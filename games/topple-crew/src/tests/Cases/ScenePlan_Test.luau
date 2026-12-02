-- Tests for ServerScriptService.Server.ScenePlan: where the scenery goes. The world was one pale 512-stud slab
-- with nothing on it ("barren and infinite looking"), then a thin ring of hills ("better, but more luscious"):
-- the plan now layers two hill rings, groves of round trees and pines, bushes and flowers along the pad, ponds,
-- clouds and distant buildings, and keeps all of it out of the way of play and inside a part budget.
return function(t)
	local ScenePlan = require(game:GetService("ServerScriptService").Server.ScenePlan)
	local expect = t.expect

	local function flat(p)
		return math.sqrt(p.x * p.x + p.z * p.z)
	end

	local function inPond(p, margin)
		for _, pond in ScenePlan.ponds() do
			if math.sqrt((p.x - pond.x) ^ 2 + (p.z - pond.z) ^ 2) < pond.radius + margin then
				return true
			end
		end
		return false
	end

	t.test("the plan is the same every time (every server builds the same world)", function()
		for _, name in { "trees", "buildings", "hills", "bushes", "flowers", "ponds", "clouds" } do
			expect.deepEqual(ScenePlan[name](), ScenePlan[name](), name)
		end
	end)

	-- The tower, café, targets and spawn are all inside this circle, and so is the camera's start (about
	-- 100 studs back). Tall scenery there would hide the tower or block a charge.
	t.test("no tall scenery inside the play area", function()
		for _, tree in ScenePlan.trees() do
			expect.truthy(flat(tree) >= ScenePlan.CLEAR, `tree at {tree.x}, {tree.z}`)
		end
		for _, building in ScenePlan.buildings() do
			expect.truthy(flat(building) - math.max(building.width, building.depth) / 2 >= ScenePlan.CLEAR)
		end
		for _, pond in ScenePlan.ponds() do
			expect.truthy(flat(pond) - pond.radius >= ScenePlan.CLEAR, "pond in the play area")
		end
	end)

	-- Low scenery (bushes and flowers) may come closer, to make a lush border round the pad, but not onto it.
	t.test("bushes and flowers hug the pad but never sit on it or in a pond", function()
		for _, bush in ScenePlan.bushes() do
			expect.truthy(flat(bush) >= ScenePlan.BORDER, `bush at {bush.x}, {bush.z}`)
			expect.falsy(inPond(bush, bush.size / 2))
		end
		for _, flower in ScenePlan.flowers() do
			expect.truthy(flat(flower) >= ScenePlan.BORDER)
			expect.falsy(inPond(flower, 1))
		end
	end)

	t.test("nothing grows in a pond", function()
		for _, tree in ScenePlan.trees() do
			expect.falsy(inPond(tree, 4), `tree at {tree.x}, {tree.z}`)
		end
	end)

	t.test("scenery stays on the lawn", function()
		local edge = ScenePlan.LAWN_SIZE / 2
		for _, hill in ScenePlan.hills() do
			expect.truthy(
				math.abs(hill.x) + hill.radius <= edge and math.abs(hill.z) + hill.radius <= edge,
				"hill off the lawn"
			)
		end
		for _, name in { "trees", "buildings", "bushes", "flowers", "clouds" } do
			for _, item in ScenePlan[name]() do
				expect.truthy(math.abs(item.x) < edge and math.abs(item.z) < edge, name)
			end
		end
	end)

	-- Part budget: scenery is anchored and shadowless, but it still replicates to every player.
	t.test("scenery is inside the part budget", function()
		expect.truthy(ScenePlan.partCount() <= ScenePlan.PART_BUDGET, `{ScenePlan.partCount()} parts`)
		expect.truthy(ScenePlan.partCount() > 0)
	end)

	-- Each ring of hills must have no gaps: neighbours overlap, so the far edge reads as hills not void.
	t.test("each ring of hills has no gaps", function()
		local rings = {}
		for _, hill in ScenePlan.hills() do
			rings[hill.ring] = rings[hill.ring] or {}
			table.insert(rings[hill.ring], hill)
		end
		expect.equal(#rings, 2) -- a near ring and a taller, paler far ring: depth, not one line
		for index, hills in rings do
			expect.truthy(#hills >= 12)
			table.sort(hills, function(a, b)
				return math.atan2(a.z, a.x) < math.atan2(b.z, b.x)
			end)
			for i, hill in hills do
				local nextHill = hills[i % #hills + 1]
				local gap = (Vector3.new(hill.x, 0, hill.z) - Vector3.new(nextHill.x, 0, nextHill.z)).Magnitude
				expect.truthy(
					gap <= (hill.radius + nextHill.radius) * 0.9,
					`ring {index}: gap {gap} between hills {i} and {i % #hills + 1}`
				)
			end
		end
	end)

	t.test("the far hills are taller than the near ones, so they show over them", function()
		local nearest, tallest = 0, 0
		for _, hill in ScenePlan.hills() do
			if hill.ring == 1 then
				nearest = math.max(nearest, hill.height)
			else
				tallest = math.max(tallest, hill.height)
			end
			expect.truthy(hill.height >= 15, "a hill too low to show")
		end
		expect.truthy(tallest > nearest)
	end)

	t.test("hills sit behind the trees", function()
		local innermost = math.huge
		for _, tree in ScenePlan.trees() do
			innermost = math.min(innermost, flat(tree))
		end
		for _, hill in ScenePlan.hills() do
			expect.truthy(flat(hill) > innermost)
		end
	end)

	-- "More luscious": a count floor, so a later trim cannot quietly turn it back into a bare field.
	t.test("the world is lush: plenty of trees, bushes and flowers", function()
		expect.truthy(#ScenePlan.trees() >= 120, `{#ScenePlan.trees()} trees`)
		expect.truthy(#ScenePlan.bushes() >= 100)
		expect.truthy(#ScenePlan.flowers() >= 100)
		expect.truthy(#ScenePlan.clouds() >= 30)
		expect.equal(#ScenePlan.ponds(), 2)
	end)

	t.test("there is variety: tree kinds and sizes, building heights, flower and bush colours", function()
		local kinds, small, large = {}, math.huge, 0
		for _, tree in ScenePlan.trees() do
			kinds[tree.kind] = true
			small = math.min(small, tree.height)
			large = math.max(large, tree.height)
		end
		expect.truthy(kinds.round and kinds.pine)
		expect.truthy(large >= small * 1.4)
		local low, high = math.huge, 0
		for _, building in ScenePlan.buildings() do
			low = math.min(low, building.height)
			high = math.max(high, building.height)
		end
		expect.truthy(high >= low * 1.5)
		local tones = {}
		for _, flower in ScenePlan.flowers() do
			tones[flower.tone] = true
		end
		expect.equal(#tones, 4)
	end)

	t.test("clouds float high above the hills", function()
		for _, puff in ScenePlan.clouds() do
			expect.truthy(puff.y - puff.size / 2 >= 100, "cloud too low: it would sit in the far hills")
		end
	end)

	-- Trees come in groves, not an even sprinkle: the nearest-neighbour distance is small for most trees.
	t.test("trees grow in groves", function()
		local trees, close = ScenePlan.trees(), 0
		for i, tree in trees do
			for j, other in trees do
				if i ~= j and (tree.x - other.x) ^ 2 + (tree.z - other.z) ^ 2 < 18 ^ 2 then
					close += 1
					break
				end
			end
		end
		expect.truthy(close >= #trees * 0.6, `{close} of {#trees} trees have a neighbour within 18 studs`)
	end)

	-- The floor. Dan, seeing a screenshot: "the floor is quite barren and bare". The pad is 220 studs of one pale
	-- colour; the plan gives it paving lines for scale, a dirt foundation under the tower, grass patches that make
	-- its edge organic, and crates and barriers near the edges. None of it may touch play.
	local SPAWN, CAMERA = { x = 46, z = 18 }, { x = 102, z = 25 } -- where players appear, and where the camera starts
	local function distanceTo(p, q)
		return math.sqrt((p.x - q.x) ^ 2 + (p.z - q.z) ^ 2)
	end

	t.test("paving lines cover the pad, evenly spaced, and stay on it", function()
		local lines = ScenePlan.paving()
		expect.truthy(#lines >= 16)
		local half = ScenePlan.PAD_SIZE / 2
		local axes = { x = 0, z = 0 }
		for _, line in lines do
			axes[line.axis] += 1
			expect.truthy(math.abs(line.offset) < half)
		end
		expect.equal(axes.x, axes.z) -- a grid: as many lines each way
	end)

	-- Dan, second screenshot: "the floor is still too barren". The decoration was all at the pad's edge, so the part
	-- of the floor you look at (the play area) was an empty plane. Tiles are flat, so they may cover the play area.
	t.test("a checkerboard of flat tiles covers the pad, no two sharing an edge", function()
		local tiles = ScenePlan.tiles()
		expect.truthy(#tiles >= 40, `{#tiles} tiles`)
		local half = ScenePlan.PAD_SIZE / 2
		local cells = {}
		for _, tile in tiles do
			expect.truthy(math.abs(tile.x) + tile.size / 2 <= half and math.abs(tile.z) + tile.size / 2 <= half)
			cells[`{tile.x},{tile.z}`] = true
		end
		for _, tile in tiles do
			expect.falsy(
				cells[`{tile.x + tile.size},{tile.z}`] or cells[`{tile.x},{tile.z + tile.size}`],
				"tiles touch"
			)
		end
	end)

	t.test("the tower stands on a dirt foundation bigger than its widest footprint", function()
		local dirt = ScenePlan.dirt()
		expect.near(dirt.x, 0, 1e-6)
		expect.near(dirt.z, 0, 1e-6)
		expect.truthy(dirt.size >= 24, "Wide is 6 blocks of 3 studs, 18 across: the dirt must show round it")
	end)

	t.test("floor decoration keeps out of the play area, the spawn and the camera's start", function()
		local origin = { x = 0, z = 0 }
		local half = ScenePlan.PAD_SIZE / 2
		local function check(item, reach, what)
			expect.truthy(distanceTo(item, origin) - reach >= ScenePlan.PLAY_RADIUS, `{what} in the play area`)
			expect.truthy(distanceTo(item, SPAWN) - reach >= 20, `{what} on the spawn`)
			expect.truthy(distanceTo(item, CAMERA) - reach >= 20, `{what} at the camera's start`)
			expect.truthy(math.abs(item.x) + reach <= half and math.abs(item.z) + reach <= half, `{what} off the pad`)
		end
		for _, patch in ScenePlan.patches() do
			check(patch, patch.radius, "grass patch")
		end
		for _, prop in ScenePlan.props() do
			check(prop, 6, prop.kind) -- 6 covers a stack of crates (its far crate is 4.8 studs from the stack's start)
		end
	end)

	t.test("the floor has plenty on it: patches, crates and barriers", function()
		local kinds = {}
		for _, prop in ScenePlan.props() do
			kinds[prop.kind] = (kinds[prop.kind] or 0) + 1
		end
		expect.truthy(#ScenePlan.patches() >= 12)
		expect.truthy((kinds.crate or 0) >= 16, "crates")
		expect.truthy((kinds.barrier or 0) >= 8, "barriers")
	end)
end
