--!strict
--[[
	Where the scenery goes: layered hills, groves of trees, a lush border of bushes and flowers, ponds, clouds
	and distant buildings that frame the demolition site, so the horizon is not an endless pale floor. Pure data
	(no instances), so a unit test can hold the rules: nothing tall inside the play area, nothing in a pond,
	everything on the lawn, inside a part budget, no gaps in either hill ring.

	The same plan is used by every server (a fixed seed), so every player sees the same world. Site.buildWorld
	turns the plan into parts. See docs/design-system.md, "The world".
]]

local ScenePlan = {}

ScenePlan.CLEAR = 135 -- studs from the tower: the site, the spawn and the camera's start (about 100 back) are inside
ScenePlan.BORDER = 118 -- studs: bushes and flowers may come this close (the pad's curb is at 110)
ScenePlan.LAWN_SIZE = 1200 -- studs across (square); everything below is placed on it
ScenePlan.PAD_SIZE = 220 -- studs across: the pale pad where all play happens
ScenePlan.PLAY_RADIUS = 78 -- studs from the tower: the farthest any site's target or the café reaches is about 56
ScenePlan.PART_BUDGET = 1100 -- scenery is anchored and shadowless, but it still replicates to every player

local SPAWN = { x = 46, z = 18 } -- where players appear (Site.SPAWN_POSITION)
local CAMERA = { x = 102, z = 25 } -- about where the camera starts (about 100 studs from the tower)
local PAVING_GAP = 20
local PATCH_COUNT, CRATE_STACKS, BARRIER_COUNT = 14, 8, 10

local SEED = 20261202
local NEAR_RING, NEAR_COUNT = 300, 20
local FAR_RING, FAR_COUNT = 430, 16
local GROVE_COUNT, TREE_COUNT = 14, 170
local GROVE_SHARE, GROVE_SPREAD = 0.75, 38 -- share of trees that stand in a grove, and how wide a grove is
local TREE_NEAR, TREE_FAR = 150, 290
local BUSH_COUNT, FLOWER_COUNT = 130, 160
local CLOUD_COUNT = 12
local BUILDING_COUNT = 16
local BUILDING_NEAR, BUILDING_FAR = 200, 270

-- A small seeded generator (Park-Miller): the same numbers on every server and in the Lune tests, which have
-- no Random class.
local function newRandom(seed: number)
	local state = seed % 2147483647
	local random = {}
	function random:NextNumber(low: number, high: number): number
		state = (state * 48271) % 2147483647
		return low + (state / 2147483647) * (high - low)
	end
	function random:NextInteger(low: number, high: number): number
		return math.min(high, low + math.floor(random:NextNumber(0, high - low + 1)))
	end
	return random
end

-- Two ponds, off to the sides of the site where nothing is aimed at.
function ScenePlan.ponds()
	return {
		{ x = -190, z = 150, radius = 38 },
		{ x = 170, z = -190, radius = 30 },
	}
end

local function inPond(x: number, z: number, margin: number): boolean
	for _, pond in ScenePlan.ponds() do
		if math.sqrt((x - pond.x) ^ 2 + (z - pond.z) ^ 2) < pond.radius + margin then
			return true
		end
	end
	return false
end

-- Pushes a point out to `minimum` studs from the tower, keeping its direction.
local function atLeast(x: number, z: number, minimum: number): (number, number)
	local distance = math.sqrt(x * x + z * z)
	if distance >= minimum then
		return x, z
	end
	local scale = minimum / math.max(distance, 1e-6)
	return x * scale, z * scale
end

-- Two rings of hills, each a sphere sunk into the ground so only `height` of it shows. The far ring is taller
-- and paler (tone 3), so it peeks over the near one and the horizon has depth, not one green line.
function ScenePlan.hills()
	local random = newRandom(SEED)
	local hills = {}
	for i = 1, NEAR_COUNT do
		local angle = (i - 1) / NEAR_COUNT * math.pi * 2 + random:NextNumber(-0.03, 0.03)
		local radius = random:NextNumber(70, 95)
		table.insert(hills, {
			ring = 1,
			x = math.cos(angle) * NEAR_RING,
			z = math.sin(angle) * NEAR_RING,
			radius = radius,
			height = radius * random:NextNumber(0.4, 0.55),
			tone = if i % 2 == 0 then 2 else 1, -- every other near hill is the bluer tone
		})
	end
	for i = 1, FAR_COUNT do
		local angle = (i - 0.5) / FAR_COUNT * math.pi * 2 + random:NextNumber(-0.03, 0.03)
		local radius = random:NextNumber(100, 130)
		table.insert(hills, {
			ring = 2,
			x = math.cos(angle) * FAR_RING,
			z = math.sin(angle) * FAR_RING,
			radius = radius,
			height = radius * random:NextNumber(0.6, 0.75),
			tone = 3,
		})
	end
	return hills
end

-- Trees stand in groves (most of them) or alone. `kind` is "round" (trunk and one canopy) or "pine" (trunk and
-- two narrower canopies); `height` is the whole tree.
function ScenePlan.trees()
	local random = newRandom(SEED + 1)
	local groves = {}
	for _ = 1, GROVE_COUNT do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = random:NextNumber(TREE_NEAR + 20, 270)
		table.insert(groves, { x = math.cos(angle) * distance, z = math.sin(angle) * distance })
	end

	local trees = {}
	for _ = 1, TREE_COUNT do
		local x, z = 0, 0
		local found = false
		for _ = 1, 8 do -- try a few spots; a tree never grows in a pond
			if random:NextNumber(0, 1) < GROVE_SHARE then
				local grove = groves[random:NextInteger(1, GROVE_COUNT)]
				local angle, spread = random:NextNumber(0, math.pi * 2), random:NextNumber(0, GROVE_SPREAD)
				x, z = grove.x + math.cos(angle) * spread, grove.z + math.sin(angle) * spread
			else
				local angle, distance = random:NextNumber(0, math.pi * 2), random:NextNumber(TREE_NEAR, TREE_FAR)
				x, z = math.cos(angle) * distance, math.sin(angle) * distance
			end
			x, z = atLeast(x, z, ScenePlan.CLEAR)
			if not inPond(x, z, 4) then
				found = true
				break
			end
		end
		-- (these draws happen whether or not the tree is kept, so a change to a pond moves few trees)
		local height, kind, tone =
			random:NextNumber(14, 32),
			if random:NextNumber(0, 1) < 0.55 then "round" else "pine",
			random:NextInteger(1, 2)
		if found then
			table.insert(trees, { x = x, z = z, height = height, kind = kind, tone = tone })
		end
	end
	return trees
end

-- Low bushes, thickest right against the pad, for a lush border. `size` is the diameter.
function ScenePlan.bushes()
	local random = newRandom(SEED + 3)
	local bushes = {}
	for _ = 1, BUSH_COUNT do
		local angle = random:NextNumber(0, math.pi * 2)
		local fraction = random:NextNumber(0, 1)
		local distance = ScenePlan.BORDER + fraction * fraction * 95 -- squared: more of them near the pad
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		local size = random:NextNumber(4, 9)
		local tone = random:NextInteger(1, 3)
		if not inPond(x, z, size / 2) then
			table.insert(bushes, { x = x, z = z, size = size, tone = tone })
		end
	end
	return bushes
end

-- Tiny flowers scattered on the lawn near the pad, in four colours (tone 1 to 4).
function ScenePlan.flowers()
	local random = newRandom(SEED + 4)
	local flowers = {}
	for _ = 1, FLOWER_COUNT do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = random:NextNumber(ScenePlan.BORDER, 200)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		local tone = random:NextInteger(1, 4)
		if not inPond(x, z, 1) then
			table.insert(flowers, { x = x, z = z, tone = tone })
		end
	end
	return flowers
end

-- Clouds: each is a small cluster of white puffs, high above the hills. Returned as a flat list of puffs.
function ScenePlan.clouds()
	local random = newRandom(SEED + 5)
	local puffs = {}
	for i = 1, CLOUD_COUNT do
		local angle = (i - 1) / CLOUD_COUNT * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		-- low and near enough to fall inside the camera's view (it looks slightly down from about 100 studs back),
		-- but above the tallest far hill (about 97 studs)
		local distance = random:NextNumber(250, 420)
		local cx, cz, cy = math.cos(angle) * distance, math.sin(angle) * distance, random:NextNumber(115, 165)
		local size = random:NextNumber(26, 40)
		for puff = 1, 4 do
			-- the two middle puffs are the biggest, so the cloud has a flat base and a rounded top
			local across = (puff - 2.5) * size * 0.8
			local scale = if puff == 2 or puff == 3 then 1 else 0.7
			table.insert(puffs, {
				x = cx + math.cos(angle + math.pi / 2) * across,
				z = cz + math.sin(angle + math.pi / 2) * across,
				y = cy + (scale - 0.7) * size * 0.5,
				size = size * scale,
			})
		end
	end
	return puffs
end

-- Distant blocks of a town: plain boxes, so they read as a skyline and cost one part each.
function ScenePlan.buildings()
	local random = newRandom(SEED + 2)
	local buildings = {}
	for i = 1, BUILDING_COUNT do
		local angle = (i - 1) / BUILDING_COUNT * math.pi * 2 + random:NextNumber(-0.1, 0.1)
		local distance = random:NextNumber(BUILDING_NEAR, BUILDING_FAR)
		table.insert(buildings, {
			x = math.cos(angle) * distance,
			z = math.sin(angle) * distance,
			width = random:NextNumber(18, 34),
			depth = random:NextNumber(18, 34),
			height = random:NextNumber(24, 70),
			tone = random:NextInteger(1, 3),
		})
	end
	return buildings
end

-- The floor of the pad. Paving: a grid of thin lines, `PAVING_GAP` apart, so the pale expanse has scale.
function ScenePlan.paving()
	local lines = {}
	local steps = math.floor(ScenePlan.PAD_SIZE / 2 / PAVING_GAP)
	for i = -steps, steps do
		table.insert(lines, { axis = "x", offset = i * PAVING_GAP }) -- a line running along x, at this z
		table.insert(lines, { axis = "z", offset = i * PAVING_GAP })
	end
	return lines
end

-- A checkerboard of flat tiles between the paving lines (every other cell), so the play area is not one plain
-- colour. Flat, so they may cover it.
function ScenePlan.tiles()
	local tiles = {}
	local cells = math.floor(ScenePlan.PAD_SIZE / PAVING_GAP) - 1 -- the cells between the lines, 10 each way
	for i = 0, cells - 1 do
		for j = 0, cells - 1 do
			if (i + j) % 2 == 0 then
				table.insert(tiles, {
					x = (i - cells / 2 + 0.5) * PAVING_GAP,
					z = (j - cells / 2 + 0.5) * PAVING_GAP,
					size = PAVING_GAP,
				})
			end
		end
	end
	return tiles
end

-- A dirt foundation under the tower (every site's tower stands at the origin).
function ScenePlan.dirt()
	return { x = 0, z = 0, size = 30 }
end

-- Where a floor decoration may go: far enough from the play area, the spawn and the camera's start, and on the pad.
local function floorSpot(random: any, near: number, far: number, reach: number): (number?, number?, number?)
	for _ = 1, 40 do
		local angle, distance = random:NextNumber(0, math.pi * 2), random:NextNumber(near, far)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		local half = ScenePlan.PAD_SIZE / 2
		local spawn = math.sqrt((x - SPAWN.x) ^ 2 + (z - SPAWN.z) ^ 2)
		local camera = math.sqrt((x - CAMERA.x) ^ 2 + (z - CAMERA.z) ^ 2)
		if
			spawn - reach >= 20
			and camera - reach >= 20
			and math.abs(x) + reach <= half
			and math.abs(z) + reach <= half
		then
			return x, z, angle
		end
	end
	return nil, nil, nil
end

-- Grass patches on the pad, toward its edge, so the pad's outline is organic and the floor is not one flat colour.
function ScenePlan.patches()
	local random = newRandom(SEED + 6)
	local patches = {}
	for _ = 1, PATCH_COUNT do
		local radius = random:NextNumber(6, 14)
		-- the pad is square, so its corners are up to 155 studs out; floorSpot rejects anything off the pad
		local x, z = floorSpot(random, ScenePlan.PLAY_RADIUS + radius, 150, radius)
		if x and z then
			table.insert(patches, { x = x, z = z, radius = radius })
		end
	end
	return patches
end

-- Crates and barriers near the pad's edge: a stack of crates is three items (two on the floor, one on top),
-- a barrier is one item (built as a body and a stripe). `yaw` is in radians.
function ScenePlan.props()
	local random = newRandom(SEED + 7)
	local props: { { kind: string, x: number, z: number, y: number?, size: number?, yaw: number } } = {}
	for _ = 1, CRATE_STACKS do
		local x, z = floorSpot(random, ScenePlan.PLAY_RADIUS + 6, 150, 6)
		if x and z then
			local yaw = random:NextNumber(0, math.pi)
			local ax, az = math.cos(yaw), math.sin(yaw) -- the stack's long direction
			table.insert(props, { kind = "crate", x = x, z = z, y = 1.5, size = 3, yaw = yaw })
			table.insert(props, { kind = "crate", x = x + ax * 3.3, z = z + az * 3.3, y = 1.5, size = 3, yaw = yaw })
			table.insert(props, { kind = "crate", x = x + ax * 1.65, z = z + az * 1.65, y = 4.5, size = 3, yaw = yaw })
		end
	end
	for _ = 1, BARRIER_COUNT do
		local x, z, angle = floorSpot(random, 90, 150, 6)
		if x and z and angle then
			table.insert(props, { kind = "barrier", x = x, z = z, yaw = angle + math.pi / 2 }) -- along the pad's edge
		end
	end
	return props
end

-- Parts the plan costs: a hill, bush, flower, cloud puff, building, grass patch or paving line is 1, a round tree
-- 2 (trunk and canopy), a pine 3 (trunk and two canopies), a pond 1, the dirt 1, a crate 1, a barrier 2.
function ScenePlan.partCount()
	local count = #ScenePlan.hills() + #ScenePlan.bushes() + #ScenePlan.flowers() + #ScenePlan.clouds()
	count += #ScenePlan.buildings() + #ScenePlan.ponds() + #ScenePlan.patches() + #ScenePlan.paving()
	count += #ScenePlan.tiles() + 1
	for _, prop in ScenePlan.props() do
		count += if prop.kind == "barrier" then 2 else 1
	end
	for _, tree in ScenePlan.trees() do
		count += if tree.kind == "pine" then 3 else 2
	end
	return count
end

return table.freeze(ScenePlan)
