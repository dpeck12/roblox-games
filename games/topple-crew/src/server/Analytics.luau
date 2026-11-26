--[[
	Every analytics event the game sends, in one place (server only:
	AnalyticsService calls from a LocalScript silently do nothing). See
	docs/analytics.md for the schema and what to look at.

	Rules: log on success, never break gameplay (every call is in pcall), and do
	not log what Roblox already reports (joins, session length, retention).
]]

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")

local Analytics = {}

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
local INVITE_COOLDOWN_SECONDS = 5 -- one invite event per player per this long; the remote is client-triggered

-- Test seams: tests replace these with fakes. In the game they stay nil.
Analytics.service = nil
Analytics.players = nil
Analytics.clock = nil -- replaces os.clock in tests

local function service()
	return Analytics.service or AnalyticsService
end

local lastInvite = {} -- [player] = clock time of the last invite event

local state = {} -- [player] = { reached = {[step]=true}, roundsPlanted = number }

local function safely(label, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn(`Analytics {label} failed: {err}`)
	end
end

local function markStep(player, step)
	local entry = state[player]
	if not entry or entry.reached[step] then
		return
	end
	entry.reached[step] = true
	safely("onboarding", function()
		service():LogOnboardingFunnelStepEvent(player, step, STEPS[step])
	end)
end

-- Call once per player when they join (and for players already here at start).
function Analytics.playerJoined(player)
	if state[player] then
		return
	end
	state[player] = { reached = {}, roundsPlanted = 0 }
	markStep(player, 1)
end

-- Call when a player's click adds a charge (not when it removes one).
function Analytics.chargePlanted(player)
	markStep(player, 2)
end

-- Call once per round when the result is final. `planters` is the set of
-- players who planted this round. Logs one event per player in the server.
function Analytics.roundScored(siteName, result, planters)
	for _, player in (Analytics.players or Players):GetPlayers() do
		local entry = state[player]
		if not entry then
			continue
		end
		local planted = planters[player] == true
		safely("RoundScored", function()
			service():LogCustomEvent(player, EVENT_ROUND_SCORED, result.stars, {
				[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = siteName,
				[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = if planted then "Planted" else "Watched",
				[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = if result.cafeSafe then "CafeSafe" else "CafeHit",
			})
		end)
		if planted then
			entry.roundsPlanted += 1
			markStep(player, 3)
			if entry.roundsPlanted >= 2 then
				markStep(player, 4)
			end
		end
	end
end

-- Call when a player finishes today's contract. value = their streak in days.
function Analytics.contractCompleted(player, streak, siteName)
	safely("ContractCompleted", function()
		service():LogCustomEvent(player, EVENT_CONTRACT_COMPLETED, streak, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = siteName,
		})
	end)
end

-- Call when a player opens the friend-invite prompt. Ignored if the same player
-- did it less than INVITE_COOLDOWN_SECONDS ago (the remote comes from the client).
function Analytics.inviteTapped(player)
	local now = (Analytics.clock or os.clock)()
	local last = lastInvite[player]
	if last and now - last < INVITE_COOLDOWN_SECONDS then
		return
	end
	lastInvite[player] = now
	safely("InviteTapped", function()
		service():LogCustomEvent(player, EVENT_INVITE_TAPPED, 1)
	end)
end

Players.PlayerRemoving:Connect(function(player)
	state[player] = nil
	lastInvite[player] = nil
end)

return Analytics
