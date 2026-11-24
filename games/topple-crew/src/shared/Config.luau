-- Names, colours and tuning shared by server and client code.

local Config = {}

-- Soft minimal palette (see docs/games/topple-crew.md, "Look and feel").
Config.COLOURS = table.freeze({
	wood = Color3.fromHex("E9C99A"),
	brick = Color3.fromHex("E88F7E"),
	steel = Color3.fromHex("7D94B5"),
	ground = Color3.fromHex("F4F1EA"),
	target = Color3.fromHex("8FD6B4"),
	cafe = Color3.fromHex("F6D776"),
	accent = Color3.fromHex("FF6A3D"),
	ink = Color3.fromHex("2B2D33"),
	muted = Color3.fromHex("8A8F99"),
	empty = Color3.fromHex("E3E0D9"),
	card = Color3.fromHex("FFFFFF"),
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
