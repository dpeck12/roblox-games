--!strict
--[[
	The first-round guide (issue #39): a player who has not yet finished a round is shown which blocks to
	tap and then to press DETONATE. Pure (no Instances), so it is unit tested (Guide_Test).

	It changes only what that player sees, never the round: the site is shared by the whole crew, so a
	charge is not planted for anyone. The guide is gone after the player's first scored round.

	It asks for the crew's full charge stock (up to GUIDED_CHARGES), spread across the base face that points at
	the target: a single charge did not bring a tower down on the target in Studio (1 Dec 2026), and neither did
	the three blocks nearest the target. A new player's first round must not be a failure the guide caused.
]]

local Guide = {}

local GUIDED_CHARGES = 3

local TEXT = {
	plant = "Tap the glowing blocks",
	detonate = "Now press DETONATE",
}

-- How many charges the guide asks for, given the charges on offer this round.
function Guide.count(chargesMax: number): number
	return math.min(chargesMax, GUIDED_CHARGES)
end

-- state = { phase, countdown, planted, max, rounds }. `rounds` is the player's saved round count, or false
-- when it has not loaded (no guide: unknown is not "new"). Returns "plant", "detonate" or nil.
function Guide.step(
	state: { phase: string, countdown: number, planted: number, max: number, rounds: number | boolean }
): string?
	if state.phase ~= "Plan" or state.countdown > 0 or state.rounds ~= 0 or state.max <= 0 then
		return nil
	end
	return if state.planted >= Guide.count(state.max) then "detonate" else "plant"
end

function Guide.text(step: string?): string?
	return if step then TEXT[step] else nil
end

-- The blocks to highlight: spread across the base face that points at the target. The face is the lowest layer's
-- blocks furthest in the target's direction; the picks are its first, middle and last block (evenly spaced for
-- other counts). Cutting that whole face tips the tower towards the target. This was the best of four plans
-- measured on 1 Dec 2026 (docs/performance.md); picking the blocks nearest the target did much worse.
-- `blocks` is a list of things with a Position; returns up to `count` of them (fewer if the face is smaller,
-- none if the list is empty).
function Guide.pickBases(blocks: { BasePart }, targetCentre: Vector3, count: number): { BasePart }
	if #blocks == 0 or count < 1 then
		return {}
	end

	local lowest = math.huge
	local sum = Vector3.zero
	for _, block in blocks do
		lowest = math.min(lowest, block.Position.Y)
		sum += Vector3.new(block.Position.X, 0, block.Position.Z)
	end
	local centre = sum / #blocks
	local towards = Vector3.new(targetCentre.X - centre.X, 0, targetCentre.Z - centre.Z)
	if towards.Magnitude < 0.01 then
		towards = Vector3.zAxis
	end
	local forward = towards.Unit
	local across = Vector3.new(forward.Z, 0, -forward.X)

	local function along(block)
		return (Vector3.new(block.Position.X, 0, block.Position.Z) - centre):Dot(forward)
	end

	local furthest = -math.huge
	for _, block in blocks do
		if block.Position.Y <= lowest + 1 then
			furthest = math.max(furthest, along(block))
		end
	end
	local face = {}
	for _, block in blocks do
		if block.Position.Y <= lowest + 1 and along(block) >= furthest - 0.5 then
			table.insert(face, block)
		end
	end
	table.sort(face, function(a, b)
		return (a.Position - centre):Dot(across) < (b.Position - centre):Dot(across)
	end)

	local size = #face
	if count >= size then
		return face
	end
	local picked = {}
	if count == 1 then
		table.insert(picked, face[math.ceil(size / 2)])
		return picked
	end
	for index = 0, count - 1 do
		table.insert(picked, face[math.floor(1 + index * (size - 1) / (count - 1))])
	end
	return picked
end

return Guide
