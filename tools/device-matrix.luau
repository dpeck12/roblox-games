--[[
	Device matrix: mounts the Topple Crew HUD on every device in DEVICES, in
	every HUD state, and runs UiAudit on it. Returns a text report.

	Run it in Edit mode through the Studio connector (execute_luau, Edit), or paste
	it in the Studio command bar. It needs the place to hold the game's code
	(Rojo connected, or the modules pasted in through the connector).

	It restores the default viewport when done. See docs/display-testing.md.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Guide = require(ReplicatedStorage.Shared.Guide)
local Theme = require(ReplicatedStorage.Shared.Theme)
local UiAudit = require(ReplicatedStorage.Kit.UiAudit)
local Ui = require(StarterPlayer.StarterPlayerScripts.Client.Ui)

-- Display names from StudioDeviceSimulatorService:GetDeviceInfoAsync. Keep one
-- of each kind of screen: smallest phone, common phone, notched phones, a
-- tablet, desktop, console. Add a name here to add a device.
local DEVICES = {
	"iPhone 7", -- smallest iPhone still in use (667x375)
	"Samsung Galaxy A06", -- low-end Android (800x360)
	"iPhone 16", -- common notched phone (852x393)
	"iPhone 17 Pro", -- current phone (874x402)
	"iPhone 16 Pro Max", -- biggest phone (956x440)
	"iPad 10th Generation", -- tablet (1180x820)
	"Average Windows", -- laptop (1366x768)
	"HD 1080", -- desktop (1920x1080)
	"Xbox One", -- console (1920x1080)
}

-- HUD states, each drives the real Ui api the way init.client.luau does.
-- settle is seconds to wait before auditing, so fades and pop-in tweens finish.
local STATES = {
	{
		name = "plan-empty",
		apply = function(ui)
			ui.setCharges(0, 3)
			ui.setStatus("Tap the tower to plant")
			ui.setDetonate("disabled")
		end,
	},
	{
		name = "plan-muted",
		apply = function(ui)
			ui.setMuted(true) -- the music button shows its struck-through note
			ui.setCharges(2, 3)
			ui.setStatus("Plant more, or detonate")
			ui.setDetonate("ready")
		end,
	},
	{
		name = "plan-ready",
		apply = function(ui)
			ui.setCharges(2, 3)
			ui.setStatus("Plant more, or detonate")
			ui.setDetonate("ready")
		end,
	},
	{
		name = "countdown",
		apply = function(ui)
			ui.setCharges(3, 3)
			ui.setStatus("Blast in 3…")
			ui.setDetonate("disabled")
		end,
	},
	{
		name = "guide-plant",
		apply = function(ui)
			ui.setCharges(0, 3)
			ui.setStatus(Guide.text("plant"))
			ui.setDetonate("disabled")
		end,
	},
	{
		name = "guide-detonate",
		settle = 0.8, -- the pulse is running
		apply = function(ui)
			ui.setCharges(1, 3)
			ui.setStatus(Guide.text("detonate"))
			ui.setDetonate("ready")
			ui.setDetonatePulse(true)
		end,
	},
	{
		name = "plan-contract",
		settle = 0.6,
		apply = function(ui)
			ui.setCharges(1, 3)
			ui.setStatus("Plant more, or detonate")
			ui.setDetonate("ready")
			ui.setContract("Light Touch: 2 stars on Protected · 12-day streak") -- the longest text it will show (the longest modifier name)
		end,
	},
	{
		-- The round-2 bug: the previous round's fade-out of DETONATE was still running when the new round showed it, and
		-- finished by hiding it. Hide, then show straight away, and the button must be there after the fade settles.
		name = "detonate-after-hide",
		settle = 0.6,
		apply = function(ui)
			ui.setCharges(0, 3)
			ui.setStatus("Tap the tower to plant")
			ui.setDetonate("hidden")
			ui.setDetonate("disabled")
		end,
		check = function(ui)
			local detonate = ui.gui:FindFirstChild("Detonate")
			if not detonate or not detonate.Visible or detonate.GroupTransparency > 0.05 then
				return "DETONATE is hidden after hide-then-show"
			end
			return nil
		end,
	},
	{
		name = "result-invite",
		settle = 1.0,
		apply = function(ui)
			ui.setStatus(nil)
			ui.setDetonate("hidden")
			ui.setContract(nil)
			ui.setFooter("Daily done · 12-day streak")
			ui.setInviteAvailable(true)
			ui.showResult({ stars = 3, onTarget = 0.66, cafeSafe = true, spare = 12 })
		end,
	},
	{
		name = "result-3-stars-confetti",
		settle = 1.0, -- the layer is skipped by the audit (decoration), but its frames must not break the card
		apply = function(ui)
			ui.setStatus(nil)
			ui.setDetonate("hidden")
			ui.showResult({ stars = 3, onTarget = 0.66, cafeSafe = true, spare = 12 })
			ui.confetti(3)
		end,
	},
	{
		name = "result-3-stars",
		settle = 1.0, -- the stars pop in one by one
		apply = function(ui)
			ui.setStatus(nil)
			ui.setDetonate("hidden")
			ui.showResult({ stars = 3, onTarget = 0.66, cafeSafe = true, spare = 12 })
		end,
	},
	{
		name = "result-0-stars",
		settle = 1.0,
		apply = function(ui)
			ui.setStatus(nil)
			ui.setDetonate("hidden")
			ui.showResult({ stars = 0, onTarget = 0.12, cafeSafe = false, spare = 0 })
		end,
	},
}

local function findDevice(service, wanted)
	for _, id in service:GetDeviceListAsync() do
		if service:GetDeviceInfoAsync(id).Name == wanted then
			return id
		end
	end
	return nil
end

-- A run that errors part-way leaves its HUD behind in StarterGui, and Studio saves it into the place (3 Dec 2026: a
-- stray results card with the matrix's test numbers shipped to the test place). Clear any before and after.
local function clearStrayHud()
	for _, child in StarterGui:GetChildren() do
		if child.Name == "Hud" then
			child:Destroy()
		end
	end
end
clearStrayHud()

local service = game:GetService("StudioDeviceSimulatorService")
local lines = {}
local failures = 0
local checked = 0

-- Which orientations the game supports.
local orientations = { { "landscape", Enum.ScreenOrientation.LandscapeLeft } }
local setting = StarterGui.ScreenOrientation
if setting == Enum.ScreenOrientation.Sensor then
	table.insert(orientations, { "portrait", Enum.ScreenOrientation.Portrait })
elseif setting == Enum.ScreenOrientation.Portrait then
	orientations = { { "portrait", Enum.ScreenOrientation.Portrait } }
end

for _, problem in Theme.checkTheme() do
	failures += 1
	table.insert(lines, "THEME  " .. problem)
end

for _, deviceName in DEVICES do
	local id = findDevice(service, deviceName)
	if not id then
		table.insert(lines, `SKIP  {deviceName}: not in this Studio's device list`)
		continue
	end
	for _, orientation in orientations do
		pcall(service.SetOrientationAsync, service, orientation[2])
		service:SetDeviceAsync(id)
		task.wait(0.3)
		local viewport = workspace.CurrentCamera.ViewportSize
		for _, state in STATES do
			local ui = Ui.mount(function() end, StarterGui, nil, function() end)
			state.apply(ui)
			task.wait(state.settle or 0.45)
			local issues = UiAudit.run(ui.gui)
			if state.check then
				local problem = state.check(ui)
				if problem then
					table.insert(issues, { rule = "state", path = "Hud.Detonate", detail = problem })
				end
			end
			checked += 1
			local label = string.format(
				"%-22s %-9s %4dx%-4d %-15s",
				deviceName,
				orientation[1],
				viewport.X,
				viewport.Y,
				state.name
			)
			if #issues == 0 then
				table.insert(lines, "PASS  " .. label)
			else
				failures += 1
				table.insert(lines, "FAIL  " .. label)
				for _, text in UiAudit.format(issues) do
					table.insert(lines, "        " .. text)
				end
			end
			ui.gui:Destroy()
		end
	end
end

pcall(service.SetOrientationAsync, service, Enum.ScreenOrientation.LandscapeLeft)
pcall(service.StopSimulationAsync, service)
clearStrayHud()

table.insert(lines, 1, `{checked} checks, {failures} failing. Viewport reset to default.`)
return table.concat(lines, "\n")
