-- Tests for ReplicatedStorage.Shared.Config: names are unique and tuning is sane.
return function(t)
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
	local expect = t.expect

	local function allUnique(dict)
		local seen = {}
		for _, name in dict do
			if seen[name] then
				return false
			end
			seen[name] = true
		end
		return true
	end

	-- Two remotes with one name would clash in ReplicatedStorage.Remotes.
	t.test("remote names are unique", function()
		expect.truthy(allUnique(Config.REMOTES))
	end)

	-- Two attributes with one name would overwrite each other.
	t.test("attribute names are unique", function()
		expect.truthy(allUnique(Config.ATTR))
	end)

	-- The old colour names the server still uses must point at the Theme roles.
	t.test("legacy colours match the theme", function()
		expect.equal(Config.COLOURS.accent, Theme.colour.primary)
		expect.equal(Config.COLOURS.ink, Theme.colour.text)
		expect.equal(Config.COLOURS.card, Theme.colour.surface)
	end)

	-- Timing and scoring tuning has to make the round playable.
	t.test("tuning values are sensible", function()
		expect.truthy(Config.CHARGES_PER_SITE >= 1)
		expect.truthy(Config.PLAN_SECONDS > 0)
		expect.truthy(Config.COUNTDOWN_SECONDS >= 1)
		expect.truthy(Config.TARGET_SHARE_FOR_STAR > 0 and Config.TARGET_SHARE_FOR_STAR <= 1)
		expect.truthy(Config.RESULT_SECONDS > 0)
	end)

	-- Config is frozen so no script can change tuning at runtime.
	t.test("config is read-only", function()
		expect.throws(function()
			Config.CHARGES_PER_SITE = 99
		end)
	end)
end
