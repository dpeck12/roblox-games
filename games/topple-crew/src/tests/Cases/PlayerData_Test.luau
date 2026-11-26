-- Tests for ServerStorage.Packages.PlayerData (ProfileStore-backed saving).
-- ProfileStore, Players and the old DataStore are replaced by fakes through `deps`, so
-- these check PlayerData's own rules: when it loads, migrates, kicks and releases.
return function(t)
	local PlayerData = require(game:GetService("ServerStorage").Packages.PlayerData)
	local expect = t.expect

	local DEFAULTS = { stage = 0, coins = 0 }

	local function newSignal()
		local listeners = {}
		return {
			Connect = function(_, fn)
				table.insert(listeners, fn)
				return { Disconnect = function() end }
			end,
			Fire = function(_, ...)
				for _, fn in listeners do
					fn(...)
				end
			end,
		}
	end

	local function newProfile(data)
		local profile = {
			Data = data or {},
			RobloxMetaData = {},
			userIds = {},
			reconciled = 0,
			ended = 0,
			OnSessionEnd = newSignal(),
		}
		function profile:AddUserId(id)
			table.insert(self.userIds, id)
		end
		function profile:Reconcile()
			self.reconciled += 1
			for k, v in DEFAULTS do
				if self.Data[k] == nil then
					self.Data[k] = v
				end
			end
		end
		function profile:EndSession()
			self.ended += 1
			self.OnSessionEnd:Fire()
		end
		return profile
	end

	-- A profile store that hands out one prepared profile (or nil) and records requests.
	local function newStore(profile)
		local store = { requests = {}, profile = profile }
		function store:StartSessionAsync(key, params)
			table.insert(self.requests, { key = key, params = params })
			return self.profile
		end
		return store
	end

	local function newPlayer(userId)
		local player = { UserId = userId, Name = `Player{userId}`, present = true, kicked = nil }
		function player:Kick(message)
			self.kicked = message
		end
		return player
	end

	-- legacy: table of [userId] = saved value, or "error" to make every read fail.
	local function newLegacy(saves)
		local legacy = { reads = 0 }
		function legacy:GetAsync(key)
			self.reads += 1
			if saves == "error" then
				error("DataStore request failed")
			end
			return saves[key]
		end
		return legacy
	end

	local function build(overrides)
		local deps = {
			players = {
				PlayerAdded = newSignal(),
				PlayerRemoving = newSignal(),
				GetPlayers = function()
					return {}
				end,
			},
			isPresent = function(player)
				return player.present
			end,
			isStudio = false,
			retrySeconds = 0,
			legacyStore = false,
		}
		for k, v in overrides do
			deps[k] = v
		end
		return PlayerData.new("TestGame", DEFAULTS, deps), deps
	end

	t.test("data is nil until loaded, then callbacks get the profile data", function()
		local profile = newProfile({ stage = 3 })
		local api = build({ profileStore = newStore(profile) })
		local player = newPlayer(1)
		local got = {}
		api.onLoaded(function(p, data)
			got = { p, data }
		end)
		expect.equal(api.get(player), nil)
		api._load(player)
		expect.equal(api.get(player), profile.Data)
		expect.equal(got[1], player)
		expect.equal(got[2], profile.Data)
	end)

	t.test("the profile is keyed by UserId, reconciled and linked to the user", function()
		local profile = newProfile({})
		local store = newStore(profile)
		local api = build({ profileStore = store })
		api._load(newPlayer(42))
		expect.equal(store.requests[1].key, "42")
		expect.equal(profile.reconciled, 1)
		expect.deepEqual(profile.userIds, { 42 })
		expect.equal(profile.Data.coins, 0) -- default filled in
	end)

	t.test("an old save is copied in once and the old store is only read", function()
		local profile = newProfile({})
		local legacy = newLegacy({ player_7 = { stage = 5 } })
		local api = build({ profileStore = newStore(profile), legacyStore = legacy })
		api._load(newPlayer(7))
		expect.equal(profile.Data.stage, 5)
		expect.truthy(profile.RobloxMetaData.legacyMigrated)
		expect.equal(legacy.reads, 1)
	end)

	t.test("an already migrated profile does not read the old store again", function()
		local profile = newProfile({ stage = 9 })
		profile.RobloxMetaData.legacyMigrated = true
		local legacy = newLegacy({ player_7 = { stage = 1 } })
		local api = build({ profileStore = newStore(profile), legacyStore = legacy })
		api._load(newPlayer(7))
		expect.equal(legacy.reads, 0)
		expect.equal(profile.Data.stage, 9) -- newer progress is never overwritten by the old save
	end)

	t.test("a player with no old save is marked migrated with defaults", function()
		local profile = newProfile({})
		local api = build({ profileStore = newStore(profile), legacyStore = newLegacy({}) })
		api._load(newPlayer(8))
		expect.truthy(profile.RobloxMetaData.legacyMigrated)
		expect.equal(profile.Data.stage, 0)
	end)

	t.test("an unreadable old save kicks the player and does not mark migrated", function()
		local profile = newProfile({})
		local legacy = newLegacy("error")
		local api = build({ profileStore = newStore(profile), legacyStore = legacy })
		local player = newPlayer(9)
		local loaded = false
		api.onLoaded(function()
			loaded = true
		end)
		api._load(player)
		expect.truthy(player.kicked)
		expect.equal(api.get(player), nil)
		expect.equal(loaded, false)
		expect.equal(profile.ended, 1)
		expect.falsy(profile.RobloxMetaData.legacyMigrated)
		expect.equal(legacy.reads, 3) -- retried
	end)

	t.test("in Studio an unreadable old save does not stop the player", function()
		local profile = newProfile({})
		local api = build({ profileStore = newStore(profile), legacyStore = newLegacy("error"), isStudio = true })
		local player = newPlayer(10)
		api._load(player)
		expect.equal(player.kicked, nil)
		expect.equal(api.get(player), profile.Data)
		expect.falsy(profile.RobloxMetaData.legacyMigrated)
	end)

	t.test("when no session can be started the player is kicked", function()
		local api = build({ profileStore = newStore(nil) })
		local player = newPlayer(11)
		api._load(player)
		expect.truthy(player.kicked)
		expect.equal(api.get(player), nil)
	end)

	-- The real ProfileStore throws (not nil) if a session for the key is already active on this
	-- server (seen in Studio, issue #29). That must not escape: the player is kicked like any
	-- other load failure, and a later attempt is not blocked by a stuck "loading" flag.
	t.test("a store that throws when starting a session kicks the player and can be retried", function()
		local profile = newProfile({})
		local failing = true
		local store = { requests = 0 }
		function store:StartSessionAsync()
			self.requests += 1
			if failing then
				error("Profile is already loaded in this session")
			end
			return profile
		end
		local api = build({ profileStore = store })
		local player = newPlayer(12)
		api._load(player)
		expect.truthy(player.kicked)
		expect.equal(api.get(player), nil)
		failing = false
		player.kicked = nil
		api._load(player) -- not blocked by the earlier failure
		expect.equal(store.requests, 2)
		expect.equal(player.kicked, nil)
		expect.truthy(api.get(player))
	end)

	t.test("a player who leaves while loading gets their session released", function()
		local profile = newProfile({})
		local store = newStore(profile)
		local player = newPlayer(12)
		function store:StartSessionAsync()
			player.present = false -- left during the wait
			return profile
		end
		local api = build({ profileStore = store })
		local called = false
		api.onLoaded(function()
			called = true
		end)
		api._load(player)
		expect.equal(profile.ended, 1)
		expect.equal(called, false)
		expect.equal(api.get(player), nil)
		expect.equal(player.kicked, nil)
	end)

	t.test("leaving ends the session once and clears the data", function()
		local profile = newProfile({})
		local api = build({ profileStore = newStore(profile) })
		local player = newPlayer(13)
		api._load(player)
		api._release(player)
		api._release(player)
		expect.equal(profile.ended, 1)
		expect.equal(api.get(player), nil)
		expect.equal(player.kicked, nil) -- ending it ourselves is not a takeover
	end)

	t.test("a session ended by another server kicks the player", function()
		local profile = newProfile({})
		local api = build({ profileStore = newStore(profile) })
		local player = newPlayer(14)
		api._load(player)
		profile.OnSessionEnd:Fire() -- ProfileStore fires this when the lock is lost
		expect.truthy(player.kicked)
		expect.equal(api.get(player), nil)
	end)

	t.test("start loads players already in the server and new joiners, and releases leavers", function()
		local existing = newPlayer(20)
		local joiner = newPlayer(21)
		local profiles = { newProfile({}), newProfile({}) }
		local index = 0
		local store = { requests = {} }
		function store:StartSessionAsync(key)
			index += 1
			table.insert(self.requests, key)
			return profiles[index]
		end
		local players = {
			PlayerAdded = newSignal(),
			PlayerRemoving = newSignal(),
			GetPlayers = function()
				return { existing }
			end,
		}
		local api = build({ profileStore = store, players = players })
		api.start()
		expect.equal(api.get(existing), profiles[1].Data)
		players.PlayerAdded:Fire(joiner)
		expect.equal(api.get(joiner), profiles[2].Data)
		players.PlayerRemoving:Fire(existing)
		expect.equal(profiles[1].ended, 1)
		expect.deepEqual(store.requests, { "20", "21" })
	end)
end
