--!strict
--[[
	Decides when physics things have come to rest by how far they DRIFT, not how fast
	they move. A big welded chunk can rock in place with bursts of speed while going
	nowhere; judging by speed alone never lets it settle (Topple Crew issue #24: a
	collapse ran to its 10 s cap instead of 2 s).

	    local rest = RestTracker.new(0.75, 1.5)   -- radius in studs, seconds
	    -- every physics step, for each chunk:
	    if rest:update(chunkRoot, chunkRoot.AssemblyCenterOfMass, dt) then ... end

	update returns true once `key` has stayed within `radius` studs of where it began
	waiting for `seconds`; leaving the radius restarts the wait. Pure maths, so it is
	unit tested (Cases/Kit/Rest_Test). Keys are held weakly, so destroyed parts vanish.
]]

local RestTracker = {}

function RestTracker.new(radius: number, seconds: number)
	local state: { [any]: { anchor: Vector3, held: number } } = setmetatable({}, { __mode = "k" }) :: any -- [key] = { anchor, held }
	local tracker = {}
	function tracker:update(key: any, position: Vector3, dt: number): boolean
		local entry = state[key]
		if not entry then
			state[key] = { anchor = position, held = 0 }
			return false
		end
		if (position - entry.anchor).Magnitude <= radius then
			entry.held += dt
		else
			entry.anchor = position
			entry.held = 0
		end
		return entry.held >= seconds
	end
	return tracker
end

return RestTracker
