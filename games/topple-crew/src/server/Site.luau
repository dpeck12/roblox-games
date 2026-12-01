--[[
	Builds the demolition site: the ground and spawn (once), and for every
	round a fresh tower, café and target zone.

	Buildings are unanchored blocks joined by WeldConstraints, so they stand
	as one solid piece until welds are broken (see Demolition).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local C = Config.COLOURS

local TOWER_BLOCK = 3 -- studs
local TOWER_BAND = 4 -- layers per colour band

-- Sites rotate each round, in this order. Each one is a hollow-square tower with a
-- target zone and a café. Keep each site under about 300 blocks (see the design doc).
-- Block count = towerSide * 4 - 4 per layer, times towerLayers, plus the café.
local SITES = {
	{
		name = "Classic",
		towerSide = 4, -- blocks along each side (hollow square)
		towerLayers = 16,
		targetCentre = Vector3.new(0, 0, 32),
		targetRadius = 16,
	},
	{
		name = "Tall",
		towerSide = 3,
		towerLayers = 22,
		targetCentre = Vector3.new(0, 0, 36),
		targetRadius = 14,
	},
	{
		name = "Wide",
		towerSide = 6, -- 20 blocks a layer: wide, but still tall enough to tip (13 layers = 260 blocks)
		towerLayers = 13, -- was 8 (18 wide by 24 tall): too squat to tip, it collapsed in place and scored 0% under every plan (#44)
		targetCentre = Vector3.new(0, 0, 34),
		targetRadius = 14,
	},
	{
		name = "Far",
		towerSide = 4,
		towerLayers = 14,
		targetCentre = Vector3.new(0, 0, 44), -- target sits further out
		targetRadius = 12,
	},
	{
		name = "Protected",
		towerSide = 5,
		towerLayers = 14,
		targetCentre = Vector3.new(0, 0, 30),
		targetRadius = 12,
		cafeCentre = Vector3.new(-17, 0, 0), -- café closer, so a sloppy fall costs more
	},
	{
		name = "Skyline",
		towerSide = 4,
		towerLayers = 20,
		targetCentre = Vector3.new(0, 0, 38),
		targetRadius = 16, -- was 13: a 60-stud tower overshoots a small zone, and the first-round plan averaged about 30% (#44)
	},
}

local CAFE_BLOCK = 2.5
local CAFE_SIZE = Vector3.new(4, 3, 3) -- blocks in x, y, z
local CAFE_CENTRE = Vector3.new(-24, 0, 0) -- default café position; a site can override it

local SPAWN_POSITION = Vector3.new(46, 0.5, 18)
local SPAWN_LOOK_AT = Vector3.new(0, 0.5, 12)

-- density (relative to water), friction, elasticity
local MATERIALS = {
	wood = { colour = C.wood, density = 0.6 },
	brick = { colour = C.brick, density = 1.8 },
	cafe = { colour = C.cafe, density = 0.6 },
}

local Site = {}

local function makeBlock(size, position, materialName, role, parent)
	local material = MATERIALS[materialName]
	local block = Instance.new("Part")
	block.Size = Vector3.one * size
	block.Position = position
	block.Anchored = false
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.BottomSurface = Enum.SurfaceType.Smooth
	block.Color = material.colour
	block.CustomPhysicalProperties = PhysicalProperties.new(material.density, 0.6, 0.05, 1, 1)
	block:SetAttribute(Config.ROLE_ATTRIBUTE, role)
	block.Parent = parent
	return block
end

local function weld(site, a, b)
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = a
	constraint.Part1 = b
	constraint.Parent = a
	table.insert(site.welds[a], constraint)
	table.insert(site.welds[b], constraint)
end

-- Builds a box of blocks on a grid. include(x, y, z) decides which cells
-- get a block, and materialFor(y) picks each layer's material. Each block
-- is welded to its neighbours below and beside it.
local function buildGrid(site, options)
	local grid = {}
	local function at(x, y, z)
		return grid[x] and grid[x][y] and grid[x][y][z]
	end

	local size = options.blockSize
	local dims = options.dims
	local origin = options.centre - Vector3.new((dims.X - 1) * size / 2, -size / 2, (dims.Z - 1) * size / 2)

	for y = 0, dims.Y - 1 do
		for x = 0, dims.X - 1 do
			for z = 0, dims.Z - 1 do
				if options.include(x, y, z) then
					local block = makeBlock(
						size,
						origin + Vector3.new(x, y, z) * size,
						options.materialFor(y),
						options.role,
						options.parent
					)
					site.welds[block] = {}
					table.insert(site.blocks, block)
					table.insert(options.into, block)

					grid[x] = grid[x] or {}
					grid[x][y] = grid[x][y] or {}
					grid[x][y][z] = block

					for _, neighbour in { at(x - 1, y, z), at(x, y - 1, z), at(x, y, z - 1) } do
						weld(site, block, neighbour)
					end
				end
			end
		end
	end
end

-- Builds the ground and spawn point. Call once per server.
function Site.buildWorld()
	local ground = Instance.new("Part")
	ground.Name = "Ground"
	ground.Anchored = true
	ground.Size = Vector3.new(512, 2, 512)
	ground.Position = Vector3.new(0, -1, 0)
	ground.Color = C.ground
	ground.Material = Enum.Material.SmoothPlastic
	ground.TopSurface = Enum.SurfaceType.Smooth
	ground.Parent = Workspace

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.lookAt(SPAWN_POSITION, SPAWN_LOOK_AT)
	spawn.Color = C.ground
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = Workspace
end

-- Number of distinct sites. Round rotates through them.
function Site.count()
	return #SITES
end

-- Name of the site at a 1-based index (wraps like Site.build does).
function Site.nameAt(index)
	return SITES[(index - 1) % #SITES + 1].name
end

-- Removes the previous site and builds a fresh one of the given index (1-based).
function Site.build(previous, index)
	local layout = SITES[(index - 1) % #SITES + 1]
	if previous then
		previous.folder:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "Site"

	local cafeCentre = layout.cafeCentre or CAFE_CENTRE
	local site = {
		folder = folder,
		blocks = {},
		towerBlocks = {},
		cafeBlocks = {},
		cafeStart = {},
		welds = {}, -- [block] = { WeldConstraint }
		centres = { tower = Vector3.zero, cafe = cafeCentre }, -- [role] = ground centre of that building
		charges = {}, -- { { block, position, marker } }
		target = { centre = layout.targetCentre, radius = layout.targetRadius },
		name = layout.name,
	}

	local tower = Instance.new("Folder")
	tower.Name = "Tower"
	tower.Parent = folder
	buildGrid(site, {
		parent = tower,
		into = site.towerBlocks,
		role = "tower",
		blockSize = TOWER_BLOCK,
		dims = Vector3.new(layout.towerSide, layout.towerLayers, layout.towerSide),
		centre = Vector3.zero,
		include = function(x, _, z)
			return x == 0 or z == 0 or x == layout.towerSide - 1 or z == layout.towerSide - 1
		end,
		materialFor = function(y)
			return if (y // TOWER_BAND) % 2 == 0 then "brick" else "wood"
		end,
	})

	local cafe = Instance.new("Folder")
	cafe.Name = "Cafe"
	cafe.Parent = folder
	buildGrid(site, {
		parent = cafe,
		into = site.cafeBlocks,
		role = "cafe",
		blockSize = CAFE_BLOCK,
		dims = CAFE_SIZE,
		centre = cafeCentre,
		include = function()
			return true
		end,
		materialFor = function()
			return "cafe"
		end,
	})
	for _, block in site.cafeBlocks do
		site.cafeStart[block] = block.Position
	end

	local target = Instance.new("Part")
	target.Name = "TargetZone"
	target.Shape = Enum.PartType.Cylinder
	target.Anchored = true
	target.CanCollide = false
	target.CanQuery = false
	target.CanTouch = false
	target.CastShadow = false
	target.Size = Vector3.new(0.2, layout.targetRadius * 2, layout.targetRadius * 2)
	target.CFrame = CFrame.new(layout.targetCentre + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
	target.Color = C.target
	target.Material = Enum.Material.SmoothPlastic
	target.Transparency = 0.25
	target.Parent = folder

	folder.Parent = Workspace

	-- The server simulates all debris, so every player sees the same collapse.
	for _, block in site.blocks do
		pcall(function()
			block:SetNetworkOwner(nil)
		end)
	end

	return site
end

return Site
