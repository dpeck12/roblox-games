--[[
	Runs the Topple Crew unit tests without Studio.

	It builds the place with Rojo, reads it with Lune, and runs the same
	ServerStorage.UnitTest.RunUnitTest harness and Cases that Studio runs, so
	there is one set of tests. Exits 1 if any test fails.

	Usage (from the repo root, with rojo and lune on PATH):
		lune run tools/test            run everything
		lune run tools/test Demolition run case files whose name contains this

	What it can and cannot test: modules are given Lune's Roblox datatypes
	(Instance, Vector3, Color3, Enum...) and the real DataModel from the built
	place. Services Lune does not implement (AnalyticsService, Players and so
	on) are empty stubs, so cases must inject fakes through the seams described
	in docs/testing.md. Anything that needs the engine (physics, rendering,
	remotes) still has to run in Studio.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

-- Which game to build and test: GAME=practice-obby lune run tools/test (default topple-crew).
local GAME = process.env.GAME or "topple-crew"
local PLACE_PATH = `build/{GAME}.rbxl`
local filter = process.args[1]

local function rojoBuild()
	if not fs.isDir("build") then
		fs.writeDir("build")
	end
	local result = process.exec("rojo", { "build", `games/{GAME}`, "-o", PLACE_PATH })
	if not result.ok then
		print(result.stderr)
		process.exit(1)
	end
end

rojoBuild()

local realGame = roblox.deserializePlace(fs.readFile(PLACE_PATH))

-- Lune does not implement every Roblox service. Missing ones become empty
-- stubs so that a module that only stores the service (and tests replace it)
-- still loads.
local function fakeSignal()
	return {
		Connect = function()
			return { Disconnect = function() end }
		end,
	}
end

-- Players is the one service whose events modules touch when they load.
local fakePlayers = {
	PlayerAdded = fakeSignal(),
	PlayerRemoving = fakeSignal(),
	GetPlayers = function()
		return {}
	end,
}

-- Case files that cannot run without the engine. Each is skipped and the
-- reason is printed, so the gap is visible and not silent. Run these in Studio
-- (docs/testing.md).
local STUDIO_ONLY = {
	-- (empty: Site_Test runs here now that Site and Demolition call SetNetworkOwner inside a pcall)
}

local gameProxy = setmetatable({
	GetService = function(_, name)
		if name == "Players" then
			return fakePlayers
		end
		local ok, service = pcall(function()
			return realGame:GetService(name)
		end)
		if ok and service then
			return service
		end
		return setmetatable({}, {
			__index = function(_, key)
				error(`{name}.{key} is not available outside Studio; inject a fake in the test`, 2)
			end,
		})
	end,
}, {
	__index = function(_, key)
		return realGame[key]
	end,
})

local environment = {
	game = gameProxy,
	task = task,
	warn = function(...)
		print(...)
	end,
}
for name, value in roblox do
	if name ~= "deserializePlace" and name ~= "deserializeModel" then
		environment[name] = value
	end
end
environment.Instance = roblox.Instance
environment.Enum = roblox.Enum

local cache = {}
local function requireModule(module)
	if cache[module] ~= nil then
		return cache[module]
	end
	local env = table.clone(environment)
	env.script = module
	env.require = requireModule
	local chunk = luau.load(module.Source, { environment = env, debugName = module:GetFullName() })
	local value = chunk()
	cache[module] = value
	return value
end

local skipped = 0
for _, case in realGame:GetService("ServerStorage").UnitTest.Cases:GetChildren() do
	local reason = STUDIO_ONLY[case.Name]
	if reason and (filter == nil or string.find(case.Name, filter, 1, true)) then
		print(`[SKIP] {case.Name} | {reason}`)
		skipped += 1
		case:Destroy()
	end
end

local runner = requireModule(realGame:GetService("ServerStorage").UnitTest.RunUnitTest)
local totals = runner(filter)
if skipped > 0 then
	print(`[NOTE] {skipped} case file(s) skipped (Studio only); see docs/testing.md`)
end
if totals.failed > 0 or totals.run == 0 then
	process.exit(1)
end
