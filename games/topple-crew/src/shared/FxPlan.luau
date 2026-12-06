--!strict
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

local function count(charges: number): number
	if charges ~= charges or charges < 1 then
		return 1 -- NaN, zero or negative: treat as one charge
	end
	return charges
end

-- Particles per charge: 40, or an even share of 120 when there are more than three charges.
local function particlesPerCharge(charges: number): number
	return math.min(PARTICLES_PER_CHARGE, math.floor(BLAST_PARTICLES / count(charges)))
end

function FxPlan.sparksFor(charges: number): number
	return math.floor(particlesPerCharge(charges) * SPARK_SHARE)
end

function FxPlan.dustFor(charges: number): number
	return particlesPerCharge(charges) - FxPlan.sparksFor(charges)
end

-- Reduced motion (quality line 23): when the player's device asks for it (GuiService.ReducedMotionEnabled, read by
-- the client), every effect that moves the camera or sweeps the screen is off: the blast shake, the field-of-view
-- punch, the countdown rumble and the confetti. Pictures and sounds stay, so the payoff still reads. Each function
-- below takes `reduced` as its last argument and returns the "no motion" value.

-- Camera shake: studs of offset, and seconds. Grows with charges and stops growing at five.
function FxPlan.shakeStuds(charges: number, reduced: boolean?): number
	if reduced then
		return 0
	end
	return 0.6 * math.clamp(0.7 + 0.15 * count(charges), 0.85, 1.35)
end

function FxPlan.shakeSeconds(charges: number): number
	return math.clamp(0.4 + 0.05 * count(charges), 0.45, 0.7)
end

-- A quick narrowing of the camera's field of view as the blast hits, in degrees (it springs back).
function FxPlan.fovPunch(charges: number, reduced: boolean?): number
	if reduced then
		return 0
	end
	return math.clamp(2 + count(charges), 3, 7)
end

-- May a landing puff play? `puffsSoFar` this round, `secondsSinceLast` since the previous one (or since the blast).
function FxPlan.puffAllowed(puffsSoFar: number, secondsSinceLast: number): boolean
	return puffsSoFar < FxPlan.MAX_PUFFS and secondsSinceLast >= FxPlan.PUFF_GAP
end

-- Anticipation (feel rule 11): the countdown builds. `step` is 1 for the first count and `steps` for the last
-- (the number of counts, normally 3). Everything rises with progress and stays below the blast itself, so the
-- blast is still the biggest moment: the rumble shake peaks at under a third of a one-charge blast's.
function FxPlan.anticipation(step: number, steps: number, reduced: boolean?)
	local total = math.max(steps, 1)
	local progress = math.clamp(step / total, 0, 1)
	return {
		progress = progress,
		markerScale = 1 + 0.5 * progress, -- charge markers swell
		markerWhite = 0.5 * progress, -- and burn towards white (0 is the normal orange)
		rumbleStuds = if reduced then 0 else 0.05 + 0.12 * progress, -- constant low shake
		rumbleVolume = 0.25 + 0.4 * progress, -- of the plan's rumble sound
	}
end

-- Confetti for a perfect round (feel rule 12): pieces on a 3-star result, none otherwise. Capped, because every
-- piece is a GUI frame the phone has to tween.
FxPlan.CONFETTI_PIECES = 30

function FxPlan.confettiPieces(stars: number, reduced: boolean?): number
	return if stars >= 3 and not reduced then FxPlan.CONFETTI_PIECES else 0
end

-- Haptics (feel rule 13): motor, intensity 0 to 1, seconds. Intensity is scaled again by the player's own haptic
-- setting, so these are the most the game asks for. Taps are light and brief, the blast is the strongest.
FxPlan.haptics = table.freeze({
	plant = table.freeze({ motor = "Small", strength = 0.3, seconds = 0.04 }),
	remove = table.freeze({ motor = "Small", strength = 0.2, seconds = 0.03 }),
	press = table.freeze({ motor = "Large", strength = 0.5, seconds = 0.08 }),
	tick = table.freeze({ motor = "Small", strength = 0.35, seconds = 0.05 }),
	star = table.freeze({ motor = "Small", strength = 0.4, seconds = 0.06 }),
})

-- The blast: stronger and longer with more charges, never more than full for 0.4 s.
function FxPlan.blastHaptic(charges: number)
	local c = count(charges)
	return {
		motor = "Large",
		strength = math.clamp(0.5 + 0.15 * c, 0.5, 1),
		seconds = math.clamp(0.15 + 0.05 * c, 0.2, 0.4),
	}
end

return FxPlan
