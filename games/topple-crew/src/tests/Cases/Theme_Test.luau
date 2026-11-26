-- Tests for ReplicatedStorage.Shared.Theme: this game's colour pairs, type scale and tokens. The contrast
-- maths itself is tested in the kit (Cases/Kit/Contrast_Test).
return function(t)
	local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
	local expect = t.expect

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
