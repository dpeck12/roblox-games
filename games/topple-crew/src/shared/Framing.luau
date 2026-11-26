--[[
	Camera framing: how far back to start so the whole site is on screen.

	A site is about SITE_SPAN studs wide on screen: the tower at one end and the
	target zone (up to 56 studs out) at the other, with the camera looking along
	the site so the screen's horizontal axis runs tower to target. Roblox's field
	of view is vertical, so the same distance shows about 2.7 times more width on a
	landscape phone than on one held upright (portrait). Without this, holding the
	phone upright cuts the target zone off. See docs/portrait.md.
]]

local Framing = {}

Framing.SITE_SPAN = 70 -- studs across the screen a site needs, with a margin

-- Distance (studs) to start the camera from the player for a viewport of the given
-- aspect ratio (width / height) and vertical field of view in degrees, clamped to
-- [minZoom, maxZoom]. A non-positive aspect returns maxZoom (show more, not less).
function Framing.startZoom(aspect, verticalFovDegrees, minZoom, maxZoom, span)
	if aspect <= 0 then
		return maxZoom
	end
	span = span or Framing.SITE_SPAN
	local tanHalfHorizontal = math.tan(math.rad(verticalFovDegrees / 2)) * aspect
	return math.clamp(span / (2 * tanHalfHorizontal), minZoom, maxZoom)
end

return table.freeze(Framing)
