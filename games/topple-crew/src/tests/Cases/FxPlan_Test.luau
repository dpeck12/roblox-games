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

	-- Anticipation (feel rule 11)
	t.test("the countdown builds: every part rises step by step and ends at full", function()
		local previous = FxPlan.anticipation(1, 3)
		for step = 2, 3 do
			local now = FxPlan.anticipation(step, 3)
			expect.truthy(now.markerScale > previous.markerScale)
			expect.truthy(now.markerWhite > previous.markerWhite)
			expect.truthy(now.rumbleStuds > previous.rumbleStuds)
			expect.truthy(now.rumbleVolume > previous.rumbleVolume)
			previous = now
		end
		expect.near(FxPlan.anticipation(3, 3).progress, 1)
	end)

	t.test("anticipation stays well below the blast itself, whatever the countdown length", function()
		for steps = 1, 10 do
			for step = 0, steps + 2 do
				local a = FxPlan.anticipation(step, steps)
				expect.truthy(a.progress >= 0 and a.progress <= 1)
				expect.truthy(a.rumbleStuds <= FxPlan.shakeStuds(1) / 3, `rumble {a.rumbleStuds} at {step}/{steps}`)
				expect.truthy(a.markerScale <= 1.5 and a.markerWhite <= 0.5 and a.rumbleVolume <= 0.65)
			end
		end
		expect.truthy(FxPlan.anticipation(1, 0).progress == 1) -- a zero-length countdown is just "full"
	end)

	-- Confetti (feel rule 12)
	t.test("confetti only for three stars, and within its cap", function()
		expect.equal(FxPlan.confettiPieces(0), 0)
		expect.equal(FxPlan.confettiPieces(2), 0)
		expect.equal(FxPlan.confettiPieces(3), FxPlan.CONFETTI_PIECES)
		expect.truthy(FxPlan.CONFETTI_PIECES <= 40)
	end)

	-- Haptics (feel rule 13)
	t.test("every haptic is a valid, short pulse", function()
		local all = {}
		for _, pulse in FxPlan.haptics do
			table.insert(all, pulse)
		end
		for charges = 1, 10 do
			table.insert(all, FxPlan.blastHaptic(charges))
		end
		for _, pulse in all do
			expect.truthy(pulse.motor == "Small" or pulse.motor == "Large")
			expect.truthy(pulse.strength > 0 and pulse.strength <= 1)
			expect.truthy(pulse.seconds > 0 and pulse.seconds <= 0.4)
		end
	end)

	t.test("the blast is the strongest haptic and grows with charges", function()
		expect.truthy(FxPlan.blastHaptic(3).strength > FxPlan.blastHaptic(1).strength)
		expect.truthy(FxPlan.blastHaptic(3).seconds > FxPlan.blastHaptic(1).seconds)
		for _, pulse in FxPlan.haptics do
			expect.truthy(FxPlan.blastHaptic(1).strength >= pulse.strength)
		end
		for _, bad in { 0, -1, 0 / 0 } do
			local h = FxPlan.blastHaptic(bad)
			expect.truthy(h.strength > 0 and h.strength <= 1 and h.seconds > 0)
		end
	end)
end
