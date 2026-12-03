-- Tests for ServerScriptService.Server.Demolition.score: the star rules.
-- Contract (docs/games/topple-crew.md): 1 star if enough of the standing tower lands in the
-- target zone; +1 if the cafe is untouched; +1 if a charge is left over. No star without the first.
return function(t)
	local ServerStorage = game:GetService("ServerStorage")
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	local Demolition = require(game:GetService("ServerScriptService").Server.Demolition)
	local expect = t.expect

	local ZONE_CENTRE = Vector3.new(0, 0, 30)
	local ZONE_RADIUS = 10

	-- Builds a fake site. `inZone` and `outZone` count tower blocks; `charges` is how many are planted.
	local function makeSite(inZone, outZone, charges)
		local folder = Instance.new("Folder")
		folder.Parent = ServerStorage
		local function block(position)
			local part = Instance.new("Part")
			part.Anchored = true
			part.Position = position
			part.Parent = folder
			return part
		end
		local site = {
			folder = folder,
			towerBlocks = {},
			cafeStart = {},
			charges = {},
			target = { centre = ZONE_CENTRE, radius = ZONE_RADIUS },
		}
		for i = 1, inZone do
			table.insert(site.towerBlocks, block(ZONE_CENTRE + Vector3.new(i * 0.1, 0, 0)))
		end
		for i = 1, outZone do
			table.insert(site.towerBlocks, block(ZONE_CENTRE + Vector3.new(ZONE_RADIUS + 5 + i, 0, 0)))
		end
		local cafe = block(Vector3.new(-20, 0, 0))
		site.cafeStart[cafe] = cafe.Position
		site.cafe = cafe
		for i = 1, charges do
			table.insert(site.charges, i)
		end
		return site
	end

	local function withSite(inZone, outZone, charges, fn)
		local site = makeSite(inZone, outZone, charges)
		local ok, err = pcall(fn, site)
		site.folder:Destroy()
		if not ok then
			error(err, 0)
		end
	end

	-- Everything lands in the zone, cafe untouched, a charge spare: full marks.
	t.test("three stars for a clean drop with a spare charge", function()
		withSite(10, 0, 1, function(site)
			local r = Demolition.score(site)
			expect.equal(r.stars, 3)
			expect.near(r.onTarget, 1)
			expect.truthy(r.cafeSafe)
			expect.equal(r.spare, Config.CHARGES_PER_SITE - 1)
		end)
	end)

	-- Using every charge forfeits the spare-charge star.
	t.test("two stars when no charge is spare", function()
		withSite(10, 0, Config.CHARGES_PER_SITE, function(site)
			local r = Demolition.score(site)
			expect.equal(r.spare, 0)
			expect.equal(r.stars, 2)
		end)
	end)

	-- Moving a cafe block more than 1 stud costs the cafe star.
	t.test("moving a cafe block loses the cafe star", function()
		withSite(10, 0, 1, function(site)
			site.cafe.Position += Vector3.new(1.5, 0, 0)
			local r = Demolition.score(site)
			expect.falsy(r.cafeSafe)
			expect.equal(r.stars, 2)
		end)
	end)

	-- A cafe block moved exactly 1 stud is not "further than" 1 stud, so the cafe is safe.
	t.test("a cafe block nudged exactly one stud is still safe", function()
		withSite(10, 0, 1, function(site)
			site.cafe.Position += Vector3.new(1, 0, 0)
			expect.truthy(Demolition.score(site).cafeSafe)
		end)
	end)

	-- A destroyed cafe block is damage.
	t.test("destroying a cafe block loses the cafe star", function()
		withSite(10, 0, 1, function(site)
			site.cafe.Parent = nil
			expect.falsy(Demolition.score(site).cafeSafe)
		end)
	end)

	-- No star at all if too little of the tower is in the zone, whatever else is true.
	t.test("zero stars below the target share", function()
		-- 10 blocks, one fewer in the zone than the share needs.
		local needed = math.ceil(Config.TARGET_SHARE_FOR_STAR * 10 - 1e-9)
		withSite(needed - 1, 10 - (needed - 1), 1, function(site)
			local r = Demolition.score(site)
			expect.equal(r.stars, 0)
			expect.truthy(r.cafeSafe) -- the cafe and spare charge do not rescue it
			expect.truthy(r.spare > 0)
		end)
	end)

	-- Exactly the target share earns the first star (the rule is "at least").
	t.test("exactly the target share earns a star", function()
		local needed = math.ceil(Config.TARGET_SHARE_FOR_STAR * 10 - 1e-9)
		withSite(needed, 10 - needed, 1, function(site)
			expect.truthy(Demolition.score(site).stars >= 1)
		end)
	end)

	-- Pulverised (destroyed) tower blocks leave the count rather than counting as misses.
	t.test("destroyed tower blocks are not counted as misses", function()
		withSite(4, 6, 1, function(site)
			for i = 5, 10 do
				site.towerBlocks[i].Parent = nil
			end
			expect.near(Demolition.score(site).onTarget, 1)
		end)
	end)

	-- With the whole tower gone there is nothing in the zone: 0 share, 0 stars, no divide by zero.
	t.test("an empty tower scores zero without error", function()
		withSite(3, 0, 1, function(site)
			for _, b in site.towerBlocks do
				b.Parent = nil
			end
			local r = Demolition.score(site)
			expect.equal(r.onTarget, 0)
			expect.equal(r.stars, 0)
		end)
	end)

	-- The zone is a circle on the ground, so height does not matter.
	t.test("height is ignored when testing the zone", function()
		withSite(5, 0, 1, function(site)
			for _, b in site.towerBlocks do
				b.Position += Vector3.new(0, 40, 0)
			end
			expect.near(Demolition.score(site).onTarget, 1)
		end)
	end)

	-- A daily modifier gives the site its own charge count (site.chargesMax); the spare star follows it.
	t.test("the spare-charge star follows the site's own charge count", function()
		withSite(10, 0, 2, function(site)
			site.chargesMax = 2
			local r = Demolition.score(site)
			expect.equal(r.spare, 0)
			expect.equal(r.stars, 2)
		end)
		withSite(10, 0, 2, function(site)
			site.chargesMax = 4
			local r = Demolition.score(site)
			expect.equal(r.spare, 2)
			expect.equal(r.stars, 3)
		end)
	end)

	-- A block exactly on the zone's edge is inside it.
	t.test("a block on the radius counts as in the zone", function()
		withSite(1, 0, 1, function(site)
			site.towerBlocks[1].Position = ZONE_CENTRE + Vector3.new(ZONE_RADIUS, 0, 0)
			expect.near(Demolition.score(site).onTarget, 1)
		end)
	end)
end
