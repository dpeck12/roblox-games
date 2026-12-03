--[[
	Charges, blasts, collapse and scoring.

	- A charge breaks every weld near it and pushes nearby blocks outwards.
	- While things fall, any falling chunk that suddenly slows down (it hit
	  something) loses the welds on its lowest blocks, so buildings crumble
	  as they land instead of bouncing as one rigid piece.
	- When everything is still, the site is frozen and scored.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local FxPlan = require(ReplicatedStorage.Shared.FxPlan)
local RestTracker = require(ServerStorage.Packages.RestTracker)
local Tuning = require(script.Parent.Tuning)

local PULVERISE_RADIUS = 4.5 -- blocks this close to a charge are destroyed (hidden by the flash)
local CUT_RADIUS = 6.5 -- welds broken within this distance of a charge
local BLAST_RADIUS = 9 -- loose blocks thrown within this distance
local BLAST_SPEED = 70 -- studs/s given to a loose block right next to a charge

-- Implosion rule: whatever is still standing near a charge starts tipping
-- over the edge on the charge side, like a real controlled demolition.
-- Players learn "blast the side you want it to fall towards".
local TIP_RADIUS = 10 -- chunks with a block this close to a charge get tipped
local TIP_SPIN = 0.5 -- radians/s of starting rotation about the base edge

local IMPACT_BREAK_SPEED = 40 -- sudden change in speed (studs/s) that counts as a hard landing
local CRUMBLE_DEPTH = 3.5 -- studs above a chunk's lowest point that break off on impact

local PUFF_SPEED_CHANGE = 15 -- sudden change in speed (studs/s) of a chunk that is worth a dust puff
local PUFF_MIN_BLOCKS = 3 -- a chunk of at least this many blocks (not a single flung block)
local PUFF_MAX_HEIGHT = 4 -- studs: only when its lowest block is near the ground

local SETTLED_SPEED = 1 -- studs/s: below this a block counts as still
local SETTLED_SECONDS = 1.5
local REST_RADIUS = 0.75 -- studs: a chunk that stays this close to where it was for SETTLED_SECONDS is at rest, however much it jitters
local MAX_COLLAPSE_SECONDS = 10
local OWNERSHIP_REFRESH_SECONDS = 0.5

local CAFE_MOVED_STUDS = 1 -- café counts as damaged if any block moved further than this

local MARKER_SIZE = 1.6

local Demolition = {}

local function breakWelds(site, block)
	local welds = site.welds[block]
	if not welds then
		return
	end
	for _, constraint in welds do
		constraint:Destroy()
	end
	table.clear(welds)
end

local function isSiteBlock(site, instance)
	return typeof(instance) == "Instance"
		and instance:IsA("BasePart")
		and site.welds[instance] ~= nil
		and instance:IsDescendantOf(site.folder)
end

-- Plants a charge on a block, or removes the one already there.
-- Returns true if anything changed.
function Demolition.toggleCharge(site, block, position)
	if not isSiteBlock(site, block) or typeof(position) ~= "Vector3" then
		return false
	end
	-- The hit point must be on the block's surface, not anywhere in the world. Written as "not within"
	-- because NaN is greater than nothing, so a "too far" test lets a NaN position through (issue #37);
	-- the same test also rejects infinity.
	if not ((position - block.Position).Magnitude <= block.Size.Magnitude) then
		return false
	end

	for index, charge in site.charges do
		if charge.block == block then
			charge.marker:Destroy()
			table.remove(site.charges, index)
			return true
		end
	end

	if #site.charges >= (site.chargesMax or Tuning.get("CHARGES_PER_SITE")) then
		return false
	end

	local marker = Instance.new("Part")
	marker.Name = "Charge"
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.one * MARKER_SIZE
	marker.Position = position
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CastShadow = false
	marker.Material = Enum.Material.Neon
	marker.Color = Config.COLOURS.accent
	marker.Parent = site.folder

	table.insert(site.charges, { block = block, position = position, marker = marker })
	return true
end

-- Sets off every planted charge. Returns their positions for client effects.
function Demolition.detonate(site)
	local clock = os.clock
	local started = clock()
	local positions = {}
	for _, charge in site.charges do
		table.insert(positions, charge.position)
		charge.marker:Destroy()
	end

	-- Destroy blocks right next to a charge, and cut the welds of blocks a
	-- little further out. Without this, cut blocks stay wedged under the
	-- building and hold it up.
	for _, position in positions do
		for _, block in site.blocks do
			if block.Parent then
				local distance = (block.Position - position).Magnitude
				if distance < CUT_RADIUS then
					breakWelds(site, block)
				end
				if distance < PULVERISE_RADIUS then
					block:Destroy()
				end
			end
		end
	end

	local destroyed = clock()

	-- Roblox regroups welded blocks into chunks on the next physics step, so
	-- wait for it before pushing, or pushes land on the old chunk.
	RunService.Heartbeat:Wait()
	local resumed = clock()

	-- Throw loose blocks out of their building (away from its centre), so they
	-- stop holding it up. Blocks still welded to a chunk are left alone here;
	-- pushing them would shove the whole building away.
	for _, position in positions do
		for _, block in site.blocks do
			local distance = (block.Position - position).Magnitude
			if block.Parent and distance < BLAST_RADIUS and #site.welds[block] == 0 then
				local centre = site.centres[block:GetAttribute(Config.ROLE_ATTRIBUTE)] or position
				local outwards = Vector3.new(block.Position.X - centre.X, 0, block.Position.Z - centre.Z)
				local direction = if outwards.Magnitude > 0.01 then outwards.Unit else Vector3.zAxis
				direction = (direction + Vector3.new(0, 0.35, 0)).Unit
				local falloff = 1 - distance / BLAST_RADIUS
				block:ApplyImpulse(direction * BLAST_SPEED * falloff * block:GetMass())
			end
		end
	end

	-- Start each chunk near a charge rotating over its base edge on the
	-- charge side (a hinge on the ground under the charges). Gravity does the rest.
	local near = {} -- [assembly root] = { [charge position] = true }
	for _, position in positions do
		for _, block in site.blocks do
			if block.Parent and #site.welds[block] > 0 and (block.Position - position).Magnitude < TIP_RADIUS then
				local root = block.AssemblyRootPart
				if root then
					near[root] = near[root] or {}
					near[root][position] = true
				end
			end
		end
	end
	for root, chargeSet in near do
		local sum, count = Vector3.zero, 0
		for position in chargeSet do
			sum += position
			count += 1
		end
		local hinge = Vector3.new(sum.X / count, 0, sum.Z / count)
		local centre = root.AssemblyCenterOfMass
		local towards = Vector3.new(hinge.X - centre.X, 0, hinge.Z - centre.Z)
		if towards.Magnitude > 0.01 then
			local direction = towards.Unit
			local spin = Vector3.new(direction.Z, 0, -direction.X) * TIP_SPIN -- up x direction: tips towards it
			root.AssemblyAngularVelocity = spin
			root.AssemblyLinearVelocity = spin:Cross(centre - hinge)
		end
	end

	-- Milliseconds spent in each part of the blast, for the performance rig (docs/performance.md). Attributes,
	-- not a table, so a script run from the Studio connector can read them (it gets its own copy of this module).
	script:SetAttribute("BlastDestroyAndCutMs", (destroyed - started) * 1000)
	script:SetAttribute("BlastImpulsesMs", (clock() - resumed) * 1000)
	return positions
end

-- Runs physics checks until the site settles, then freezes it in place.
-- Returns (seconds it took, true if it hit MAX_COLLAPSE_SECONDS). `onImpact(position)` (optional) is
-- called where a chunk hits the ground hard, at most FxPlan.MAX_PUFFS times and FxPlan.PUFF_GAP apart,
-- so clients can show a dust puff.
function Demolition.watchCollapse(site, onImpact)
	local rest = RestTracker.new(REST_RADIUS, SETTLED_SECONDS)
	local previousVelocity = {} -- [assembly root] = Vector3
	local elapsed = 0
	local stillFor = 0
	local sinceOwnership = 0
	local puffs = 0
	local lastPuffAt = 0

	while elapsed < MAX_COLLAPSE_SECONDS do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		sinceOwnership += dt

		-- Group blocks into chunks (assemblies) that are still welded together.
		local chunks = {}
		local fastest = 0
		for _, block in site.blocks do
			if block.Parent then
				local root = block.AssemblyRootPart
				if root then
					local chunk = chunks[root]
					if not chunk then
						chunk = {}
						chunks[root] = chunk
					end
					table.insert(chunk, block)
				end
			end
		end

		local nextVelocity = {}
		for root, chunk in chunks do
			local velocity = root.AssemblyLinearVelocity
			-- A chunk that has stayed put for the settle time is at rest, even if it still twitches.
			if not rest:update(root, root.AssemblyCenterOfMass, dt) then
				fastest = math.max(fastest, velocity.Magnitude)
			end
			local before = previousVelocity[root]
			local change = if before then (velocity - before).Magnitude else 0

			-- A dust puff where a real piece of the tower lands. Its own, lower threshold than the crumble
			-- below: crumbling needs a very hard hit, a puff only needs a visible landing (issue #41).
			if onImpact and change > PUFF_SPEED_CHANGE and #chunk >= PUFF_MIN_BLOCKS then
				local lowestBlock = nil
				for _, block in chunk do
					if not lowestBlock or block.Position.Y < lowestBlock.Position.Y then
						lowestBlock = block
					end
				end
				if
					lowestBlock
					and lowestBlock.Position.Y < PUFF_MAX_HEIGHT
					and FxPlan.puffAllowed(puffs, elapsed - lastPuffAt)
				then
					puffs += 1
					lastPuffAt = elapsed
					onImpact(Vector3.new(lowestBlock.Position.X, 0.5, lowestBlock.Position.Z))
				end
			end

			if before and #chunk > 1 and change > IMPACT_BREAK_SPEED then
				local lowest = math.huge
				for _, block in chunk do
					lowest = math.min(lowest, block.Position.Y)
				end
				for _, block in chunk do
					if block.Position.Y < lowest + CRUMBLE_DEPTH then
						breakWelds(site, block)
					end
				end
			end
			nextVelocity[root] = velocity
		end
		previousVelocity = nextVelocity

		-- New chunks can be handed to a nearby player's device; keep the server in charge.
		if sinceOwnership >= OWNERSHIP_REFRESH_SECONDS then
			sinceOwnership = 0
			for _, block in site.blocks do
				if block.Parent then
					pcall(function()
						block:SetNetworkOwner(nil)
					end)
				end
			end
		end

		if fastest < SETTLED_SPEED then
			stillFor += dt
			if stillFor >= SETTLED_SECONDS then
				break
			end
		else
			stillFor = 0
		end
	end

	for _, block in site.blocks do
		if block.Parent then
			block.Anchored = true
		end
	end

	-- How long it took, and whether it ran to the cap and was frozen mid-motion (issue #36).
	return elapsed, elapsed >= MAX_COLLAPSE_SECONDS
end

-- Returns { stars, onTarget (0-1), cafeSafe, spare }.
function Demolition.score(site)
	-- Share of the tower's remaining blocks (not counting pulverised ones) in the zone.
	local centre = site.target.centre
	local inZone, remaining = 0, 0
	for _, block in site.towerBlocks do
		if block.Parent then
			remaining += 1
			local flat = Vector3.new(block.Position.X - centre.X, 0, block.Position.Z - centre.Z)
			if flat.Magnitude <= site.target.radius then
				inZone += 1
			end
		end
	end
	local onTarget = if remaining > 0 then inZone / remaining else 0

	local cafeSafe = true
	for block, start in site.cafeStart do
		if not block.Parent or (block.Position - start).Magnitude > CAFE_MOVED_STUDS then
			cafeSafe = false
			break
		end
	end

	local spare = (site.chargesMax or Tuning.get("CHARGES_PER_SITE")) - #site.charges

	local stars = 0
	if onTarget >= Tuning.get("TARGET_SHARE_FOR_STAR") then
		stars = 1 + (if cafeSafe then 1 else 0) + (if spare > 0 then 1 else 0)
	end

	return { stars = stars, onTarget = onTarget, cafeSafe = cafeSafe, spare = spare }
end

return Demolition
