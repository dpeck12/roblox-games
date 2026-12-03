-- Tests for Shared.SfxPlan: which sound plays for which event, and how pitch and volume follow the game
-- state (issue #40). Pure data and maths, so the rules can be checked without playing audio.
return function(t)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local SfxPlan = require(ReplicatedStorage.Shared.SfxPlan)
	local expect = t.expect

	local REQUIRED = { "plant", "remove", "press", "tick", "blast", "debris", "star" }

	t.test("every event the game plays has a sound", function()
		for _, name in REQUIRED do
			expect.truthy(SfxPlan.sounds[name], `missing sound: {name}`)
		end
	end)

	t.test("sound ids are real asset ids and volumes are in range", function()
		for name, sound in SfxPlan.sounds do
			expect.truthy(type(sound.id) == "number" and sound.id > 0 and sound.id == math.floor(sound.id), name)
			expect.truthy(sound.volume > 0 and sound.volume <= 1, name)
		end
	end)

	-- Only Roblox's own audio and its licensed libraries (see docs/sound.md); each id here was checked
	-- to load in Studio on 1 Dec 2026. Adding an id means adding it, and its source, to docs/sound.md.
	t.test("every sound is listed with its source in the allowlist", function()
		for name, sound in SfxPlan.sounds do
			expect.truthy(SfxPlan.sources[sound.id], `no source for {name} ({sound.id})`)
		end
	end)

	t.test("the countdown tick rises in pitch as the count falls", function()
		expect.truthy(SfxPlan.tickSpeed(2) > SfxPlan.tickSpeed(3))
		expect.truthy(SfxPlan.tickSpeed(1) > SfxPlan.tickSpeed(2))
	end)

	t.test("tick pitch stays in a sane range for any count", function()
		for _, count in { 1, 2, 3, 5, 10, 60 } do
			local speed = SfxPlan.tickSpeed(count)
			expect.truthy(speed >= 0.5 and speed <= 2, `count {count} -> {speed}`)
		end
	end)

	t.test("each star chimes higher than the one before", function()
		expect.truthy(SfxPlan.starSpeed(2) > SfxPlan.starSpeed(1))
		expect.truthy(SfxPlan.starSpeed(3) > SfxPlan.starSpeed(2))
		expect.near(SfxPlan.starSpeed(1), 1, 1e-9)
	end)

	t.test("more charges blast louder, never above the sound's own volume", function()
		local base = SfxPlan.sounds.blast.volume
		expect.truthy(SfxPlan.blastVolume(1) < SfxPlan.blastVolume(3))
		expect.truthy(SfxPlan.blastVolume(3) <= base)
		expect.truthy(SfxPlan.blastVolume(1) > 0)
		expect.truthy(SfxPlan.blastVolume(0) > 0) -- a bad count never silences or breaks it
	end)

	t.test("star chimes line up with the card's star pop (0.15 s per star after 0.15 s)", function()
		expect.near(SfxPlan.starDelay(1), 0.3, 1e-9)
		expect.near(SfxPlan.starDelay(3), 0.6, 1e-9)
	end)

	-- Anticipation and the perfect-round fanfare (feel rules 11 and 12)
	t.test(
		"the countdown rumble has a sound, quieter than the blast and slower (lower) than the debris it reuses",
		function()
			local rumble = SfxPlan.sounds.rumble
			expect.truthy(rumble)
			expect.truthy(rumble.volume < SfxPlan.sounds.blast.volume)
			expect.truthy(rumble.speed < SfxPlan.sounds.debris.speed)
		end
	)

	t.test("the fanfare chimes rise above the third star and come in order", function()
		expect.truthy(#SfxPlan.fanfare >= 1)
		local speed, delay = SfxPlan.starSpeed(3), 0
		for _, chime in SfxPlan.fanfare do
			expect.truthy(chime.speed > speed, "each chime is higher than the last")
			expect.truthy(chime.delay > delay and chime.delay <= 0.5, "in order, and soon")
			speed, delay = chime.speed, chime.delay
		end
		expect.truthy(speed <= 2, "no chime above double speed")
	end)
end
