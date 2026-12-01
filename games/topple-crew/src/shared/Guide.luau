--[[
	The first-round guide (issue #39): a player who has not yet finished a round is shown which blocks to
	tap and then to press DETONATE. Pure (no Instances), so it is unit tested (Guide_Test).

	It changes only what that player sees, never the round: the site is shared by the whole crew, so a
	charge is not planted for anyone. The guide is gone after the player's first scored round.

	It asks for the crew's full charge stock (up to GUIDED_CHARGES) on the base blocks nearest the target:
	a single charge on a single block did not bring a tower down on the target in Studio (1 Dec 2026), and a
	new player's first round must not be a failure that the guide caused.
]]

local Guide = {}

local GUIDED_CHARGES = 3
Guide.MIN_SEPARATION = 4 -- studs between guided blocks, so the charges cut different parts of the base

local TEXT = {
	plant = "Tap the glowing blocks",
	detonate = "Now press DETONATE",
}

-- How many charges the guide asks for, given the charges on offer this round.
function Guide.count(chargesMax)
	return math.min(chargesMax, GUIDED_CHARGES)
end

-- state = { phase, countdown, planted, max, rounds }. `rounds` is the player's saved round count, or false
-- when it has not loaded (no guide: unknown is not "new"). Returns "plant", "detonate" or nil.
function Guide.step(state)
	if state.phase ~= "Plan" or state.countdown > 0 or state.rounds ~= 0 or state.max <= 0 then
		return nil
	end
	return if state.planted >= Guide.count(state.max) then "detonate" else "plant"
end

function Guide.text(step)
	return if step then TEXT[step] else nil
end

-- The blocks to highlight: among the lowest blocks (within a stud of the lowest), those nearest the target,
-- at least MIN_SEPARATION apart. Blasting the base on the target's side tips the tower towards it. `blocks`
-- is a list of things with a Position; returns up to `count` of them, nearest first (fewer if the base does
-- not have enough spread-out blocks, none if the list is empty).
function Guide.pickBases(blocks, targetCentre, count)
	local lowest = math.huge
	for _, block in blocks do
		lowest = math.min(lowest, block.Position.Y)
	end
	local base = {}
	for _, block in blocks do
		if block.Position.Y <= lowest + 1 then
			local flat = Vector3.new(block.Position.X - targetCentre.X, 0, block.Position.Z - targetCentre.Z)
			table.insert(base, { block = block, distance = flat.Magnitude })
		end
	end
	table.sort(base, function(a, b)
		return a.distance < b.distance
	end)

	local picked = {}
	for _, entry in base do
		if #picked >= count then
			break
		end
		local apart = true
		for _, chosen in picked do
			if (chosen.Position - entry.block.Position).Magnitude < Guide.MIN_SEPARATION then
				apart = false
				break
			end
		end
		if apart then
			table.insert(picked, entry.block)
		end
	end
	return picked
end

return Guide
