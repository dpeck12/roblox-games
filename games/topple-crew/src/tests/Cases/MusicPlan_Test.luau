-- Tests for Shared.MusicPlan: how loud the music bed is in each moment, and that it can be turned off (#50).
return function(t)
	local MusicPlan = require(game:GetService("ReplicatedStorage").Shared.MusicPlan)
	local expect = t.expect

	t.test("the track is a real asset id with a source written down", function()
		expect.truthy(MusicPlan.id > 0 and MusicPlan.id == math.floor(MusicPlan.id))
		expect.truthy(#MusicPlan.source > 10)
	end)

	t.test("muted is silence in every phase", function()
		for _, phase in { "Plan", "Collapse", "Score" } do
			for _, countdown in { 0, 1, 3 } do
				expect.equal(MusicPlan.volume(phase, countdown, true), 0)
			end
		end
	end)

	t.test("the music is quiet: never above a quarter of full volume", function()
		for _, phase in { "Plan", "Collapse", "Score" } do
			for _, countdown in { 0, 1, 3 } do
				local volume = MusicPlan.volume(phase, countdown, false)
				expect.truthy(volume > 0 and volume <= 0.25, `{phase} {countdown}: {volume}`)
			end
		end
	end)

	t.test("it ducks under the countdown and further under the collapse, then comes back", function()
		local plan = MusicPlan.volume("Plan", 0, false)
		local counting = MusicPlan.volume("Plan", 3, false)
		local collapse = MusicPlan.volume("Collapse", 0, false)
		expect.truthy(counting < plan)
		expect.truthy(collapse < counting)
		expect.equal(MusicPlan.volume("Score", 0, false), plan)
	end)

	t.test("the fade is short enough to feel responsive and long enough not to click", function()
		expect.truthy(MusicPlan.FADE_SECONDS >= 0.2 and MusicPlan.FADE_SECONDS <= 1.5)
	end)
end
