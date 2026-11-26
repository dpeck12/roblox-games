--[[
	Rocking-chunk rig for the collapse settle rule (issue #24). Builds a 4x4 slab of
	welded blocks far from the game (x=1000, z=1000), nudges it back and forth every
	0.7 s so it keeps twitching without going anywhere, and times the real
	Demolition.watchCollapse on it. Prints how long the collapse took and how far
	the slab drifted.

	Run it in a Play session on the SERVER datamodel (execute_luau, Server).
	Expected: a rocking slab settles in about 2 s. If it takes 10 s (the cap), the
	settle rule is judging by speed again instead of drift.
	The control (nudge = false) settles in about 1.5 s, the minimum.
]]

local Demolition = require(game:GetService("ServerScriptService").Server.Demolition)

local function run(nudge)
	local folder = Instance.new("Folder")
	folder.Name = "RockRig"
	folder.Parent = workspace
	local ground = Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(80, 2, 80)
	ground.Position = Vector3.new(1000, -1, 1000)
	ground.Parent = folder

	local blocks, welds = {}, {}
	local first
	for x = 0, 3 do
		for z = 0, 3 do
			local block = Instance.new("Part")
			block.Name = "Part"
			block.Size = Vector3.new(3, 3, 3)
			block.Position = Vector3.new(1000 + x * 3, 1.6, 1000 + z * 3)
			block.Parent = folder
			table.insert(blocks, block)
			welds[block] = {}
			if first then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = first
				weld.Part1 = block
				weld.Parent = block
				table.insert(welds[block], weld)
			else
				first = block
			end
		end
	end
	local site = { folder = folder, blocks = blocks, welds = welds }
	task.wait(0.5)

	local running = nudge
	if nudge then
		task.spawn(function()
			local direction = 1
			while running do
				local root = first.AssemblyRootPart
				root:ApplyImpulse(Vector3.new(direction * 2.2, 0, 0) * root.AssemblyMass)
				direction = -direction
				task.wait(0.7)
			end
		end)
	end

	local started = os.clock()
	Demolition.watchCollapse(site)
	local took = os.clock() - started
	running = false
	local drift = (first.Position - Vector3.new(1000, 1.6, 1000)).Magnitude
	folder:Destroy()
	return took, drift
end

local rockingTook, rockingDrift = run(true)
local quietTook, quietDrift = run(false)
return string.format(
	"rocking slab: %.1fs, drift %.2f studs\nquiet slab (control): %.1fs, drift %.2f studs",
	rockingTook,
	rockingDrift,
	quietTook,
	quietDrift
)
