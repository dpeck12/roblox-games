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
})

-- Every block players can plant on has this attribute ("tower" or "cafe").
Config.ROLE_ATTRIBUTE = "Role"

-- RemoteEvents, created by the server in ReplicatedStorage.Remotes.
Config.REMOTES = table.freeze({
	PlantCharge = "PlantCharge", -- client -> server: (block, hitPosition)
	Detonate = "Detonate", -- client -> server
	Blast = "Blast", -- server -> clients: ({Vector3}) for effects
})

Config.CHARGES_PER_SITE = 3
Config.PLAN_SECONDS = 30 -- planning time; the blast starts when this runs out with a charge planted
Config.COUNTDOWN_SECONDS = 3
Config.ALL_PLANTED_GRACE_SECONDS = 5 -- once everyone has planted, wait this long for more charges before the countdown
Config.TARGET_SHARE_FOR_STAR = 0.4 -- share of the tower's remaining blocks that must land in the target zone
Config.RESULT_SECONDS = 6

return table.freeze(Config)
