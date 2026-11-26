--[[
	Live tuning for Topple Crew: reads the round and scoring numbers from Roblox's
	ConfigService, so they can be changed from Creator Hub (Configs) and measured
	with an experiment, without publishing a new version. Server only (ConfigService
	errors on a client). See docs/tuning.md for the keys and how to change one.

	The defaults live in shared/Config.luau and are always the fallback: if
	ConfigService is down, a key is not set, or a value is invalid (wrong type,
	out of range, not a whole number where one is needed), the game uses the Config
	value and warns once. A bad value in Creator Hub can never break a round.

	Values change only between rounds. Round.luau calls Tuning.refresh() at the
	start of each round, so a round never changes rules halfway through.

	Usage:  local Tuning = require(script.Parent.Tuning)
	        Tuning.get("PLAN_SECONDS")   -- same names as in Config.luau
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

-- name (as in Config.luau) -> the config key in Creator Hub and the allowed range.
local SPEC = table.freeze({
	PLAN_SECONDS = { key = "planSeconds", min = 10, max = 120 },
	CHARGES_PER_SITE = { key = "chargesPerSite", min = 1, max = 10, integer = true },
	COUNTDOWN_SECONDS = { key = "countdownSeconds", min = 1, max = 10, integer = true },
	ALL_PLANTED_GRACE_SECONDS = { key = "allPlantedGraceSeconds", min = 0, max = 30 },
	TARGET_SHARE_FOR_STAR = { key = "targetShareForStar", min = 0.05, max = 0.95 },
	RESULT_SECONDS = { key = "resultSeconds", min = 3, max = 20 },
	CONTRACT_STARS = { key = "contractStars", min = 1, max = 3, integer = true },
})

local Tuning = {}

-- Test seam: tests put a fake here. In the game it stays nil and the real service is used.
Tuning.service = nil

Tuning.spec = SPEC

local snapshot = nil -- ConfigSnapshot, once loaded
local current = {} -- name -> value in use
local warned = {} -- "key=value" already warned about

for name in SPEC do
	current[name] = Config[name]
end

-- Returns (true, value) if the raw config value is acceptable for this setting.
local function check(spec, raw)
	if type(raw) ~= "number" or raw ~= raw or raw == math.huge or raw == -math.huge then
		return false
	end
	if raw < spec.min or raw > spec.max then
		return false
	end
	if spec.integer and raw % 1 ~= 0 then
		return false
	end
	return true
end

local function warnOnce(spec, raw)
	local id = `{spec.key}={tostring(raw)}`
	if warned[id] then
		return
	end
	warned[id] = true
	local rule = `a number from {spec.min} to {spec.max}{if spec.integer then ", whole" else ""}`
	warn(`Tuning: config "{spec.key}" is {tostring(raw)}, expected {rule}; using the default`)
end

-- Reads every key from the snapshot into `current`. Missing keys keep the default.
local function apply()
	for name, spec in SPEC do
		local value = Config[name]
		if snapshot then
			local ok, raw = pcall(snapshot.GetValue, snapshot, spec.key)
			if ok and raw ~= nil then
				if check(spec, raw) then
					value = raw
				else
					warnOnce(spec, raw)
				end
			end
		end
		current[name] = value
	end
end

local function loadSnapshot()
	local ok, result = pcall(function()
		return (Tuning.service or game:GetService("ConfigService")):GetConfigAsync()
	end)
	if ok then
		snapshot = result
	else
		warn(`Tuning: ConfigService unavailable, using defaults ({result})`)
	end
end

-- The value in use for a Config.luau name, for example Tuning.get("PLAN_SECONDS").
function Tuning.get(name)
	if SPEC[name] == nil then
		error(`Tuning.get: "{tostring(name)}" is not a tunable value`, 2)
	end
	return current[name]
end

-- Pulls the latest published values. Call between rounds, never mid-round. Yields
-- briefly. Never throws.
function Tuning.refresh()
	if snapshot == nil then
		loadSnapshot()
	else
		local ok, err = pcall(snapshot.Refresh, snapshot)
		if not ok then
			warn(`Tuning: refresh failed, keeping the last values ({err})`)
		end
	end
	apply()
end

-- For tests: back to the defaults with nothing loaded.
function Tuning.reset()
	snapshot = nil
	table.clear(warned)
	for name in SPEC do
		current[name] = Config[name]
	end
end

return Tuning
