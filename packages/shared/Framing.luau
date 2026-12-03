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

-- Distance (studs) from the camera at which something `height` studs tall fills `fraction` of the screen's height
-- (0 to 1), for a vertical field of view in degrees. Tall things need the camera further back than the width
-- alone says: a 66-stud tower cut off at the top of the screen at the start distance (3 Dec 2026, #51).
function Framing.distanceForHeight(height: number, verticalFovDegrees: number, fraction: number): number
	assert(
		height > 0 and fraction > 0 and fraction <= 1,
		"Framing.distanceForHeight needs a height and a fraction in (0, 1]"
	)
	return height / (2 * math.tan(math.rad(verticalFovDegrees / 2)) * fraction)
end

-- Studs to raise the camera (and so what it looks at) to move a point on screen down to `targetY`. `screenY` is where
-- the point is now (0 is the top of the screen, 1 the bottom) and `distance` how far it is from the camera. A point
-- already below `targetY` gives a negative number (lower the camera). Raising the camera moves the picture down.
function Framing.liftToPlace(screenY: number, targetY: number, distance: number, verticalFovDegrees: number): number
	local studsPerScreen = 2 * distance * math.tan(math.rad(verticalFovDegrees / 2))
	return (targetY - screenY) * studsPerScreen
end

return table.freeze(Framing)
