-- Tests for Packages.AnalyticsKit: the plumbing every game's analytics uses. The game-level
-- events are tested in Analytics_Test; this checks the kit on its own with a made-up game.
return function(t)
	local AnalyticsKit = require(game:GetService("ServerStorage").Packages.AnalyticsKit)
	local expect = t.expect

	local STEPS = { [1] = "Joined", [2] = "Did A Thing" }

	-- A made-up game module holding the seams, with a fake service that records calls.
	local function setup()
		local owner = {}
		local steps, events = {}, {}
		owner.service = {
			LogOnboardingFunnelStepEvent = function(_, player, step, name)
				table.insert(steps, { player = player, step = step, name = name })
			end,
			LogCustomEvent = function(_, player, name, value, fields)
				table.insert(events, { player = player, name = name, value = value, fields = fields })
			end,
		}
		local players = { { Name = "A" }, { Name = "B" } }
		owner.players = {
			GetPlayers = function()
				return players
			end,
		}
		return AnalyticsKit.new(owner, STEPS), owner, players, steps, events
	end

	-- The seams win over the real services, and the real ones are the fallback.
	t.test("the seams replace the real services", function()
		local kit, owner = setup()
		expect.equal(kit.service(), owner.service)
		expect.equal(kit.players(), owner.players)
		owner.clock = function()
			return 42
		end
		expect.equal(kit.now(), 42)
		owner.service, owner.players, owner.clock = nil, nil, nil
		expect.equal(kit.service(), game:GetService("AnalyticsService"))
		expect.equal(kit.players(), game:GetService("Players"))
		expect.truthy(type(kit.now()) == "number")
	end)

	-- Joining twice must not reset a player's funnel progress.
	t.test("join returns an entry once and carries the game's own fields", function()
		local kit, _, players = setup()
		local entry = kit.join(players[1], { rounds = 0 })
		expect.truthy(entry)
		expect.equal(entry.rounds, 0)
		expect.equal(kit.join(players[1], { rounds = 5 }), nil)
		expect.equal(kit.entry(players[1]).rounds, 0)
	end)

	-- No step without a join; one log per step per player; the step name comes from the list.
	t.test("markStep logs once per player and only after a join", function()
		local kit, _, players, steps = setup()
		kit.markStep(players[1], 1) -- never joined: ignored
		expect.equal(#steps, 0)
		kit.join(players[1])
		kit.markStep(players[1], 1)
		kit.markStep(players[1], 1)
		kit.markStep(players[1], 2)
		expect.equal(#steps, 2)
		expect.equal(steps[1].name, "Joined")
		expect.equal(steps[2].name, "Did A Thing")
	end)

	-- Players are independent.
	t.test("each player has their own steps", function()
		local kit, _, players, steps = setup()
		kit.join(players[1])
		kit.join(players[2])
		kit.markStep(players[1], 1)
		kit.markStep(players[2], 1)
		expect.equal(#steps, 2)
	end)

	-- Custom events pass value and fields straight through.
	t.test("logCustom sends the event", function()
		local kit, _, players, _, events = setup()
		kit.logCustom(players[1], "Thing", 3, { CustomField01 = "x" })
		expect.equal(#events, 1)
		expect.equal(events[1].name, "Thing")
		expect.equal(events[1].value, 3)
		expect.equal(events[1].fields.CustomField01, "x")
	end)

	-- Analytics must never break a game: a service that throws is swallowed.
	t.test("a failing service does not raise", function()
		local kit, owner, players = setup()
		owner.service.LogCustomEvent = function()
			error("boom")
		end
		owner.service.LogOnboardingFunnelStepEvent = function()
			error("boom")
		end
		kit.join(players[1])
		kit.markStep(players[1], 1)
		kit.logCustom(players[1], "Thing", 1)
		kit.safely("direct", function()
			error("boom")
		end)
	end)

	-- Cooldowns are per player and per key, measured on the injected clock.
	t.test("allow enforces a per-player, per-key cooldown", function()
		local kit, owner, players = setup()
		local now = 100
		owner.clock = function()
			return now
		end
		expect.truthy(kit.allow(players[1], "invite", 5))
		expect.falsy(kit.allow(players[1], "invite", 5))
		now += 4.9
		expect.falsy(kit.allow(players[1], "invite", 5))
		expect.truthy(kit.allow(players[1], "other", 5)) -- a different key is independent
		expect.truthy(kit.allow(players[2], "invite", 5)) -- a different player is independent
		now += 0.2
		expect.truthy(kit.allow(players[1], "invite", 5))
	end)
end
