-- Plays the music bed on this player's device (issue #50). What plays and how loud is MusicPlan; this module makes the
-- looping Sound and fades it. Like Sfx, music is a bonus: nothing here may throw into the game, and a failure is
-- reported once as a warning (it then shows in Creator Hub's Error Report).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local MusicPlan = require(ReplicatedStorage.Shared.MusicPlan)

local Music = {}

local sound: Sound? = nil
local warned = false

local function fail(err)
	if not warned then
		warned = true
		warn(`Music: {err}`)
	end
end

local function ensure(): Sound?
	if sound then
		return sound
	end
	local ok, err = pcall(function()
		local made = Instance.new("Sound")
		made.Name = "ToppleCrewMusic"
		made.SoundId = `rbxassetid://{MusicPlan.id}`
		made.Looped = true
		made.Volume = 0
		made.Parent = SoundService
		sound = made
	end)
	if not ok then
		fail(err)
	end
	return sound
end

-- Fades to the right volume for the moment and starts the track if it is not playing (and not muted).
function Music.update(phase: string, countdown: number, muted: boolean)
	local ok, err = pcall(function()
		local music = ensure()
		if not music then
			return
		end
		local volume = MusicPlan.volume(phase, countdown, muted)
		if volume > 0 and not music.IsPlaying then
			music:Play()
		end
		TweenService:Create(music, TweenInfo.new(MusicPlan.FADE_SECONDS), { Volume = volume }):Play()
	end)
	if not ok then
		fail(err)
	end
end

return Music
