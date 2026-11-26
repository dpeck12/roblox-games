-- Blast effects, run on each player's device: an expanding glow, a small
-- spark burst and a short camera shake. Kept small on purpose: the
-- collapse is the show.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local SPARKS = 40
local SHAKE_SECONDS = 0.45
local SHAKE_STUDS = 0.6

local Effects = {}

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

local function sparks(position)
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
	emitter:Emit(SPARKS)
	Debris:AddItem(holder, 1.5)
end

local function shake()
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local started = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - started) / SHAKE_SECONDS
		if t >= 1 then
			humanoid.CameraOffset = Vector3.zero
			connection:Disconnect()
			return
		end
		local strength = SHAKE_STUDS * (1 - t)
		humanoid.CameraOffset = Vector3.new(
			(math.random() - 0.5) * strength,
			(math.random() - 0.5) * strength,
			(math.random() - 0.5) * strength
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

function Effects.blast(positions)
	for _, position in positions do
		glow(position)
		sparks(position)
	end
	shake()
end

return Effects
