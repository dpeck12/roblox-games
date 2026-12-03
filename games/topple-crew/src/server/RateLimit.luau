--!strict
--[[
	A per-player, per-key cooldown for remotes a client can fire as fast as it likes.
	`allow(player, key, seconds)` is true (and starts the cooldown) if that player has not done `key`
	in the last `seconds`. Call `forget(player)` when they leave. The clock is a parameter so tests
	can drive it. See docs/learn/01-how-roblox-works.md on validating remotes.
]]

local RateLimit = {}

function RateLimit.new(clock: () -> number)
	local limit = {}
	local last: { [any]: { [string]: number } } = {} -- [player] = { [key] = clock time }

	function limit.allow(player: any, key: string, seconds: number): boolean
		local now = clock()
		local keys = last[player]
		if not keys then
			keys = {}
			last[player] = keys
		end
		local before = keys[key]
		if before and now - before < seconds then
			return false
		end
		keys[key] = now
		return true
	end

	function limit.forget(player: any)
		last[player] = nil
	end

	return limit
end

return RateLimit
