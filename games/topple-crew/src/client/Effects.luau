-- Blast effects, run on each player's device: an expanding glow, a small
-- spark burst and a short camera shake. Kept small on purpose: the
-- collapse is the show.

local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Framing = require(ReplicatedStorage.Kit.Framing)
local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
local Theme = require(ReplicatedStorage.Shared.Theme)

local Effects = {}

-- The camera is lifted a little so a tall tower clears the HUD (frameTower). Humanoid.CameraOffset carries that lift
-- and the shake together, so everything that sets it goes through setOffset.
local lift = 0
local function setOffset(humanoid, jitter)
	humanoid.CameraOffset = Vector3.new(0, lift, 0) + jitter
end

local function glow(position)
	local ball = Instance.new("Part")
	ball.Shape = Enum.PartType.Ball
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball.Material = Enum.Material.Neon
	ball.Color = Config.COLOURS.accent
	ball.Size = Vector3.one * 2
	ball.Position = position
	ball.Parent = Workspace
	local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ball, info, { Size = Vector3.one * 16, Transparency = 1 }):Play()
	Debris:AddItem(ball, 0.5)
end

local function sparks(position, count)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.Position = position
	holder.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(Config.COLOURS.accent, Color3.new(1, 1, 1))
	emitter.LightEmission = 0.6
	emitter.Size = NumberSequence.new(0.6, 0)
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Speed = NumberRange.new(18, 34)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 4
	emitter.Parent = holder
	emitter:Emit(count)
	Debris:AddItem(holder, 1.5)
end

local DUST_COLOUR = Theme.colour.dust -- a token: the ground's own colour would vanish against the ground

-- A soft cloud that rises and thins out, warm grey so it reads as dust and not smoke.
-- Part of the same particle budget as the sparks (FxPlan), so a blast is bigger without costing more.
local function dust(position, count, spread)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.Position = position
	holder.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(DUST_COLOUR)
	emitter.LightEmission = 0
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.5),
		NumberSequenceKeypoint.new(1, 6),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.9, 1.6)
	emitter.Speed = NumberRange.new(3, 9)
	emitter.SpreadAngle = Vector2.new(spread, spread)
	emitter.Acceleration = Vector3.new(0, 3, 0) -- drifts upwards as it fades
	emitter.Drag = 2
	emitter.Parent = holder
	emitter:Emit(count)
	Debris:AddItem(holder, 2.5)
end

-- The device's reduced-motion request (quality line 23). Read each time, in a pcall, because it is a read-only engine
-- property whose behaviour this repo has not checked in Studio; if it cannot be read, motion stays on.
local function reducedMotion(): boolean
	local ok, value = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return ok and value == true
end
Effects.reducedMotion = reducedMotion

local function shake(strength, seconds)
	if strength <= 0 then
		return
	end
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local started = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - started) / seconds
		if t >= 1 then
			setOffset(humanoid, Vector3.zero)
			connection:Disconnect()
			return
		end
		local amount = strength * (1 - t)
		setOffset(
			humanoid,
			Vector3.new((math.random() - 0.5) * amount, (math.random() - 0.5) * amount, (math.random() - 0.5) * amount)
		)
	end)
end

-- Instant feedback for a tap, before the server confirms. The real marker is
-- made by the server, so on a slow connection it can arrive half a second late.
local PENDING_SECONDS = 1.2 -- give up on the server this long after the tap
local MARKER_SIZE = 1.6 -- keep equal to Demolition's marker

-- A ghost charge where you tapped. It goes away when the server's charge count
-- changes (the real marker is there), or after PENDING_SECONDS if it never does.
function Effects.pendingPlant(position)
	local ghost = Instance.new("Part")
	ghost.Name = "GhostCharge"
	ghost.Shape = Enum.PartType.Ball
	ghost.Anchored = true
	ghost.CanCollide = false
	ghost.CanQuery = false
	ghost.CanTouch = false
	ghost.CastShadow = false
	ghost.Material = Enum.Material.Neon
	ghost.Color = Config.COLOURS.accent
	ghost.Size = Vector3.one * MARKER_SIZE * 1.4
	ghost.Transparency = 0.45
	ghost.Position = position
	ghost.Parent = Workspace
	TweenService:Create(
		ghost,
		TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = Vector3.one * MARKER_SIZE }
	):Play()
	local function clear()
		if ghost.Parent then
			ghost:Destroy()
		end
	end
	ReplicatedStorage:GetAttributeChangedSignal(Config.ATTR.ChargesPlanted):Once(clear)
	Debris:AddItem(ghost, PENDING_SECONDS)
end

-- The countdown builds (feel rule 11, FxPlan.anticipation): the charge markers swell and burn towards white, and a low
-- rumble shakes the camera a little more each count. endAnticipation stops it (the blast calls it, and so does the HUD
-- when the countdown ends without one).
local rumbleStuds = 0
local rumbling = nil

local function rumble()
	if rumbling then
		return
	end
	rumbling = RunService.RenderStepped:Connect(function()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			setOffset(
				humanoid,
				Vector3.new(
					(math.random() - 0.5) * rumbleStuds,
					(math.random() - 0.5) * rumbleStuds,
					(math.random() - 0.5) * rumbleStuds
				)
			)
		end
	end)
