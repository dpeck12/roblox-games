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
		expect.throws(function()
			Theme.motion.quick.time = 5
		end)
	end)

	-- Motion is a token too: every UI change animates in 0.15 to 0.25 s (docs/design-system.md), the
	-- attention pulse is slower, and nothing may be so long that it makes the HUD feel sluggish.
	t.test("motion tokens are in range", function()
		for _, name in { "quick", "pop" } do
			local motion = Theme.motion[name]
			expect.truthy(motion.time >= 0.15 and motion.time <= 0.25, name)
		end
		expect.truthy(Theme.motion.pulse.time >= 0.4 and Theme.motion.pulse.time <= 1)
		for name, motion in Theme.motion do
			expect.truthy(motion.style and motion.direction, name)
		end
	end)

	-- The HUD is chunky, not a soft white card: a solid lip under each panel and a visible outline.
	t.test("elevation and stroke tokens make a solid, outlined card", function()
		expect.truthy(Theme.elevation.offset >= 3 and Theme.elevation.offset <= 8)
		expect.truthy(Theme.elevation.lipTransparency <= 0.5, "the lip must read as an edge, not a faint shadow")
		expect.truthy(Theme.stroke.card >= 2 and Theme.stroke.button >= Theme.stroke.card)
	end)

	t.test("a panel is dark enough that its edge and lip are darker still", function()
		local C = Theme.colour
		expect.truthy(Theme.luminance(C.panelLip) < Theme.luminance(C.panel))
		expect.truthy(Theme.luminance(C.primaryLip) < Theme.luminance(C.primary))
		expect.truthy(Theme.luminance(C.disabledOnPanel) < 0.15, "a disabled button is a darker slate, not a pale grey")
		expect.truthy(Theme.luminance(C.panel) < 0.1)
	end)

	-- Disabled controls get their own colour, not a faded copy of the enabled one: fading the orange
	-- DETONATE to 45% opacity made its label 1.6:1 against it.
	t.test("the disabled colour is not just a faded primary", function()
		expect.truthy(Theme.colour.disabled ~= Theme.colour.primary)
		expect.truthy(Theme.contrast(Theme.colour.text, Theme.colour.disabled) >= Theme.min.contrast)
	end)
end
