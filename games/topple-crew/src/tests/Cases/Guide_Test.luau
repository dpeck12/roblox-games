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

	-- A hollow square tower like the game's: `side` blocks along each edge, `layers` high, 3 studs a block,
	-- centred on the origin. Returns the list of blocks.
	local function tower(side, layers)
		local blocks = {}
		for layer = 0, layers - 1 do
			for ix = 0, side - 1 do
				for iz = 0, side - 1 do
					if ix == 0 or iz == 0 or ix == side - 1 or iz == side - 1 then
						table.insert(
							blocks,
							block((ix - (side - 1) / 2) * 3, 1.5 + layer * 3, (iz - (side - 1) / 2) * 3)
						)
					end
				end
			end
		end
		return blocks
	end

	-- Plan P1 of the 1 Dec 2026 experiment (docs/performance.md): charges spread across the base face that
	-- points at the target. It beat the nearest-blocks plan on every site and was the only one that came
	-- near the star share on Far, Skyline and Classic.
	t.test("pickBases spreads the charges across the base face that points at the target", function()
		local blocks = tower(4, 6)
		local picked = Guide.pickBases(blocks, Vector3.new(0, 0, 32), 3)
		expect.equal(#picked, 3)
		for _, b in picked do
			expect.near(b.Position.Y, 1.5, 1e-9) -- the lowest layer
			expect.near(b.Position.Z, 4.5, 1e-9) -- the face nearest the target (z = +)
		end
		local xs = {}
		for _, b in picked do
			table.insert(xs, b.Position.X)
		end
		table.sort(xs)
		expect.deepEqual(xs, { -4.5, -1.5, 4.5 }) -- first, middle and last of the four face blocks
	end)

	t.test("pickBases follows the target's direction, not a fixed axis", function()
		local picked = Guide.pickBases(tower(4, 6), Vector3.new(30, 0, 0), 3)
		expect.equal(#picked, 3)
		for _, b in picked do
			expect.near(b.Position.X, 4.5, 1e-9) -- the +x face
		end
	end)

	t.test("pickBases never picks above the base layer", function()
		for _, b in Guide.pickBases(tower(5, 14), Vector3.new(0, 0, 30), 3) do
			expect.near(b.Position.Y, 1.5, 1e-9)
		end
	end)

	t.test("pickBases handles every site's tower width", function()
		for _, side in { 3, 4, 5, 6 } do
			local picked = Guide.pickBases(tower(side, 8), Vector3.new(0, 0, 34), 3)
			expect.equal(#picked, 3)
			local first = picked[1].Position.X
			local last = picked[3].Position.X
			expect.truthy(math.abs(first - last) >= 6) -- spread, never three neighbours bunched at one end
		end
	end)

	t.test("pickBases with fewer charges still spreads, and one charge goes in the middle", function()
		local two = Guide.pickBases(tower(5, 6), Vector3.new(0, 0, 30), 2)
		expect.equal(#two, 2)
		expect.truthy(math.abs(two[1].Position.X - two[2].Position.X) >= 9)
		local one = Guide.pickBases(tower(5, 6), Vector3.new(0, 0, 30), 1)
		expect.equal(#one, 1)
		expect.near(one[1].Position.X, 0, 1e-9)
	end)

	t.test("pickBases never returns more blocks than the face has", function()
		expect.equal(#Guide.pickBases(tower(3, 4), Vector3.new(0, 0, 30), 10), 3)
	end)

	t.test("pickBases with no blocks returns an empty list", function()
		expect.equal(#Guide.pickBases({}, Vector3.new(0, 0, 30), 3), 0)
	end)
end
