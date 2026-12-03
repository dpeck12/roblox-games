--[[
	Builds the demolition site: the ground and spawn (once), and for every
	round a fresh tower, café and target zone.

	Buildings are unanchored blocks joined by WeldConstraints, so they stand
	as one solid piece until welds are broken (see Demolition).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Modifier = require(ReplicatedStorage.Shared.Modifier)
local Theme = require(ReplicatedStorage.Shared.Theme)
local ScenePlan = require(script.Parent.ScenePlan)

local C = Config.COLOURS

local PAD_SIZE = ScenePlan.PAD_SIZE -- the pale pad all play happens on, 110 studs each way from the tower
local CURB = 2 -- studs: width of the low edge around the pad
local CURB_HEIGHT = 1.2
local TARGET_RIM = 0.8 -- studs: how wide the target's edge ring is
local TOWER_BLOCK = 3 -- studs
local TOWER_BAND = 4 -- layers per colour band

-- Sites rotate each round, in this order. Each one is a hollow-square tower with a
-- target zone and a café. Keep each site under about 300 blocks (see the design doc).
-- Block count = towerSide * 4 - 4 per layer, times towerLayers, plus the café.
-- Silhouettes. A shape says how big the grid is and which cells hold a block; every site picks one (default
-- "square", the hollow square). Each returns dims (cells in x, layers, cells in z) and include(x, y, z).
local SHAPES = {}

function SHAPES.square(layout)
	local side = layout.towerSide
	return Vector3.new(side, layout.towerLayers, side),
		function(x, _, z)
			return x == 0 or z == 0 or x == side - 1 or z == side - 1
		end
end

-- A slim column carrying a wide hollow tank: top-heavy, so it tips easily. Layers = column + 1 floor + tank walls.
function SHAPES.tank(layout)
	local column, walls = layout.columnLayers, layout.tankLayers
	return Vector3.new(4, column + 1 + walls, 4),
		function(x, y, z)
			if y < column then
				return x >= 1 and x <= 2 and z >= 1 and z <= 2
			elseif y == column then
				return true -- the tank's floor, welded to the column and to the wall above
			end
			return x == 0 or z == 0 or x == 3 or z == 3
		end
end

-- Two spires, one behind the other, joined by a deck near the top. The long axis is z, towards the target: with it
-- along x the whole thing swung sideways (mean landing x of -23, into the cafe) and reached only 19% on target.
function SHAPES.twin(layout)
	local deck = layout.deckLayers
	return Vector3.new(2, layout.towerLayers, 7),
		function(_, y, z)
			if y >= layout.towerLayers - deck then
				return true
			end
			return z <= 1 or z >= 5
		end
end

-- An L-shaped footprint with arms two blocks wide (the one inner cell is left hollow like the square's middle).
function SHAPES.corner(layout)
	return Vector3.new(5, layout.towerLayers, 5),
		function(x, _, z)
			return (x <= 1 or z <= 1) and not (x == 1 and z == 1)
		end
end

local SITES = {
	{
		name = "Classic",
		modifiers = { light = true, tight = true },
		towerSide = 4, -- blocks along each side (hollow square)
		towerLayers = 16,
		targetCentre = Vector3.new(0, 0, 32),
		targetRadius = 16,
	},
	{
		name = "Chimney",
		modifiers = { light = true },
		towerSide = 2, -- a solid 2 x 2 column: slim and easy to tip
		towerLayers = 22,
		targetCentre = Vector3.new(0, 0, 34),
		targetRadius = 14,
	},
	{
		name = "Tall",
		towerSide = 3,
		towerLayers = 22,
		targetCentre = Vector3.new(0, 0, 36),
		targetRadius = 14,
	},
	{
		name = "Water Tower",
		modifiers = { light = true, tight = true },
		shape = "tank",
		columnLayers = 10,
		tankLayers = 4,
		targetCentre = Vector3.new(0, 0, 32),
		targetRadius = 14,
	},
	{
		name = "Wide",
		modifiers = { tight = true },
		towerSide = 6, -- 20 blocks a layer: wide, but still tall enough to tip (13 layers = 260 blocks)
		towerLayers = 13, -- was 8 (18 wide by 24 tall): too squat to tip, it collapsed in place and scored 0% under every plan (#44)
		targetCentre = Vector3.new(0, 0, 34),
		targetRadius = 14,
	},
	{
		name = "Twin Spires",
		modifiers = { light = true },
		shape = "twin",
		towerLayers = 22, -- was 18: two 2-deep spires only reached 9 to 26% on target and hit the cafe twice in three rounds
		deckLayers = 2,
		targetCentre = Vector3.new(0, 0, 34),
		targetRadius = 16,
	},
	{
		name = "Far",
		towerSide = 4,
		towerLayers = 14,
		targetCentre = Vector3.new(0, 0, 44), -- target sits further out
		targetRadius = 12,
	},
	{
		name = "Corner",
		modifiers = { light = true },
		shape = "corner",
		towerLayers = 16, -- was 14, radius 14: 28, 38 and 51% in three rounds
		targetCentre = Vector3.new(0, 0, 32),
		targetRadius = 16,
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
		modifiers = { light = true, tight = true },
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
	-- `surface` is only how it looks (a real brick or plank texture, tinted by the colour); the physics is the
	-- density and CustomPhysicalProperties, so the collapse is unchanged.
	wood = { colour = C.wood, density = 0.6, surface = Enum.Material.WoodPlanks },
	brick = { colour = C.brick, density = 1.8, surface = Enum.Material.Brick },
	cafe = { colour = C.cafe, density = 0.6, surface = Enum.Material.Plastic },
}

local Site = {}

local function makeBlock(size, position, materialName, role, parent)
	local material = MATERIALS[materialName]
	local block = Instance.new("Part")
	block.Size = Vector3.one * size
	block.Position = position
	block.Anchored = false
	block.Material = material.surface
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

-- Real Roblox textures where they make the world richer (Dan: "barren"): grass on the lawn and hills, and the
-- pad is concrete. Everything else stays smooth plastic, the toy-model look. Colours are still the tokens.
local SCENERY_MATERIAL = {
	Lawn = Enum.Material.Grass,
	Hill = Enum.Material.Grass,
}

-- One piece of backdrop: anchored, never in the way (no collision, queries or touches) and no shadow of its own,
-- so hundreds of them cost the client almost nothing.
local function scenery(name, shape, size, cframe, colour, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Size = size
	part.CFrame = cframe
	part.Color = colour
	part.Material = SCENERY_MATERIAL[name] or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- The backdrop from ScenePlan: two rings of hills, groves of trees, a border of bushes and flowers, ponds,
-- clouds and a few distant buildings around the pad, so the horizon is not an endless pale floor. Anything tall
-- sits beyond ScenePlan.CLEAR studs from the tower; low things come as close as ScenePlan.BORDER.
local function buildScenery(folder)
	local colour = Theme.colour
	local ball, block, cylinder = Enum.PartType.Ball, Enum.PartType.Block, Enum.PartType.Cylinder

	local hillColours = { colour.hill, colour.hillFar, colour.hillMist }
	for _, hill in ScenePlan.hills() do
		-- a sphere sunk into the ground: `height` of it shows
		scenery(
			"Hill",
			ball,
			Vector3.one * hill.radius * 2,
			CFrame.new(hill.x, hill.height - hill.radius, hill.z),
			hillColours[hill.tone],
			folder
		)
	end

	for _, tree in ScenePlan.trees() do
		local pine = tree.kind == "pine"
		local trunkHeight = tree.height * (if pine then 0.3 else 0.4)
		scenery(
			"Trunk",
			cylinder,
			Vector3.new(trunkHeight, tree.height * 0.08, tree.height * 0.08),
			CFrame.new(tree.x, trunkHeight / 2, tree.z) * CFrame.Angles(0, 0, math.rad(90)),
			colour.trunk,
			folder
		)
		if pine then
			-- two narrower canopies, one above the other: a taller, darker shape than the round tree
			local green = if tree.tone == 1 then colour.pine else colour.pineAlt
			scenery(
				"Canopy",
				ball,
				Vector3.one * tree.height * 0.46,
				CFrame.new(tree.x, tree.height * 0.3 + tree.height * 0.23, tree.z),
				green,
				folder
			)
			scenery(
				"Canopy",
				ball,
				Vector3.one * tree.height * 0.32,
				CFrame.new(tree.x, tree.height * 0.84, tree.z),
				green,
				folder
			)
		else
			local canopy = tree.height * 0.7
			scenery(
				"Canopy",
				ball,
				Vector3.one * canopy,
				CFrame.new(tree.x, tree.height * 0.3 + canopy / 2, tree.z),
				if tree.tone == 1 then colour.leaf else colour.leafAlt,
				folder
			)
		end
	end

	local bushColours = { colour.bush, colour.leaf, colour.leafAlt }
	for _, bush in ScenePlan.bushes() do
		-- squashed a little so it sits on the lawn rather than balancing on it
		scenery(
			"Bush",
			ball,
			Vector3.one * bush.size,
			CFrame.new(bush.x, bush.size * 0.3, bush.z),
			bushColours[bush.tone],
			folder
		)
	end

	local petals = { colour.petal1, colour.petal2, colour.petal3, colour.petal4 }
	for _, flower in ScenePlan.flowers() do
		scenery("Flower", ball, Vector3.one * 1.4, CFrame.new(flower.x, 0.3, flower.z), petals[flower.tone], folder)
	end

	for _, pond in ScenePlan.ponds() do
		scenery(
			"Pond",
			cylinder,
			Vector3.new(0.2, pond.radius * 2, pond.radius * 2),
			CFrame.new(pond.x, -0.1, pond.z) * CFrame.Angles(0, 0, math.rad(90)),
			colour.water,
			folder
		)
	end

	for _, puff in ScenePlan.clouds() do
		local cloud =
			scenery("Cloud", ball, Vector3.one * puff.size, CFrame.new(puff.x, puff.y, puff.z), colour.cloud, folder)
		cloud.Transparency = 0.1
	end

	local towns = { colour.town1, colour.town2, colour.town3 }
	for _, building in ScenePlan.buildings() do
		scenery(
			"Building",
			block,
			Vector3.new(building.width, building.height, building.depth),
			CFrame.new(building.x, building.height / 2, building.z)
				* CFrame.Angles(0, math.atan2(building.x, building.z), 0),
			towns[building.tone],
			folder
		)
	end
end

-- The floor of the pad: paving lines for scale, a dirt foundation under the tower, grass patches, and crates and
-- barriers near the edges. All flat or low, never in the play area (ScenePlan keeps them out).
local function buildFloor(folder)
	local colour = Theme.colour
	local block, cylinder = Enum.PartType.Block, Enum.PartType.Cylinder
	local size = ScenePlan.PAD_SIZE

	-- a quiet checkerboard under the lines, so the play area is not one plain colour
	for _, tile in ScenePlan.tiles() do
		scenery(
			"Tile",
			block,
			Vector3.new(tile.size, 0.05, tile.size),
			CFrame.new(tile.x, 0.025, tile.z),
			colour.tile,
			folder
		)
	end

	for _, line in ScenePlan.paving() do
		if line.axis == "x" then
			scenery(
				"Paving",
				block,
				Vector3.new(size, 0.06, 1),
				CFrame.new(0, 0.03, line.offset),
				colour.paving,
				folder
			)
		else
			scenery(
				"Paving",
				block,
				Vector3.new(1, 0.06, size),
				CFrame.new(line.offset, 0.03, 0),
				colour.paving,
				folder
			)
		end
	end

	local dirt = ScenePlan.dirt()
	scenery(
		"Dirt",
		block,
		Vector3.new(dirt.size, 0.08, dirt.size),
		CFrame.new(dirt.x, 0.04, dirt.z),
		colour.dirt,
		folder
	)

	for _, patch in ScenePlan.patches() do
		scenery(
			"Patch",
			cylinder,
			Vector3.new(0.1, patch.radius * 2, patch.radius * 2),
			CFrame.new(patch.x, 0.04, patch.z) * CFrame.Angles(0, 0, math.rad(90)),
			colour.lawn,
			folder
		)
	end

	for _, prop in ScenePlan.props() do
		if prop.kind == "crate" then
			scenery(
				"Crate",
				block,
				Vector3.one * prop.size,
				CFrame.new(prop.x, prop.y, prop.z) * CFrame.Angles(0, -prop.yaw, 0),
				colour.crate,
				folder
			)
		else
			local at = CFrame.new(prop.x, 0, prop.z) * CFrame.Angles(0, -prop.yaw, 0)
			scenery("Barrier", block, Vector3.new(8, 2, 1.2), at * CFrame.new(0, 1, 0), colour.steel, folder)
			scenery(
				"BarrierStripe",
				block,
				Vector3.new(8.05, 0.5, 1.25),
				at * CFrame.new(0, 1.5, 0),
				colour.surface,
				folder
			)
		end
	end
end

-- Builds the ground and spawn point. Call once per server.
-- The world is a diorama: a pale pad where play happens (the ground), a low curb around it, a lawn under
-- everything, and the scenery ring beyond. The pad was once a bare 512-stud slab that read as infinite.
function Site.buildWorld()
	local ground = Instance.new("Part")
	ground.Name = "Ground"
	ground.Anchored = true
	ground.Size = Vector3.new(PAD_SIZE, 2, PAD_SIZE)
	ground.Position = Vector3.new(0, -1, 0)
	ground.Color = C.ground
	ground.Material = Enum.Material.Concrete
	ground.TopSurface = Enum.SurfaceType.Smooth
	ground.Parent = Workspace

	local world = Instance.new("Folder")
	world.Name = "World"
	local lawn = scenery(
		"Lawn",
		Enum.PartType.Block,
		Vector3.new(ScenePlan.LAWN_SIZE, 2, ScenePlan.LAWN_SIZE),
		CFrame.new(0, -1.3, 0), -- its top is 0.3 below the pad, so the pad's edge reads
		Theme.colour.lawn,
		world
	)
	lawn.CanCollide = true -- the lawn is real ground: a player who walks off the pad stands on it
	lawn.CanQuery = true
	local half = PAD_SIZE / 2
	for _, side in
		{
			{ 0, half, PAD_SIZE + CURB, CURB },
			{ 0, -half, PAD_SIZE + CURB, CURB },
			{ half, 0, CURB, PAD_SIZE },
			{ -half, 0, CURB, PAD_SIZE },
		}
	do
		scenery(
			"Curb",
			Enum.PartType.Block,
			Vector3.new(side[3], CURB_HEIGHT, side[4]),
			CFrame.new(side[1], CURB_HEIGHT / 2, side[2]),
			Theme.colour.curb,
			world
		)
	end
	buildFloor(world)
	buildScenery(world)
	world.Parent = Workspace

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

-- True when a daily modifier (by key) may apply on this site. The guide plan replayed each modifier on every site
-- (docs/performance.md); a modifier is allowed only where it kept the 2-star contract reachable.
function Site.allows(name, modifierKey)
	for _, layout in SITES do
		if layout.name == name then
			return layout.modifiers ~= nil and layout.modifiers[modifierKey] == true
		end
	end
	return false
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
-- `modifier` (shared/Modifier) scales the target zone; it defaults to none.
function Site.build(previous, index, modifier)
	modifier = modifier or Modifier.none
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
		target = { centre = layout.targetCentre, radius = Modifier.radius(modifier, layout.targetRadius) },
		name = layout.name,
	}

	local tower = Instance.new("Folder")
	tower.Name = "Tower"
	tower.Parent = folder
	local towerDims, towerInclude = SHAPES[layout.shape or "square"](layout)
	buildGrid(site, {
		parent = tower,
		into = site.towerBlocks,
		role = "tower",
		blockSize = TOWER_BLOCK,
		dims = towerDims,
		centre = Vector3.zero,
		include = towerInclude,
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

	-- The target: a ring in the edge colour whose outer edge is exactly the scoring radius, with the softer fill
	-- sitting on top of it. The fill alone was 1.35:1 against the ground, so the one thing a player aims at was
	-- nearly invisible; the ring is 3.8:1 (docs/design-system.md, world legibility).
	local function disc(name, radius, height, colour)
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Size = Vector3.new(0.2, radius * 2, radius * 2)
		part.CFrame = CFrame.new(layout.targetCentre + Vector3.new(0, height, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part.Color = colour
		part.Material = Enum.Material.SmoothPlastic
		part.Parent = folder
		return part
	end
	disc("TargetZone", site.target.radius, 0.05, Theme.colour.targetEdge)
	disc("TargetFill", site.target.radius - TARGET_RIM, 0.07, Theme.colour.target)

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
