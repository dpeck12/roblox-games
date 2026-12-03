-- Tests for the PlantCharge path (issue #37): Demolition.toggleCharge must reject any position a
-- client could send that is not a real point on the block, and RateLimit must stop a client from
-- flooding the remote. The client sends the block and a Vector3; the server trusts neither.
return function(t)
	local ServerStorage = game:GetService("ServerStorage")
	local Demolition = require(game:GetService("ServerScriptService").Server.Demolition)
	local RateLimit = require(game:GetService("ServerScriptService").Server.RateLimit)
	local expect = t.expect

	-- A one-block site: just what toggleCharge reads.
	local function withSite(fn)
		local folder = Instance.new("Folder")
		folder.Parent = ServerStorage
		local block = Instance.new("Part")
		block.Anchored = true
		block.Size = Vector3.new(4, 4, 4)
		block.Position = Vector3.new(0, 10, 0)
		block.Parent = folder
		local site = { folder = folder, welds = { [block] = {} }, charges = {} }
		local ok, err = pcall(fn, site, block)
		folder:Destroy()
		if not ok then
			error(err, 0)
		end
	end

	t.test("a position on the block plants a charge", function()
		withSite(function(site, block)
			expect.truthy(Demolition.toggleCharge(site, block, block.Position + Vector3.new(2, 0, 0)))
			expect.equal(#site.charges, 1)
		end)
	end)

	t.test("a site's own charge count caps planting (daily modifier)", function()
		withSite(function(site, block)
			site.chargesMax = 0
			expect.falsy(Demolition.toggleCharge(site, block, block.Position + Vector3.new(2, 0, 0)))
			expect.equal(#site.charges, 0)
		end)
	end)

	t.test("a position far from the block is rejected", function()
		withSite(function(site, block)
			expect.falsy(Demolition.toggleCharge(site, block, block.Position + Vector3.new(500, 0, 0)))
			expect.equal(#site.charges, 0)
		end)
	end)

	-- NaN compares false with everything, so a "distance greater than the limit" check lets it through.
	t.test("a NaN position is rejected", function()
		withSite(function(site, block)
			local nan = 0 / 0
			expect.falsy(Demolition.toggleCharge(site, block, Vector3.new(nan, nan, nan)))
			expect.falsy(Demolition.toggleCharge(site, block, Vector3.new(block.Position.X, nan, block.Position.Z)))
			expect.equal(#site.charges, 0)
		end)
	end)

	t.test("an infinite position is rejected", function()
		withSite(function(site, block)
			expect.falsy(Demolition.toggleCharge(site, block, Vector3.new(math.huge, 0, 0)))
			expect.falsy(Demolition.toggleCharge(site, block, Vector3.new(-math.huge, 0, 0)))
			expect.equal(#site.charges, 0)
		end)
	end)

	t.test("a non-vector position or a non-block target is rejected", function()
		withSite(function(site, block)
			expect.falsy(Demolition.toggleCharge(site, block, "x"))
			expect.falsy(Demolition.toggleCharge(site, nil, block.Position))
			expect.falsy(Demolition.toggleCharge(site, workspace, block.Position))
			expect.equal(#site.charges, 0)
		end)
	end)

	t.test("rate limit: the first call is allowed, a call inside the interval is not", function()
		local now = 100
		local limit = RateLimit.new(function()
			return now
		end)
		local player = {}
		expect.truthy(limit.allow(player, "plant", 0.1))
		now += 0.05
		expect.falsy(limit.allow(player, "plant", 0.1))
		now += 0.06
		expect.truthy(limit.allow(player, "plant", 0.1))
	end)

	t.test("rate limit: players and keys are independent", function()
		local limit = RateLimit.new(function()
			return 5
		end)
		local a, b = {}, {}
		expect.truthy(limit.allow(a, "plant", 1))
		expect.truthy(limit.allow(b, "plant", 1))
		expect.truthy(limit.allow(a, "other", 1))
		expect.falsy(limit.allow(a, "plant", 1))
	end)

	t.test("rate limit: forget drops a player's history", function()
		local limit = RateLimit.new(function()
			return 5
		end)
		local a = {}
		expect.truthy(limit.allow(a, "plant", 1))
		limit.forget(a)
		expect.truthy(limit.allow(a, "plant", 1))
	end)
end
