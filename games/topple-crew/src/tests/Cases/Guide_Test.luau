-- Tests for Shared.Guide: the first-round guide (issue #39). A player with no finished rounds is
-- shown which blocks to tap (the base blocks nearest the target), then told to press DETONATE.
-- Everyone else sees the normal HUD. One charge on one block does not drop a tower on the target
-- (seen in Studio, 1 Dec 2026), so the guide asks for the crew's full stock, up to three.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Guide = require(ReplicatedStorage.Shared.Guide)
	local expect = t.expect

	local function state(overrides)
		local s = { phase = "Plan", countdown = 0, planted = 0, max = 3, rounds = 0 }
		for key, value in overrides or {} do
			s[key] = value
		end
		return s
	end

	t.test("a new player with nothing planted is told to plant", function()
		expect.equal(Guide.step(state()), "plant")
	end)

	t.test("still told to plant until the guided number of charges is in", function()
		expect.equal(Guide.step(state({ planted = 1 })), "plant")
		expect.equal(Guide.step(state({ planted = 2 })), "plant")
	end)

	t.test("with all guided charges planted, a new player is told to detonate", function()
		expect.equal(Guide.step(state({ planted = 3 })), "detonate")
	end)

	t.test("the guided number never exceeds the charges on offer", function()
		expect.equal(Guide.count(3), 3)
		expect.equal(Guide.count(2), 2)
		expect.equal(Guide.count(10), 3)
		expect.equal(Guide.step(state({ max = 2, planted = 2 })), "detonate")
	end)

	t.test("no guide when the charge stock is unknown or zero", function()
		expect.equal(Guide.step(state({ max = 0 })), nil)
	end)

	t.test("no guide once the countdown has started", function()
		expect.equal(Guide.step(state({ planted = 3, countdown = 2 })), nil)
	end)

	t.test("no guide outside the planning phase", function()
		expect.equal(Guide.step(state({ phase = "Collapse" })), nil)
		expect.equal(Guide.step(state({ phase = "Score" })), nil)
	end)

	t.test("no guide for a player who has finished a round", function()
		expect.equal(Guide.step(state({ rounds = 1 })), nil)
		expect.equal(Guide.step(state({ rounds = 12, planted = 2 })), nil)
	end)

	-- Saved data can be late or missing (Studio, a slow load). Unknown means "do not nag".
	t.test("no guide while the saved round count is unknown", function()
		expect.equal(Guide.step(state({ rounds = false })), nil)
	end)

	t.test("every step has a short text", function()
		for _, step in { "plant", "detonate" } do
			local text = Guide.text(step)
			expect.truthy(type(text) == "string" and #text > 0 and #text <= 24)
		end
		expect.equal(Guide.text(nil), nil)
	end)

	local function block(x, y, z)
		return { Position = Vector3.new(x, y, z) }
	end

	t.test("pickBases takes the lowest blocks nearest the target, spread apart", function()
		local blocks = {
			block(0, 20, 5), -- high and near: not a base block
			block(-6, 2, 0),
			block(0, 2, 6), -- nearest the target at z = 30
			block(0.5, 2, 5.5), -- almost on top of the one above: skipped for spacing
			block(6, 2, 0),
			block(-6, 2, 6),
		}
		local picked = Guide.pickBases(blocks, Vector3.new(0, 0, 30), 3)
		expect.equal(#picked, 3)
		expect.equal(picked[1], blocks[3])
		for i = 1, #picked do
			for j = i + 1, #picked do
				expect.truthy((picked[i].Position - picked[j].Position).Magnitude >= Guide.MIN_SEPARATION)
			end
		end
		for _, b in picked do
			expect.truthy(b ~= blocks[1] and b ~= blocks[4])
		end
	end)

	t.test("pickBases returns fewer when there are not enough spread-out blocks", function()
		local blocks = { block(0, 2, 0), block(1, 2, 0) }
		expect.equal(#Guide.pickBases(blocks, Vector3.new(0, 0, 30), 3), 1)
	end)

	t.test("pickBases with no blocks returns an empty list", function()
		expect.equal(#Guide.pickBases({}, Vector3.new(0, 0, 30), 3), 0)
	end)
end
