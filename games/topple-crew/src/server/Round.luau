--[[
	The round loop, shared by everyone in the server:
	Plan (plant charges) -> Collapse (watch) -> Score (results card) -> next site.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Analytics = require(script.Parent.Analytics)
local Contract = require(script.Parent.Contract)
local Demolition = require(script.Parent.Demolition)
local Progress = require(script.Parent.Progress)
local Site = require(script.Parent.Site)

local PHASE = Config.PHASE
local ATTR = Config.ATTR

local Round = {}

local function makeRemotes()
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	local remotes = {}
	for _, name in Config.REMOTES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		remotes[name] = remote
	end
	folder.Parent = ReplicatedStorage
	return remotes
end

local function set(attribute, value)
	ReplicatedStorage:SetAttribute(attribute, value)
end

function Round.start()
	local remotes = makeRemotes()
	Site.buildWorld()

	local site = nil
	local phase = nil
	local detonateRequested = false
	-- Players who have added at least one charge this round.
	local planters = {}

	local function setPhase(newPhase)
		phase = newPhase
		set(ATTR.Phase, newPhase)
	end

	-- True once every player in the server has planted at least one charge.
	local function everyoneHasPlanted()
		local players = Players:GetPlayers()
		if #players == 0 then
			return false
		end
		for _, player in players do
			if not planters[player] then
				return false
			end
		end
		return true
	end

	remotes.PlantCharge.OnServerEvent:Connect(function(player, block, position)
		if phase ~= PHASE.Plan or detonateRequested or not site then
			return
		end
		local before = #site.charges
		if Demolition.toggleCharge(site, block, position) then
			set(ATTR.ChargesPlanted, #site.charges)
			if #site.charges > before then
				planters[player] = true
				Analytics.chargePlanted(player)
			end
		end
	end)

	remotes.Detonate.OnServerEvent:Connect(function()
		if phase == PHASE.Plan and site and #site.charges > 0 then
			detonateRequested = true
		end
	end)

	set(ATTR.ChargesMax, Config.CHARGES_PER_SITE)

	Players.PlayerAdded:Connect(Analytics.playerJoined)
	for _, player in Players:GetPlayers() do
		Analytics.playerJoined(player)
	end

	remotes.Invite.OnServerEvent:Connect(Analytics.inviteTapped)

	-- Daily contract: one site per UTC day. The first round of every server is
	-- today's site, then the usual rotation continues.
	local contract
	local contractStore = Contract.openStore(function(player, data)
		if contract then
			contract.playerLoaded(player, data)
		end
	end)
	contract = Contract.new({ players = Players, analytics = Analytics, store = contractStore })
	local siteOffset = Progress.featuredIndex(Progress.dayNumber(os.time()), Site.count()) - 1

	local roundNumber = 0
	while true do
		roundNumber += 1
		site = Site.build(site, roundNumber + siteOffset)
		local dailyName = Site.nameAt(Progress.featuredIndex(Progress.dayNumber(os.time()), Site.count()))
		set(ATTR.DailySite, dailyName)
		contract.beginRound(os.time(), dailyName)
		detonateRequested = false
		table.clear(planters)
		set(ATTR.ChargesPlanted, 0)
		setPhase(PHASE.Plan)

		-- Plan ends when someone presses DETONATE, when everyone has planted
		-- (after a short grace so they can add more), or when the timer runs
		-- out with at least one charge planted. Either way a 3-2-1 countdown runs first.
		local planEnd = os.clock() + Config.PLAN_SECONDS
		local allPlantedAt = nil
		repeat
			task.wait()
			if #site.charges > 0 and everyoneHasPlanted() then
				allPlantedAt = allPlantedAt or os.clock()
				if os.clock() >= allPlantedAt + Config.ALL_PLANTED_GRACE_SECONDS then
					detonateRequested = true
				end
			else
				allPlantedAt = nil
			end
			if os.clock() >= planEnd then
				if #site.charges > 0 then
					detonateRequested = true
				else
					-- Nothing planted yet: give the crew another full window instead of
					-- blasting the moment the first charge goes in.
					planEnd = os.clock() + Config.PLAN_SECONDS
				end
			end
		until detonateRequested

		for count = Config.COUNTDOWN_SECONDS, 1, -1 do
			set(ATTR.Countdown, count)
			task.wait(1)
		end
		set(ATTR.Countdown, 0)

		setPhase(PHASE.Collapse)
		remotes.Blast:FireAllClients(Demolition.detonate(site))
		Demolition.watchCollapse(site)

		local result = Demolition.score(site)
		set(ATTR.Stars, result.stars)
		set(ATTR.OnTarget, result.onTarget)
		set(ATTR.CafeSafe, result.cafeSafe)
		set(ATTR.Spare, result.spare)
		setPhase(PHASE.Score)
		Analytics.roundScored(site.name, result, planters)
		contract.roundScored(site.name, result, planters)

		task.wait(Config.RESULT_SECONDS)
	end
end

return Round
