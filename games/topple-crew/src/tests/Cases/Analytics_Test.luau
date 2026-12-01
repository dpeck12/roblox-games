-- Tests for ServerScriptService.Server.Analytics: the funnel steps and the RoundScored event,
-- using a fake AnalyticsService and fake players (the module's test seams).
return function(t)
	local Analytics = require(game:GetService("ServerScriptService").Server.Analytics)
	local expect = t.expect

	-- Fresh fake service and players for each case. Returns helpers.
	local function setup(playerCount)
		local steps, events = {}, {}
		local players = {}
		for i = 1, playerCount do
			players[i] = { Name = `Fake{i}` }
		end
		Analytics.service = {
			LogOnboardingFunnelStepEvent = function(_, player, step, name)
				table.insert(steps, { player = player, step = step, name = name })
			end,
			LogCustomEvent = function(_, player, name, value, fields)
				table.insert(events, { player = player, name = name, value = value, fields = fields })
			end,
		}
		Analytics.players = {
			GetPlayers = function()
				return players
			end,
		}
		local function stepsFor(player)
			local out = {}
			for _, s in steps do
				if s.player == player then
					table.insert(out, s.step)
				end
			end
			return out
		end
		return players, steps, events, stepsFor
	end

	local RESULT = { stars = 3, cafeSafe = true }
	local FIELD1 = Enum.AnalyticsCustomFieldKeys.CustomField01.Name
	local FIELD2 = Enum.AnalyticsCustomFieldKeys.CustomField02.Name
	local FIELD3 = Enum.AnalyticsCustomFieldKeys.CustomField03.Name

	-- Joining logs step 1 once, even if the join is reported twice.
	t.test("join logs step 1 once", function()
		local players, _, _, stepsFor = setup(1)
		Analytics.playerJoined(players[1])
		Analytics.playerJoined(players[1])
		expect.deepEqual(stepsFor(players[1]), { 1 })
	end)

	-- Planting before joining is ignored: no step without a step 1.
	t.test("planting by an unknown player logs nothing", function()
		local players, steps = setup(1)
		Analytics.chargePlanted(players[1])
		expect.equal(#steps, 0)
	end)

	-- Step 2 fires on the first plant only.
	t.test("first charge logs step 2 once", function()
		local players, _, _, stepsFor = setup(1)
		Analytics.playerJoined(players[1])
		Analytics.chargePlanted(players[1])
		Analytics.chargePlanted(players[1])
		expect.deepEqual(stepsFor(players[1]), { 1, 2 })
	end)

	-- Every joined player gets a RoundScored event with the stars as its value and the fields set.
	t.test("RoundScored goes to every player with the right fields", function()
		local players, _, events = setup(2)
		for _, p in players do
			Analytics.playerJoined(p)
		end
		Analytics.roundScored("Tall", { stars = 2, cafeSafe = false }, { [players[1]] = true })
		expect.equal(#events, 2)
		expect.equal(events[1].name, "RoundScored")
		expect.equal(events[1].value, 2)
		expect.equal(events[1].fields[FIELD1], "Tall")
		expect.equal(events[1].fields[FIELD2], "Planted")
		expect.equal(events[1].fields[FIELD3], "CafeHit")
		expect.equal(events[2].fields[FIELD2], "Watched")
	end)

	-- Step 3 is for players who planted; a watcher does not reach it.
	t.test("only planters reach step 3", function()
		local players, _, _, stepsFor = setup(2)
		for _, p in players do
			Analytics.playerJoined(p)
		end
		Analytics.chargePlanted(players[1])
		Analytics.roundScored("Classic", RESULT, { [players[1]] = true })
		expect.deepEqual(stepsFor(players[1]), { 1, 2, 3 })
		expect.deepEqual(stepsFor(players[2]), { 1 })
	end)

	-- Step 4 needs two rounds with a plant: not after one, and not repeated after three.
	t.test("step 4 comes after the second planted round, once", function()
		local players, _, _, stepsFor = setup(1)
		local p = players[1]
		Analytics.playerJoined(p)
		Analytics.chargePlanted(p)
		Analytics.roundScored("Classic", RESULT, { [p] = true })
		expect.deepEqual(stepsFor(p), { 1, 2, 3 })
		Analytics.roundScored("Tall", RESULT, { [p] = true })
		expect.deepEqual(stepsFor(p), { 1, 2, 3, 4 })
		Analytics.roundScored("Wide", RESULT, { [p] = true })
		expect.deepEqual(stepsFor(p), { 1, 2, 3, 4 })
	end)

	-- Rounds in which the player only watched do not count towards step 4.
	t.test("watched rounds do not count toward step 4", function()
		local players, _, _, stepsFor = setup(1)
		local p = players[1]
		Analytics.playerJoined(p)
		Analytics.chargePlanted(p)
		Analytics.roundScored("Classic", RESULT, { [p] = true })
		Analytics.roundScored("Tall", RESULT, {})
		Analytics.roundScored("Wide", RESULT, {})
		expect.deepEqual(stepsFor(p), { 1, 2, 3 })
	end)

	-- A player who never joined analytics (no state) gets no event rather than an error.
	t.test("players without state are skipped", function()
		local _, _, events = setup(1)
		Analytics.roundScored("Classic", RESULT, {})
		expect.equal(#events, 0)
	end)

	-- Analytics must never break the round: a failing service does not raise.
	t.test("a failing service does not throw", function()
		local players = setup(1)
		Analytics.playerJoined(players[1])
		Analytics.service.LogCustomEvent = function()
			error("boom")
		end
		Analytics.service.LogOnboardingFunnelStepEvent = function()
			error("boom")
		end
		Analytics.chargePlanted(players[1])
		Analytics.roundScored("Classic", RESULT, { [players[1]] = true })
	end)

	-- The contract event carries the streak as its value and the site as a field.
	t.test("contractCompleted logs the streak and the site", function()
		local players, _, events = setup(1)
		Analytics.contractCompleted(players[1], 3, "Wide")
		expect.equal(#events, 1)
		expect.equal(events[1].name, "ContractCompleted")
		expect.equal(events[1].value, 3)
		expect.equal(events[1].fields[FIELD1], "Wide")
	end)

	-- The invite remote comes from the client, so repeats inside the cooldown are dropped.
	t.test("inviteTapped is rate limited per player", function()
		local players, _, events = setup(2)
		local now = 100
		Analytics.clock = function()
			return now
		end
		Analytics.inviteTapped(players[1])
		Analytics.inviteTapped(players[1]) -- same instant
		now += 4.9
		Analytics.inviteTapped(players[1]) -- still inside the cooldown
		expect.equal(#events, 1)
		now += 0.2 -- 5.1 s after the first
		Analytics.inviteTapped(players[1])
		expect.equal(#events, 2)
		Analytics.inviteTapped(players[2]) -- another player is independent
		expect.equal(#events, 3)
		expect.equal(events[1].name, "InviteTapped")
		Analytics.clock = nil
	end)

	-- Analytics must never break the game: a failing service does not raise from the new events.
	t.test("the new events survive a failing service", function()
		local players = setup(1)
		Analytics.service.LogCustomEvent = function()
			error("boom")
		end
		Analytics.contractCompleted(players[1], 1, "Tall")
		Analytics.clock = function()
			return 1000
		end
		Analytics.inviteTapped(players[1])
		Analytics.clock = nil
	end)

	-- Collapse-length buckets (issue #36): how long the physics took, so a collapse that ran to the
	-- cap shows up in the data. Boundaries are the budget (about 5 s) and the 10 s cap.
	t.test("collapseBucket sorts a collapse by length, and the cap wins", function()
		expect.equal(Analytics.collapseBucket(2, false), "Under5")
		expect.equal(Analytics.collapseBucket(4.99, false), "Under5")
		expect.equal(Analytics.collapseBucket(5, false), "5to8")
		expect.equal(Analytics.collapseBucket(7.99, false), "5to8")
		expect.equal(Analytics.collapseBucket(8, false), "8to10")
		expect.equal(Analytics.collapseBucket(9.9, false), "8to10")
		expect.equal(Analytics.collapseBucket(3, true), "Cap") -- hitting the cap is what matters, not the number
		expect.equal(Analytics.collapseBucket(10.1, true), "Cap")
	end)

	-- Roblox allows only three custom fields and RoundScored uses them all, so the duration is its own
	-- event: CollapseTimed, once per ROUND (not per player), value = seconds, field 1 = site, field 2 = bucket.
	t.test("collapseTimed logs one event per round with seconds, site and bucket", function()
		local players, _, events = setup(3)
		for _, p in players do
			Analytics.playerJoined(p)
		end
		Analytics.collapseTimed("Skyline", 6.24, false)
		expect.equal(#events, 1) -- three players in the server, one event
		expect.equal(events[1].name, "CollapseTimed")
		expect.near(events[1].value, 6.2, 1e-9) -- rounded to a tenth
		expect.equal(events[1].fields[Enum.AnalyticsCustomFieldKeys.CustomField01.Name], "Skyline")
		expect.equal(events[1].fields[Enum.AnalyticsCustomFieldKeys.CustomField02.Name], "5to8")
	end)

	-- A capped collapse is labelled Cap whatever its number says.
	t.test("collapseTimed labels a capped collapse", function()
		local players, _, events = setup(1)
		Analytics.playerJoined(players[1])
		Analytics.collapseTimed("Tall", 10.2, true)
		expect.equal(events[1].fields[Enum.AnalyticsCustomFieldKeys.CustomField02.Name], "Cap")
	end)

	-- No player to attach it to (everyone left): nothing is logged and nothing errors.
	t.test("collapseTimed with nobody in the server logs nothing", function()
		local _, _, events = setup(0)
		Analytics.collapseTimed("Tall", 4, false)
		expect.equal(#events, 0)
	end)

	-- Issue #38: the context every other number needs. Round index is the server's round count,
	-- bucketed so a chart has few bars: 1, 2, 3, 4to6, 7plus.
	t.test("roundBucket groups the round number", function()
		expect.equal(Analytics.roundBucket(1), "1")
		expect.equal(Analytics.roundBucket(2), "2")
		expect.equal(Analytics.roundBucket(3), "3")
		expect.equal(Analytics.roundBucket(4), "4to6")
		expect.equal(Analytics.roundBucket(6), "4to6")
		expect.equal(Analytics.roundBucket(7), "7plus")
		expect.equal(Analytics.roundBucket(40), "7plus")
	end)

	-- RoundShape: once per round, not per player. value = players in the server; field 1 = site,
	-- field 2 = round bucket, field 3 = how planning ended (Everyone planted, Timer ran out, a player Pressed).
	t.test("roundShape logs one event per round with players, site, round and end reason", function()
		local players, _, events = setup(4)
		for _, p in players do
			Analytics.playerJoined(p)
		end
		Analytics.roundShape("Tall", 5, "Pressed")
		expect.equal(#events, 1)
		expect.equal(events[1].name, "RoundShape")
		expect.equal(events[1].value, 4)
		expect.equal(events[1].fields[FIELD1], "Tall")
		expect.equal(events[1].fields[FIELD2], "4to6")
		expect.equal(events[1].fields[FIELD3], "Pressed")
	end)

	t.test("roundShape with nobody in the server logs nothing", function()
		local _, _, events = setup(0)
		Analytics.roundShape("Tall", 1, "Timer")
		expect.equal(#events, 0)
	end)

	-- FirstPlant: per player, the first time they plant in a round. value = seconds from the start of
	-- planning (time to first plant); field 1 = site; field 2 = round bucket.
	t.test("firstPlant logs seconds, site and round bucket for that player", function()
		local players, _, events = setup(2)
		for _, p in players do
			Analytics.playerJoined(p)
		end
		Analytics.firstPlant(players[2], 7.46, "Wide", 2)
		expect.equal(#events, 1)
		expect.equal(events[1].player, players[2])
		expect.equal(events[1].name, "FirstPlant")
		expect.near(events[1].value, 7.5, 1e-9)
		expect.equal(events[1].fields[FIELD1], "Wide")
		expect.equal(events[1].fields[FIELD2], "2")
	end)

	t.test("firstPlant by an unknown player logs nothing", function()
		local players, _, events = setup(1)
		Analytics.firstPlant(players[1], 3, "Wide", 1)
		expect.equal(#events, 0)
	end)

	t.test("firstPlant with a negative or non-finite time logs nothing", function()
		local players, _, events = setup(1)
		Analytics.playerJoined(players[1])
		Analytics.firstPlant(players[1], -1, "Wide", 1)
		Analytics.firstPlant(players[1], 0 / 0, "Wide", 1)
		Analytics.firstPlant(players[1], math.huge, "Wide", 1)
		expect.equal(#events, 0)
	end)
end
