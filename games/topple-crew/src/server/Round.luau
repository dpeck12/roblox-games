--[[
	The round loop, shared by everyone in the server:
	Plan (plant charges) -> Collapse (watch) -> Score (results card) -> next site.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Demolition = require(script.Parent.Demolition)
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

	local function setPhase(newPhase)
		phase = newPhase
		set(ATTR.Phase, newPhase)
	end

	remotes.PlantCharge.OnServerEvent:Connect(function(_player, block, position)
		if phase ~= PHASE.Plan or detonateRequested or not site then
			return
		end
		if Demolition.toggleCharge(site, block, position) then
			set(ATTR.ChargesPlanted, #site.charges)
		end
	end)

	remotes.Detonate.OnServerEvent:Connect(function()
		if phase == PHASE.Plan and site and #site.charges > 0 then
			detonateRequested = true
		end
	end)

	set(ATTR.ChargesMax, Config.CHARGES_PER_SITE)

	local roundNumber = 0
	while true do
		roundNumber += 1
		site = Site.build(site, roundNumber)
		detonateRequested = false
		set(ATTR.ChargesPlanted, 0)
		setPhase(PHASE.Plan)

		-- Plan ends when someone presses DETONATE, or the timer runs out
		-- with at least one charge planted. Either way a 3-2-1 countdown runs first.
		local planEnd = os.clock() + Config.PLAN_SECONDS
		repeat
			task.wait()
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

		task.wait(Config.RESULT_SECONDS)
	end
end

return Round
