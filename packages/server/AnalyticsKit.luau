--[[
	The plumbing every game's analytics needs, so a game's own Analytics module is only
	its event list. Server only (AnalyticsService calls from a LocalScript silently do
	nothing). See docs/kit.md and docs/analytics.md.

	    local Analytics = {}                         -- the game's module; also holds the test seams
	    local kit = AnalyticsKit.new(Analytics, { [1] = "Player Joined", [2] = "First Round" })

	    function Analytics.playerJoined(player)
	        if kit.join(player, { roundsPlayed = 0 }) then kit.markStep(player, 1) end
	    end
	    function Analytics.roundScored(player, stars) kit.logCustom(player, "RoundScored", stars) end

	What it gives you:
	- kit.safely: every analytics call runs in pcall, so analytics can never break a round.
	- Test seams: set owner.service, owner.players or owner.clock to fakes in a test; in the
	  game they stay nil and the real AnalyticsService, Players and os.clock are used.
	- Per-player funnel state (kit.join, kit.entry, kit.markStep): each onboarding step is
	  logged once per player per session, only for players who have joined.
	- kit.allow: a per-player cooldown, for events a client can trigger through a remote.
	- State is dropped when the player leaves.

	Rules it does not enforce, so keep to them: log on success, not intent; do not log what
	Roblox already reports (joins, session length, retention); prefer custom fields to new
	event names (100 names, 10 funnels, 10 currencies per game).
]]

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")

local AnalyticsKit = {}

function AnalyticsKit.new(owner, steps)
	local kit = {}
	local state = {} -- [player] = { reached = { [step] = true }, ...whatever the game added }
	local lastAllowed = {} -- [player] = { [key] = clock time }

	function kit.service()
		return owner.service or AnalyticsService
	end

	-- Something with :GetPlayers(): the real Players service, or a test fake.
	function kit.players()
		return owner.players or Players
	end

	function kit.now()
		return (owner.clock or os.clock)()
	end

	-- Runs fn, and warns instead of raising if it fails.
	function kit.safely(label, fn, ...)
		local ok, err = pcall(fn, ...)
		if not ok then
			warn(`Analytics {label} failed: {err}`)
		end
	end

	-- Starts tracking a player. `extra` is a table of the game's own per-player fields. Returns the
	-- new entry, or nil if the player was already tracked (so a repeated join does nothing).
	function kit.join(player, extra)
		if state[player] then
			return nil
		end
		local entry = { reached = {} }
		for key, value in extra or {} do
			entry[key] = value
		end
		state[player] = entry
		return entry
	end

	-- The player's entry, or nil if they never joined.
	function kit.entry(player)
		return state[player]
	end

	-- Logs onboarding funnel step `step` (named in `steps`) once per player. Ignored for a player who
	-- has not joined or has already reached it.
	function kit.markStep(player, step)
		local entry = state[player]
		if not entry or entry.reached[step] then
			return
		end
		entry.reached[step] = true
		kit.safely("onboarding", function()
			kit.service():LogOnboardingFunnelStepEvent(player, step, steps[step])
		end)
	end

	-- Logs a custom event. `fields` maps Enum.AnalyticsCustomFieldKeys names to strings, or is nil.
	function kit.logCustom(player, name, value, fields)
		kit.safely(name, function()
			kit.service():LogCustomEvent(player, name, value, fields)
		end)
	end

	-- True (and starts the cooldown) if this player has not done `key` in the last `seconds`.
	function kit.allow(player, key, seconds)
		local now = kit.now()
		local keys = lastAllowed[player]
		if not keys then
			keys = {}
			lastAllowed[player] = keys
		end
		local last = keys[key]
		if last and now - last < seconds then
			return false
		end
		keys[key] = now
		return true
	end

	Players.PlayerRemoving:Connect(function(player)
		state[player] = nil
		lastAllowed[player] = nil
	end)

	return kit
end

return AnalyticsKit
