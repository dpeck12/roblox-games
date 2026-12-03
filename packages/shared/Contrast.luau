--!strict
--[[
	Colour contrast maths (WCAG), shared by every game's design tokens and by UiAudit.
	Pure functions, no services, so they are unit tested (Contrast_Test).
]]

local Contrast = {}

local function channel(c: number): number
	return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end

-- Relative luminance of a Color3: 0 (black) to 1 (white).
function Contrast.luminance(colour: Color3): number
	return 0.2126 * channel(colour.R) + 0.7152 * channel(colour.G) + 0.0722 * channel(colour.B)
end

-- WCAG contrast ratio between two colours, 1 to 21. Order does not matter.
function Contrast.ratio(a: Color3, b: Color3): number
	local la, lb = Contrast.luminance(a), Contrast.luminance(b)
	local hi, lo = math.max(la, lb), math.min(la, lb)
	return (hi + 0.05) / (lo + 0.05)
end

-- Checks colour pairs a design relies on. `colours` is a table of role -> Color3 and
-- `pairs` a list of { foregroundRole, backgroundRole, minimumRatio }. Returns a list of
-- readable problems, empty when every pair passes.
function Contrast.checkPairs(colours: { [string]: Color3 }, pairs: { { any } }): { string }
	local issues: { string } = {}
	for _, pair in pairs do
		local foreground, background = colours[pair[1]], colours[pair[2]]
		if not foreground or not background then
			table.insert(issues, `{pair[1]} on {pair[2]}: a colour is not defined`)
			continue
		end
		local ratio = Contrast.ratio(foreground, background)
		if ratio < pair[3] then
			table.insert(issues, string.format("%s on %s is %.2f:1, needs %.1f:1", pair[1], pair[2], ratio, pair[3]))
		end
	end
	return issues
end

return table.freeze(Contrast)
