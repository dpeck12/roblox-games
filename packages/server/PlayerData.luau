--[[
	PlayerData: loads each player's saved data when they join, keeps it in
	memory while they play, and saves it (via ProfileStore) every few minutes,
	when they leave and when the server shuts down.

	ProfileStore adds session locking: only one server holds a player's data at
	a time, so two servers can never save over each other (the cause of lost or
	duplicated items when a player hops between servers). It also keeps the data
	in a store of its own, named "<storeName>_Profiles".

	Server only. Usage (the same as before ProfileStore):
		local store = PlayerData.new("MyGame_v1", { coins = 0 })
		store.onLoaded(function(player, data) ... end)
		store.start()

		local data = store.get(player) -- nil until loaded
		data.coins += 10               -- saved automatically later

	Failure behaviour:
	- If a player's data cannot be started (or the session is taken over by
	  another server), the player is kicked with a message. They are never
	  allowed to play on blank data that could later overwrite real progress.
	- In Studio without API access ProfileStore uses an in-memory mock, so you
	  can test but nothing is kept between runs.

	Migration: saves made before ProfileStore (raw values at "player_<UserId>"
	in the DataStore called <storeName>) are copied into the profile once, the
	first time that player loads. The old entry is never changed or deleted, so
	rolling back is safe. If the old entry cannot be read outside Studio, the
	player is kicked and tries again on their next join, because playing on
	defaults now would overwrite the old save with a blank one later.

	Tests pass fakes through `deps` (see docs/testing.md): profileStore,
	legacyStore, players, isPresent, isStudio, retrySeconds. In the game, leave
	`deps` nil.
]]

local MAX_ATTEMPTS = 3
local RETRY_SECONDS = 2

local KICK_NO_DATA = "Your data could not be loaded, so you were removed to keep your progress safe. Please rejoin."
local KICK_SESSION_ENDED = "Your data session ended (you may have joined another server). Please rejoin."

local PlayerData = {}

local function defaultProfileStore(storeName, defaults)
	local ServerStorage = game:GetService("ServerStorage")
	local packages = ServerStorage:FindFirstChild("ServerPackages")
	local module = packages and packages:FindFirstChild("ProfileStore")
	assert(module, "PlayerData needs wally/ServerPackages/ProfileStore: run `wally install` in wally/")
	return require(module).New(`{storeName}_Profiles`, defaults)
end

function PlayerData.new(storeName, defaults, deps)
	deps = deps or {}
	local Players = deps.players or game:GetService("Players")
	local isPresent = deps.isPresent or function(player)
		return player.Parent == Players
	end
	local isStudio = deps.isStudio
	if isStudio == nil then
		isStudio = game:GetService("RunService"):IsStudio()
	end
	local retrySeconds = deps.retrySeconds or RETRY_SECONDS

	local store = deps.profileStore or defaultProfileStore(storeName, defaults)

	-- The pre-ProfileStore DataStore, read only to migrate old saves.
	local legacyStore = deps.legacyStore -- false means "no old store" (tests)
	if legacyStore == false then
		legacyStore = nil
	elseif legacyStore == nil then
		local ok, result = pcall(function()
			return game:GetService("DataStoreService"):GetDataStore(storeName)
		end)
		legacyStore = if ok then result else nil
	end

	local sessions = {} -- [Player] = profile
	local loading = {} -- [Player] = true while a session is being started
	local loadedCallbacks = {}

	local function kick(player, message)
		if isPresent(player) then
			player:Kick(message)
		end
	end

	-- Reads the old save, retrying a few times. Returns (true, value) or (false).
	local function readLegacy(player)
		for attempt = 1, MAX_ATTEMPTS do
			local ok, result = pcall(function()
				return legacyStore:GetAsync(`player_{player.UserId}`)
			end)
			if ok then
				return true, result
			end
			warn(`PlayerData: old save read for {player.Name} failed (attempt {attempt} of {MAX_ATTEMPTS}): {result}`)
			if attempt < MAX_ATTEMPTS then
				task.wait(retrySeconds)
			end
		end
		return false, nil
	end

	-- Copies a pre-ProfileStore save into the profile, once. Returns false if the
	-- caller must not let this player play (old save exists but cannot be read).
	local function migrate(player, profile)
		if legacyStore == nil or profile.RobloxMetaData.legacyMigrated then
			return true
		end
		local ok, legacy = readLegacy(player)
		if not ok then
			-- Studio without API access always fails here; that is not a real save.
			return isStudio
		end
		if type(legacy) == "table" then
			for key, value in legacy do
				profile.Data[key] = value
			end
		end
		profile.RobloxMetaData.legacyMigrated = true
		return true
	end

	local function load(player)
		if sessions[player] or loading[player] then
			return
		end
		loading[player] = true
		-- ProfileStore returns nil when it gives up, but it THROWS if a session for this key is
		-- already active on this server. Treat both as "no data": kick, never play unsaved.
		local started, profile = pcall(function()
			return store:StartSessionAsync(`{player.UserId}`, {
				Cancel = function()
					return not isPresent(player)
				end,
			})
		end)
		loading[player] = nil
		if not started then
			warn(`PlayerData: could not start a session for {player.Name}: {profile}`)
			profile = nil
		end

		if profile == nil then
			kick(player, KICK_NO_DATA) -- no-op if they already left
			return
		end

		profile:AddUserId(player.UserId) -- links the key to the player for data-deletion requests
		profile:Reconcile() -- fills in keys added to `defaults` since they last played

		if not isPresent(player) then
			profile:EndSession()
			return
		end
		if not migrate(player, profile) then
			profile:EndSession()
			kick(player, KICK_NO_DATA)
			return
		end
		if not isPresent(player) then
			profile:EndSession()
			return
		end

		-- Fires for every end of the session, including our own EndSession on leave
		-- (release clears sessions[player] first). Only a still-registered session
		-- ending means another server took it.
		profile.OnSessionEnd:Connect(function()
			if sessions[player] ~= profile then
				return
			end
			sessions[player] = nil
			kick(player, KICK_SESSION_ENDED)
		end)
		sessions[player] = profile
		for _, callback in loadedCallbacks do
			task.spawn(callback, player, profile.Data)
		end
	end

	local function release(player)
		local profile = sessions[player]
		sessions[player] = nil
		if profile then
			profile:EndSession() -- saves, then releases the session lock
		end
	end

	local api = {}

	function api.get(player)
		local profile = sessions[player]
		return profile and profile.Data
	end

	function api.onLoaded(callback)
		table.insert(loadedCallbacks, callback)
	end

	-- Autosave and the save on server shutdown are done by ProfileStore itself.
	function api.start()
		Players.PlayerAdded:Connect(function(player)
			task.spawn(load, player)
		end)
		Players.PlayerRemoving:Connect(release)
		for _, player in Players:GetPlayers() do
			task.spawn(load, player)
		end
	end

	-- Test seams: run the same steps without a Players service.
	api._load = load
	api._release = release

	return api
end

return PlayerData
