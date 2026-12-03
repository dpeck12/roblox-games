--!strict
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
	disabled = Color3.fromHex("E3E0D9"), -- a control that cannot be used now; its label is `text` (10:1), not a faded one
	-- The chunky game HUD (2 Dec 2026: white pills looked "like a PowerPoint"): deep navy panels, a darker lip and
	-- outline, one orange accent, gold stars. Text on a panel is `onPanel` or `onPanelMuted`, never `text`.
	panel = Color3.fromHex("222B45"), -- status chip, contract line and results card
	panelLip = Color3.fromHex("121829"), -- the solid edge under a panel and the outline round it
	onPanel = Color3.fromHex("FFFFFF"), -- titles and status text on a panel
	onPanelMuted = Color3.fromHex("C9D0E6"), -- secondary text on a panel
	trackOnPanel = Color3.fromHex("465177"), -- empty charge dots and stars on a panel (decorative)
	primaryLip = Color3.fromHex("B8431B"), -- the darker edge under the orange DETONATE button
	disabledOnPanel = Color3.fromHex("4A5578"), -- DETONATE when it cannot be pressed yet: slate, with a white label (the pale grey looked dead)
	star = Color3.fromHex("FFC83D"), -- earned stars
	-- World materials
	wood = Color3.fromHex("E9C99A"),
	brick = Color3.fromHex("E88F7E"),
	steel = Color3.fromHex("7D94B5"),
	ground = Color3.fromHex("F4F1EA"),
	target = Color3.fromHex("8FD6B4"),
	cafe = Color3.fromHex("F6D776"),
	-- World effects and edges
	targetEdge = Color3.fromHex("1F8A68"), -- the ring around the target zone: 3.8:1 on the ground, the thing you aim at
	dust = Color3.fromHex("C4BDB0"), -- dust clouds: warm grey, visible on the pale ground (the ground colour itself vanishes)
	-- Scenery: soft, low-contrast, so it frames the site without competing with the tower and the target
	lawn = Color3.fromHex("B9DCA0"), -- the grass around the site's pale pad
	curb = Color3.fromHex("D9D3C4"), -- the low edge of the pad
	tile = Color3.fromHex("E9E3D3"), -- every other 20-stud cell of the pad: a quiet checkerboard
	paving = Color3.fromHex("DDD5C2"), -- the grid of lines on the pad: scale without noise, still visible from the far camera
	dirt = Color3.fromHex("D8C9AE"), -- the foundation under the tower
	crate = Color3.fromHex("C9A26B"), -- crates on the pad's edge, deeper than the tower's wood so they never read as tower
	hill = Color3.fromHex("A3D08C"), -- near hills
	hillFar = Color3.fromHex("B5D6D0"), -- every other hill, paler and bluer so the ring has depth
	leaf = Color3.fromHex("6DB87F"),
	leafAlt = Color3.fromHex("88C77A"),
	trunk = Color3.fromHex("B98B66"),
	hillMist = Color3.fromHex("C4DCE6"), -- the far ring of hills: pale blue, as distant land looks
	pine = Color3.fromHex("4E9E6B"), -- pine canopies, deeper than the round trees
	pineAlt = Color3.fromHex("3F8E62"),
	bush = Color3.fromHex("5FAE74"),
	petal1 = Color3.fromHex("F4A6B8"), -- flowers: pink, yellow, white, lilac
	petal2 = Color3.fromHex("FFD866"),
	petal3 = Color3.fromHex("FFFFFF"),
	petal4 = Color3.fromHex("C7A8F0"),
	water = Color3.fromHex("8CCBE6"), -- ponds
	cloud = Color3.fromHex("FFFFFF"),
	town1 = Color3.fromHex("DDE3EE"), -- distant buildings: three pale, cool-to-warm tones
	town2 = Color3.fromHex("F0DDC8"),
	town3 = Color3.fromHex("CFE3DE"),
})

-- Type scale in Roblox UI pixels. Nothing a player must read is below `caption`.
Theme.textSize = table.freeze({
	title = 28,
	heading = 22,
	body = 18,
	chip = 16, -- the status chip: smaller than body so the bar stays slim
	caption = 14,
})

-- Spacing scale (pixels). Use these for padding and gaps.
Theme.space = table.freeze({
	xs = 4,
	sm = 8,
	md = 14,
	lg = 24,
})

-- Motion: how long and how each kind of UI change animates. Quick for changes, pop for things arriving,
-- pulse for "press this" (slow, repeating). Build a TweenInfo from these, never write durations in UI code.
Theme.motion = table.freeze({
	quick = table.freeze({ time = 0.2, style = Enum.EasingStyle.Quad, direction = Enum.EasingDirection.Out }),
	pop = table.freeze({ time = 0.25, style = Enum.EasingStyle.Back, direction = Enum.EasingDirection.Out }),
	pulse = table.freeze({ time = 0.6, style = Enum.EasingStyle.Sine, direction = Enum.EasingDirection.InOut }),
})

-- Elevation: a card sits on a solid lip, `offset` pixels of it showing under the card (a chunky, button-like
-- edge, not a soft shadow). `lipTransparency` 0 is fully solid.
Theme.elevation = table.freeze({
	offset = 6,
	lipTransparency = 0,
})

-- Outline round cards and buttons, in pixels.
Theme.stroke = table.freeze({
	card = 3,
	button = 4,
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
local PAIRS: { { any } } = {
	{ "text", "surface", Theme.min.contrast },
	{ "textMuted", "surface", Theme.min.contrast },
	{ "onPrimary", "primary", Theme.min.contrast },
	{ "text", "ground", Theme.min.contrast },
	-- The HUD panels: everything readable on a panel, the orange accent against it, and the gold stars
	{ "onPanel", "panel", Theme.min.contrast },
	{ "onPanelMuted", "panel", Theme.min.contrast },
	{ "onPanel", "disabledOnPanel", Theme.min.contrast }, -- the disabled DETONATE's white label
	{ "primary", "panel", 3 },
	{ "star", "panel", 3 },
	{ "trackOnPanel", "panel", 1.5 },
	-- A disabled control must still be readable: its label is the only thing saying what it is.
	{ "text", "disabled", Theme.min.contrast },
	-- Things in the world a player must see (3:1 is the floor for non-text graphics). The target ring is what
	-- you aim at; dust and the café are held to a lower bar because they are shaded and moving or shaped.
	{ "targetEdge", "ground", 3 },
	{ "dust", "ground", 1.5 },
	{ "brick", "ground", 2 },
	{ "steel", "ground", 2.5 },
	-- Scenery: the pad must stand out from the lawn (it is where play happens), and the tower's materials must
	-- not disappear into the hills and buildings behind them. Held to a low floor: these are backdrops.
	{ "ground", "lawn", 1.15 },
	{ "tile", "ground", 1.05 }, -- a checkerboard you notice but do not read
	{ "paving", "ground", 1.1 }, -- visible as a grid from the far camera (1.05 was too faint), never louder than the target
	{ "brick", "dirt", 1.3 }, -- the tower's base must stand out from its foundation
	{ "brick", "hill", 1.3 },
	{ "brick", "town1", 1.3 },
	{ "wood", "hill", 1.1 },
}
Theme.pairs = table.freeze(PAIRS)

function Theme.checkTheme()
	return Contrast.checkPairs(Theme.colour, Theme.pairs)
end

return table.freeze(Theme)
