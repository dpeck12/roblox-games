-- Tests for ReplicatedStorage.Shared.Framing: the start zoom that keeps the whole site on screen.
-- Contract (docs/portrait.md): the visible width at the chosen distance is at least the site's span
-- (unless clamped); narrower screens zoom out further; the result stays within [min, max].
return function(t)
	local Framing = require(game:GetService("ReplicatedStorage").Shared.Framing)
	local expect = t.expect

	local FOV = 70 -- Roblox's default vertical field of view
	local MIN, MAX = 60, 128
	local LANDSCAPE = 852 / 393 -- iPhone 16 held sideways
	local PORTRAIT = 393 / 852 -- the same phone upright

	local function visibleWidth(distance, aspect)
		return 2 * distance * math.tan(math.rad(FOV / 2)) * aspect
	end

	-- Landscape already shows far more than a site needs at the minimum zoom.
	t.test("landscape phones keep the minimum zoom", function()
		expect.equal(Framing.startZoom(LANDSCAPE, FOV, MIN, MAX), MIN)
	end)

	-- Upright, the same zoom would cut the target off, so it moves back.
	t.test("portrait phones zoom out", function()
		local zoom = Framing.startZoom(PORTRAIT, FOV, MIN, MAX)
		expect.truthy(zoom > MIN + 20)
		-- By hand: 70 / (2 * tan(35 deg) * 393/852) = 70 / 0.646 = 108.4
		expect.near(zoom, 108.4, 0.5)
	end)

	-- The point of it: the chosen distance shows the whole site (when not clamped).
	t.test("the visible width covers the site", function()
		for _, aspect in { 0.45, 0.516, 0.6, 0.75 } do
			local zoom = Framing.startZoom(aspect, FOV, MIN, MAX)
			expect.truthy(visibleWidth(zoom, aspect) >= Framing.SITE_SPAN - 1e-6)
		end
	end)

	-- A narrower screen never needs less distance than a wider one.
	t.test("zoom never decreases as the screen gets narrower", function()
		local previous = 0
		for _, aspect in { 3, 2, 1.5, 1, 0.75, 0.6, 0.5, 0.45 } do
			local zoom = Framing.startZoom(aspect, FOV, MIN, MAX)
			expect.truthy(zoom >= previous)
			previous = zoom
		end
	end)

	-- Never past the camera's maximum zoom, even on an absurdly thin screen.
	t.test("clamps to the maximum", function()
		expect.equal(Framing.startZoom(0.1, FOV, MIN, MAX), MAX)
	end)

	-- Never closer than the minimum, even on an ultra-wide screen.
	t.test("clamps to the minimum", function()
		expect.equal(Framing.startZoom(10, FOV, MIN, MAX), MIN)
	end)

	-- Bad input (a viewport that reports 0 before it is laid out) must not give inf or nan.
	t.test("a zero or negative aspect gives the maximum", function()
		expect.equal(Framing.startZoom(0, FOV, MIN, MAX), MAX)
		expect.equal(Framing.startZoom(-1, FOV, MIN, MAX), MAX)
	end)

	-- A bigger site needs more distance.
	t.test("a wider span needs more distance", function()
		local small = Framing.startZoom(PORTRAIT, FOV, 0, 500, 50)
		local large = Framing.startZoom(PORTRAIT, FOV, 0, 500, 100)
		expect.truthy(large > small)
	end)

	-- The widest site (target 44 studs out, radius 12, plus half the tower) fits in the span.
	t.test("the span covers the widest site", function()
		local widest = 44 + 12 + 6
		expect.truthy(Framing.SITE_SPAN >= widest)
	end)
end
