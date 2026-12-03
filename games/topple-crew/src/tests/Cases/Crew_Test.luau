-- Tests for ServerScriptService.Server.Crew: every avatar gets the same toy-model look (#46).
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerStorage = game:GetService("ServerStorage")
	local Crew = require(game:GetService("ServerScriptService").Server.Crew)
	local Theme = require(ReplicatedStorage.Shared.Theme)
	local expect = t.expect

	-- A fake character: a model with some clothing and a hat, and (optionally) its own body colours.
	local function withCharacter(withColours, fn)
		local model = Instance.new("Model")
		model.Parent = ServerStorage
		for _, class in { "Shirt", "Pants", "ShirtGraphic", "Accessory", "Part" } do
			Instance.new(class).Parent = model
		end
		if withColours then
			Instance.new("BodyColors").Parent = model
		end
		local ok, err = pcall(fn, model)
		model:Destroy()
		if not ok then
			error(err, 0)
		end
	end

	t.test("clothing and accessories come off, other parts stay", function()
		withCharacter(true, function(model)
			Crew.style(model)
			expect.falsy(model:FindFirstChildOfClass("Shirt"))
			expect.falsy(model:FindFirstChildOfClass("Pants"))
			expect.falsy(model:FindFirstChildOfClass("ShirtGraphic"))
			expect.falsy(model:FindFirstChildOfClass("Accessory"))
			expect.truthy(model:FindFirstChildOfClass("Part"))
		end)
	end)

	t.test("the body takes the palette: orange torso and legs, sand head and arms", function()
		withCharacter(true, function(model)
			Crew.style(model)
			local colours = model:FindFirstChildOfClass("BodyColors")
			expect.equal(colours.TorsoColor3, Theme.colour.primary)
			expect.equal(colours.LeftLegColor3, Theme.colour.primary)
			expect.equal(colours.RightLegColor3, Theme.colour.primary)
			expect.equal(colours.HeadColor3, Theme.colour.wood)
			expect.equal(colours.LeftArmColor3, Theme.colour.wood)
			expect.equal(colours.RightArmColor3, Theme.colour.wood)
		end)
	end)

	t.test("a character with no body colours gets them, and styling twice changes nothing", function()
		withCharacter(false, function(model)
			Crew.style(model)
			Crew.style(model)
			local count = 0
			for _, child in model:GetChildren() do
				if child:IsA("BodyColors") then
					count += 1
				end
			end
			expect.equal(count, 1)
			expect.equal(model:FindFirstChildOfClass("BodyColors").TorsoColor3, Theme.colour.primary)
		end)
	end)

	t.test("the torso colour is readable against the lawn, so the crew can be found in the field", function()
		expect.truthy(Theme.contrast(Theme.colour.primary, Theme.colour.lawn) >= 1.8)
	end)
end
