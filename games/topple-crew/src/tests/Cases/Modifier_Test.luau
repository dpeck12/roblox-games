-- Tests for ReplicatedStorage.Shared.Modifier: the daily twist on today's site.
return function(t)
	local Modifier = require(game:GetService("ReplicatedStorage").Shared.Modifier)
	local expect = t.expect

	t.test("every day has a modifier and the same day always gives the same one", function()
		for day = 20000, 20100 do
			expect.truthy(Modifier.forDay(day))
			expect.equal(Modifier.forDay(day).key, Modifier.forDay(day).key)
		end
	end)

	t.test("it cycles through every modifier, plain days included", function()
		local seen = {}
		for day = 20000, 20005 do
			seen[Modifier.forDay(day).key] = true
		end
		for _, modifier in Modifier.list do
			expect.truthy(seen[modifier.key], `{modifier.key} never comes up`)
		end
		expect.truthy(seen.none)
	end)

	t.test("each site meets each modifier within thirty days (ten sites, three modifiers)", function()
		local met = {}
		for day = 20000, 20029 do
			met[(day % 10) .. Modifier.forDay(day).key] = true
		end
		local count = 0
		for _ in met do
			count += 1
		end
		expect.equal(count, 30)
	end)

	t.test("a plain day changes nothing", function()
		expect.equal(Modifier.charges(Modifier.none, 3), 3)
		expect.equal(Modifier.radius(Modifier.none, 14), 14)
		expect.equal(Modifier.none.name, "")
	end)

	t.test("every modifier is a trade, never only harder or only easier", function()
		for _, modifier in Modifier.list do
			if modifier.key ~= "none" then
				local fewerCharges = modifier.chargeDelta < 0
				local biggerZone = modifier.targetScale > 1
				expect.truthy(fewerCharges == biggerZone, `{modifier.key} is one-sided`)
				expect.truthy(modifier.name ~= "")
			end
		end
	end)

	t.test("charges stay between 1 and 10 whatever the tuned base is", function()
		for _, modifier in Modifier.list do
			for _, base in { 1, 3, 10 } do
				local charges = Modifier.charges(modifier, base)
				expect.truthy(charges >= 1 and charges <= 10, `{modifier.key} with {base} gave {charges}`)
			end
		end
	end)

	t.test("names are short enough for the phone HUD line", function()
		for _, modifier in Modifier.list do
			expect.truthy(#modifier.name <= 11, modifier.name)
		end
	end)
end
