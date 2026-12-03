--[[
	Every player's avatar gets the same look (feel rule 14): the crew, in toy-model colours. The default Roblox
	character (red cap, blue shirt, a random head) did not belong in the soft pastel world (docs/feel.md, #46), so
	clothing and accessories come off and the body takes the palette: hi-vis orange torso and legs, warm sand head and
	arms. Same for everyone, so the crew reads as a crew. Colours are tokens from Theme.

	`style` takes a character Model and is unit tested (Crew_Test) with a fake. `start` applies it to every avatar as
	its appearance loads, on the server so every player sees the same thing.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)

local Crew = {}

-- Classes removed from a character: clothing and anything worn.
local WORN = { "Shirt", "Pants", "ShirtGraphic", "Accessory", "Accessories" }

function Crew.style(character)
	for _, child in character:GetChildren() do
		for _, class in WORN do
			if child.ClassName == class then
				child:Destroy()
				break
			end
		end
	end

	local colours = character:FindFirstChildOfClass("BodyColors")
	if not colours then
		colours = Instance.new("BodyColors")
		colours.Parent = character
	end
	colours.HeadColor3 = Theme.colour.wood
	colours.LeftArmColor3 = Theme.colour.wood
	colours.RightArmColor3 = Theme.colour.wood
	colours.TorsoColor3 = Theme.colour.primary
	colours.LeftLegColor3 = Theme.colour.primary
	colours.RightLegColor3 = Theme.colour.primary
end

function Crew.start()
	local function watch(player)
		player.CharacterAppearanceLoaded:Connect(function(character)
			-- A failed restyle must never stop a player joining a round.
			local ok, err = pcall(Crew.style, character)
			if not ok then
				warn(`Crew: styling an avatar failed: {err}`)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return Crew
