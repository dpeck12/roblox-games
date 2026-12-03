-- Tests for ServerScriptService.Server.Progress: the daily contract and streak rules.
-- Contract (docs/daily-contract.md): completing the contract on consecutive days builds a streak;
-- missing a whole day ends it; doing it twice in a day counts once; a day is a UTC day number.
return function(t)
	local Progress = require(game:GetService("ServerScriptService").Server.Progress)
	local expect = t.expect

	local DAY = 20000 -- an arbitrary day number

	-- Day 0 is 1 Jan 1970; every 86400 s is the next day.
	t.test("day number counts whole UTC days", function()
		expect.equal(Progress.dayNumber(0), 0)
		expect.equal(Progress.dayNumber(86399), 0)
		expect.equal(Progress.dayNumber(86400), 1)
		expect.equal(Progress.dayNumber(86400 * 20000 + 5), 20000)
	end)

	-- The same day gives the same site everywhere, and it is always a real site.
	t.test("featured site is stable within a day and always valid", function()
		for day = DAY, DAY + 30 do
			local index = Progress.featuredIndex(day, 6)
			expect.truthy(index >= 1 and index <= 6)
			expect.equal(index, Progress.featuredIndex(day, 6))
		end
	end)

	-- Over six days every one of six sites is featured once.
	t.test("featured site cycles through every site", function()
		local seen = {}
		for day = DAY, DAY + 5 do
			seen[Progress.featuredIndex(day, 6)] = true
		end
		local count = 0
		for _ in seen do
			count += 1
		end
		expect.equal(count, 6)
	end)

	-- Tomorrow's site is a different one from today's (when there is more than one).
	t.test("the featured site changes each day", function()
		expect.truthy(Progress.featuredIndex(DAY, 6) ~= Progress.featuredIndex(DAY + 1, 6))
	end)

	-- A new player starts with nothing done.
	t.test("new player defaults", function()
		local data = Progress.defaults()
		expect.equal(data.streak, 0)
		expect.falsy(Progress.contractDone(data, DAY))
		expect.equal(Progress.currentStreak(data, DAY), 0)
		expect.equal(data.rounds, 0)
	end)

	-- Defaults are fresh each time, so one player's data never leaks into another's.
	t.test("defaults are not shared", function()
		local a, b = Progress.defaults(), Progress.defaults()
		a.bestStars.Classic = 3
		expect.equal(b.bestStars.Classic, nil)
	end)

	-- First ever completion starts a streak of one.
	t.test("first completion gives a streak of 1", function()
		local data = Progress.defaults()
		local done, streak = Progress.completeContract(data, DAY)
		expect.truthy(done)
		expect.equal(streak, 1)
		expect.truthy(Progress.contractDone(data, DAY))
	end)

	-- Finishing it again on the same day changes nothing.
	t.test("completing twice in one day counts once", function()
		local data = Progress.defaults()
		Progress.completeContract(data, DAY)
		local done, streak = Progress.completeContract(data, DAY)
		expect.falsy(done)
		expect.equal(streak, 1)
	end)

	-- Consecutive days build the streak.
	t.test("consecutive days extend the streak", function()
		local data = Progress.defaults()
		Progress.completeContract(data, DAY)
		local _, streak2 = Progress.completeContract(data, DAY + 1)
		local _, streak3 = Progress.completeContract(data, DAY + 2)
		expect.equal(streak2, 2)
		expect.equal(streak3, 3)
	end)

	-- Missing a whole day restarts at 1.
	t.test("a missed day restarts the streak at 1", function()
		local data = Progress.defaults()
		Progress.completeContract(data, DAY)
		Progress.completeContract(data, DAY + 1)
		local _, streak = Progress.completeContract(data, DAY + 3) -- skipped DAY + 2
		expect.equal(streak, 1)
	end)

	-- The streak shown today is still alive if they did it yesterday, so they can extend it.
	t.test("the streak is still shown the day after", function()
		local data = Progress.defaults()
		Progress.completeContract(data, DAY)
		Progress.completeContract(data, DAY + 1)
		expect.equal(Progress.currentStreak(data, DAY + 1), 2) -- done today
		expect.equal(Progress.currentStreak(data, DAY + 2), 2) -- not yet today, still alive
		expect.falsy(Progress.contractDone(data, DAY + 2))
	end)

	-- After a missed day the streak reads 0 even before they play.
	t.test("the streak reads 0 after a missed day", function()
		local data = Progress.defaults()
		Progress.completeContract(data, DAY)
		expect.equal(Progress.currentStreak(data, DAY + 2), 0)
	end)

	-- Best stars only ever go up, per site.
	t.test("best stars keep the highest per site", function()
		local data = Progress.defaults()
		Progress.recordRound(data, "Tall", 2)
		Progress.recordRound(data, "Tall", 1)
		Progress.recordRound(data, "Tall", 3)
		Progress.recordRound(data, "Wide", 0)
		expect.equal(data.bestStars.Tall, 3)
		expect.equal(data.bestStars.Wide, nil) -- zero stars is not a best
		expect.equal(data.rounds, 4)
	end)

	-- The music preference (#50): saved with progress; saves from before it existed have the music on.
	t.test("the music is on by default, and a save from before the setting reads as on", function()
		expect.falsy(Progress.isMuted(Progress.defaults()))
		local old = { streak = 3, lastDay = DAY, bestStars = {}, rounds = 4 } -- no `muted` field
		expect.falsy(Progress.isMuted(old))
	end)

	t.test("setting the music off and on again is remembered", function()
		local data = Progress.defaults()
		Progress.setMuted(data, true)
		expect.truthy(Progress.isMuted(data))
		Progress.setMuted(data, false)
		expect.falsy(Progress.isMuted(data))
	end)
end
