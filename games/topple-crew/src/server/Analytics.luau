--[[
	Every analytics event Topple Crew sends, in one place. The plumbing (safe calls, test
	seams, per-player funnel state, cooldowns) is the kit's AnalyticsKit; this file is only
	the events. See docs/analytics.md for the schema and what to look at.

	Rules: log on success, never break gameplay, and do not log what Roblox already reports
	(joins, session length, retention).
]]

local ServerStorage = game:GetService("ServerStorage")

local AnalyticsKit = require(ServerStorage.Packages.AnalyticsKit)

local Analytics = {}

-- Test seams: tests replace these with fakes. In the game they stay nil.
Analytics.service = nil
Analytics.players = nil
Analytics.clock = nil -- replaces os.clock in tests

-- Onboarding funnel: steps a new player reaches by doing something.
-- Step 1 is the join; the rest are actions, so drop-off between them means
-- something (did not understand, did not finish, did not come back for more).
local STEPS = {
	[1] = "Player Joined",
	[2] = "First Charge Planted",
	[3] = "First Round Scored",
	[4] = "Planted In Two Rounds",
}

local EVENT_ROUND_SCORED = "RoundScored"
local EVENT_CONTRACT_COMPLETED = "ContractCompleted"
local EVENT_INVITE_TAPPED = "InviteTapped"
local EVENT_COLLAPSE_TIMED = "CollapseTimed"
local INVITE_COOLDOWN_SECONDS = 5 -- one invite event per player per this long; the remote is client-triggered

local kit = AnalyticsKit.new(Analytics, STEPS)

-- Call once per player when they join (and for players already here at start).
function Analytics.playerJoined(player)
	if kit.join(player, { roundsPlanted = 0 }) then
		kit.markStep(player, 1)
	end
end

-- Call when a player's click adds a charge (not when it removes one).
function Analytics.chargePlanted(player)
	kit.markStep(player, 2)
end

-- Call once per round when the result is final. `planters` is the set of
-- players who planted this round. Logs one event per player in the server.
function Analytics.roundScored(siteName, result, planters)
	for _, player in kit.players():GetPlayers() do
		local entry = kit.entry(player)
		if not entry then
			continue
		end
		local planted = planters[player] == true
		kit.logCustom(player, EVENT_ROUND_SCORED, result.stars, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = siteName,
			[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = if planted then "Planted" else "Watched",
			[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = if result.cafeSafe then "CafeSafe" else "CafeHit",
		})
		if planted then
			entry.roundsPlanted += 1
			kit.markStep(player, 3)
			if entry.roundsPlanted >= 2 then
				kit.markStep(player, 4)
			end
		end
	end
end

-- How long a collapse took to settle, as a label: under the 5 s budget, up to 8 s, up to the 10 s cap,
-- or "Cap" if it ran to the cap and was frozen where it stood (issue #36).
function Analytics.collapseBucket(seconds, capped)
	if capped then
		return "Cap"
	elseif seconds < 5 then
		return "Under5"
	elseif seconds < 8 then
		return "5to8"
	end
	return "8to10"
end

-- Call once per round with how long the collapse took (Demolition.watchCollapse). Logged once per round,
-- not per player: Roblox gives only three custom fields and RoundScored uses them all, and a duration is a
-- property of the round. Attached to the first player in the server; nothing is logged if there is none.
function Analytics.collapseTimed(siteName, seconds, capped)
	for _, player in kit.players():GetPlayers() do
		if kit.entry(player) then
			kit.logCustom(player, EVENT_COLLAPSE_TIMED, math.round(seconds * 10) / 10, {
				[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = siteName,
				[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = Analytics.collapseBucket(seconds, capped),
			})
			return
		end
	end
end

-- Call when a player finishes today's contract. value = their streak in days.
function Analytics.contractCompleted(player, streak, siteName)
	kit.logCustom(player, EVENT_CONTRACT_COMPLETED, streak, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = siteName,
	})
end

-- Call when a player opens the friend-invite prompt. Ignored if the same player
-- did it less than INVITE_COOLDOWN_SECONDS ago (the remote comes from the client).
function Analytics.inviteTapped(player)
	if kit.allow(player, EVENT_INVITE_TAPPED, INVITE_COOLDOWN_SECONDS) then
		kit.logCustom(player, EVENT_INVITE_TAPPED, 1)
	end
end

return Analytics
