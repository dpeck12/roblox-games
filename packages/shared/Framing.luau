--!strict
--[[
	Camera framing: how far back to start so everything that matters is on screen.

	`span` is how many studs across the screen the scene needs (Topple Crew:
	Config.SITE_SPAN, the tower at one end and the farthest target zone at the other).
	Roblox's field of view is vertical, so the same distance shows about 2.7 times more
	width on a landscape phone than on one held upright (portrait). Without this,
	holding the phone upright cuts the scene off. See docs/portrait.md and docs/kit.md.
]]

local Framing = {}

-- Distance (studs) to start the camera from the player for a viewport of the given
-- aspect ratio (width / height) and vertical field of view in degrees, clamped to
-- [minZoom, maxZoom], to fit `span` studs across the screen. A non-positive aspect
-- returns maxZoom (show more, not less).
function Framing.startZoom(
	aspect: number,
	verticalFovDegrees: number,
	minZoom: number,
	maxZoom: number,
	span: number
): number
	if aspect <= 0 then
		return maxZoom
	end
	assert(span and span > 0, "Framing.startZoom needs a span in studs")
	local tanHalfHorizontal = math.tan(math.rad(verticalFovDegrees / 2)) * aspect
	return math.clamp(span / (2 * tanHalfHorizontal), minZoom, maxZoom)
end

return table.freeze(Framing)
