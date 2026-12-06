--[[
	Client entry point: input (tap or click a block to plant a charge, Space
	or the button to detonate), the HUD, and blast effects. The server owns
	the round; this script only asks and displays.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Framing = require(ReplicatedStorage.Kit.Framing)
local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
local Guide = require(ReplicatedStorage.Shared.Guide)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Effects = require(script.Effects)
local Haptics = require(script.Haptics)
local Music = require(script.Music)
local Sfx = require(script.Sfx)
local Ui = require(script.Ui)

local PHASE = Config.PHASE
local ATTR = Config.ATTR

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local plantCharge = remotes:WaitForChild(Config.REMOTES.PlantCharge)
local detonate = remotes:WaitForChild(Config.REMOTES.Detonate)
local setMuted = remotes:WaitForChild(Config.REMOTES.SetMuted)
local blast = remotes:WaitForChild(Config.REMOTES.Blast)
local inviteTapped = remotes:WaitForChild(Config.REMOTES.Invite)
local impact = remotes:WaitForChild(Config.REMOTES.Impact)

local player = Players.LocalPlayer

local function get(attribute)
	return ReplicatedStorage:GetAttribute(attribute)
end

-- Daily contract text. The server sets DailySite on ReplicatedStorage and the
-- player's own streak and done flag as attributes on the Player.
local function dailyInfo()
	local streak = player:GetAttribute(Config.PLAYER_ATTR.DailyStreak) or 0
	local done = player:GetAttribute(Config.PLAYER_ATTR.DailyDone) == true
	return get(ATTR.DailySite), streak, done
end

-- Stars needed for the daily contract. The server can tune it (server/Tuning), so read its
-- attribute; Config is the fallback until the first round sets it.
local function contractStars()
	return ReplicatedStorage:GetAttribute(Config.ATTR.ContractStars) or Config.CONTRACT_STARS
end

-- The line under the status chip while planning. nil when there is no daily site yet.
local function contractLine()
	local site, streak, done = dailyInfo()
	if not site then
		return nil
	end
	local streakText = if streak > 0 then ` · {streak}-day streak` else ""
	if done then
		return `Daily contract done{streakText}`
	end
	-- A round with a daily modifier names it in place of "Daily" ("Light Touch: 2 stars on Skyline").
	local label = get(ATTR.Modifier)
	if not label or label == "" then
		label = "Daily"
	end
	return `{label}: {contractStars()} stars on {site}{streakText}` -- short, so it fits a phone held upright
end

-- The small line at the bottom of the results card.
local function footerLine()
	local site, streak, done = dailyInfo()
	if not site then
		return "Next site in a moment"
	end
	if done then
		return if streak > 1 then `Daily done · {streak}-day streak` else "Daily contract done"
	end
	return `Daily: {contractStars()} stars on {site}`
end

-- "Invite friends" only shows when Roblox says this player can send invites.
local inviteAllowed = false
task.spawn(function()
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
	inviteAllowed = ok and can == true
end)

-- First-round guide: pulsing outlines on the blocks to tap (Guide.pickBases), for this player only.
local guideHighlights = {}
local function clearGuideBlocks()
	for _, highlight in guideHighlights do
		highlight:Destroy()
	end
	table.clear(guideHighlights)
end

-- Outlines `count` base blocks, or clears them when count is 0. Rebuilt when the site changes (new round).
local function showGuideBlocks(count)
	if count <= 0 then
		clearGuideBlocks()
		return
	end
	if #guideHighlights > 0 and guideHighlights[1].Parent then
		return
	end
	clearGuideBlocks()
	local site = Workspace:FindFirstChild("Site")
	local tower = site and site:FindFirstChild("Tower")
	local zone = site and site:FindFirstChild("TargetZone")
	if not (tower and zone) then
		return
	end
	local blocks = {}
	for _, child in tower:GetChildren() do
		if child:IsA("BasePart") then
			table.insert(blocks, child)
		end
	end
	for _, block in Guide.pickBases(blocks, zone.Position, count) do
		local highlight = Instance.new("Highlight")
		highlight.Name = "GuideHighlight"
		highlight.Adornee = block
		highlight.FillColor = Config.COLOURS.accent
		highlight.OutlineColor = Color3.new(1, 1, 1)
		highlight.FillTransparency = 0.5
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = block
		-- A pointer above the block: the outline is a few pixels at the start distance (3 Dec 2026, #51), so a
		-- bobbing orange arrow with a white edge says where to tap, and stays one size on screen.
		local pointer = Instance.new("BillboardGui")
		pointer.Name = "GuidePointer"
		pointer.Adornee = block
		pointer.AlwaysOnTop = true
		pointer.Size = UDim2.fromOffset(44, 44)
		pointer.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
		pointer.Parent = highlight
		local arrow = Instance.new("TextLabel")
		arrow.BackgroundTransparency = 1
		arrow.Size = UDim2.fromScale(1, 1)
		arrow.Text = "▼"
		arrow.TextSize = 40
		arrow.FontFace = Font.fromEnum(Enum.Font.SourceSansBold)
		arrow.TextColor3 = Config.COLOURS.accent
		arrow.TextStrokeColor3 = Color3.new(1, 1, 1)
		arrow.TextStrokeTransparency = 0
		arrow.Parent = pointer
		local bob = Theme.motion.pulse
		TweenService:Create(
			arrow,
			TweenInfo.new(bob.time, bob.style, bob.direction, -1, true),
			{ Position = UDim2.fromOffset(0, 8) }
		):Play()
		local pulse = Theme.motion.pulse
		TweenService:Create(
			highlight,
			TweenInfo.new(pulse.time, pulse.style, pulse.direction, -1, true),
			{ FillTransparency = 0.15 }
		):Play()
		table.insert(guideHighlights, highlight)
	end
end

local muted = false -- the music is off (saved with progress; the server publishes it as a player attribute)
local resultShown = false -- the results card is up for this round's score
local countdownTotal = 0 -- how many counts this countdown has (the first number it showed)
local lastTick = 0 -- the countdown number whose tick last played, so each number ticks once
local render

local ui
ui = Ui.mount(
	function()
		-- Respond at once; the server's countdown follows a moment later on a slow
		-- connection. render() puts the real state back if nothing changes.
		Sfx.press()
		Haptics.press()
		ui.setDetonate("disabled")
		ui.setStatus("Here we go…")
		task.delay(2, function()
			render()
		end)
		detonate:FireServer()
	end,
	nil,
	function()
		-- Roblox's own invite prompt; the server only counts it (analytics).
		pcall(SocialService.PromptGameInvite, SocialService, player)
		inviteTapped:FireServer()
	end,
	function()
		-- The music toggle: answer at once, then tell the server so it is saved. The player attribute the
		-- server publishes brings every client back to the saved value.
		muted = not muted
		ui.setMuted(muted)
		Music.update(get(ATTR.Phase) or "Plan", get(ATTR.Countdown) or 0, muted)
		setMuted:FireServer(muted)
	end
)
ui.setMuted(muted)

-- Refreshes only the contract line and the results footer (not the whole HUD, so
-- the stars do not replay when the streak arrives a moment after the result).
local function renderContract()
	local phase = get(ATTR.Phase)
	ui.setContract(if phase == PHASE.Plan then contractLine() else nil)
	if phase == PHASE.Score then
		ui.setFooter(footerLine())
	end
end

function render()
	local phase = get(ATTR.Phase)
	Music.update(phase or "Plan", get(ATTR.Countdown) or 0, muted)
	local planted = get(ATTR.ChargesPlanted) or 0
	local max = get(ATTR.ChargesMax) or 0
	ui.setCharges(planted, max)

	local countdown = get(ATTR.Countdown) or 0
	if phase ~= PHASE.Score then
		resultShown = false
	end
	local step = Guide.step({
		phase = phase,
		countdown = countdown,
		planted = planted,
		max = max,
		rounds = player:GetAttribute(Config.PLAYER_ATTR.Rounds) or false,
	})
	ui.setDetonatePulse(step == "detonate")
	showGuideBlocks(if step == "plant" then Guide.count(max) else 0)
	if countdown ~= lastTick then
		lastTick = countdown
		if phase == PHASE.Plan and countdown > 0 then
			Sfx.tick(countdown)
			Haptics.tick()
			-- The countdown builds (feel rule 11): the first count seen is the length of the countdown.
			countdownTotal = math.max(countdownTotal, countdown)
			local count = countdownTotal - countdown + 1
			Effects.anticipate(count, countdownTotal)
			Sfx.rumble(FxPlan.anticipation(count, countdownTotal).rumbleVolume)
		else
			countdownTotal = 0
			Effects.endAnticipation()
		end
	end
	if phase == PHASE.Plan and countdown > 0 then
		ui.hideResult()
		ui.setStatus(`Blast in {countdown}…`)
		ui.setDetonate("disabled")
	elseif phase == PHASE.Plan then
		ui.hideResult()
		ui.setStatus(Guide.text(step) or (if planted == 0 then "Tap the tower to plant" else "Plant more, or detonate"))
		ui.setDetonate(if planted > 0 then "ready" else "disabled")
	elseif phase == PHASE.Collapse then
		ui.setStatus("Here it goes…")
		ui.setDetonate("hidden")
	elseif phase == PHASE.Score then
		ui.setStatus(nil)
		ui.setDetonate("hidden")
		-- Once per result: render also runs when the saved round count arrives a moment after the
		-- score, and showing the card again would replay the stars (and their chimes).
		ui.setInviteAvailable(inviteAllowed)
		if resultShown then
			renderContract()
			return
		end
		resultShown = true
		ui.showResult({
			stars = get(ATTR.Stars) or 0,
			onTarget = get(ATTR.OnTarget) or 0,
			cafeSafe = get(ATTR.CafeSafe) == true,
			spare = get(ATTR.Spare) or 0,
		}, function(index)
			Sfx.star(index)
			Haptics.star()
			if index == 3 then
				ui.confetti(3, Effects.reducedMotion())
				Sfx.fanfare()
			end
		end)
		ui.setInviteAvailable(inviteAllowed)
	end
	renderContract()
end

for _, attribute in { ATTR.Phase, ATTR.ChargesPlanted, ATTR.ChargesMax, ATTR.Countdown } do
	ReplicatedStorage:GetAttributeChangedSignal(attribute):Connect(render)
end
for _, attribute in { Config.PLAYER_ATTR.DailyStreak, Config.PLAYER_ATTR.DailyDone } do
	player:GetAttributeChangedSignal(attribute):Connect(renderContract)
end
player:GetAttributeChangedSignal(Config.PLAYER_ATTR.Rounds):Connect(render)
player:GetAttributeChangedSignal(Config.PLAYER_ATTR.Muted):Connect(function()
	muted = player:GetAttribute(Config.PLAYER_ATTR.Muted) == true
	ui.setMuted(muted)
	render()
end)
ReplicatedStorage:GetAttributeChangedSignal(ATTR.DailySite):Connect(renderContract)
ReplicatedStorage:GetAttributeChangedSignal(ATTR.Modifier):Connect(renderContract)
muted = player:GetAttribute(Config.PLAYER_ATTR.Muted) == true -- the saved choice, if it loaded before this script ran
ui.setMuted(muted)
render()

-- The charge marker already on this block, if any. Markers sit on a block's
-- surface, so one whose position is on the block's faces belongs to it.
local function chargeOn(block)
	local site = Workspace:FindFirstChild("Site")
	if not site then
		return nil
	end
	local half = block.Size / 2 + Vector3.one * 0.1
	for _, child in site:GetChildren() do
		if child.Name == "Charge" then
			local offset = block.CFrame:PointToObjectSpace(child.Position)
			if math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z then
				return child
			end
		end
	end
	return nil
end

-- Show what the tap will do straight away, before the server answers. The
-- server still decides: if it disagrees, the ghost or dimmed marker times out.
local function showTapFeedback(block, position)
	local existing = chargeOn(block)
	if existing then
		Effects.pendingRemove(existing)
		Sfx.remove()
		Haptics.remove()
	elseif (get(ATTR.ChargesPlanted) or 0) >= (get(ATTR.ChargesMax) or 0) then
		ui.setStatus("All charges used")
		task.delay(1.8, render)
	else
		Effects.pendingPlant(position)
		Sfx.plant()
		Haptics.plant()
	end
end

local function tryPlant(screenPosition)
	if get(ATTR.Phase) ~= PHASE.Plan then
		return
	end
	local camera = Workspace.CurrentCamera
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if hit and hit.Instance:GetAttribute(Config.ROLE_ATTRIBUTE) then
		showTapFeedback(hit.Instance, hit.Position)
		plantCharge:FireServer(hit.Instance, hit.Position)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		tryPlant(input.Position)
	elseif input.KeyCode == Enum.KeyCode.Space and (get(ATTR.ChargesPlanted) or 0) > 0 then
		detonate:FireServer()
	end
end)

UserInputService.TouchTapInWorld:Connect(function(position, processed)
	if not processed then
		tryPlant(position)
	end
end)

impact.OnClientEvent:Connect(function(position)
	if typeof(position) == "Vector3" then
		Effects.puff(position)
	end
end)

blast.OnClientEvent:Connect(function(positions)
	Effects.blast(positions)
	Sfx.blast(#positions)
	Haptics.blast(#positions)
end)

-- Start each life zoomed out far enough to see the whole site. Forcing the
-- minimum zoom for one frame moves the camera out, then players can zoom freely.
-- The distance depends on the screen: held upright, a phone shows far less width, so
-- the camera starts further back to keep the target zone on screen (Framing, docs/portrait.md).
local MIN_START_ZOOM = 60
local SPAWN_TO_TOWER = 50 -- studs from where the player stands to the tower (the camera is this much nearer the avatar)
local TOWER_SHARE = 0.4 -- how much of the screen's height the tallest tower should fill
local function frameTower()
	Effects.frameTower(ui.topHudBottom())
end

local function zoomOut()
	local camera = Workspace.CurrentCamera
	local size = camera.ViewportSize
	-- Far enough back for the site's width AND for the tallest tower's height (it was cut off at the top of the screen).
	local heightZoom = Framing.distanceForHeight(Config.SITE_HEIGHT, camera.FieldOfView, TOWER_SHARE) - SPAWN_TO_TOWER
	local zoom = Framing.startZoom(
		size.X / math.max(size.Y, 1),
		camera.FieldOfView,
		math.max(MIN_START_ZOOM, heightZoom),
		player.CameraMaxZoomDistance,
		Config.SITE_SPAN
	)
	local normalMin = player.CameraMinZoomDistance
	player.CameraMinZoomDistance = zoom
	-- Hold the minimum until the camera has really moved out (a slow device can take more than a tenth of a second),
	-- but never for more than two seconds.
	local started = os.clock()
	repeat
		task.wait(0.1)
	until (camera.CFrame.Position - camera.Focus.Position).Magnitude >= zoom - 1 or os.clock() - started > 2
	player.CameraMinZoomDistance = normalMin
	task.wait(0.3)
	frameTower()
end
-- Every round builds a new site (a different height): lift the camera again once it has arrived.
Workspace.ChildAdded:Connect(function(child)
	if child.Name == "Site" then
		task.delay(1, frameTower)
	end
end)
player.CharacterAdded:Connect(zoomOut)
if player.Character then
	task.spawn(zoomOut)
end

-- Turning the phone changes the aspect ratio: frame the site again (once things settle).
local reframing = false
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	if reframing then
		return
	end
	reframing = true
	task.delay(0.4, function()
		reframing = false
		zoomOut()
	end)
end)
