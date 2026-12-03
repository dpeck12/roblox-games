--!strict
--[[
	The hard minimums every game's UI must meet on every device, enforced by UiAudit
	and the device matrix. They are the design system's floor, not a game's taste:
	change them here, for all games, with a reason.
]]

return table.freeze({
	text = 14, -- px, any text the player reads
	tap = 48, -- px, both sides of anything you tap
	contrast = 4.5, -- :1, text on its background
	contrastLarge = 3, -- :1, text at 24 px or more
	edge = 8, -- px between interactive UI and the screen edge
})
