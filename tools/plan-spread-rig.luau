--[[
	Plan-spread test (docs/game-quality-framework.md, Stage 3b, quality line 21). A Studio-only bot, not a Lune script.

	How to run (Topple Crew Test place open, Rojo connected, one player):
	  1. start_stop_play (start). In the Server datamodel set `game.ReplicatedStorage:SetAttribute("ForceModifier", "none")`
	     so the daily modifier cannot confound a round.
	  2. Run this file's body in the Client datamodel (execute_luau, datamodel_type Client). It returns at once and works in a
	     task; results are the lines of the attribute `HLog` on ReplicatedStorage (client side), one per round, ending in DONE.
	  3. Read `HLog` every couple of minutes. 50 rounds take about 9 minutes. Stop play afterwards.

	What it does: round k plays the site at Site.nameAt(k + OFFSET) with the plan PLANS[(k - 1) // 10 + 1], so ten
	consecutive rounds cover every site with one plan. Plans: "guide" = Guide.pickBases on the base face towards the target
	(the first-round guide); "mid" and "top" = the same face rule on the middle and top layer; "away" = the base face on the
	far side from the target; "random" = three random blocks. It plants, presses DETONATE, and logs stars, share on target and
	café safety. One run per cell, so samples are small and physics varies run to run.

	Set OFFSET from the Server: Progress.featuredIndex(Progress.dayNumber(os.time()), Site.count()) - 1, and NAMES from
	Site.nameAt(1..Site.count()). Pass line (framework): on at least 7 of 10 sites the best plan beats the median plan by
	0.5 stars, and no plan is best everywhere. Results: docs/games/topple-crew-quality.md.
]]

local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Guide = require(RS.Shared.Guide)
local remotes = RS:WaitForChild("Remotes")
local NAMES =
	{ "Classic", "Chimney", "Tall", "Water Tower", "Wide", "Twin Spires", "Far", "Corner", "Protected", "Skyline" }
local OFFSET = 3
local PLANS = { "guide", "mid", "top", "away", "random" }
local ROUNDS = 50
local log = {}
local function publish(extra)
	RS:SetAttribute("HLog", table.concat(log, "\n") .. (extra or ""))
end

local function waitFor(cond, timeout)
	local t = os.clock()
	while not cond() do
		if os.clock() - t > timeout then
			return false
		end
		task.wait(0.1)
	end
	return true
end

local function layerBlocks(blocks, which)
	local ys, seen = {}, {}
	for _, b in blocks do
		local y = math.floor(b.Position.Y * 2 + 0.5) / 2
		if not seen[y] then
			seen[y] = true
			table.insert(ys, y)
		end
	end
	table.sort(ys)
	local y = if which == "mid" then ys[math.ceil(#ys / 2)] else ys[#ys]
	local out = {}
	for _, b in blocks do
		if math.abs(b.Position.Y - y) < 0.75 then
			table.insert(out, b)
		end
	end
	return out
end

local function choose(plan, blocks, target, k)
	if plan == "guide" then
		return Guide.pickBases(blocks, target, 3)
	elseif plan == "mid" or plan == "top" then
		return Guide.pickBases(layerBlocks(blocks, plan), target, 3)
	elseif plan == "away" then
		return Guide.pickBases(blocks, Vector3.new(-target.X, 0, -target.Z), 3)
	else
		local rng = Random.new(k * 7919)
		local pool, picked = table.clone(blocks), {}
		for _ = 1, 3 do
			table.insert(picked, table.remove(pool, rng:NextInteger(1, #pool)))
		end
		return picked
	end
end

task.spawn(function()
	local ok, err = pcall(function()
		local lastFolder = nil
		for k = 1, ROUNDS do
			local good = waitFor(function()
				local f = Workspace:FindFirstChild("Site")
				return f
					and f ~= lastFolder
					and RS:GetAttribute("Phase") == "Plan"
					and RS:GetAttribute("ChargesPlanted") == 0
					and f:FindFirstChild("Tower")
					and f:FindFirstChild("TargetZone")
			end, 90)
			if not good then
				table.insert(log, `round {k}: no fresh plan phase`)
				publish()
				return
			end
			task.wait(0.5)
			local folder = Workspace.Site
			lastFolder = folder
			local blocks = {}
			for _, b in folder.Tower:GetChildren() do
				if b:IsA("BasePart") then
					table.insert(blocks, b)
				end
			end
			local target = folder.TargetZone.Position
			local plan = PLANS[((k - 1) // 10) % #PLANS + 1]
			local site = NAMES[((k + OFFSET - 1) % 10) + 1]
			local modifier = RS:GetAttribute("Modifier")
			local picks = choose(plan, blocks, target, k)
			for _, b in picks do
				remotes.PlantCharge:FireServer(b, b.Position)
				task.wait(0.15) -- the server ignores taps closer than 0.1 s
			end
			local planted = RS:GetAttribute("ChargesPlanted")
			remotes.Detonate:FireServer()
			if not waitFor(function()
				return RS:GetAttribute("Phase") == "Score"
			end, 60) then
				table.insert(log, `{k} {site} {plan}: no score`)
				publish()
				return
			end
			table.insert(
				log,
				string.format(
					"%d|%s|%s|planted=%s|stars=%s|share=%.3f|cafeSafe=%s|mod=%s",
					k,
					site,
					plan,
					tostring(planted),
					tostring(RS:GetAttribute("ResultStars")),
					RS:GetAttribute("ResultOnTarget") or -1,
					tostring(RS:GetAttribute("ResultCafeSafe")),
					tostring(modifier)
				)
			)
			publish()
		end
		table.insert(log, "DONE")
		publish()
	end)
	if not ok then
		table.insert(log, "ERROR " .. tostring(err))
		publish()
	end
end)
return "started"
