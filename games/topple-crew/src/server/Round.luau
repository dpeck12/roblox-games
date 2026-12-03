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
local Modifier = require(ReplicatedStorage.Shared.Modifier)
local Progress = require(script.Parent.Progress)
local RateLimit = require(script.Parent.RateLimit)
local Site = require(script.Parent.Site)
local Tuning = require(script.Parent.Tuning)

local PLANT_MIN_INTERVAL = 0.1 -- seconds between one player's plant or remove taps that the server will act on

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
	local roundNumber = 0
	local planStart = os.clock() -- when this round's planning began (for time to first plant)
	local endReason = nil -- how planning ended this round: "Everyone", "Timer" or "Pressed"
	local limiter = RateLimit.new(os.clock)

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
		-- A client can fire this as fast as it likes; a person taps a few times a second at most.
		if not limiter.allow(player, "plant", PLANT_MIN_INTERVAL) then
			return
		end
		local before = #site.charges
		if Demolition.toggleCharge(site, block, position) then
			set(ATTR.ChargesPlanted, #site.charges)
			if #site.charges > before then
				local firstThisRound = not planters[player]
				planters[player] = true
				Analytics.chargePlanted(player)
				if firstThisRound then
					Analytics.firstPlant(player, os.clock() - planStart, site.name, roundNumber)
				end
			end
		end
	end)

	remotes.Detonate.OnServerEvent:Connect(function()
		if phase == PHASE.Plan and site and #site.charges > 0 then
			detonateRequested = true
			endReason = endReason or "Pressed"
		end
	end)

	Players.PlayerRemoving:Connect(limiter.forget)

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

	-- The music toggle: only a real boolean, and no faster than a person can tap.
	remotes.SetMuted.OnServerEvent:Connect(function(player, muted)
		if typeof(muted) == "boolean" and limiter.allow(player, "mute", 0.3) then
			contract.setMuted(player, muted)
		end
	end)
	local siteOffset = Progress.featuredIndex(Progress.dayNumber(os.time()), Site.count()) - 1

	while true do
		roundNumber += 1
		-- New tuning values apply from here, so a round never changes rules halfway through.
		Tuning.refresh()
		set(ATTR.ContractStars, Tuning.get("CONTRACT_STARS"))
		set(ATTR.StarShare, Tuning.get("TARGET_SHARE_FOR_STAR"))
		-- The daily modifier applies only on today's site (same for everyone, from the UTC day).
		local day = Progress.dayNumber(os.time())
		local dailyName = Site.nameAt(Progress.featuredIndex(day, Site.count()))
		local modifier = Modifier.none
		if Site.nameAt(roundNumber + siteOffset) == dailyName and Site.allows(dailyName, Modifier.forDay(day).key) then
			modifier = Modifier.forDay(day)
		end
		-- Test seam for replays: a server-set ForceModifier attribute (a modifier key) applies it on every site.
		-- Clients cannot set attributes on ReplicatedStorage for the server to read.
		local forcedKey = ReplicatedStorage:GetAttribute("ForceModifier")
		for _, candidate in Modifier.list do
			if candidate.key == forcedKey then
				modifier = candidate
			end
		end
		site = Site.build(site, roundNumber + siteOffset, modifier)
		site.chargesMax = Modifier.charges(modifier, Tuning.get("CHARGES_PER_SITE"))
		set(ATTR.ChargesMax, site.chargesMax)
		set(ATTR.Modifier, modifier.name)
		set(ATTR.DailySite, dailyName)
		contract.beginRound(os.time(), dailyName)
		detonateRequested = false
		table.clear(planters)
		endReason = nil
		set(ATTR.ChargesPlanted, 0)
		setPhase(PHASE.Plan)
		planStart = os.clock()

		-- Plan ends when someone presses DETONATE, when everyone has planted
		-- (after a short grace so they can add more), or when the timer runs
		-- out with at least one charge planted. Either way a 3-2-1 countdown runs first.
		local planSeconds = Tuning.get("PLAN_SECONDS")
		local graceSeconds = Tuning.get("ALL_PLANTED_GRACE_SECONDS")
		local planEnd = os.clock() + planSeconds
		local allPlantedAt = nil
		repeat
			task.wait()
			if #site.charges > 0 and everyoneHasPlanted() then
				allPlantedAt = allPlantedAt or os.clock()
				if os.clock() >= allPlantedAt + graceSeconds then
					detonateRequested = true
					endReason = endReason or "Everyone"
				end
			else
				allPlantedAt = nil
			end
			if os.clock() >= planEnd then
				if #site.charges > 0 then
					detonateRequested = true
					endReason = endReason or "Timer"
				else
					-- Nothing planted yet: give the crew another full window instead of
					-- blasting the moment the first charge goes in.
					planEnd = os.clock() + planSeconds
				end
			end
		until detonateRequested

		Analytics.roundShape(site.name, roundNumber, endReason or "Pressed")

		for count = Tuning.get("COUNTDOWN_SECONDS"), 1, -1 do
			set(ATTR.Countdown, count)
			task.wait(1)
		end
		set(ATTR.Countdown, 0)

		setPhase(PHASE.Collapse)
		remotes.Blast:FireAllClients(Demolition.detonate(site))
		local collapseSeconds, collapseCapped = Demolition.watchCollapse(site, function(position)
			remotes.Impact:FireAllClients(position)
		end)

		local result = Demolition.score(site)
		set(ATTR.Stars, result.stars)
		set(ATTR.OnTarget, result.onTarget)
		set(ATTR.CafeSafe, result.cafeSafe)
		set(ATTR.Spare, result.spare)
		setPhase(PHASE.Score)
		Analytics.roundScored(site.name, result, planters)
		Analytics.collapseTimed(site.name, collapseSeconds, collapseCapped)
		contract.roundScored(site.name, result, planters)

		task.wait(Tuning.get("RESULT_SECONDS"))
	end
end

return Round
