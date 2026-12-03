--[[
	Applies the daily contract (Progress rules) to real players: keeps each player's
	saved progress, finishes the contract when a round qualifies, and publishes the
	result as Player attributes for their HUD. See docs/daily-contract.md.

	Everything it touches comes in through `deps`, so tests pass fakes:
	  players    { GetPlayers = fn }
	  analytics  { contractCompleted = fn(player, streak, siteName) }
	  store      { get = fn(player) -> data or nil }   (see Contract.openStore)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Progress = require(script.Parent.Progress)
local Tuning = require(script.Parent.Tuning)

local PLAYER_ATTR = Config.PLAYER_ATTR

local Contract = {}

-- Progress is saved through ServerStorage.Packages.PlayerData when the place has it
-- (it saves on leave, every few minutes and at shutdown, and never overwrites real
-- progress with a blank save after a load failure). Without it, or in a Studio run
-- without API access, progress lives in memory for the session. Swap this one
-- function if saving moves to another package (issue #17).
-- Finds the PlayerData module in the place, or nil if the place does not have it.
local function defaultPlayerDataLoader()
	local packages = ServerStorage:FindFirstChild("Packages")
	local module = packages and packages:FindFirstChild("PlayerData")
	return module and require(module) or nil
end

-- `loadPlayerData` is a test seam (a function returning a PlayerData-like module, or nil).
function Contract.openStore(onLoaded, loadPlayerData)
	-- All of saving is in one pcall: a missing module, a missing ProfileStore (PlayerData asserts
	-- on it) or any error while starting. Saving is a bonus: the game must run without it, with
	-- progress in memory for the session, and say so in the log.
	local ok, saved = pcall(function()
		local PlayerData = (loadPlayerData or defaultPlayerDataLoader)()
		if not PlayerData then
			return nil
		end
		local store = PlayerData.new("ToppleCrew_v1", Progress.defaults())
		store.onLoaded(onLoaded)
		store.start()
		return store
	end)
	if ok and saved then
		return saved
	end
	warn(`Contract: progress will not be saved this session ({if ok then "no PlayerData in this place" else saved})`)

	local sessions = {}
	local function join(player)
		sessions[player] = Progress.defaults()
		onLoaded(player, sessions[player])
	end
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		join(player)
	end
	return {
		get = function(player)
			return sessions[player]
		end,
	}
end

function Contract.new(deps)
	local self = { day = 0, dailyName = nil }

	local function publish(player, data)
		player:SetAttribute(PLAYER_ATTR.DailyStreak, Progress.currentStreak(data, self.day))
		player:SetAttribute(PLAYER_ATTR.DailyDone, Progress.contractDone(data, self.day))
		player:SetAttribute(PLAYER_ATTR.Rounds, data.rounds)
		player:SetAttribute(PLAYER_ATTR.Muted, Progress.isMuted(data))
	end

	-- Call at the start of every round with the time and today's site name.
	function self.beginRound(unixSeconds, dailyName)
		self.day = Progress.dayNumber(unixSeconds)
		self.dailyName = dailyName
		for _, player in deps.players:GetPlayers() do
			local data = deps.store.get(player)
			if data then
				publish(player, data)
			end
		end
	end

	-- The player turned the music off or on. Ignored until their data has loaded (nothing to save it in).
	function self.setMuted(player, muted)
		local data = deps.store.get(player)
		if data then
			Progress.setMuted(data, muted)
			publish(player, data)
		end
	end

	-- Call when a player's saved data has loaded.
	function self.playerLoaded(player, data)
		publish(player, data)
	end

	-- Call once per round when the result is final. `planters` is the set of players
	-- who planted this round; only they take part. Returns the players who completed
	-- the contract this round.
	function self.roundScored(siteName, result, planters)
		local completed = {}
		for _, player in deps.players:GetPlayers() do
			local data = deps.store.get(player)
			if not data or not planters[player] then
				continue
			end
			Progress.recordRound(data, siteName, result.stars)
			if siteName == self.dailyName and result.stars >= Tuning.get("CONTRACT_STARS") then
				local done, streak = Progress.completeContract(data, self.day)
				if done then
					table.insert(completed, player)
					deps.analytics.contractCompleted(player, streak, siteName)
				end
			end
			publish(player, data)
		end
		return completed
	end

	return self
end

return Contract
