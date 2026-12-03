--!strict
--[[
	Which sound plays for which event, and how pitch and volume follow the game state (issue #40).
	Pure data and maths, so it is unit tested (SfxPlan_Test); the client's Sfx module plays it.

	Only Roblox's own audio and its licensed libraries are used. Each id below was checked to load in Studio
	on 1 Dec 2026, and `sources` records where it came from. Adding a sound means adding its source here and
	in docs/sound.md. Nobody has listened to these through speakers in a build yet: they were chosen from
	their names and descriptions, so expect to swap some after a listen.
]]

local SfxPlan = {}

-- id: Roblox asset id. volume: 0 to 1 (before the player's own volume). speed: playback speed (pitch).
SfxPlan.sounds = table.freeze({
	plant = table.freeze({ id = 15675059323, volume = 0.7, speed = 1 }),
	remove = table.freeze({ id = 12221976, volume = 0.6, speed = 0.8 }),
	press = table.freeze({ id = 12221976, volume = 0.8, speed = 1.1 }),
	tick = table.freeze({ id = 15675059323, volume = 0.6, speed = 1 }), -- pitch set per count, see tickSpeed
	blast = table.freeze({ id = 9119037874, volume = 1, speed = 0.9 }),
	debris = table.freeze({ id = 9125869804, volume = 0.7, speed = 1 }),
	rumble = table.freeze({ id = 9125869804, volume = 0.5, speed = 0.5 }), -- the debris sound slowed to a low rumble; volume set per count
	star = table.freeze({ id = 9116394545, volume = 0.6, speed = 1 }), -- pitch set per star, see starSpeed
})

-- Where each id comes from. Keep to Roblox itself and its licensed libraries.
SfxPlan.sources = table.freeze({
	[15675059323] = "Roblox: Roblox_UI_Bright_Click",
	[12221976] = "Roblox: clickfast.wav",
	[9119037874] = "Pro Sound Effects (licensed library on the Creator Store): Shale Break 15 (SFX)",
	[9125869804] = "Pro Sound Effects: Rock Drops Smashes Impacts Hits Some Rocking (SFX)",
	[9116394545] = "Pro Sound Effects: Magic Glows Soft Clusters Of Chiming Hits 1 (SFX)",
})

-- Countdown ticks rise in pitch as the count falls: 3 is 1.0, 2 is 1.2, 1 is 1.4. Clamped so any count is sane.
function SfxPlan.tickSpeed(count: number): number
	return math.clamp(1.6 - 0.2 * count, 0.8, 1.6)
end

-- Each star chimes a little higher than the one before: 1.0, 1.12, 1.24.
function SfxPlan.starSpeed(index: number): number
	return 1 + (index - 1) * 0.12
end

-- Seconds after the results card opens that star `index` pops in (Ui.showResult), so its chime lines up.
function SfxPlan.starDelay(index: number): number
	return 0.15 + index * 0.15
end

-- The chimes after the third star of a perfect round: higher again, a little apart, after the star chime itself.
SfxPlan.fanfare = table.freeze({
	table.freeze({ delay = 0.15, speed = 1.5 }),
	table.freeze({ delay = 0.3, speed = 1.8 }),
})

-- The blast is louder with more charges: a third of the way up from one charge, full at three or more.
function SfxPlan.blastVolume(charges: number): number
	local base = SfxPlan.sounds.blast.volume
	return base * math.clamp(0.55 + 0.15 * charges, 0.55, 1)
end

return SfxPlan
