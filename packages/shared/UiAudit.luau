--[[
	Layout audit for a ScreenGui at the current viewport size. Returns a list of
	issues; an empty list means it passed. Works in Edit mode (StarterGui) and
	in Play mode (PlayerGui). The device matrix runner calls this once per
	device and orientation. See docs/display-testing.md.

	Rules (limits come from Kit.Limits unless you pass your own):
	  offscreen     a visible element reaches outside the screen
	  edge          something you tap is closer to the screen edge than limits.edge
	  text-size     text smaller than limits.text
	  text-fit      text is cut off (TextFits is false)
	  tap-size      a button is under limits.tap on either side
	  overlap       two tappable things overlap, or two cards overlap
	  contrast      text against the nearest solid background

	Skip a node: set the attribute AuditSkip to a comma list of rules (for
	example "contrast" on decorative empty stars) or to "all".
]]

local Contrast = require(script.Parent.Contrast)
local Limits = require(script.Parent.Limits)

local UiAudit = {}

local function isText(obj)
	return obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")
end

local function isTappable(obj)
	return obj:IsA("TextButton") or obj:IsA("ImageButton")
end

local function skips(obj, rule)
	local value = obj:GetAttribute("AuditSkip")
	if value == nil then
		return false
	end
	return value == "all" or string.find(value, rule, 1, true) ~= nil
end

-- True when the node and every ancestor up to the ScreenGui is visible and
-- not fully transparent as a CanvasGroup.
local function isShown(obj, root)
	local node = obj
	while node and node ~= root do
		if node:IsA("GuiObject") then
			if not node.Visible then
				return false
			end
			if node:IsA("CanvasGroup") and node.GroupTransparency >= 0.99 then
				return false
			end
		end
		node = node.Parent
	end
	return true
end

-- Colour behind a piece of text: the nearest ancestor with a solid fill.
local function backgroundOf(obj, root)
	local node = obj
	while node and node ~= root do
		if node:IsA("GuiObject") and node.BackgroundTransparency < 0.5 then
			return node.BackgroundColor3
		end
		node = node.Parent
	end
	return nil
end

local function rectOf(obj)
	local p, s = obj.AbsolutePosition, obj.AbsoluteSize
	return { x0 = p.X, y0 = p.Y, x1 = p.X + s.X, y1 = p.Y + s.Y }
end

local function overlaps(a, b)
	return a.x0 < b.x1 - 1 and b.x0 < a.x1 - 1 and a.y0 < b.y1 - 1 and b.y0 < a.y1 - 1
end

local function path(obj, root)
	local parts = {}
	local node = obj
	while node and node ~= root do
		table.insert(parts, 1, node.Name)
		node = node.Parent
	end
	return root.Name .. "." .. table.concat(parts, ".")
end

-- screen: Rect-like {x0,y0,x1,y1} that content must stay inside (the viewport
-- minus any inset you want to enforce). Defaults to the ScreenGui's own area.
-- limits: a table shaped like Kit.Limits; defaults to Kit.Limits.
function UiAudit.run(gui, screen, limits)
	limits = limits or Limits
	local issues = {}
	local function add(rule, obj, detail)
		table.insert(issues, { rule = rule, path = path(obj, gui), detail = detail })
	end

	local area = screen
		or {
			x0 = gui.AbsolutePosition.X,
			y0 = gui.AbsolutePosition.Y,
			x1 = gui.AbsolutePosition.X + gui.AbsoluteSize.X,
			y1 = gui.AbsolutePosition.Y + gui.AbsoluteSize.Y,
		}

	local tappable = {}
	local cards = {}
	local offscreen = {}

	for _, obj in gui:GetDescendants() do
		if obj:IsA("GuiObject") and isShown(obj, gui) then
			local r = rectOf(obj)
			local size = obj.AbsoluteSize

			if
				size.X > 0
				and size.Y > 0
				and (r.x0 < area.x0 - 1 or r.y0 < area.y0 - 1 or r.x1 > area.x1 + 1 or r.y1 > area.y1 + 1)
				and not skips(obj, "offscreen")
			then
				-- Report the top-most element only, not every child inside it.
				if not offscreen[obj.Parent] then
					add(
						"offscreen",
						obj,
						string.format(
							"%.0f,%.0f to %.0f,%.0f is outside %.0fx%.0f",
							r.x0,
							r.y0,
							r.x1,
							r.y1,
							area.x1 - area.x0,
							area.y1 - area.y0
						)
					)
				end
				offscreen[obj] = true
			end

			if isText(obj) and obj.Text ~= "" then
				local effective = obj.TextSize
				if effective < limits.text and not skips(obj, "text-size") then
					add("text-size", obj, string.format("%d px, minimum %d", effective, limits.text))
				end
				if not obj.TextFits and not skips(obj, "text-fit") then
					add("text-fit", obj, string.format('"%s" does not fit in %.0fx%.0f', obj.Text, size.X, size.Y))
				end
				local background = backgroundOf(obj, gui)
				if background and not skips(obj, "contrast") then
					local needed = if effective >= 24 then limits.contrastLarge else limits.contrast
					local ratio = Contrast.ratio(obj.TextColor3, background)
					if ratio < needed then
						add("contrast", obj, string.format("%.2f:1, needs %.1f:1", ratio, needed))
					end
				end
			end

			if isTappable(obj) and obj.Active then
				table.insert(tappable, { obj = obj, rect = r })
				if (size.X < limits.tap or size.Y < limits.tap) and not skips(obj, "tap-size") then
					add("tap-size", obj, string.format("%.0fx%.0f, minimum %d", size.X, size.Y, limits.tap))
				end
				local edge = limits.edge
				if
					(r.x0 < area.x0 + edge or r.y0 < area.y0 + edge or r.x1 > area.x1 - edge or r.y1 > area.y1 - edge)
					and not skips(obj, "edge")
				then
					add("edge", obj, string.format("within %d px of the screen edge", edge))
				end
			end

			-- Cards are the direct CanvasGroup children of the ScreenGui.
			if obj.Parent == gui and obj:IsA("CanvasGroup") and not skips(obj, "overlap") then
				table.insert(cards, { obj = obj, rect = r })
			end
		end
	end

	for i = 1, #tappable do
		for j = i + 1, #tappable do
			if overlaps(tappable[i].rect, tappable[j].rect) then
				add("overlap", tappable[i].obj, "overlaps " .. tappable[j].obj.Name)
			end
		end
	end
	for i = 1, #cards do
		for j = i + 1, #cards do
			if overlaps(cards[i].rect, cards[j].rect) then
				add("overlap", cards[i].obj, "overlaps " .. cards[j].obj.Name)
			end
		end
	end

	return issues
end

-- One-line summary per issue, for console output and reports.
function UiAudit.format(issues)
	local lines = {}
	for _, issue in issues do
		table.insert(lines, string.format("%s  %s  %s", issue.rule, issue.path, issue.detail))
	end
	return lines
end

return UiAudit
