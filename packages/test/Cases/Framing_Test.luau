-- Tests for ReplicatedStorage.Kit.Framing: the start zoom that keeps a scene on screen.
-- Contract (docs/portrait.md, docs/kit.md): the visible width at the chosen distance is at least the span
-- (unless clamped); narrower screens zoom out further; the result stays within [min, max].
return function(t)
	local Framing = require(game:GetService("ReplicatedStorage").Kit.Framing)
	local expect = t.expect

	local SPAN = 70 -- any game passes its own; the maths does not care which
	local FOV = 70 -- Roblox's default vertical field of view
	local MIN, MAX = 60, 128
	local LANDSCAPE = 852 / 393 -- iPhone 16 held sideways
	local PORTRAIT = 393 / 852 -- the same phone upright

	local function visibleWidth(distance, aspect)
		return 2 * distance * math.tan(math.rad(FOV / 2)) * aspect
	end

	-- Landscape already shows far more than a site needs at the minimum zoom.
	t.test("landscape phones keep the minimum zoom", function()
		expect.equal(Framing.startZoom(LANDSCAPE, FOV, MIN, MAX, SPAN), MIN)
	end)

	-- Upright, the same zoom would cut the target off, so it moves back.
	t.test("portrait phones zoom out", function()
		local zoom = Framing.startZoom(PORTRAIT, FOV, MIN, MAX, SPAN)
		expect.truthy(zoom > MIN + 20)
		-- By hand: 70 / (2 * tan(35 deg) * 393/852) = 70 / 0.646 = 108.4
		expect.near(zoom, 108.4, 0.5)
	end)

	-- The point of it: the chosen distance shows the whole site (when not clamped).
	t.test("the visible width covers the site", function()
		for _, aspect in { 0.45, 0.516, 0.6, 0.75 } do
			local zoom = Framing.startZoom(aspect, FOV, MIN, MAX, SPAN)
			expect.truthy(visibleWidth(zoom, aspect) >= SPAN - 1e-6)
		end
	end)

	-- A narrower screen never needs less distance than a wider one.
	t.test("zoom never decreases as the screen gets narrower", function()
		local previous = 0
		for _, aspect in { 3, 2, 1.5, 1, 0.75, 0.6, 0.5, 0.45 } do
			local zoom = Framing.startZoom(aspect, FOV, MIN, MAX, SPAN)
			expect.truthy(zoom >= previous)
			previous = zoom
		end
	end)

	-- Never past the camera's maximum zoom, even on an absurdly thin screen.
	t.test("clamps to the maximum", function()
		expect.equal(Framing.startZoom(0.1, FOV, MIN, MAX, SPAN), MAX)
	end)

	-- Never closer than the minimum, even on an ultra-wide screen.
	t.test("clamps to the minimum", function()
		expect.equal(Framing.startZoom(10, FOV, MIN, MAX, SPAN), MIN)
	end)

	-- Bad input (a viewport that reports 0 before it is laid out) must not give inf or nan.
	t.test("a zero or negative aspect gives the maximum", function()
		expect.equal(Framing.startZoom(0, FOV, MIN, MAX, SPAN), MAX)
		expect.equal(Framing.startZoom(-1, FOV, MIN, MAX, SPAN), MAX)
	end)

	-- A bigger site needs more distance.
	t.test("a wider span needs more distance", function()
		local small = Framing.startZoom(PORTRAIT, FOV, 0, 500, 50)
		local large = Framing.startZoom(PORTRAIT, FOV, 0, 500, 100)
		expect.truthy(large > small)
	end)

	-- A scene with no span is a bug in the caller, not something to guess at.
	t.test("a missing or non-positive span is rejected", function()
		expect.throws(function()
			Framing.startZoom(PORTRAIT, FOV, MIN, MAX, nil :: any)
		end)
		expect.throws(function()
			Framing.startZoom(PORTRAIT, FOV, MIN, MAX, 0)
		end)
	end)

	-- Height framing (#51)
	t.test("a taller thing needs the camera further back, and a bigger share of the screen needs it nearer", function()
		expect.truthy(Framing.distanceForHeight(66, FOV, 0.35) > Framing.distanceForHeight(33, FOV, 0.35))
		expect.truthy(Framing.distanceForHeight(66, FOV, 0.5) < Framing.distanceForHeight(66, FOV, 0.25))
	end)

	t.test("at the computed distance the thing fills exactly that share of the screen", function()
		local d = Framing.distanceForHeight(66, FOV, 0.4)
		local shown = 2 * d * math.tan(math.rad(FOV / 2)) -- studs the screen's height covers at that distance
		expect.near(66 / shown, 0.4, 1e-9)
	end)

	t.test("a bad height or share is rejected", function()
		expect.throws(function()
			Framing.distanceForHeight(0, FOV, 0.4)
		end)
		expect.throws(function()
			Framing.distanceForHeight(66, FOV, 0)
		end)
		expect.throws(function()
			Framing.distanceForHeight(66, FOV, 1.5)
		end)
	end)

	t.test("lifting moves a point down: above the target needs a positive lift, below it a negative one", function()
		expect.truthy(Framing.liftToPlace(0.05, 0.3, 100, FOV) > 0)
		expect.truthy(Framing.liftToPlace(0.6, 0.3, 100, FOV) < 0)
		expect.near(Framing.liftToPlace(0.3, 0.3, 100, FOV), 0, 1e-9)
	end)

	t.test("the lift is proportional to the move and to the distance", function()
		local near = Framing.liftToPlace(0.1, 0.3, 50, FOV)
		local far = Framing.liftToPlace(0.1, 0.3, 100, FOV)
		expect.near(far, near * 2, 1e-9)
		expect.near(Framing.liftToPlace(0.1, 0.5, 100, FOV), far * 2, 1e-9)
	end)
end
