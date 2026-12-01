--[[
	How big the blast effects are for a given number of charges, and when a landing puff may play (issue #41).
	Pure maths, so it is unit tested (FxPlan_Test); client Effects reads it and the server uses puffAllowed.

	Budget (docs/performance.md): at most 40 particles per charge and 120 for one blast, so a blast looks
	bigger without costing a phone more than it did. Up to three charges use the full 40 each; more charges
	share the 120. The look is flash-free on purpose: a shake and a small field-of-view punch, no screen flash.
]]

local FxPlan = {}

local PARTICLES_PER_CHARGE = 40
local BLAST_PARTICLES = 120
local SPARK_SHARE = 0.6 -- the rest of each charge's particles are dust

FxPlan.MAX_PUFFS = 6 -- landing puffs in one round
FxPlan.PUFF_GAP = 0.3 -- seconds between landing puffs
FxPlan.PUFF_PARTICLES = 14 -- per landing puff (6 x 14 = 84, inside the 120 budget)

local function count(charges)
	if charges ~= charges or charges < 1 then
		return 1 -- NaN, zero or negative: treat as one charge
	end
	return charges
end

-- Particles per charge: 40, or an even share of 120 when there are more than three charges.
local function particlesPerCharge(charges)
	return math.min(PARTICLES_PER_CHARGE, math.floor(BLAST_PARTICLES / count(charges)))
end

function FxPlan.sparksFor(charges)
	return math.floor(particlesPerCharge(charges) * SPARK_SHARE)
end

function FxPlan.dustFor(charges)
	return particlesPerCharge(charges) - FxPlan.sparksFor(charges)
end

-- Camera shake: studs of offset, and seconds. Grows with charges and stops growing at five.
function FxPlan.shakeStuds(charges)
	return 0.6 * math.clamp(0.7 + 0.15 * count(charges), 0.85, 1.35)
end

function FxPlan.shakeSeconds(charges)
	return math.clamp(0.4 + 0.05 * count(charges), 0.45, 0.7)
end

-- A quick narrowing of the camera's field of view as the blast hits, in degrees (it springs back).
function FxPlan.fovPunch(charges)
	return math.clamp(2 + count(charges), 3, 7)
end

-- May a landing puff play? `puffsSoFar` this round, `secondsSinceLast` since the previous one (or since the blast).
function FxPlan.puffAllowed(puffsSoFar, secondsSinceLast)
	return puffsSoFar < FxPlan.MAX_PUFFS and secondsSinceLast >= FxPlan.PUFF_GAP
end

return FxPlan
