--[[
	Where the scenery goes: a ring of hills, trees and distant buildings that frame the demolition site so the
	horizon is not an endless pale floor. Pure data (no instances), so a unit test can hold the rules:
	nothing inside the play area, everything on the lawn, inside a part budget, no gaps in the hill ring.

	The same plan is used by every server (a fixed seed), so every player sees the same world. Site.buildWorld
	turns the plan into parts. See docs/design-system.md, "The world".
]]

local ScenePlan = {}

ScenePlan.CLEAR = 135 -- studs from the tower: the site, the spawn and the camera's start (about 100 back) are inside
ScenePlan.LAWN_SIZE = 900 -- studs across (square); everything below is placed on it
ScenePlan.PART_BUDGET = 400 -- scenery is anchored, but it still replicates to every player

local SEED = 20261202
local HILL_COUNT = 20
local HILL_RING = 300 -- studs from the tower to each hill's centre
local TREE_COUNT = 90
local TREE_NEAR, TREE_FAR = 150, 250
local BUILDING_COUNT = 16
local BUILDING_NEAR, BUILDING_FAR = 200, 270

-- A small seeded generator (Park-Miller): the same numbers on every server and in the Lune tests, which have
-- no Random class.
local function newRandom(seed)
	local state = seed % 2147483647
	local random = {}
	function random:NextNumber(low, high)
		state = (state * 48271) % 2147483647
		return low + (state / 2147483647) * (high - low)
	end
	function random:NextInteger(low, high)
		return math.min(high, low + math.floor(random:NextNumber(0, high - low + 1)))
	end
	return random
end

-- A hill is a sphere sunk into the ground, so only `height` of it shows.
function ScenePlan.hills()
	local random = newRandom(SEED)
	local hills = {}
	for i = 1, HILL_COUNT do
		local angle = (i - 1) / HILL_COUNT * math.pi * 2 + random:NextNumber(-0.03, 0.03)
		local radius = random:NextNumber(70, 95)
		local height = radius * random:NextNumber(0.4, 0.55)
		table.insert(hills, {
			x = math.cos(angle) * HILL_RING,
			z = math.sin(angle) * HILL_RING,
			radius = radius,
			height = height,
			far = i % 2 == 0, -- every other hill is the paler, bluer "far" tone, so the ring has depth
		})
	end
	return hills
end

-- A tree is a trunk and a round canopy; `height` is the whole tree.
function ScenePlan.trees()
	local random = newRandom(SEED + 1)
	local trees = {}
	for _ = 1, TREE_COUNT do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = random:NextNumber(TREE_NEAR, TREE_FAR)
		table.insert(trees, {
			x = math.cos(angle) * distance,
			z = math.sin(angle) * distance,
			height = random:NextNumber(14, 30),
			tone = random:NextInteger(1, 2),
		})
	end
	return trees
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

-- Parts the plan costs: a hill is 1, a tree 2 (trunk and canopy), a building 1.
function ScenePlan.partCount()
	return #ScenePlan.hills() + #ScenePlan.trees() * 2 + #ScenePlan.buildings()
end

return table.freeze(ScenePlan)