end

function Effects.endAnticipation()
	if rumbling then
		rumbling:Disconnect()
		rumbling = nil
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			setOffset(humanoid, Vector3.zero)
		end
	end
	rumbleStuds = 0
end

-- Frames the tower under the HUD (#51): works out where the top of the tower is on screen and lifts the camera so it
-- sits just below the top HUD (`hudBottom`, in GUI pixels: measured from below Roblox's top bar). A short tower already below it lowers the lift back to
-- zero. The lift eases in over half a second and never goes past MAX_LIFT.
local MAX_LIFT = 80
function Effects.frameTower(hudBottom)
	local camera = Workspace.CurrentCamera
	local site = Workspace:FindFirstChild("Site")
	local tower = site and site:FindFirstChild("Tower")
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (camera and tower and humanoid) then
		return
	end
	local topY = -math.huge
	local topPart
	for _, block in tower:GetChildren() do
		if block:IsA("BasePart") and block.Position.Y > topY then
			topY, topPart = block.Position.Y, block
		end
	end
	if not topPart then
		return
	end
	local top = topPart.Position + Vector3.new(0, topPart.Size.Y / 2, 0)
	local point, onScreen = camera:WorldToViewportPoint(top)
	local height = math.max(camera.ViewportSize.Y, 1)
	local distance = math.max(point.Z, 1)
	if point.Z <= 0 then
		return -- behind the camera: nothing sensible to measure
	end
	local screenY = point.Y / height
	-- GUI pixels start below the top bar (58 px on a desktop window), but WorldToViewportPoint measures from the very
	-- top of the viewport, so add the inset: leaving it out put the tower top behind the HUD in the browser.
	local inset = GuiService:GetGuiInset().Y
	local targetY = math.clamp((hudBottom + inset + 12) / height, 0.05, 0.7)
	local wanted = Framing.liftToPlace(screenY, targetY, distance, camera.FieldOfView)
	local target = math.clamp(lift + wanted, 0, MAX_LIFT)
	local from = lift
	local started = os.clock()
	task.spawn(function()
		while true do
			local t = math.clamp((os.clock() - started) / 0.5, 0, 1)
			lift = from + (target - from) * (1 - (1 - t) ^ 2)
			if humanoid.Parent and not rumbling then
				setOffset(humanoid, Vector3.zero)
			end
			if t >= 1 then
				return
			end
			RunService.RenderStepped:Wait()
		end
	end)
	return onScreen
end

-- `step` of `steps` counts so far (1 is the first count).
function Effects.anticipate(step, steps)
	local plan = FxPlan.anticipation(step, steps, reducedMotion())
	local site = Workspace:FindFirstChild("Site")
	if site then
		local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for _, child in site:GetChildren() do
			if child.Name == "Charge" then
				TweenService:Create(child, info, {
					Size = Vector3.one * MARKER_SIZE * plan.markerScale,
					Color = Config.COLOURS.accent:Lerp(Color3.new(1, 1, 1), plan.markerWhite),
				}):Play()
			end
		end
	end
	rumbleStuds = plan.rumbleStuds
	if rumbleStuds > 0 then
		rumble()
	end
end

-- Dims a charge marker you tapped to remove. The server destroys it when it
-- agrees; if it never does, the marker comes back after PENDING_SECONDS.
function Effects.pendingRemove(marker)
	marker.Transparency = 0.75
	task.delay(PENDING_SECONDS, function()
		if marker.Parent then
			marker.Transparency = 0
		end
	end)
end

-- A quick narrowing of the field of view as the blast hits, then it springs back. One at a time, and
-- it always returns to the field of view the camera had before (Framing reads it for the start zoom).
local punching = false
local function punch(degrees)
	local camera = Workspace.CurrentCamera
	if degrees <= 0 or punching or not camera then
		return
	end
	punching = true
	local base = camera.FieldOfView
	local tweenIn =
		TweenService:Create(camera, TweenInfo.new(0.07, Enum.EasingStyle.Quad), { FieldOfView = base - degrees })
	tweenIn:Play()
	tweenIn.Completed:Once(function()
		local tweenOut = TweenService:Create(
			camera,
			TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = base }
		)
		tweenOut:Play()
		tweenOut.Completed:Once(function()
			camera.FieldOfView = base
			punching = false
		end)
	end)
end

-- positions: one per charge. The look grows with the number of charges (FxPlan), inside the particle budget.
function Effects.blast(positions)
	Effects.endAnticipation()
	local charges = #positions
	for _, position in positions do
		glow(position)
		sparks(position, FxPlan.sparksFor(charges))
		dust(position, FxPlan.dustFor(charges), 180)
	end
	local reduced = reducedMotion()
	shake(FxPlan.shakeStuds(charges, reduced), FxPlan.shakeSeconds(charges))
	punch(FxPlan.fovPunch(charges, reduced))
end

-- A puff of dust where a chunk of the tower hit the ground hard (the server decides when, FxPlan.puffAllowed).
function Effects.puff(position)
	dust(position, FxPlan.PUFF_PARTICLES, 60)
end

return Effects
