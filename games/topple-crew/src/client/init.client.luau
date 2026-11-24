--[[
	Client entry point: input (tap or click a block to plant a charge, Space
	or the button to detonate), the HUD, and blast effects. The server owns
	the round; this script only asks and displays.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Effects = require(script.Effects)
local Ui = require(script.Ui)

local PHASE = Config.PHASE
local ATTR = Config.ATTR

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local plantCharge = remotes:WaitForChild(Config.REMOTES.PlantCharge)
local detonate = remotes:WaitForChild(Config.REMOTES.Detonate)
local blast = remotes:WaitForChild(Config.REMOTES.Blast)

local player = Players.LocalPlayer

local function get(attribute)
	return ReplicatedStorage:GetAttribute(attribute)
end

local ui = Ui.mount(function()
	detonate:FireServer()
end)

local function render()
	local phase = get(ATTR.Phase)
	local planted = get(ATTR.ChargesPlanted) or 0
	local max = get(ATTR.ChargesMax) or 0
	ui.setCharges(planted, max)

	local countdown = get(ATTR.Countdown) or 0
	if phase == PHASE.Plan and countdown > 0 then
		ui.hideResult()
		ui.setStatus(`Blast in {countdown}…`)
		ui.setDetonate("disabled")
	elseif phase == PHASE.Plan then
		ui.hideResult()
		ui.setStatus(if planted == 0 then "Tap the tower to plant" else "Plant more, or detonate")
		ui.setDetonate(if planted > 0 then "ready" else "disabled")
	elseif phase == PHASE.Collapse then
		ui.setStatus("Here it goes…")
		ui.setDetonate("hidden")
	elseif phase == PHASE.Score then
		ui.setStatus(nil)
		ui.setDetonate("hidden")
		ui.showResult({
			stars = get(ATTR.Stars) or 0,
			onTarget = get(ATTR.OnTarget) or 0,
			cafeSafe = get(ATTR.CafeSafe) == true,
			spare = get(ATTR.Spare) or 0,
		})
	end
end

for _, attribute in { ATTR.Phase, ATTR.ChargesPlanted, ATTR.ChargesMax, ATTR.Countdown } do
	ReplicatedStorage:GetAttributeChangedSignal(attribute):Connect(render)
end
render()

local function tryPlant(screenPosition)
	if get(ATTR.Phase) ~= PHASE.Plan then
		return
	end
	local camera = Workspace.CurrentCamera
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if hit and hit.Instance:GetAttribute(Config.ROLE_ATTRIBUTE) then
		plantCharge:FireServer(hit.Instance, hit.Position)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		tryPlant(input.Position)
	elseif input.KeyCode == Enum.KeyCode.Space and (get(ATTR.ChargesPlanted) or 0) > 0 then
		detonate:FireServer()
	end
end)

UserInputService.TouchTapInWorld:Connect(function(position, processed)
	if not processed then
		tryPlant(position)
	end
end)

blast.OnClientEvent:Connect(Effects.blast)

-- Start each life zoomed out far enough to see the whole site. Forcing the
-- minimum zoom for one frame moves the camera out, then players can zoom freely.
local START_ZOOM = 60
local function zoomOut()
	local normalMin = player.CameraMinZoomDistance
	player.CameraMinZoomDistance = START_ZOOM
	task.wait(0.1)
	player.CameraMinZoomDistance = normalMin
end
player.CharacterAdded:Connect(zoomOut)
if player.Character then
	task.spawn(zoomOut)
end
