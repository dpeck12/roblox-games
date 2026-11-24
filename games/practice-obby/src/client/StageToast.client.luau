--[[
	Runs on each player's device. Shows a short message when you reach a new
	stage, and when you finish. It reads the Stage value the server keeps in
	leaderstats (which Roblox copies to every client), so it needs no
	RemoteEvents.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local TOAST_SECONDS = 2

local player = Players.LocalPlayer
local stageValue = player:WaitForChild("leaderstats"):WaitForChild("Stage")

local gui = Instance.new("ScreenGui")
gui.Name = "StageToast"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 80)
label.Size = UDim2.fromOffset(300, 56)
label.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
label.BackgroundTransparency = 0.25
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.Visible = false
label.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.Parent = label

local latestToast = 0

local function show(text)
	latestToast += 1
	local thisToast = latestToast
	label.Text = text
	label.Visible = true
	task.delay(TOAST_SECONDS, function()
		if latestToast == thisToast then
			label.Visible = false
		end
	end)
end

local lastStage = stageValue.Value
stageValue.Changed:Connect(function(stage)
	local isNew = stage > lastStage
	lastStage = stage
	if not isNew then
		return
	end
	if stage == Workspace:GetAttribute(Config.FINAL_STAGE_ATTRIBUTE) then
		show("You finished!")
	else
		show(`Stage {stage}`)
	end
end)
