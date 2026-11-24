--[[
	The obby rules:
	- Touching a later checkpoint saves your stage and makes it your respawn point.
	- Touching a kill part sends you back to your last checkpoint.
	- When you come back to the game, you start on your saved stage.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerData = require(ServerStorage.Packages.PlayerData)

local store = PlayerData.new(Config.DATA_STORE, { stage = 0 })

local Progress = {}

-- Calls fn for every instance with the tag now, and for any tagged later.
local function forEachTagged(tag, fn)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(fn, instance)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
end

local function checkpointFor(stage)
	for _, pad in CollectionService:GetTagged(Config.CHECKPOINT_TAG) do
		if pad:GetAttribute(Config.STAGE_ATTRIBUTE) == stage then
			return pad
		end
	end
	return nil
end

local function finalStage()
	local highest = 0
	for _, pad in CollectionService:GetTagged(Config.CHECKPOINT_TAG) do
		local stage = pad:GetAttribute(Config.STAGE_ATTRIBUTE)
		if type(stage) == "number" and stage > highest then
			highest = stage
		end
	end
	return highest
end

-- Returns the player (if any) and living humanoid that a touching part belongs to.
local function ownerOf(hit)
	local character = hit:FindFirstAncestorOfClass("Model")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return Players:GetPlayerFromCharacter(character), humanoid
end

-- Returns the player's Stage value, creating it if needed. "leaderstats" is a
-- special folder name: Roblox shows the values inside it in the player list.
local function stageStat(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end
	local stat = leaderstats:FindFirstChild("Stage")
	if not stat then
		stat = Instance.new("IntValue")
		stat.Name = "Stage"
		stat.Parent = leaderstats
	end
	return stat
end

-- Runs in either order with onDataLoaded, so neither assumes the other ran first.
local function onPlayerAdded(player)
	stageStat(player)
	if not player.RespawnLocation then
		player.RespawnLocation = checkpointFor(0)
	end
end

local function onDataLoaded(player, data)
	-- If the course changed and the saved stage no longer exists, start from the beginning.
	local pad = checkpointFor(data.stage) or checkpointFor(0)
	stageStat(player).Value = data.stage
	player.RespawnLocation = pad
	if data.stage > 0 and player.Character then
		player:LoadCharacter() -- move them to their saved checkpoint
	end
end

local function onCheckpointTouched(pad, hit)
	local player = ownerOf(hit)
	local data = player and store.get(player)
	local stage = pad:GetAttribute(Config.STAGE_ATTRIBUTE)
	if not data or type(stage) ~= "number" or stage <= data.stage then
		return
	end
	data.stage = stage
	player.RespawnLocation = pad
	stageStat(player).Value = stage
end

local function onKillTouched(hit)
	local _, humanoid = ownerOf(hit)
	if humanoid then
		humanoid.Health = 0
	end
end

function Progress.start()
	Players.RespawnTime = Config.RESPAWN_SECONDS
	Workspace:SetAttribute(Config.FINAL_STAGE_ATTRIBUTE, finalStage())

	forEachTagged(Config.CHECKPOINT_TAG, function(pad)
		pad.Touched:Connect(function(hit)
			onCheckpointTouched(pad, hit)
		end)
	end)
	forEachTagged(Config.KILL_TAG, function(part)
		part.Touched:Connect(onKillTouched)
	end)

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	store.onLoaded(onDataLoaded)
	store.start()
end

return Progress
