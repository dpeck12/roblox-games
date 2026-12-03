-- Names, colours and tuning shared by server and client code.

local Config = {}

local Theme = require(script.Parent.Theme)

-- Old colour names kept for the server's world-building code. New code should
-- read Theme.colour roles (see docs/design-system.md).
local colour = Theme.colour
Config.COLOURS = table.freeze({
	wood = colour.wood,
	brick = colour.brick,
	steel = colour.steel,
	ground = colour.ground,
	target = colour.target,
	cafe = colour.cafe,
	accent = colour.primary,
	ink = colour.text,
	muted = colour.textMuted,
	empty = colour.track,
	card = colour.surface,
})

-- Round phases, stored in ReplicatedStorage's "Phase" attribute.
Config.PHASE = table.freeze({
	Plan = "Plan",
	Collapse = "Collapse",
	Score = "Score",
})

-- Attributes the server sets on ReplicatedStorage for clients to read.
Config.ATTR = table.freeze({
	Phase = "Phase",
	ChargesPlanted = "ChargesPlanted",
	ChargesMax = "ChargesMax",
	Countdown = "Countdown", -- seconds left before the blast, 0 when none
	Stars = "ResultStars",
	OnTarget = "ResultOnTarget",
	CafeSafe = "ResultCafeSafe",
	Spare = "ResultSpare",
	DailySite = "DailySite", -- name of today's contract site
	Modifier = "Modifier", -- name of this round's daily modifier ("" when the round has none; see shared/Modifier)
	ContractStars = "ContractStars", -- stars needed for the daily contract (tunable, see server/Tuning)
	StarShare = "StarShare", -- share of the tower that must land on target for a star (tunable)
})

-- Attributes the server sets on each Player for their own HUD.
Config.PLAYER_ATTR = table.freeze({
	DailyStreak = "DailyStreak", -- days in a row with the daily contract done
	DailyDone = "DailyDone", -- true once today's contract is done
	Rounds = "Rounds", -- scored rounds the player has planted in (saved); 0 means the first-round guide shows
	Muted = "Muted", -- true when the player has turned the music off (saved)
})

-- Every block players can plant on has this attribute ("tower" or "cafe").
Config.ROLE_ATTRIBUTE = "Role"

-- RemoteEvents, created by the server in ReplicatedStorage.Remotes.
Config.REMOTES = table.freeze({
	PlantCharge = "PlantCharge", -- client -> server: (block, hitPosition)
	Detonate = "Detonate", -- client -> server
	Blast = "Blast", -- server -> clients: ({Vector3}) for effects
	Invite = "Invite", -- client -> server: the player opened the friend-invite prompt (analytics only)
	SetMuted = "SetMuted", -- client -> server: (boolean) the player turned the music off or on (saved with their progress)
	Impact = "Impact", -- server -> clients: (Vector3) a chunk of the tower hit the ground hard, for a dust puff
})

-- Defaults for the tuning numbers below. server/Tuning.luau can override them live from
-- ConfigService (docs/tuning.md); these are what the game uses if it cannot.
Config.CHARGES_PER_SITE = 3
Config.PLAN_SECONDS = 30 -- planning time; the blast starts when this runs out with a charge planted
Config.COUNTDOWN_SECONDS = 3
Config.ALL_PLANTED_GRACE_SECONDS = 5 -- once everyone has planted, wait this long for more charges before the countdown
Config.TARGET_SHARE_FOR_STAR = 0.4 -- share of the tower's remaining blocks that must land in the target zone
Config.RESULT_SECONDS = 6
-- Studs across the screen a whole site needs (the tower at one end, the farthest target zone
-- at the other, about 62 studs, plus a margin). The camera starts far enough back to fit it.
Config.SITE_SPAN = 70
-- Studs tall the tallest tower is (22 layers of 3 studs), with a margin. The camera starts far enough back to fit it
-- under the HUD (Framing.distanceForHeight); Site_Test fails if a tower is taller.
Config.SITE_HEIGHT = 69
Config.CONTRACT_STARS = 2 -- stars needed on the daily site to finish the daily contract

return table.freeze(Config)
