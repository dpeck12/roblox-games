--!strict
--[[
	The music bed and how loud it is in each moment of a round (issue #50). Pure data and maths, unit tested
	(MusicPlan_Test); the client's Music module plays it.

	The track is a placeholder chosen from its name and length, not by ear: nobody has listened to it in a build. Swap
	`id` (and `source`) after a listen (docs/sound.md). It must load in Studio and be long enough not to loop obviously
	(this one is 166 s). Music is a bonus and a preference: it is quiet, it ducks under the countdown and the blast so
	the sound effects stay the show, and one toggle turns it off (saved with the player's progress).
]]

local MusicPlan = {}

MusicPlan.id = 84797666595507
MusicPlan.source =
	"Creator Store, free audio from the verified creator DistrokidOfficial: Citrus Daydream (166 s). Licence terms for use in a published game are unverified"
MusicPlan.FADE_SECONDS = 0.6
MusicPlan.BASE_VOLUME = 0.22 -- the level while planning and on the results card

-- Music volume (0 to 1) for a phase ("Plan", "Collapse" or "Score") and the countdown number (0 when none).
-- Muted is silence. A countdown ducks it, and the collapse ducks it further so the blast and the debris carry.
function MusicPlan.volume(phase: string, countdown: number, muted: boolean): number
	if muted then
		return 0
	end
	if phase == "Collapse" then
		return MusicPlan.BASE_VOLUME * 0.35
	end
	if phase == "Plan" and countdown > 0 then
		return MusicPlan.BASE_VOLUME * 0.6
	end
	return MusicPlan.BASE_VOLUME
end

return MusicPlan
