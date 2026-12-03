--[[
	Plays the game's sound effects on this player's device (issue #40). What plays and how is decided by the
	shared SfxPlan; this module only makes the Sound instances and plays them. Sound is a bonus: nothing here
	may throw into the game, so every call is protected.

	Each play uses a clone, so quick repeats (plant, plant, plant) overlap instead of cutting each other off.
]]

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SfxPlan = require(ReplicatedStorage.Shared.SfxPlan)

local Sfx = {}

local templates = {} -- [event name] = Sound, kept in SoundService so it is loaded before first use
local group = Instance.new("SoundGroup")
group.Name = "ToppleCrewSfx"
group.Volume = 1
group.Parent = SoundService

for name, plan in SfxPlan.sounds do
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = `rbxassetid://{plan.id}`
	sound.Volume = plan.volume
	sound.PlaybackSpeed = plan.speed
	sound.SoundGroup = group
	sound.Parent = group
	templates[name] = sound
end

-- Load everything now, so the first tap is not silent while the audio downloads.
task.spawn(function()
	local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, group:GetChildren())
	if not ok then
		warn(`Sfx: preloading sounds failed: {err}`)
	end
end)

-- Sound must never cost a round, so a failed play is swallowed, but it is still reported: a warning shows in Creator
-- Hub's Error Report (docs/game-quality-framework.md). Once per sound name, and no ids in the text, so the report
-- groups it as one row instead of one per play.
local warned = {}

-- Plays event `name` once. `volume` and `speed` override the plan's for this play.
local function play(name, volume, speed)
	local ok, err = pcall(function()
		local template = templates[name]
		if not template then
			return
		end
		local sound = template:Clone()
		sound.Volume = volume or template.Volume
		sound.PlaybackSpeed = speed or template.PlaybackSpeed
		sound.Parent = group
		sound:Play()
		Debris:AddItem(sound, math.max(template.TimeLength, 1) / math.max(sound.PlaybackSpeed, 0.1) + 0.5)
	end)
	if not ok and not warned[name] then
		warned[name] = true
		warn(`Sfx: playing "{name}" failed: {err}`)
	end
end

function Sfx.plant()
	play("plant")
end

function Sfx.remove()
	play("remove")
end

function Sfx.press()
	play("press")
end

-- One tick of the 3-2-1 countdown.
function Sfx.tick(count)
	play("tick", nil, SfxPlan.tickSpeed(count))
end

-- The blast, louder with more charges, then the debris coming down.
function Sfx.blast(charges)
	play("blast", SfxPlan.blastVolume(charges))
	task.delay(0.35, play, "debris")
end

-- The low rumble under the countdown, louder each count (volume from FxPlan.anticipation).
function Sfx.rumble(volume)
	play("rumble", volume)
end

-- The extra chimes of a perfect round, after the third star's own chime.
function Sfx.fanfare()
	for _, chime in SfxPlan.fanfare do
		task.delay(chime.delay, play, "star", nil, chime.speed)
	end
end

-- Star number `index` of the results card.
function Sfx.star(index)
	play("star", nil, SfxPlan.starSpeed(index))
end

return Sfx
