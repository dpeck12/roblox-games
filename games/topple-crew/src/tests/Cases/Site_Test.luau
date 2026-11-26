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

	-- The roadmap's week 3 rotation has six sites.
	t.test("there are six sites", function()
		expect.equal(Site.count(), 6)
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
