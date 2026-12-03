--!strict
--[[
	Daily modifiers: a twist on today's contract site, so the daily is not only "the site of the day". Pure data and
	rules, no services, unit tested (Modifier_Test). See docs/daily-contract.md.

	A modifier applies only to rounds on today's site, and everyone gets the same one: it is picked from the UTC day
	number. Each one is a trade (fewer charges but a bigger zone, or more charges and a smaller one), so the contract
	stays winnable with the guide's plan on every site (replayed in docs/performance.md).
]]

local Modifier = {}

export type Modifier = { key: string, name: string, chargeDelta: number, targetScale: number }

local MIN_CHARGES, MAX_CHARGES = 1, 10

-- chargeDelta is added to the live charge count (Tuning, so a tuned game still shifts by the same amount);
-- targetScale multiplies the target zone's radius.
Modifier.none = table.freeze({ key = "none", name = "", chargeDelta = 0, targetScale = 1 })

Modifier.list = table.freeze({
	Modifier.none,
	table.freeze({ key = "light", name = "Light Touch", chargeDelta = -1, targetScale = 1.3 }),
	table.freeze({ key = "tight", name = "Tight Zone", chargeDelta = 1, targetScale = 0.8 }),
})

-- The modifier for a UTC day number (whole days since 1 Jan 1970). Cycles through the list. The list length is 3
-- and the site count is 10, so every site meets every modifier within 30 days.
function Modifier.forDay(day: number): Modifier
	return Modifier.list[day % #Modifier.list + 1]
end

-- Charges a round gets on `modifier`, from the base count.
function Modifier.charges(modifier: Modifier, base: number): number
	return math.clamp(base + modifier.chargeDelta, MIN_CHARGES, MAX_CHARGES)
end

-- Target radius on `modifier`.
function Modifier.radius(modifier: Modifier, base: number): number
	return base * modifier.targetScale
end

return table.freeze(Modifier)
