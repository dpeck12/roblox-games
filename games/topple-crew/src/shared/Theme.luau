--[[
	Design tokens for Topple Crew: the single source of colour, type, space and
	shape. UI code reads roles from here, never hex or raw numbers. See
	docs/design-system.md. UiAudit checks the HUD against the minimums below.

	Colours are named by role (what they are for), not by look. World materials
	(wood, brick, steel...) are roles too, so art and UI share one palette.
]]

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

-- Hard minimums the audit enforces on every device.
Theme.min = table.freeze({
	text = 14, -- px, any text the player reads
	tap = 48, -- px, both sides of anything you tap
	contrast = 4.5, -- :1, text on its background
	contrastLarge = 3, -- :1, text at 24 px or more
	edge = 8, -- px between interactive UI and the screen edge
})

local function channel(c)
	return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end

function Theme.luminance(colour)
	return 0.2126 * channel(colour.R) + 0.7152 * channel(colour.G) + 0.0722 * channel(colour.B)
end

-- WCAG contrast ratio between two colours, 1 to 21.
function Theme.contrast(a, b)
	local la, lb = Theme.luminance(a), Theme.luminance(b)
	local hi, lo = math.max(la, lb), math.min(la, lb)
	return (hi + 0.05) / (lo + 0.05)
end

-- Pairs the design relies on, checked by UiAudit.checkTheme.
Theme.pairs = table.freeze({
	{ "text", "surface", Theme.min.contrast },
	{ "textMuted", "surface", Theme.min.contrast },
	{ "onPrimary", "primary", Theme.min.contrast },
	{ "text", "ground", Theme.min.contrast },
})

function Theme.checkTheme()
	local issues = {}
	for _, pair in Theme.pairs do
		local ratio = Theme.contrast(Theme.colour[pair[1]], Theme.colour[pair[2]])
		if ratio < pair[3] then
			table.insert(issues, string.format("%s on %s is %.2f:1, needs %.1f:1", pair[1], pair[2], ratio, pair[3]))
		end
	end
	return issues
end

return table.freeze(Theme)
