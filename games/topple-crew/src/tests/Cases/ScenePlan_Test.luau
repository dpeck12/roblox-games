-- Tests for ServerScriptService.Server.ScenePlan: where the scenery goes. The world was one pale 512-stud slab
-- with nothing on it ("barren and infinite looking"); the plan frames the site with a lawn, hills, trees and
-- distant buildings, and keeps all of it out of the way of play and inside a part budget.
return function(t)
	local ScenePlan = require(game:GetService("ServerScriptService").Server.ScenePlan)
	local expect = t.expect

	local function flat(p)
		return math.sqrt(p.x * p.x + p.z * p.z)
	end

	t.test("the plan is the same every time (every server builds the same world)", function()
		expect.deepEqual(ScenePlan.trees(), ScenePlan.trees())
		expect.deepEqual(ScenePlan.buildings(), ScenePlan.buildings())
		expect.deepEqual(ScenePlan.hills(), ScenePlan.hills())
	end)

	-- The tower, café, targets and spawn are all inside this circle, and so is the camera's start (about
	-- 100 studs back). Scenery there would hide the tower or block a charge.
	t.test("no scenery inside the play area", function()
		for _, tree in ScenePlan.trees() do
			expect.truthy(flat(tree) >= ScenePlan.CLEAR, `tree at {tree.x}, {tree.z}`)
		end
		for _, building in ScenePlan.buildings() do
			expect.truthy(flat(building) - math.max(building.width, building.depth) / 2 >= ScenePlan.CLEAR)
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
		for _, tree in ScenePlan.trees() do
			expect.truthy(math.abs(tree.x) < edge and math.abs(tree.z) < edge)
		end
		for _, building in ScenePlan.buildings() do
			expect.truthy(math.abs(building.x) < edge and math.abs(building.z) < edge)
		end
	end)

	-- Part budget: scenery is anchored and unlit-cheap, but it still replicates to every player.
	t.test("scenery is inside the part budget", function()
		expect.truthy(ScenePlan.partCount() <= ScenePlan.PART_BUDGET, `{ScenePlan.partCount()} parts`)
		expect.truthy(ScenePlan.partCount() > 0)
	end)

	-- The horizon must not show gaps: neighbouring hills overlap, so the far edge reads as hills not void.
	t.test("the ring of hills has no gaps", function()
		local hills = ScenePlan.hills()
		expect.truthy(#hills >= 12)
		table.sort(hills, function(a, b)
			return math.atan2(a.z, a.x) < math.atan2(b.z, b.x)
		end)
		for i, hill in hills do
			local nextHill = hills[i % #hills + 1]
			local gap = (Vector3.new(hill.x, 0, hill.z) - Vector3.new(nextHill.x, 0, nextHill.z)).Magnitude
			expect.truthy(
				gap <= (hill.radius + nextHill.radius) * 0.9,
				`gap {gap} between hills {i} and {i % #hills + 1}`
			)
		end
	end)

	t.test("hills rise above the ground and sit behind the trees", function()
		local innermost = math.huge
		for _, tree in ScenePlan.trees() do
			innermost = math.min(innermost, flat(tree))
		end
		for _, hill in ScenePlan.hills() do
			expect.truthy(hill.height >= 15, "a hill too low to show")
			expect.truthy(flat(hill) > innermost)
		end
	end)

	t.test("there is variety: trees differ in size and buildings in height", function()
		local small, large = math.huge, 0
		for _, tree in ScenePlan.trees() do
			small = math.min(small, tree.height)
			large = math.max(large, tree.height)
		end
		expect.truthy(large >= small * 1.4)
		local low, high = math.huge, 0
		for _, building in ScenePlan.buildings() do
			low = math.min(low, building.height)
			high = math.max(high, building.height)
		end
		expect.truthy(high >= low * 1.5)
	end)
end
