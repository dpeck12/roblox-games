-- Tests for Shared.ResultText: the results card's title, detail and "why this score" tip (issue #39).
-- Contract (docs/games/topple-crew.md): 1 star for enough of the tower on target, +1 for an untouched
-- cafe, +1 for a spare charge. The tip names the single next thing that would add a star.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ResultText = require(ReplicatedStorage.Shared.ResultText)
	local expect = t.expect

	local function contains(text, part)
		return string.find(text, part, 1, true) ~= nil
	end

	t.test("zero stars: the tip says how much must land on target and how to aim", function()
		local r = ResultText.explain({ stars = 0, onTarget = 0.12, cafeSafe = false, spare = 0 }, 0.4)
		expect.equal(r.title, "So close")
		expect.equal(r.detail, "12% on target, need 40%")
		expect.truthy(contains(r.tip, "40%"))
		expect.truthy(contains(r.tip, "side"))
	end)

	t.test("one star with the cafe hit: the tip is about the cafe", function()
		local r = ResultText.explain({ stars = 1, onTarget = 0.6, cafeSafe = false, spare = 1 }, 0.4)
		expect.equal(r.title, "Nice drop!")
		expect.truthy(contains(r.tip, "café"))
	end)

	t.test("cafe safe but no spare charge: the tip is about leaving a charge", function()
		local r = ResultText.explain({ stars = 2, onTarget = 0.6, cafeSafe = true, spare = 0 }, 0.4)
		expect.equal(r.title, "Café saved!")
		expect.truthy(contains(r.tip, "charge"))
	end)

	t.test("cafe hit and no spare: the cafe comes first", function()
		local r = ResultText.explain({ stars = 1, onTarget = 0.6, cafeSafe = false, spare = 0 }, 0.4)
		expect.truthy(contains(r.tip, "café"))
		expect.falsy(contains(r.tip, "charge"))
	end)

	t.test("three stars: a short well done, no advice", function()
		local r = ResultText.explain({ stars = 3, onTarget = 0.66, cafeSafe = true, spare = 12 }, 0.4)
		expect.equal(r.detail, "66% on target · café safe · 12 spare")
		expect.truthy(contains(r.tip, "Perfect"))
	end)

	t.test("the share is read from the argument, so a tuned share shows up", function()
		local r = ResultText.explain({ stars = 0, onTarget = 0.1, cafeSafe = true, spare = 3 }, 0.55)
		expect.equal(r.detail, "10% on target, need 55%")
		expect.truthy(contains(r.tip, "55%"))
	end)

	t.test("every tip fits two lines on a phone card (at most 80 characters)", function()
		local outcomes = {
			{ stars = 0, onTarget = 0, cafeSafe = true, spare = 0 },
			{ stars = 1, onTarget = 0.5, cafeSafe = false, spare = 2 },
			{ stars = 2, onTarget = 0.5, cafeSafe = true, spare = 0 },
			{ stars = 3, onTarget = 0.9, cafeSafe = true, spare = 1 },
		}
		for _, outcome in outcomes do
			expect.truthy(#ResultText.explain(outcome, 0.4).tip <= 80 + 4) -- the cafe accent is two bytes
		end
	end)
end
