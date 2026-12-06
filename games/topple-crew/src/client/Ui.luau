--[[
	The HUD, in a chunky game style: one rounded display font, deep navy panels
	with a dark outline and a solid lip (they look like buttons you could press),
	one orange accent, gold stars, and at most three things on screen while
	playing (status chip, charge dots, DETONATE). Dan, 2 Dec 2026: the white
	pills "looked like a PowerPoint presentation"; every colour is a Theme token.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
local ResultText = require(ReplicatedStorage.Shared.ResultText)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.colour

-- Fredoka One: a chunky, rounded face that reads as a game, not a slide. It has one weight, so BOLD and MEDIUM
-- are the same font (the hierarchy comes from size and colour).
local BOLD = Font.fromEnum(Enum.Font.FredokaOne)
local MEDIUM = BOLD
local TEXT_SIZE = Theme.textSize

local function tweenInfo(motion)
	return TweenInfo.new(motion.time, motion.style, motion.direction)
end
local QUICK = tweenInfo(Theme.motion.quick)
local POP = tweenInfo(Theme.motion.pop)
local PULSE = TweenInfo.new(
	Theme.motion.pulse.time,
	Theme.motion.pulse.style,
	Theme.motion.pulse.direction,
	-1, -- repeat for ever
	true -- and back
)

local SHADOW_OFFSET = Theme.elevation.offset
local SPACE = Theme.space
local TIP_HEIGHT = 36 -- two lines of caption text on the results card

local Ui = {}

local function new(className, props, children)
	local instance = Instance.new(className)
	for key, value in props do
		if key ~= "Parent" then
			instance[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	instance.Parent = props.Parent
	return instance
end

local function corner(radius)
	return new("UICorner", { CornerRadius = radius })
end

local function padding(vertical, horizontal)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, vertical),
		PaddingBottom = UDim.new(0, vertical),
		PaddingLeft = UDim.new(0, horizontal),
		PaddingRight = UDim.new(0, horizontal),
	})
end

-- Text on a panel: white by default, with a dark outline so it pops off the navy.
local function label(props)
	props.BackgroundTransparency = 1
	props.FontFace = props.FontFace or MEDIUM
	props.TextColor3 = props.TextColor3 or C.onPanel
	props.TextSize = props.TextSize or TEXT_SIZE.body
	return new("TextLabel", props)
end

local function outline(colour, thickness)
	return new("UIStroke", {
		Color = colour,
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

-- A light-to-slightly-darker wash from the top: the gradient multiplies the fill, so the top is the true colour
-- (what the contrast audit reads) and the bottom is a little deeper, which makes a flat fill look rounded.
local function wash()
	return new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.8, 0.8, 0.8)),
		Rotation = 90,
	})
end

-- How much taller (and wider) than its surface a card's group is: the lip showing underneath, and the outline
-- on every side. The outline is drawn outside its frame, and a CanvasGroup clips what is outside it, so the
-- group has to leave room for it (the first version clipped DETONATE's outline flat at the top and sides).
local function extra(stroke)
	return Vector2.new(2 * stroke, SHADOW_OFFSET + 2 * stroke)
end

-- A card that fades as one piece: a CanvasGroup holding a solid lip (the chunky
-- edge under it) and an outlined surface. `Size` is the surface; the group is bigger by `extra`.
-- Returns (group, surface). Put content in the surface. `Colour` is the fill, `Lip` the edge under it.
local function card(props)
	local stroke = props.StrokeThickness or Theme.stroke.card
	local more = extra(stroke)
	local group = new("CanvasGroup", {
		Name = props.Name,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = props.Size + UDim2.fromOffset(more.X, more.Y),
		BackgroundTransparency = 1,
		Parent = props.Parent,
	})
	local inner = UDim2.new(1, -more.X, 1, -more.Y) -- the surface, which follows the group if it is resized
	new("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(stroke, stroke + SHADOW_OFFSET),
		Size = inner,
		BackgroundColor3 = props.Lip or C.panelLip,
		BackgroundTransparency = Theme.elevation.lipTransparency,
		ZIndex = 1,
		Parent = group,
	}, { corner(props.Radius), outline(C.panelLip, stroke) })
	local surface = new(props.SurfaceClass or "Frame", {
		Name = "Surface",
		Position = UDim2.fromOffset(stroke, stroke),
		Size = inner,
		BackgroundColor3 = props.Colour or C.panel,
		ZIndex = 2,
		Parent = group,
	}, { corner(props.Radius), outline(C.panelLip, stroke), wash() })
	return group, surface
