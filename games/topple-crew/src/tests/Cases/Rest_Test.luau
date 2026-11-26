-- Tests for Demolition.newRestTracker: decides when a chunk of blocks has come to rest.
-- Contract: a key is "rested" once its position has stayed within `radius` studs of where it
-- started waiting for `seconds`. Speed does not matter, only drift, so a chunk that jitters in
-- place (the Tall site's rocking chunk, issue #24) still settles. Leaving the radius restarts the wait.
return function(t)
	local Demolition = require(game:GetService("ServerScriptService").Server.Demolition)
	local expect = t.expect

	local RADIUS = 0.75
	local SECONDS = 1.5
	local DT = 0.1

	local function tracker()
		return Demolition.newRestTracker(RADIUS, SECONDS)
	end

	-- No history yet, so a brand new key is never rested.
	t.test("a new key is not rested", function()
		expect.falsy(tracker():update("a", Vector3.zero, DT))
	end)

	-- Holding still long enough is rest.
	t.test("a key that stays put becomes rested after the wait", function()
		local r = tracker()
		local rested = false
		for _ = 1, 20 do
			rested = r:update("a", Vector3.new(5, 5, 5), DT)
		end
		expect.truthy(rested)
	end)

	-- Not before the wait is up.
	t.test("a key is not rested before the wait", function()
		local r = tracker()
		local rested = false
		for _ = 1, 10 do -- 1.0 s of 1.5 s
			rested = r:update("a", Vector3.zero, DT)
		end
		expect.falsy(rested)
	end)

	-- The Tall-site case: moves back and forth but never far.
	t.test("jitter inside the radius still counts as rest", function()
		local r = tracker()
		local rested = false
		for i = 1, 30 do
			local wobble = if i % 2 == 0 then 0.3 else -0.3
			rested = r:update("a", Vector3.new(wobble, 0, 0), DT)
		end
		expect.truthy(rested)
	end)

	-- Real movement never rests.
	t.test("a key that keeps travelling is never rested", function()
		local r = tracker()
		for i = 1, 50 do
			expect.falsy(r:update("a", Vector3.new(i * 0.5, 0, 0), DT)) -- 5 studs/s
		end
	end)

	-- A late move restarts the wait from the new place.
	t.test("leaving the radius restarts the wait", function()
		local r = tracker()
		for _ = 1, 12 do
			r:update("a", Vector3.zero, DT) -- 1.2 s still
		end
		expect.falsy(r:update("a", Vector3.new(4, 0, 0), DT)) -- jumped away
		local rested = false
		for _ = 1, 10 do
			rested = r:update("a", Vector3.new(4, 0, 0), DT) -- 1.0 s at the new place
		end
		expect.falsy(rested)
		for _ = 1, 6 do
			rested = r:update("a", Vector3.new(4, 0, 0), DT) -- past 1.5 s
		end
		expect.truthy(rested)
	end)

	-- Exactly on the radius is inside it.
	t.test("a drift of exactly the radius is still rest", function()
		local r = tracker()
		r:update("a", Vector3.zero, DT)
		local rested = false
		for _ = 1, 20 do
			rested = r:update("a", Vector3.new(RADIUS, 0, 0), DT)
		end
		expect.truthy(rested)
	end)

	-- Each chunk is judged on its own.
	t.test("keys are tracked independently", function()
		local r = tracker()
		local restedA, restedB = false, false
		for i = 1, 20 do
			restedA = r:update("a", Vector3.zero, DT)
			restedB = r:update("b", Vector3.new(i * 0.5, 0, 0), DT)
		end
		expect.truthy(restedA)
		expect.falsy(restedB)
	end)
end
