-- Quality line 23 (docs/game-quality-framework.md, Stage 3b): colour is never the only cue, and motion can be reduced.
-- The colour-blind simulation uses the Machado, Oliveira and Fernandes (2009) matrices at full severity, applied in
-- linear RGB. A signal colour pair passes when it still has a contrast of at least 3.0 under all three simulations,
-- or when the pair is also told apart by something other than colour (the table says what).
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Contrast = require(ReplicatedStorage.Kit.Contrast)
	local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
	local Theme = require(ReplicatedStorage.Shared.Theme)
	local expect = t.expect

	local MIN_RATIO = 3.0 -- WCAG for graphical objects

	local MATRICES = {
		protanopia = {
			{ 0.152286, 1.052583, -0.204868 },
			{ 0.114503, 0.786281, 0.099216 },
			{ -0.003882, -0.048116, 1.051998 },
		},
		deuteranopia = {
			{ 0.367322, 0.860646, -0.227968 },
			{ 0.280085, 0.672501, 0.047413 },
			{ -0.011820, 0.042940, 0.968881 },
		},
		tritanopia = {
			{ 1.255528, -0.076749, -0.178779 },
			{ -0.078411, 0.930809, 0.147602 },
			{ 0.004733, 0.691367, 0.303900 },
		},
	}

	local function toLinear(c: number): number
		return if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
	end

	local function toSrgb(c: number): number
		c = math.clamp(c, 0, 1)
		return if c <= 0.0031308 then c * 12.92 else 1.055 * c ^ (1 / 2.4) - 0.055
	end

	local function simulate(colour: Color3, matrix): Color3
		local r, g, b = toLinear(colour.R), toLinear(colour.G), toLinear(colour.B)
		local function row(m)
			return toSrgb(m[1] * r + m[2] * g + m[3] * b)
		end
		return Color3.new(row(matrix[1]), row(matrix[2]), row(matrix[3]))
	end

	-- Pairs the game asks a player to tell apart. `also` names the non-colour cue, if there is one.
	local SIGNALS = {
		{ "targetEdge", "ground", "the ring you aim at, on the floor", nil },
		{ "primary", "panel", "DETONATE and the charge dots on the HUD", nil },
		{ "star", "trackOnPanel", "an earned star against an empty one", nil },
		{ "onPanel", "panel", "HUD text", nil },
		{
			"cafe",
			"target",
			"the café you must not hit against the zone you want",
			"a standing building against a flat disc",
		},
	}

	t.test("the simulation leaves greys alone and changes saturated colours", function()
		local grey = Color3.new(0.5, 0.5, 0.5)
		for name, matrix in MATRICES do
			local out = simulate(grey, matrix)
			expect.truthy(math.abs(out.R - out.G) < 0.02 and math.abs(out.G - out.B) < 0.02, `{name} tinted a grey`)
		end
		local red = simulate(Color3.new(1, 0, 0), MATRICES.deuteranopia)
		expect.truthy(red.G > 0.2, "deuteranopia should pull red towards a dull yellow-brown")
	end)

	for _, signal in SIGNALS do
		local a, b, what, also = signal[1], signal[2], signal[3], signal[4]
		t.test(`{a} against {b} ({what}) stays readable under colour blindness`, function()
			local ca, cb = Theme.colour[a], Theme.colour[b]
			expect.truthy(ca and cb, "unknown colour role")
			for name, matrix in MATRICES do
				local ratio = Contrast.ratio(simulate(ca, matrix), simulate(cb, matrix))
				if not also then
					expect.truthy(ratio >= MIN_RATIO, string.format("%s: %.2f:1, needs %.1f:1", name, ratio, MIN_RATIO))
				end
			end
		end)
	end

	t.test("a signal pair that fails by colour alone says what else tells it apart", function()
		for _, signal in SIGNALS do
			local a, b = signal[1], signal[2]
			local failsSomewhere = false
			for _, matrix in MATRICES do
				if Contrast.ratio(simulate(Theme.colour[a], matrix), simulate(Theme.colour[b], matrix)) < MIN_RATIO then
					failsSomewhere = true
				end
			end
			if failsSomewhere then
				expect.truthy(signal[4], `{a} on {b} relies on colour alone`)
			end
		end
	end)

	t.test("reduced motion turns off the shake, the punch, the rumble and the confetti", function()
		for charges = 1, 10 do
			expect.equal(FxPlan.shakeStuds(charges, true), 0)
			expect.equal(FxPlan.fovPunch(charges, true), 0)
		end
		for step = 1, 3 do
			expect.equal(FxPlan.anticipation(step, 3, true).rumbleStuds, 0)
		end
		expect.equal(FxPlan.confettiPieces(3, true), 0)
	end)

	t.test("reduced motion keeps the pictures: markers still swell, particles still burst", function()
		expect.truthy(FxPlan.anticipation(3, 3, true).markerScale > 1)
		expect.truthy(FxPlan.sparksFor(3) + FxPlan.dustFor(3) > 0)
	end)

	t.test("with motion on, nothing changed", function()
		expect.truthy(FxPlan.shakeStuds(3) > 0)
		expect.truthy(FxPlan.shakeStuds(3, false) == FxPlan.shakeStuds(3))
		expect.truthy(FxPlan.fovPunch(3) > 0)
		expect.truthy(FxPlan.anticipation(3, 3).rumbleStuds > 0)
		expect.equal(FxPlan.confettiPieces(3), FxPlan.CONFETTI_PIECES)
		expect.equal(FxPlan.confettiPieces(2), 0)
	end)

	t.test("no repeating effect is fast enough to flash the screen", function()
		-- The only repeats are landing puffs (small particles, not a screen-wide change) and countdown ticks.
		-- Flashing guidance (WCAG 2.3.1) is about more than three large-area flashes a second.
		expect.truthy(1 / FxPlan.PUFF_GAP < 4, "landing puffs repeat faster than 3.9 a second")
	end)
end
