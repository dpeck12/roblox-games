--[[
	Design tokens for Topple Crew: the single source of colour, type, space and
	shape. UI code reads roles from here, never hex or raw numbers. See
	docs/design-system.md. The kit's UiAudit checks the HUD against Theme.min.

	Colours are named by role (what they are for), not by look. World materials
	(wood, brick, steel...) are roles too, so art and UI share one palette.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contrast = require(ReplicatedStorage.Kit.Contrast)
local Limits = require(ReplicatedStorage.Kit.Limits)

local Theme = {}

Theme.colour = table.freeze({
	-- UI roles
	surface = Color3.fromHex("FFFFFF"), -- cards and chips
	text = Color3.fromHex("2B2D33"), -- body text and titles
	textMuted = Color3.fromHex("6B7280"), -- secondary text; 4.8:1 on surface
	primary = Color3.fromHex("FF6A3D"), -- the one bright colour: DETONATE, charges, stars
	onPrimary = Color3.fromHex("2B2D33"), -- label on primary; white on this orange is only 2.8:1
	track = Color3.fromHex("E3E0D9"), -- empty dots and stars (decorative, exempt from contrast)
	-- World materials
	wood = Color3.fromHex("E9C99A"),
	brick = Color3.fromHex("E88F7E"),
	steel = Color3.fromHex("7D94B5"),
	ground = Color3.fromHex("F4F1EA"),
	target = Color3.fromHex("8FD6B4"),
	cafe = Color3.fromHex("F6D776"),
})

-- Type scale in Roblox UI pixels. Nothing a player must read is below `caption`.
Theme.textSize = table.freeze({
	title = 28,
	heading = 22,
	body = 18,
	caption = 14,
})

-- Spacing scale (pixels). Use these for padding and gaps.
Theme.space = table.freeze({
	xs = 4,
	sm = 8,
	md = 14,
	lg = 24,
})

Theme.radius = table.freeze({
	card = 20,
	pill = 1, -- UDim scale, fully round
})

-- Hard minimums the audit enforces on every device: the design system's floor, shared by
-- every game (packages/shared/Limits.luau).
Theme.min = Limits

Theme.luminance = Contrast.luminance
Theme.contrast = Contrast.ratio

-- Pairs the design relies on, checked by UiAudit.checkTheme.
Theme.pairs = table.freeze({
	{ "text", "surface", Theme.min.contrast },
	{ "textMuted", "surface", Theme.min.contrast },
	{ "onPrimary", "primary", Theme.min.contrast },
	{ "text", "ground", Theme.min.contrast },
})

function Theme.checkTheme()
	return Contrast.checkPairs(Theme.colour, Theme.pairs)
end

return table.freeze(Theme)
