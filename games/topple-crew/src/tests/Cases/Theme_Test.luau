-- Tests for ReplicatedStorage.Shared.Theme: contrast maths and the design's own colour pairs.
return function(t)
	local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
	local expect = t.expect

	-- Black on white is the maximum WCAG ratio, 21:1.
	t.test("contrast of black on white is 21", function()
		expect.near(Theme.contrast(Color3.new(0, 0, 0), Color3.new(1, 1, 1)), 21, 0.01)
	end)

	-- Identical colours have the minimum ratio, 1:1.
	t.test("contrast of a colour with itself is 1", function()
		expect.near(Theme.contrast(Theme.colour.primary, Theme.colour.primary), 1, 1e-9)
	end)

	-- Contrast does not depend on which colour is text and which is background.
	t.test("contrast is symmetric", function()
		local a, b = Theme.colour.primary, Theme.colour.surface
		expect.near(Theme.contrast(a, b), Theme.contrast(b, a), 1e-9)
	end)

	-- Luminance runs from 0 (black) to 1 (white).
	t.test("luminance bounds", function()
		expect.near(Theme.luminance(Color3.new(0, 0, 0)), 0, 1e-9)
		expect.near(Theme.luminance(Color3.new(1, 1, 1)), 1, 1e-9)
	end)

	-- Known value: white on the orange primary is about 2.85:1, which is why the label is dark.
	t.test("white on primary fails the 4.5 floor", function()
		local ratio = Theme.contrast(Color3.new(1, 1, 1), Theme.colour.primary)
		expect.near(ratio, 2.85, 0.05)
		expect.truthy(ratio < Theme.min.contrast)
	end)

	-- Every pair the design relies on must meet its minimum.
	t.test("the shipped theme has no contrast failures", function()
		expect.deepEqual(Theme.checkTheme(), {})
	end)

	-- Pairs name real colours, so a typo cannot hide a check.
	t.test("every pair refers to defined colours", function()
		for _, pair in Theme.pairs do
			expect.truthy(Theme.colour[pair[1]])
			expect.truthy(Theme.colour[pair[2]])
		end
	end)

	-- Nothing the player must read is below the text floor.
	t.test("type scale respects the text floor", function()
		for _, size in Theme.textSize do
			expect.truthy(size >= Theme.min.text)
		end
	end)

	-- Tokens are frozen so UI code cannot change the look at runtime.
	t.test("tokens are read-only", function()
		expect.throws(function()
			Theme.colour.primary = Color3.new(0, 0, 0)
		end)
	end)
end
