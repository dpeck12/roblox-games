--!strict
--[[
	Pure rules for the daily contract and a player's saved progress. No services,
	no Instances, so they are unit tested (Progress_Test). See docs/daily-contract.md.

	The contract: each UTC day one site is "today's site". A player who plants in a
	round on that site and gets Config.CONTRACT_STARS stars or more completes the
	contract for the day. Completing it on consecutive days builds a streak; missing
	a whole day ends it.

	A day is a whole number: days since 1 Jan 1970 UTC, so everyone on every server
	agrees on today's site without talking to each other.
]]

local Progress = {}

export type Data = {
	streak: number,
	lastDay: number,
	bestStars: { [string]: number },
	rounds: number,
	muted: boolean?, -- the music is off; absent in saves from before it existed, which reads as on
}

local SECONDS_PER_DAY = 86400

-- Whole days since 1 Jan 1970 UTC.
function Progress.dayNumber(unixSeconds: number): number
	return math.floor(unixSeconds / SECONDS_PER_DAY)
end

-- Which site (1-based) is today's, for `siteCount` sites. Changes every day and
-- cycles through all of them.
function Progress.featuredIndex(day: number, siteCount: number): number
	return day % siteCount + 1
end

-- What a new player has saved.
function Progress.defaults(): Data
	return { streak = 0, lastDay = -1, bestStars = {}, rounds = 0, muted = false }
end

-- Streak to show on `day`: still alive if the contract was done today or yesterday,
-- otherwise 0 (a whole day was missed).
function Progress.currentStreak(data: Data, day: number): number
	if data.lastDay == day or data.lastDay == day - 1 then
		return data.streak
	end
	return 0
end

function Progress.contractDone(data: Data, day: number): boolean
	return data.lastDay == day
end

-- Marks today's contract done. Returns (completedNow, streak). Doing it twice in
-- one day changes nothing.
function Progress.completeContract(data: Data, day: number): (boolean, number)
	if data.lastDay == day then
		return false, data.streak
	end
	if data.lastDay == day - 1 then
		data.streak += 1
	else
		data.streak = 1
	end
	data.lastDay = day
	return true, data.streak
end

-- Music preference: saved with progress, and old saves without it have the music on.
function Progress.isMuted(data: Data): boolean
	return data.muted == true
end

function Progress.setMuted(data: Data, muted: boolean)
	data.muted = muted
end

-- Counts a scored round the player took part in and keeps their best stars per site.
function Progress.recordRound(data: Data, siteName: string, stars: number)
	data.rounds += 1
	local best = data.bestStars[siteName] or 0
	if stars > best then
		data.bestStars[siteName] = stars
	end
end

return Progress
