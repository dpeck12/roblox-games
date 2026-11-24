--[[
	PlayerData: loads each player's saved data when they join, keeps it in
	memory while they play, and saves it when they leave, every few minutes,
	and when the server shuts down.

	If loading fails (a DataStore outage, or Studio without API access) the
	player plays with the defaults and nothing is saved for them. An outage
	can then never overwrite real progress with a blank save.

	Server only. Usage:
		local store = PlayerData.new("MyGame_v1", { coins = 0 })
		store.onLoaded(function(player, data) ... end)
		store.start()

		local data = store.get(player) -- nil until loaded
		data.coins += 10               -- saved automatically later
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local MAX_ATTEMPTS = 3
local RETRY_SECONDS = 2
local AUTOSAVE_SECONDS = 120

local PlayerData = {}

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepCopy(v)
	end
	return copy
end

-- Calls fn up to MAX_ATTEMPTS times. Returns (true, result) or (false, nil).
local function retry(label, fn)
	for attempt = 1, MAX_ATTEMPTS do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(`{label} failed (attempt {attempt} of {MAX_ATTEMPTS}): {result}`)
		if attempt < MAX_ATTEMPTS then
			task.wait(RETRY_SECONDS)
		end
	end
	return false, nil
end

function PlayerData.new(storeName, defaults)
	local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, storeName)
	if not ok then
		warn(`PlayerData: DataStore unavailable, progress will not save ({store})`)
		store = nil
	end

	local sessions = {} -- [Player] = { data = table, canSave = boolean }
	local loadedCallbacks = {}

	local function key(player)
		return `player_{player.UserId}`
	end

	local function save(player)
		local session = sessions[player]
		if not session or not session.canSave then
			return
		end
		retry(`PlayerData: save {player.Name}`, function()
			-- The UserId list links the key to the player for data-deletion requests.
			store:SetAsync(key(player), session.data, { player.UserId })
		end)
	end

	local function load(player)
		local data = deepCopy(defaults)
		local canSave = false
		if store then
			local loaded, saved = retry(`PlayerData: load {player.Name}`, function()
				return store:GetAsync(key(player))
			end)
			if loaded then
				canSave = true
				if type(saved) == "table" then
					for k, v in saved do
						data[k] = v
					end
				end
			end
		end
		if player.Parent ~= Players then
			return -- left while loading
		end
		sessions[player] = { data = data, canSave = canSave }
		for _, callback in loadedCallbacks do
			task.spawn(callback, player, data)
		end
	end

	local function release(player)
		save(player)
		sessions[player] = nil
	end

	local api = {}

	function api.get(player)
		local session = sessions[player]
		return session and session.data
	end

	function api.onLoaded(callback)
		table.insert(loadedCallbacks, callback)
	end

	function api.start()
		Players.PlayerAdded:Connect(load)
		Players.PlayerRemoving:Connect(release)
		for _, player in Players:GetPlayers() do
			task.spawn(load, player)
		end

		task.spawn(function()
			while true do
				task.wait(AUTOSAVE_SECONDS)
				for player in sessions do
					task.spawn(save, player)
				end
			end
		end)

		game:BindToClose(function()
			local pending = 0
			for player in sessions do
				pending += 1
				task.spawn(function()
					save(player)
					pending -= 1
				end)
			end
			while pending > 0 do
				task.wait()
			end
		end)
	end

	return api
end

return PlayerData
