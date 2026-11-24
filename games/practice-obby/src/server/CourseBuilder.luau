--[[
	Builds a simple 10-stage course from code, so the game is playable the
	first time you open it. To build your own course in Studio, put it in a
	folder called Course in Workspace: the builder then leaves it alone.

	Your own course needs:
	- Checkpoints: SpawnLocations tagged "Checkpoint", each with a number
	  attribute "Stage" (0 for the start, then 1, 2, 3...). Set Neutral on,
	  AllowTeamChangeOnTouch off and Duration 0.
	- Hazards: any part tagged "KillPart".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local STAGE_COUNT = 10
local PLATFORMS_PER_STAGE = 4
local PLATFORM_DEPTH = 5
local BAR_PLATFORM_DEPTH = 8
local RISE_PER_PLATFORM = 0.5
local PAD_SIZE = Vector3.new(12, 1, 12)
local KILL_FLOOR_DROP = 20

local PLATFORM_COLOUR = Color3.fromRGB(235, 235, 240)
local START_COLOUR = Color3.fromRGB(160, 170, 185)
local CHECKPOINT_COLOUR = Color3.fromRGB(70, 200, 120)
local FINISH_COLOUR = Color3.fromRGB(255, 200, 40)
local KILL_COLOUR = Color3.fromRGB(230, 50, 50)

local CourseBuilder = {}

local function makePart(className, props, parent)
	local part = Instance.new(className)
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Material = Enum.Material.SmoothPlastic
	for name, value in props do
		part[name] = value
	end
	part.Parent = parent
	return part
end

local function makeCheckpoint(stage, position, colour, parent)
	local pad = makePart("SpawnLocation", {
		Name = `Checkpoint{stage}`,
		Size = PAD_SIZE,
		Position = position,
		Color = colour,
		Duration = 0, -- no spawn force field
		Neutral = true,
		AllowTeamChangeOnTouch = false,
	}, parent)
	pad:SetAttribute(Config.STAGE_ATTRIBUTE, stage)
	pad:AddTag(Config.CHECKPOINT_TAG)
end

local function makeKillPart(props, parent)
	props.Color = KILL_COLOUR
	props.Material = Enum.Material.Neon
	local part = makePart("Part", props, parent)
	part:AddTag(Config.KILL_TAG)
end

function CourseBuilder.buildIfMissing()
	if Workspace:FindFirstChild("Course") then
		return
	end

	local course = Instance.new("Folder")
	course.Name = "Course"

	makeCheckpoint(0, Vector3.zero, START_COLOUR, course)
	local edge = PAD_SIZE.Z / 2 -- far (z) edge of the last thing placed
	local height = 0

	for stage = 1, STAGE_COUNT do
		-- Later stages: wider gaps, narrower platforms, more zig-zag.
		-- A default character jumps about 8 studs on the flat, so gaps stay under 7.
		local gap = 3 + stage * 0.3
		local width = math.max(4, 8 - stage * 0.4)
		local sway = math.min(stage * 0.5, 3)

		for i = 1, PLATFORMS_PER_STAGE do
			-- From stage 3, one platform per stage has a low bar to hop over.
			local hasBar = stage >= 3 and i == PLATFORMS_PER_STAGE - 1
			local depth = if hasBar then BAR_PLATFORM_DEPTH else PLATFORM_DEPTH

			height += RISE_PER_PLATFORM
			local centre = Vector3.new(if i % 2 == 0 then sway else -sway, height, edge + gap + depth / 2)
			makePart("Part", {
				Name = `Stage{stage}_{i}`,
				Size = Vector3.new(width, 1, depth),
				Position = centre,
				Color = PLATFORM_COLOUR,
			}, course)
			edge = centre.Z + depth / 2

			if hasBar then
				makeKillPart({
					Name = `Stage{stage}_Bar`,
					Size = Vector3.new(width, 1.5, 0.6),
					Position = centre + Vector3.new(0, 1.25, 0),
				}, course)
			end
		end

		local padCentre = Vector3.new(0, height, edge + gap + PAD_SIZE.Z / 2)
		local colour = if stage == STAGE_COUNT then FINISH_COLOUR else CHECKPOINT_COLOUR
		makeCheckpoint(stage, padCentre, colour, course)
		edge = padCentre.Z + PAD_SIZE.Z / 2
	end

	-- Anyone who falls lands on this and goes back to their last checkpoint.
	makeKillPart({
		Name = "KillFloor",
		Size = Vector3.new(200, 1, edge + 100),
		Position = Vector3.new(0, -KILL_FLOOR_DROP, edge / 2),
		Transparency = 0.6,
	}, course)

	course.Parent = Workspace
end

return CourseBuilder
