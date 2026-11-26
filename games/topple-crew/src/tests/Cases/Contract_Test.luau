-- Tests for ServerScriptService.Server.Contract: who gets credit for the daily contract, and what
-- the HUD attributes say. Uses fake players, a fake store and a fake analytics.
-- Contract (docs/daily-contract.md): a player who PLANTED in a round on today's site and got at
-- least Config.CONTRACT_STARS completes today's contract; watchers do not; once per day.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Config = require(ReplicatedStorage.Shared.Config)
	local Contract = require(game:GetService("ServerScriptService").Server.Contract)
	local Progress = require(game:GetService("ServerScriptService").Server.Progress)
	local expect = t.expect

	local DAY = 20000
	local NOW = DAY * 86400 + 3600 -- one hour into DAY
	local STREAK = Config.PLAYER_ATTR.DailyStreak
	local DONE = Config.PLAYER_ATTR.DailyDone

	-- Builds a contract with `count` fake players who all have fresh saved data.
	local function setup(count)
		local players, data, completions = {}, {}, {}
		for i = 1, count do
			local attributes = {}
			players[i] = {
				Name = `Fake{i}`,
				SetAttribute = function(_, name, value)
					attributes[name] = value
				end,
				GetAttribute = function(_, name)
					return attributes[name]
				end,
			}
			data[players[i]] = Progress.defaults()
		end
		local contract = Contract.new({
			players = {
				GetPlayers = function()
					return players
				end,
			},
			analytics = {
				contractCompleted = function(player, streak, siteName)
					table.insert(completions, { player = player, streak = streak, siteName = siteName })
				end,
			},
			store = {
				get = function(player)
					return data[player]
				end,
			},
		})
		return contract, players, data, completions
	end

	local function stars(n)
		return { stars = n, cafeSafe = true }
	end

	-- Before anyone has played, the HUD sees a streak of 0 and nothing done.
	t.test("beginRound publishes an empty state", function()
		local contract, players = setup(1)
		contract.beginRound(NOW, "Tall")
		expect.equal(players[1]:GetAttribute(STREAK), 0)
		expect.equal(players[1]:GetAttribute(DONE), false)
	end)

	-- The normal path: plant on today's site, get enough stars.
	t.test("a planter with enough stars on today's site completes the contract", function()
		local contract, players, _, completions = setup(1)
		contract.beginRound(NOW, "Tall")
		local completed = contract.roundScored("Tall", stars(Config.CONTRACT_STARS), { [players[1]] = true })
		expect.equal(#completed, 1)
		expect.equal(players[1]:GetAttribute(DONE), true)
		expect.equal(players[1]:GetAttribute(STREAK), 1)
		expect.equal(#completions, 1)
		expect.equal(completions[1].streak, 1)
		expect.equal(completions[1].siteName, "Tall")
	end)

	-- Exactly the required stars counts, one fewer does not.
	t.test("one star short does not complete it", function()
		local contract, players, _, completions = setup(1)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Tall", stars(Config.CONTRACT_STARS - 1), { [players[1]] = true })
		expect.equal(players[1]:GetAttribute(DONE), false)
		expect.equal(#completions, 0)
	end)

	-- Watching someone else's drop is not enough; the contract is for people who took part.
	t.test("a watcher does not get credit", function()
		local contract, players, _, completions = setup(2)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Tall", stars(3), { [players[1]] = true })
		expect.equal(players[1]:GetAttribute(DONE), true)
		expect.equal(players[2]:GetAttribute(DONE), false)
		expect.equal(#completions, 1)
	end)

	-- Only today's site counts, however many stars.
	t.test("a different site does not complete it but is recorded", function()
		local contract, players, data, completions = setup(1)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Classic", stars(3), { [players[1]] = true })
		expect.equal(#completions, 0)
		expect.equal(players[1]:GetAttribute(DONE), false)
		expect.equal(data[players[1]].bestStars.Classic, 3)
		expect.equal(data[players[1]].rounds, 1)
	end)

	-- A second qualifying round the same day does not fire the event again.
	t.test("completing twice in a day fires one event", function()
		local contract, players, _, completions = setup(1)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Tall", stars(3), { [players[1]] = true })
		contract.beginRound(NOW + 600, "Tall")
		contract.roundScored("Tall", stars(3), { [players[1]] = true })
		expect.equal(#completions, 1)
		expect.equal(players[1]:GetAttribute(STREAK), 1)
	end)

	-- Next day, after completing yesterday, the streak extends.
	t.test("the next day extends the streak", function()
		local contract, players, _, completions = setup(1)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Tall", stars(3), { [players[1]] = true })
		contract.beginRound(NOW + 86400, "Wide")
		expect.equal(players[1]:GetAttribute(DONE), false) -- new day, not done yet
		expect.equal(players[1]:GetAttribute(STREAK), 1) -- but the streak is alive
		contract.roundScored("Wide", stars(2), { [players[1]] = true })
		expect.equal(players[1]:GetAttribute(STREAK), 2)
		expect.equal(completions[2].streak, 2)
	end)

	-- Skipping a day shows a streak of 0 straight away.
	t.test("a missed day shows no streak", function()
		local contract, players = setup(1)
		contract.beginRound(NOW, "Tall")
		contract.roundScored("Tall", stars(3), { [players[1]] = true })
		contract.beginRound(NOW + 2 * 86400, "Far")
		expect.equal(players[1]:GetAttribute(STREAK), 0)
	end)

	-- A player whose saved data has not loaded yet is skipped, not an error.
	t.test("players without data are skipped", function()
		local contract, players, data = setup(1)
		data[players[1]] = nil
		contract.beginRound(NOW, "Tall")
		local completed = contract.roundScored("Tall", stars(3), { [players[1]] = true })
		expect.equal(#completed, 0)
	end)

	-- Data that loads after the round began still reaches the HUD.
	t.test("a late-loading player gets their streak published", function()
		local contract, players = setup(1)
		contract.beginRound(NOW, "Tall")
		local saved = Progress.defaults()
		Progress.completeContract(saved, DAY - 1)
		Progress.completeContract(saved, DAY)
		contract.playerLoaded(players[1], saved)
		expect.equal(players[1]:GetAttribute(DONE), true)
		expect.equal(players[1]:GetAttribute(STREAK), 2)
	end)
end
