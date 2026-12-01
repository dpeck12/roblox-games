-- Tests for Shared.FxPlan: how big the blast effects are for a given number of charges, and when a
-- landing puff may play (issue #41). Pure maths, so the particle budget is checked in a unit test.
-- Budget (docs/performance.md): at most 40 particles per charge and 120 for one blast.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
	local expect = t.expect

	t.test("particles per charge never exceed 40, and a whole blast never exceeds 120", function()
		for charges = 1, 10 do
			local each = FxPlan.sparksFor(charges) + FxPlan.dustFor(charges)
			expect.truthy(each <= 40, `{charges} charges: {each} per charge`)
			expect.truthy(each * charges <= 120, `{charges} charges: {each * charges} in all`)
			expect.truthy(each >= 1)
		end
	end)

	t.test("up to three charges use the full 40 per charge", function()
		for charges = 1, 3 do
			expect.equal(FxPlan.sparksFor(charges) + FxPlan.dustFor(charges), 40)
		end
	end)

	t.test("dust is a real share of the burst, not an afterthought", function()
		expect.truthy(FxPlan.dustFor(3) >= 12)
		expect.truthy(FxPlan.sparksFor(3) >= 12)
	end)

	t.test("a bad charge count never breaks it", function()
		for _, bad in { 0, -2, 0 / 0 } do
			local each = FxPlan.sparksFor(bad) + FxPlan.dustFor(bad)
			expect.truthy(each >= 1 and each <= 40)
			expect.truthy(FxPlan.shakeStuds(bad) > 0)
			expect.truthy(FxPlan.shakeSeconds(bad) > 0)
			expect.truthy(FxPlan.fovPunch(bad) > 0)
		end
	end)

	t.test("more charges shake harder and longer, but not without limit", function()
		expect.truthy(FxPlan.shakeStuds(3) > FxPlan.shakeStuds(1))
		expect.truthy(FxPlan.shakeSeconds(3) > FxPlan.shakeSeconds(1))
		expect.truthy(FxPlan.shakeStuds(10) <= 1.2)
		expect.truthy(FxPlan.shakeSeconds(10) <= 0.8)
	end)

	t.test("the camera punch grows with charges and stays small", function()
		expect.truthy(FxPlan.fovPunch(3) > FxPlan.fovPunch(1))
		expect.truthy(FxPlan.fovPunch(10) <= 7)
	end)

	t.test("landing puffs are limited in number and spaced out", function()
		expect.truthy(FxPlan.puffAllowed(0, 10)) -- the first puff, long after the blast
		expect.falsy(FxPlan.puffAllowed(0, 0.1)) -- too soon after the last one
		expect.truthy(FxPlan.puffAllowed(0, FxPlan.PUFF_GAP))
		expect.falsy(FxPlan.puffAllowed(FxPlan.MAX_PUFFS, 10)) -- the round's cap
		expect.truthy(FxPlan.puffAllowed(FxPlan.MAX_PUFFS - 1, 10))
	end)

	t.test("all the landing puffs of a round stay inside the blast's particle budget", function()
		expect.truthy(FxPlan.MAX_PUFFS * FxPlan.PUFF_PARTICLES <= 120)
	end)
end
