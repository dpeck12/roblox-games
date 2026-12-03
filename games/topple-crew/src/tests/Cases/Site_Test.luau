-- Tests for ServerScriptService.Server.Site: every site in the rotation is playable and in budget.
return function(t)
	local ServerStorage = game:GetService("ServerStorage")
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	local Site = require(game:GetService("ServerScriptService").Server.Site)
	local expect = t.expect

	local BLOCK_BUDGET = 300 -- docs/games/topple-crew.md, performance budget

	-- Builds a site and moves it out of Workspace straight away (no yield), so the
	-- live round never sees it. The caller destroys it.
	local function build(index)
		local site = Site.build(nil, index)
		site.folder.Parent = ServerStorage
		return site
	end

	-- Six original towers plus four new silhouettes (#48): a slim chimney, a water tower, twin spires, an L-shaped corner.
	t.test("there are ten sites, no two with the same silhouette and size", function()
		expect.equal(Site.count(), 10)
		local seen = {}
		for i = 1, Site.count() do
			local site = build(i)
			local mins, maxs = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, block in site.towerBlocks do
				mins = mins:Min(block.Position)
				maxs = maxs:Max(block.Position)
			end
			local key = `{#site.towerBlocks}:{maxs.X - mins.X}:{maxs.Y - mins.Y}:{maxs.Z - mins.Z}`
			site.folder:Destroy()
			expect.falsy(seen[key], `{site.name} repeats another site's footprint`)
			seen[key] = true
		end
	end)

	-- The camera starts far enough back to fit the tallest tower under the HUD (Config.SITE_HEIGHT, Framing).
	t.test("no tower is taller than Config.SITE_HEIGHT", function()
		for i = 1, Site.count() do
			local site = build(i)
			local top = 0
			for _, block in site.towerBlocks do
				top = math.max(top, block.Position.Y + block.Size.Y / 2)
			end
			site.folder:Destroy()
			expect.truthy(top <= Config.SITE_HEIGHT, `{i}: {top} studs`)
		end
	end)

	-- A daily modifier scales the zone: the scoring radius and both rings follow it, and every site's whole zone
	-- stays inside the camera's span (Config.SITE_SPAN) at the biggest scale.
	t.test("a modifier scales the target zone, scoring radius and rings together", function()
		local Modifier = require(game:GetService("ReplicatedStorage").Shared.Modifier)
		for _, modifier in Modifier.list do
			for i = 1, Site.count() do
				local plain = build(i)
				local site = Site.build(nil, i, modifier)
				site.folder.Parent = ServerStorage
				local ok, err = pcall(function()
					expect.near(site.target.radius, plain.target.radius * modifier.targetScale, 1e-6)
					expect.near(site.folder.TargetZone.Size.Y, site.target.radius * 2, 1e-3)
					expect.truthy(site.folder.TargetFill.Size.Y < site.folder.TargetZone.Size.Y)
					local far = Vector3.new(site.target.centre.X, 0, site.target.centre.Z).Magnitude
						+ site.target.radius
					expect.truthy(far <= Config.SITE_SPAN, `{site.name} with {modifier.key} reaches {far}`)
				end)
				plain.folder:Destroy()
				site.folder:Destroy()
				if not ok then
					error(err, 0)
				end
			end
		end
	end)

	-- Modifiers apply only where the replays showed the contract stays reachable; every real modifier is allowed on
	-- several sites, and an unknown site or key is never allowed.
	t.test("each modifier is allowed on at least three sites, and unknown names are refused", function()
		local Modifier = require(game:GetService("ReplicatedStorage").Shared.Modifier)
		for _, modifier in Modifier.list do
			if modifier.key ~= "none" then
				local sites = 0
				for i = 1, Site.count() do
					if Site.allows(Site.nameAt(i), modifier.key) then
						sites += 1
					end
				end
				expect.truthy(sites >= 3, `{modifier.key} is allowed on {sites} sites`)
			end
		end
		expect.falsy(Site.allows("No Such Site", "light"))
		expect.falsy(Site.allows("Classic", "bogus"))
		expect.falsy(Site.allows("Wide", "light"))
	end)

	-- After the last site the rotation starts again.
	t.test("the rotation wraps", function()
		local first, wrapped = build(1), build(Site.count() + 1)
		local same = first.name == wrapped.name
		first.folder:Destroy()
		wrapped.folder:Destroy()
		expect.truthy(same)
	end)

	-- Players should meet a different site each round, so names are unique.
	t.test("site names are unique", function()
		local seen = {}
		for i = 1, Site.count() do
			local site = build(i)
			local name = site.name
			site.folder:Destroy()
			expect.truthy(name and name ~= "")
			expect.falsy(seen[name])
			seen[name] = true
		end
	end)

	-- #44: Wide was 18 studs wide and 24 tall, collapsed in place and scored 0% under every plan. A tower
	-- has to be at least twice as tall as it is wide to tip towards the target.
	for i = 1, Site.count() do
		t.test(`site {i}'s tower is tall enough to tip`, function()
			local site = build(i)
			local ok, err = pcall(function()
				local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
				for _, block in site.towerBlocks do
					local half = block.Size.X / 2
					minX = math.min(minX, block.Position.X - half)
					maxX = math.max(maxX, block.Position.X + half)
					minY = math.min(minY, block.Position.Y - half)
					maxY = math.max(maxY, block.Position.Y + half)
				end
				expect.truthy((maxY - minY) >= 2 * (maxX - minX), `{site.name}: {maxY - minY} tall, {maxX - minX} wide`)
			end)
			site.folder:Destroy()
			if not ok then
				error(err, 0)
			end
		end)

		-- The target ring: its outer edge is the scoring boundary (a block counts if it is within the
		-- radius), and it must be a visible edge (design-system rule: targetEdge is 3:1 against the ground).
		t.test(`site {i}'s target has a ring at the scoring edge and a fill inside it`, function()
			local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
			local site = build(i)
			local ok, err = pcall(function()
				local ring = site.folder:FindFirstChild("TargetZone")
				local fill = site.folder:FindFirstChild("TargetFill")
				expect.truthy(ring and fill)
				expect.near(ring.Size.Y, site.target.radius * 2, 1e-6) -- the ring's outer edge is the scoring radius
				expect.truthy(fill.Size.Y < ring.Size.Y)
				expect.equal(ring.Color, Theme.colour.targetEdge)
				expect.equal(fill.Color, Theme.colour.target)
				expect.truthy(fill.CFrame.Position.Y > ring.CFrame.Position.Y) -- the fill sits on top of the ring, not under it
			end)
			site.folder:Destroy()
			if not ok then
				error(err, 0)
			end
		end)
	end

	-- "Barren and infinite looking": the world is a pad on a lawn with a scenery ring, not one bare slab. The test
	-- builds the world, checks it, and removes what it added (the live server may already have built its own).
	t.test("the world is a pad on a lawn with scenery around it, all out of the way", function()
		local Workspace = game:GetService("Workspace")
		local before = {}
		for _, child in Workspace:GetChildren() do
			before[child] = true
		end
		Site.buildWorld()
		local added = {}
		for _, child in Workspace:GetChildren() do
			if not before[child] then
				table.insert(added, child)
			end
		end
		local ok, err = pcall(function()
			local world
			local ground
			for _, child in added do
				if child.Name == "World" then
					world = child
				elseif child.Name == "Ground" then
					ground = child
				end
			end
			expect.truthy(world and ground)
			expect.truthy(ground.Size.X < 400, "the pad is a bounded pad, not a 512 slab") -- it was 512 and read as infinite
			local ScenePlan = require(game:GetService("ServerScriptService").Server.ScenePlan)
			local descendants = world:GetChildren()
			-- the lawn, four curb pieces, and every planned part
			expect.equal(#descendants, 1 + 4 + ScenePlan.partCount())
			local collidable = 0
			for _, part in descendants do
				if part.CanCollide then
					collidable += 1
				end
				expect.truthy(part.Anchored)
			end
			expect.equal(collidable, 1) -- only the lawn: scenery never blocks a player or a chunk of debris
		end)
		for _, child in added do
			child:Destroy()
		end
		if not ok then
			error(err, 0)
		end
	end)

	for i = 1, Site.count() do
		-- Each site holds the same promises: in budget, tagged, a target on the ground.
		t.test(`site {i} is within budget and well formed`, function()
			local site = build(i)
			local ok, err = pcall(function()
				expect.truthy(#site.blocks <= BLOCK_BUDGET)
				expect.truthy(#site.towerBlocks > 0)
				expect.truthy(next(site.cafeStart) ~= nil)
				expect.truthy(site.target.radius > 0)
				expect.near(site.target.centre.Y, 0, 0.01)
				for _, block in site.towerBlocks do
					expect.equal(block:GetAttribute(Config.ROLE_ATTRIBUTE), "tower")
				end
				for block, start in site.cafeStart do
					expect.equal(block:GetAttribute(Config.ROLE_ATTRIBUTE), "cafe")
					expect.equal(block.Position, start) -- start position recorded for damage checks
				end
				expect.equal(#site.charges, 0)
			end)
			site.folder:Destroy()
			if not ok then
				error(err, 0)
			end
		end)
	end
end
