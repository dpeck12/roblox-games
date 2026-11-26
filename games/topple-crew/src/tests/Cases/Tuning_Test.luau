-- Tests for the server's Tuning module: ConfigService values override the Config.luau
-- defaults only when valid, and only after refresh() (between rounds). ConfigService is
-- replaced by a fake through Tuning.service.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")
	local Config = require(ReplicatedStorage.Shared.Config)
	local Tuning = require(ServerScriptService.Server.Tuning)
	local expect = t.expect

	-- A fake service whose snapshot only changes when Refresh() is called, like the real one.
	local function fakeService(values, pending)
		local snapshot = { values = values, pending = pending or values, refreshes = 0 }
		function snapshot:GetValue(key)
			return self.values[key]
		end
		function snapshot:Refresh()
			self.refreshes += 1
			self.values = self.pending
		end
		local service = { snapshot = snapshot, loads = 0 }
		function service:GetConfigAsync()
			self.loads += 1
			return snapshot
		end
		return service
	end

	local function fresh(service)
		Tuning.reset()
		Tuning.service = service
	end

	local function finish()
		Tuning.service = nil
		Tuning.reset()
	end

	t.test("defaults are the Config values before anything loads", function()
		fresh(nil)
		for name in Tuning.spec do
			expect.equal(Tuning.get(name), Config[name])
		end
		finish()
	end)

	t.test("every tunable name exists in Config and its default is inside its own range", function()
		for name, spec in Tuning.spec do
			expect.truthy(Config[name] ~= nil)
			expect.truthy(Config[name] >= spec.min and Config[name] <= spec.max)
			if spec.integer then
				expect.equal(Config[name] % 1, 0)
			end
		end
	end)

	t.test("config keys are unique", function()
		local seen = {}
		for _, spec in Tuning.spec do
			expect.falsy(seen[spec.key])
			seen[spec.key] = true
		end
	end)

	t.test("published values override the defaults after refresh", function()
		local service = fakeService({ planSeconds = 45, targetShareForStar = 0.3, chargesPerSite = 4 })
		fresh(service)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), 45)
		expect.near(Tuning.get("TARGET_SHARE_FOR_STAR"), 0.3)
		expect.equal(Tuning.get("CHARGES_PER_SITE"), 4)
		expect.equal(Tuning.get("COUNTDOWN_SECONDS"), Config.COUNTDOWN_SECONDS) -- not set: default
		finish()
	end)

	t.test("values change only when refresh runs, not when they are published", function()
		local service = fakeService({ planSeconds = 40 }, { planSeconds = 60 })
		fresh(service)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), 40)
		expect.equal(Tuning.get("PLAN_SECONDS"), 40) -- still the same mid-round
		Tuning.refresh() -- next round
		expect.equal(Tuning.get("PLAN_SECONDS"), 60)
		expect.equal(service.loads, 1) -- the snapshot is loaded once, then refreshed
		expect.equal(service.snapshot.refreshes, 1)
		finish()
	end)

	t.test("a value that is removed goes back to the default", function()
		local service = fakeService({ planSeconds = 40 }, {})
		fresh(service)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), 40)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), Config.PLAN_SECONDS)
		finish()
	end)

	t.test("invalid values fall back to the default", function()
		local service = fakeService({
			planSeconds = "fast", -- wrong type
			chargesPerSite = 2.5, -- must be whole
			countdownSeconds = 0, -- below the minimum
			allPlantedGraceSeconds = 999, -- above the maximum
			targetShareForStar = 0 / 0, -- NaN
			resultSeconds = math.huge, -- infinite
			contractStars = true, -- wrong type
		})
		fresh(service)
		Tuning.refresh()
		for name in Tuning.spec do
			expect.equal(Tuning.get(name), Config[name])
		end
		finish()
	end)

	t.test("range edges are allowed", function()
		local service =
			fakeService({ planSeconds = 10, resultSeconds = 20, contractStars = 3, targetShareForStar = 0.05 })
		fresh(service)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), 10)
		expect.equal(Tuning.get("RESULT_SECONDS"), 20)
		expect.equal(Tuning.get("CONTRACT_STARS"), 3)
		expect.near(Tuning.get("TARGET_SHARE_FOR_STAR"), 0.05)
		finish()
	end)

	t.test("one bad value does not stop the others", function()
		local service = fakeService({ planSeconds = "fast", resultSeconds = 8 })
		fresh(service)
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), Config.PLAN_SECONDS)
		expect.equal(Tuning.get("RESULT_SECONDS"), 8)
		finish()
	end)

	t.test("an unavailable service keeps the defaults and does not throw", function()
		local service = {}
		function service:GetConfigAsync()
			error("ConfigService is down")
		end
		fresh(service)
		Tuning.refresh()
		for name in Tuning.spec do
			expect.equal(Tuning.get(name), Config[name])
		end
		finish()
	end)

	t.test("a failing refresh keeps the last good values", function()
		local service = fakeService({ planSeconds = 40 })
		fresh(service)
		Tuning.refresh()
		function service.snapshot:Refresh()
			error("network")
		end
		Tuning.refresh()
		expect.equal(Tuning.get("PLAN_SECONDS"), 40)
		finish()
	end)

	t.test("asking for a name that is not tunable is an error", function()
		expect.throws(function()
			Tuning.get("NOT_A_SETTING")
		end)
	end)
end
