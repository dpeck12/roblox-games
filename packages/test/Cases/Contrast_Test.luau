-- Tests for ReplicatedStorage.Kit.Contrast and Kit.Limits: the WCAG maths every game's colours
-- are checked with, and the design system's floor.
return function(t)
	local Kit = game:GetService("ReplicatedStorage").Kit
	local Contrast = require(Kit.Contrast)
	local Limits = require(Kit.Limits)
	local expect = t.expect

	local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)

	-- Black on white is the maximum WCAG ratio, 21:1.
	t.test("contrast of black on white is 21", function()
		expect.near(Contrast.ratio(BLACK, WHITE), 21, 0.01)
	end)

	-- Identical colours have the minimum ratio, 1:1.
	t.test("contrast of a colour with itself is 1", function()
		local colour = Color3.fromHex("FF6A3D")
		expect.near(Contrast.ratio(colour, colour), 1, 1e-9)
	end)

	-- Contrast does not depend on which colour is text and which is background.
	t.test("contrast is symmetric", function()
		local a, b = Color3.fromHex("FF6A3D"), Color3.fromHex("FFFFFF")
		expect.near(Contrast.ratio(a, b), Contrast.ratio(b, a), 1e-9)
	end)

	-- Luminance runs from 0 (black) to 1 (white).
	t.test("luminance bounds", function()
		expect.near(Contrast.luminance(BLACK), 0, 1e-9)
		expect.near(Contrast.luminance(WHITE), 1, 1e-9)
	end)

	-- Known value worked by hand: white on #FF6A3D is 1.05 / (0.3191 + 0.05) = 2.84.
	t.test("white on a mid orange is about 2.85", function()
		expect.near(Contrast.ratio(WHITE, Color3.fromHex("FF6A3D")), 2.85, 0.05)
	end)

	-- checkPairs reports each failing pair in words and nothing for passing ones.
	t.test("checkPairs reports only the failing pairs", function()
		local colours = { ink = BLACK, paper = WHITE, grey = Color3.fromHex("999999") }
		local issues = Contrast.checkPairs(colours, {
			{ "ink", "paper", 4.5 },
			{ "grey", "paper", 4.5 }, -- about 2.8:1, fails
		})
		expect.equal(#issues, 1)
		expect.truthy(string.find(issues[1], "grey on paper", 1, true))
	end)

	-- A typo in a role name must not silently pass.
	t.test("checkPairs flags an undefined colour", function()
		local issues = Contrast.checkPairs({ ink = BLACK }, { { "ink", "paper", 4.5 } })
		expect.equal(#issues, 1)
		expect.truthy(string.find(issues[1], "not defined", 1, true))
	end)

	-- The floor itself: nothing a player reads may drop below these without a reason.
	t.test("the limits are the agreed floor", function()
		expect.equal(Limits.text, 14)
		expect.equal(Limits.tap, 48)
		expect.equal(Limits.contrast, 4.5)
		expect.equal(Limits.contrastLarge, 3)
		expect.equal(Limits.edge, 8)
	end)

	-- Limits are frozen so no game can loosen the floor at runtime.
	t.test("limits are read-only", function()
		expect.throws(function()
			Limits.tap = 10
		end)
	end)
end