end

-- Width in pixels of a line of text in the HUD font, so a bar can hug its text instead of being a fixed
-- (too wide) size. Falls back to an estimate if the measuring service is unavailable.
local textParams = nil
local function textWidth(text, size)
	if not textParams then
		textParams = Instance.new("GetTextBoundsParams")
		textParams.Font = BOLD
		textParams.Width = 10000
	end
	textParams.Text = text
	textParams.Size = size
	local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, textParams)
	return if ok then bounds.X else #text * size * 0.58
end

local function fade(group, visible)
	if visible then
		group.Visible = true
	end
	local tween = TweenService:Create(group, QUICK, { GroupTransparency = if visible then 0 else 1 })
	tween:Play()
	if not visible then
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and group.GroupTransparency >= 1 then
				group.Visible = false
			end
		end)
	end
end

-- Builds the HUD. onDetonate is called when DETONATE is pressed. `parent` is
-- where the ScreenGui goes (default: the local player's PlayerGui); the device
-- matrix passes StarterGui so it can audit the HUD in Edit mode. `onInvite` is
-- called when "Invite friends" on the results card is tapped.
function Ui.mount(onDetonate, parent, onInvite, onMute)
	local gui = new("ScreenGui", {
		Name = "Hud",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		-- Keep the HUD out of notches, rounded corners and home bars, and out from under Roblox's own top bar
		-- (menu, chat, headset): DeviceSafeInsets alone let the status chip slide under it on narrow screens.
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Parent = parent or Players.LocalPlayer:WaitForChild("PlayerGui"),
	})

	-- Status chip (top centre): a short line of text and the charge dots. It is as wide as its text, no wider
	-- (Dan, 2 Dec 2026: "the bar is too large"); resizeChip sets that whenever the text or dot count changes.
	local CHIP_HEIGHT, CHIP_PADDING, CHIP_GAP = 38, 18, 14
	local CHIP_TOP = SPACE.sm + SPACE.xs
	local cardExtra = extra(Theme.stroke.card)
	local chip, chipSurface = card({
		Name = "Chip",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, CHIP_TOP),
		Size = UDim2.fromOffset(240, CHIP_HEIGHT),
		Radius = UDim.new(Theme.radius.pill, 0),
		Parent = gui,
	})
	padding(0, CHIP_PADDING).Parent = chipSurface
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, CHIP_GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = chipSurface,
	})
	local chipText = label({
		Name = "Text",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		TextSize = TEXT_SIZE.chip,
		LayoutOrder = 1,
		Parent = chipSurface,
	})
	local dotCount = 0
	local function resizeChip()
		local width = textWidth(chipText.Text, TEXT_SIZE.chip) + 2 * CHIP_PADDING + 6
		if dotCount > 0 then
			width += CHIP_GAP + dotCount * 12 + (dotCount - 1) * 6
		end
		if gui.AbsoluteSize.X > 0 then
			width = math.min(width, gui.AbsoluteSize.X - SPACE.lg - cardExtra.X)
		end
		chip.Size = UDim2.fromOffset(width + cardExtra.X, CHIP_HEIGHT + cardExtra.Y)
	end
	local dots = new("Frame", {
		Name = "Dots",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 12),
		LayoutOrder = 2,
		Parent = chipSurface,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}),
	})

	-- Daily contract line, just under the chip. Shown while planning.
	local CONTRACT_HEIGHT = 24
	local contract, contractSurface = card({
		Name = "Contract",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, CHIP_TOP + CHIP_HEIGHT + cardExtra.Y + SPACE.xs),
		Size = UDim2.fromOffset(200, CONTRACT_HEIGHT), -- as wide as its text; setContract sizes it
		Radius = UDim.new(Theme.radius.pill, 0),
		Parent = gui,
	})
	contract.Visible = false
	contract.GroupTransparency = 1
	local contractText = label({
		Name = "Text",
		Size = UDim2.fromScale(1, 1),
		TextSize = TEXT_SIZE.caption,
		TextColor3 = C.onPanelMuted,
		Parent = contractSurface,
	})

	-- DETONATE (bottom right, in thumb reach).
	local detonate, button = card({
		Name = "Detonate",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -SPACE.lg, 1, -SPACE.lg),
		Size = UDim2.fromOffset(136, 136),
		Radius = UDim.new(Theme.radius.pill, 0),
		Colour = C.primary,
		Lip = C.primaryLip,
		StrokeThickness = Theme.stroke.button,
		SurfaceClass = "TextButton",
		Parent = gui,
	})
	button.AutoButtonColor = false
	button.Text = "DETONATE"
	button.FontFace = BOLD
	button.TextSize = TEXT_SIZE.heading
	button.TextColor3 = C.onPrimary
	-- a glossy highlight near the top, so the ready button reads as a dome; hidden while it is disabled
	local shine = new("Frame", {
		Name = "Shine",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromScale(0.5, 0.14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.55,
		Visible = false,
		ZIndex = 3,
		Parent = button,
	}, { corner(UDim.new(1, 0)) })
	local buttonScale = new("UIScale", { Parent = button })
	local pulseScale = new("UIScale", { Parent = detonate }) -- separate from the press scale, so they multiply
	local detonateEnabled = false
	button.Activated:Connect(function()
		if not detonateEnabled then
			return
		end
		buttonScale.Scale = 0.9
		TweenService:Create(buttonScale, POP, { Scale = 1 }):Play()
		onDetonate()
	end)

	-- Music toggle: a 48 px round button with a note, struck through when the music is off.
	local MUTE_SIZE = 48
	local muteButton = new("TextButton", {
		Name = "Mute",
		-- Bottom right, just left of DETONATE: Roblox's chat window covers the top left on a desktop window (found in the
		-- browser on 3 Dec 2026, #51), and the thumb is already there on a phone.
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -(SPACE.lg + 136 + SPACE.lg), 1, -SPACE.lg), -- a full 24 px clear of DETONATE: its pulse grows it
		Size = UDim2.fromOffset(MUTE_SIZE, MUTE_SIZE),
		BackgroundColor3 = C.panel,
		AutoButtonColor = false,
		Text = "♪",
		FontFace = Font.fromEnum(Enum.Font.SourceSansBold), -- the note glyph is not in every font
		TextSize = 30,
		TextColor3 = C.onPanel,
		Parent = gui,
	}, {
		corner(UDim.new(1, 0)),
		new(
			"UIStroke",
			{ Color = C.panelLip, Thickness = Theme.stroke.card, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
		),
	})
	local muteStrike = new("Frame", {
		Name = "Strike",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.8, 0, 0, 4),
		Rotation = -45,
		BackgroundColor3 = C.primary,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = muteButton,
	}, { corner(UDim.new(1, 0)) })
	muteButton.Activated:Connect(function()
		if onMute then
			onMute()
		end
	end)

	-- Results card (centre).
	local result, resultSurface = card({
		Name = "Result",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 208 + TIP_HEIGHT + 8),
		Radius = UDim.new(0, Theme.radius.card),
		Parent = gui,
	})
	result.Visible = false
	result.GroupTransparency = 1
	local resultScale = new("UIScale", { Parent = result })
	padding(18, 24).Parent = resultSurface
	new("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = resultSurface,
	})
	local starRow = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		LayoutOrder = 1,
		Parent = resultSurface,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
		}),
	})
	local stars = {}
	for i = 1, 3 do
		local star = label({
			Text = "★",
			FontFace = BOLD,
			TextSize = 48,
			TextColor3 = C.trackOnPanel,
			TextStrokeColor3 = C.panelLip,
			TextStrokeTransparency = 0,
			Size = UDim2.fromOffset(52, 52),
			LayoutOrder = i,
			Parent = starRow,
		})
		star:SetAttribute("AuditSkip", "contrast") -- decorative; the title says the result
		stars[i] = { label = star, scale = new("UIScale", { Parent = star }) }
	end
	local title = label({
		FontFace = BOLD,
		TextSize = TEXT_SIZE.title,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 2,
		Parent = resultSurface,
	})
	local detail = label({
		TextSize = TEXT_SIZE.body,
		TextColor3 = C.onPanelMuted,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = 3,
		Parent = resultSurface,
	})
	-- Why this score: the one next thing that would earn another star (ResultText).
	local tip = label({
		Name = "Tip",
		TextSize = TEXT_SIZE.caption,
		TextColor3 = C.onPanelMuted,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, TIP_HEIGHT),
		LayoutOrder = 4,
		Parent = resultSurface,
	})
	local footer = label({
		Text = "Next site in a moment",
		TextSize = TEXT_SIZE.caption,
		TextColor3 = C.onPanelMuted,
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 5,
		Parent = resultSurface,
	})
	footer.TextTransparency = 0.2
	local inviteButton = new("TextButton", {
		Name = "Invite",
		Text = "Invite friends",
		FontFace = BOLD,
		TextSize = TEXT_SIZE.body,
		TextColor3 = C.onPrimary,
		BackgroundColor3 = C.primary,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(200, 48),
		LayoutOrder = 6,
		Visible = false,
		Parent = resultSurface,
	}, { corner(UDim.new(Theme.radius.pill, 0)), outline(C.panelLip, Theme.stroke.card) })
	local RESULT_HEIGHT = 208 + TIP_HEIGHT + 8 -- the card as it was (220, less 12 of padding), plus the tip line and its gap
	local INVITE_EXTRA = 56 -- button 48 + gap 8
	inviteButton.Activated:Connect(function()
		if onInvite then
			onInvite()
		end
	end)

	local api = { gui = gui }

	-- Pass nil to hide the chip.
	-- Shows whether the music is off (a struck-through note) or on.
	function api.setMuted(muted)
		muteStrike.Visible = muted
		muteButton.TextColor3 = if muted then C.onPanelMuted else C.onPanel
	end

	-- Where the top HUD (status chip and daily line) ends, in the pixels `Camera:WorldToViewportPoint` uses, so the
	-- camera can keep the tower below it (Effects.frameTower).
	function api.topHudBottom()
		return gui.AbsolutePosition.Y + CHIP_TOP + CHIP_HEIGHT + cardExtra.Y + SPACE.xs + CONTRACT_HEIGHT + cardExtra.Y
	end

	function api.setStatus(text)
		if text then
			chipText.Text = text
			resizeChip()
		end
		fade(chip, text ~= nil)
	end

	-- Pass nil to hide the daily contract line. The line is as wide as its text, and never wider than the screen.
	function api.setContract(text)
		if text then
			contractText.Text = text
			local width = textWidth(text, TEXT_SIZE.caption) + 2 * SPACE.md + 6
			if gui.AbsoluteSize.X > 0 then
				width = math.min(width, gui.AbsoluteSize.X - SPACE.lg - cardExtra.X)
			end
			contract.Size = UDim2.fromOffset(width + cardExtra.X, CONTRACT_HEIGHT + cardExtra.Y)
		end
		fade(contract, text ~= nil)
	end

	-- Replaces the small line at the bottom of the results card.
	function api.setFooter(text)
		footer.Text = text
	end

	-- Shows or hides "Invite friends" on the results card (and sizes the card to fit).
	function api.setInviteAvailable(available)
		inviteButton.Visible = available
		result.Size =
			UDim2.fromOffset(340 + cardExtra.X, RESULT_HEIGHT + (if available then INVITE_EXTRA else 0) + cardExtra.Y)
	end

	function api.setCharges(planted, max)
		local existing = dots:GetChildren()
		local frames = {}
		for _, child in existing do
			if child:IsA("Frame") then
				table.insert(frames, child)
			end
		end
		for i = #frames + 1, max do
			table.insert(
				frames,
				new("Frame", {
					Name = `Dot{i}`,
					LayoutOrder = i,
					Size = UDim2.fromOffset(12, 12),
					Parent = dots,
				}, { corner(UDim.new(1, 0)) })
			)
		end
		table.sort(frames, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		for i, frame in frames do
			frame.Visible = i <= max
			TweenService:Create(frame, QUICK, { BackgroundColor3 = if i <= planted then C.primary else C.trackOnPanel })
				:Play()
		end
		dots.Visible = max > 0
		dotCount = max
		resizeChip()
	end

	-- A slow, gentle pulse on DETONATE to say "press this" (first-round guide). Off by default.
	local pulseTween = nil
	function api.setDetonatePulse(on)
		if on and not pulseTween then
			pulseTween = TweenService:Create(pulseScale, PULSE, { Scale = 1.08 })
			pulseTween:Play()
		elseif not on and pulseTween then
			pulseTween:Cancel()
			pulseTween = nil
			pulseScale.Scale = 1
		end
	end

	-- state: "ready", "disabled" or "hidden"
	function api.setDetonate(state)
		detonateEnabled = state == "ready"
		button.Active = detonateEnabled
		if state == "hidden" then
			fade(detonate, false)
		else
			-- Show it with a fade-in, not by setting the properties: a fade-OUT from the end of the last round is usually
			-- still running when the new round starts (the HUD re-renders as the charge count resets, a few milliseconds
			-- before the phase changes), and a plain assignment does not stop it. It finished and hid the button, so from
			-- round 2 DETONATE was missing until a charge was planted (found in the browser, 3 Dec 2026). A new tween on
			-- the same property cancels the old one.
			fade(detonate, true)
			-- Ready: glossy orange, dark label. Disabled: dark slate with a white label and a dark lip, which looks
			-- like a button waiting for you, not a dead grey disc. Never a faded orange: that put the label at 1.6:1.
			shine.Visible = detonateEnabled
			button.TextColor3 = if detonateEnabled then C.onPrimary else C.onPanel
			TweenService
				:Create(button, QUICK, { BackgroundColor3 = if detonateEnabled then C.primary else C.disabledOnPanel })
				:Play()
			TweenService
				:Create(
					detonate.Lip,
					QUICK,
					{ BackgroundColor3 = if detonateEnabled then C.primaryLip else C.panelLip }
				)
				:Play()
		end
	end

	-- The target share can be tuned by the server (server/Tuning), so read its attribute.
	local function starShare()
		return ReplicatedStorage:GetAttribute(Config.ATTR.StarShare) or Config.TARGET_SHARE_FOR_STAR
	end

	-- `onStar(i)` (optional) is called as each earned star pops in, for its sound.
	function api.showResult(outcome, onStar)
		local words = ResultText.explain(outcome, starShare())
		title.Text = words.title
		detail.Text = words.detail
		tip.Text = words.tip

		for i, star in stars do
			star.label.TextColor3 = if i <= outcome.stars then C.star else C.trackOnPanel
			star.scale.Scale = 0
		end
		resultScale.Scale = 0.9
		fade(result, true)
		TweenService:Create(resultScale, POP, { Scale = 1 }):Play()
		for i, star in stars do
			task.delay(0.15 + i * 0.15, function()
				TweenService:Create(star.scale, POP, { Scale = 1 }):Play()
				if onStar and i <= outcome.stars then
					onStar(i)
				end
			end)
		end
	end

	-- Confetti for a perfect round (feel rule 12): FxPlan.confettiPieces(stars) small pieces fall from the top in the
	-- palette's own colours. No flash: they are opaque and fall once. They are decoration, so the audit skips them.
	local confettiColours = { C.star, C.primary, C.target, C.petal1, C.petal4 }
	function api.confetti(starCount, reduced)
		local pieces = FxPlan.confettiPieces(starCount, reduced)
		if pieces == 0 then
			return
		end
		local layer = new("Frame", {
			Name = "Confetti",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Active = false,
			ClipsDescendants = true,
			ZIndex = 20,
			Parent = gui,
		})
		layer:SetAttribute("AuditSkip", "all") -- decoration, falls off screen by design
		for i = 1, pieces do
			local fall = 1.6 + math.random() * 1.0
			local piece = new("Frame", {
				Name = "Piece",
				Size = UDim2.fromOffset(8, 14),
				Position = UDim2.fromScale(math.random(), -0.05),
				Rotation = math.random(0, 359),
				BackgroundColor3 = confettiColours[i % #confettiColours + 1],
				BorderSizePixel = 0,
				ZIndex = 20,
				Parent = layer,
			})
			TweenService:Create(
				piece,
				TweenInfo.new(fall, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromScale(math.random(), 1.08), Rotation = piece.Rotation + math.random(-360, 360) }
			):Play()
		end
		task.delay(3, function()
			layer:Destroy()
		end)
	end

	function api.hideResult()
		if result.Visible then
			fade(result, false)
		end
	end

	return api
end

return Ui
