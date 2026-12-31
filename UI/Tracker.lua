-- Quests Tracker: the tracker window (flat style).
--
-- A header (collapse button, logo, settings gear) and, under it, the list:
-- a scroll frame whose child (the body) holds the views' cards. The mouse
-- wheel scrolls the list when the cards don't fit. Collapsed, only the header
-- shows (saved per character). Where it is, how wide and how tall the list
-- can be are set in the game's Edit Mode (UI/EditMode.lua), per Edit Mode
-- layout: there, grips on the right edge, the bottom edge and the corner
-- resize it with the mouse.

local _, ns = ...
local L = ns.L

local Tracker = {}
ns.Tracker = Tracker

Tracker.DEFAULT_WIDTH = 300
Tracker.MIN_WIDTH = 220
Tracker.MAX_WIDTH = 500
Tracker.HEADER_HEIGHT = 40
Tracker.INSET = 4 -- room around the cards inside the list, for their frames
Tracker.ORNAMENT = 50 -- room on each side of the cards for a theme's ornaments (the elite wing, #79)
Tracker.MAP_ORNAMENT = 6 -- in the map's quest log: the cards take its width, an elite wing may be cut (#140)

-- The room on each side of the cards for ornaments now
function Tracker.Ornament()
	return Tracker.mapHost and Tracker.MAP_ORNAMENT or Tracker.ORNAMENT
end
Tracker.TABS_HEIGHT = 30 -- the views' tabs, under the header (UI/Views.lua fills them)
Tracker.GAP = 6 -- between the tabs and the list
Tracker.MIN_HEIGHT = 120 -- the shortest the list can be
Tracker.MAX_HEIGHT = 1000
Tracker.DEFAULT_HEIGHT = 500
Tracker.SCREEN_MARGIN = 20 -- kept free under the list, at the bottom of the screen
Tracker.SCROLL_STEP = 40
-- Where it starts, under the minimap (Edit Mode's "default position")
Tracker.DEFAULT_POSITION = { point = "TOPRIGHT", x = -90, y = -240 }

ns.CHAR_DEFAULTS.collapsed = false
-- ns.db.layouts[Edit Mode layout name] = { point, x, y, width, height }, once moved or resized
ns.DEFAULTS.layouts = {}

-- Pure helpers (tested) -------------------------------------------------------------

-- The list's height: what it shows of the cards, at most its maximum
function Tracker.ViewHeight(content, maximum)
	return math.max(0, math.min(content, maximum))
end

-- A scroll offset kept between the top and the last card
function Tracker.ClampScroll(offset, content, view)
	return math.max(0, math.min(offset, math.max(0, content - view)))
end

-- The list fades out at its edges (#57): at the bottom while there is more
-- below, at the top once scrolled down. Textures (backgrounds, frames, icons)
-- go through a gradient mask; text can't be masked, so each line gets an
-- alpha by how close it is to the edge.
Tracker.EDGE = 40 -- the height of the fading band, in pixels

-- How opaque something at height y is (screen coordinates, growing upwards),
-- in a list from top to bottom that fades at the top and/or the bottom
function Tracker.EdgeFade(y, top, bottom, fadeTop, fadeBottom, band)
	local alpha = 1
	if fadeBottom then
		alpha = math.min(alpha, (y - bottom) / band)
	end
	if fadeTop then
		alpha = math.min(alpha, (top - y) / band)
	end
	return math.max(0, math.min(1, alpha))
end

-- The list's maximum height, within the minimum and the room on screen
function Tracker.ClampHeight(height, room)
	return math.floor(math.max(Tracker.MIN_HEIGHT, math.min(height, math.max(Tracker.MIN_HEIGHT, room))) + 0.5)
end

-- Colors come from the theme in use (ns.T(), UI/Themes.lua)


-- A frame with a flat background and the rounded border, in the colors of a
-- theme's surface ({ bg, edge })
local function dress(frame, surface, edgeSize)
	ns.Themes.Dress(frame, surface, { tooltip = edgeSize })
end

-- A width within its limits
function Tracker.ClampWidth(width)
	return math.floor(math.max(Tracker.MIN_WIDTH, math.min(width, Tracker.MAX_WIDTH)) + 0.5)
end

-- The offsets that put a frame's anchor point where its edges are now, from
-- the same point of a parent of the given size (how Edit Mode saves places:
-- SetPoint(point, UIParent, point, x, y))
function Tracker.OffsetsFor(point, left, right, top, bottom, parentWidth, parentHeight)
	local x, y
	if point:find("LEFT") then
		x = left
	elseif point:find("RIGHT") then
		x = right - parentWidth
	else
		x = (left + right) / 2 - parentWidth / 2
	end
	if point:find("TOP") then
		y = top - parentHeight
	elseif point:find("BOTTOM") then
		y = bottom
	else
		y = (top + bottom) / 2 - parentHeight / 2
	end
	return math.floor(x + 0.5), math.floor(y + 0.5)
end

-- The same place anchored by the top edge: TOPLEFT, TOPRIGHT or TOP after the
-- horizontal side of the point given (Edit Mode can save LEFT, RIGHT or the
-- center). The list grows and shrinks downwards, so the header never moves.
function Tracker.TopPoint(point)
	if point:find("LEFT") then
		return "TOPLEFT"
	elseif point:find("RIGHT") then
		return "TOPRIGHT"
	end
	return "TOP"
end

-- The saved place and size of an Edit Mode layout (made empty the first time)
function Tracker.LayoutEntry(layouts, name)
	name = name or "?"
	layouts[name] = layouts[name] or {}
	return layouts[name]
end

-- Position ---------------------------------------------------------------------

-- What the tracker uses now: the active Edit Mode layout's entry (until Edit
-- Mode tells which, or without it, the defaults)
local current = {}

local function place(frame, saved)
	saved = saved or current
	local default = Tracker.DEFAULT_POSITION
	local point = saved.point or default.point
	frame:ClearAllPoints()
	frame:SetPoint(point, UIParent, point, saved.x or default.x, saved.y or default.y)
end

-- Collapse button: a red square with a minus (expanded) or a plus (collapsed),
-- drawn with two bars (the game's font has no proper minus sign)
-- Paints a collapse button in the colors of a theme's surface ({ bg, edge, glyph })
function Tracker.PaintCollapse(button, surface)
	dress(button, surface, 10)
	button.plus:SetColorTexture(unpack(surface.glyph))
	button.across:SetColorTexture(unpack(surface.glyph))
end

local function collapseButton(parent)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(26, 26)
	local across = button:CreateTexture(nil, "OVERLAY")
	across:SetSize(12, 3)
	across:SetPoint("CENTER")
	local down = button:CreateTexture(nil, "OVERLAY")
	down:SetSize(3, 12)
	down:SetPoint("CENTER")
	button.plus, button.across = down, across
	Tracker.PaintCollapse(button, ns.T().collapse)
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetColorTexture(1, 1, 1, 0.15)
	glow:SetPoint("TOPLEFT", 3, -3)
	glow:SetPoint("BOTTOMRIGHT", -3, 3)
	return button
end

Tracker.CollapseButton = collapseButton -- also for the views' section headers

-- The logo: our "Q" icon, then "uests" in cream and "Tracker" in gold
local function logo(parent)
	local q = parent:CreateTexture(nil, "ARTWORK")
	q:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\icon")
	q:SetSize(28, 28)
	local uests = parent:CreateFontString(nil, "ARTWORK")
	ns.Themes.SetFont(uests, 20)
	uests:SetText("uests")
	uests:SetPoint("BOTTOMLEFT", q, "BOTTOMRIGHT", -3, 3)
	local tracker = parent:CreateFontString(nil, "ARTWORK")
	ns.Themes.SetFont(tracker, 20)
	tracker:SetText("Tracker")
	tracker:SetPoint("BOTTOMLEFT", uests, "BOTTOMRIGHT", 6, 0)
	Tracker.logo = { first = uests, second = tracker }
	return q
end

local function gearButton(parent)
	local gear = CreateFrame("Button", nil, parent)
	gear:SetSize(24, 24)
	gear:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
	gear:SetHighlightTexture("Interface\\Buttons\\UI-OptionsButton")
	gear:GetHighlightTexture():SetBlendMode("ADD")
	gear:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(L.TRACKER_SETTINGS)
		GameTooltip:Show()
	end)
	gear:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	gear:SetScript("OnClick", function()
		if ns.OpenSettings then -- the settings page comes with its own issue
			ns.OpenSettings()
		end
	end)
	return gear
end

-- The details button (#59): lines while the cards show their details, arrows
-- pointing inwards while they're hidden. Saved per character (hideDetails).
ns.CHAR_DEFAULTS.hideDetails = false

local function paintDetails(button)
	local hidden = ns.charDB and ns.charDB.hideDetails
	button.glyph:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\" .. (hidden and "nodetails" or "details"))
end

function Tracker.SetDetailsHidden(hidden)
	ns.charDB.hideDetails = hidden == true
	if Tracker.details then
		paintDetails(Tracker.details)
	end
	if ns.Cards then
		ns.Cards.Redraw()
	end
end

local function detailsButton(parent)
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(24, 24)
	button.glyph = button:CreateTexture(nil, "ARTWORK")
	button.glyph:SetAllPoints()
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\circle")
	glow:SetAllPoints()
	glow:SetVertexColor(1, 1, 1, 0.12)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(ns.charDB.hideDetails and L.DETAILS_SHOW or L.DETAILS_HIDE)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	button:SetScript("OnClick", function(self)
		Tracker.SetDetailsHidden(not ns.charDB.hideDetails)
		self:GetScript("OnEnter")(self) -- the tooltip says the new action
	end)
	paintDetails(button)
	return button
end

-- The window ---------------------------------------------------------------------

-- The tabs' height: none while they're hidden (inside a dungeon, #62)
function Tracker.TabsHeight()
	return Tracker.tabsHidden and 0 or Tracker.TABS_HEIGHT
end

-- Hides the views' tabs (inside a dungeon there is only its view) or shows them
function Tracker.SetTabsHidden(hidden)
	hidden = hidden == true
	if Tracker.tabsHidden == hidden or not Tracker.tabs then
		Tracker.tabsHidden = hidden
		return
	end
	Tracker.tabsHidden = hidden
	Tracker.tabs:SetHeight(hidden and 0.001 or Tracker.TABS_HEIGHT)
	Tracker.tabs:SetShown(not hidden and not ns.charDB.collapsed)
	Tracker.Layout()
end

function Tracker.SetCollapsed(collapsed)
	if ns.Items and ns.Items.Busy() then -- an item button on show, in combat
		ns.Items.WhenFree("collapse", function()
			Tracker.SetCollapsed(collapsed)
		end)
		return
	end
	ns.charDB.collapsed = collapsed
	Tracker.frame.collapse.plus:SetShown(collapsed)
	Tracker.list:SetShown(not collapsed)
	Tracker.tabs:SetShown(not collapsed and not Tracker.tabsHidden)
	Tracker.Layout()
end

-- Room on screen for the list, from under the header to the bottom margin
local function room()
	local top = Tracker.frame:GetTop()
	if not top then
		return Tracker.MAX_HEIGHT -- not placed yet: no limit until it is
	end
	return top - Tracker.HEADER_HEIGHT - Tracker.TabsHeight() - Tracker.GAP - Tracker.SCREEN_MARGIN
end

local function maxHeight()
	local host = Tracker.mapHost
	if host then -- in the map's quest log (#140): all its height under the tabs
		return math.max(1, (host:GetHeight() or 0) - Tracker.TabsHeight() - Tracker.GAP - 4)
	end
	return Tracker.ClampHeight(current.height or Tracker.DEFAULT_HEIGHT, room())
end

-- The width of the header and the cards now; in the map's quest log, its
-- width, the cards' frames and ornaments inside it (#140)
function Tracker.Width()
	local host = Tracker.mapHost
	if host then
		return Tracker.MapWidth(host:GetWidth())
	end
	return Tracker.ClampWidth(current.width or Tracker.DEFAULT_WIDTH)
end

-- The cards' width in the map's quest log (pure): the log's, but the room
-- the cards' frames and ornaments take on each side
function Tracker.MapWidth(width)
	return math.max(Tracker.MIN_MAP_WIDTH, math.floor((width or 0) - (Tracker.INSET + Tracker.MAP_ORNAMENT) * 2))
end

local editing = false -- in Edit Mode: the list shows its whole height, and the grips
-- The width last given to the window. Kept here, not read back with GetWidth:
-- the game snaps sizes to pixels (300 can read 299.99), and comparing with
-- that redrew the cards forever.
local appliedWidth

-- Uses a layout's entry (Edit Mode: at login, on a layout change, when the
-- player moves or resizes the tracker)
function Tracker.SetLayout(entry)
	current = entry or {}
	if Tracker.frame then
		place(Tracker.frame)
		Tracker.Layout()
	end
end

-- Saves the window's place, where it is now, in a layout's entry (the one in
-- use when not given), anchored by its top edge after the horizontal side of
-- the point given (Edit Mode's, or the saved one)
function Tracker.SavePlace(point, saved)
	local frame = Tracker.frame
	saved = saved or current
	if not frame:GetTop() then
		return
	end
	point = Tracker.TopPoint(point or saved.point or Tracker.DEFAULT_POSITION.point)
	saved.point = point
	-- The window's edges are in its own scale; the screen's size, in UIParent's
	local scale = frame:GetScale()
	saved.x, saved.y = Tracker.OffsetsFor(point, frame:GetLeft(), frame:GetRight(), frame:GetTop(),
		frame:GetBottom(), UIParent:GetWidth() / scale, UIParent:GetHeight() / scale)
	place(frame, saved)
end

-- Sizes the list to its cards (body height), up to its maximum, and keeps the
-- scroll inside. Called by the views after they fill the body.
function Tracker.Layout()
	local list, body = Tracker.list, Tracker.body
	if not list then
		return
	end
	local width = Tracker.Width()
	if appliedWidth ~= width then
		appliedWidth = width
		Tracker.frame:SetWidth(width)
		body:SetWidth(width + (Tracker.INSET + Tracker.Ornament()) * 2)
		if ns.Cards then
			ns.Cards.Redraw() -- the cards take the new width (and call Layout again)
			return
		end
	end
	local content = body:GetHeight()
	local view = (editing or Tracker.mapHost) and maxHeight() or Tracker.ViewHeight(content, maxHeight())
	list:SetHeight(math.max(view, 1))
	list:SetVerticalScroll(Tracker.ClampScroll(list:GetVerticalScroll(), content, view))
	Tracker.FadeEdges()
	if Tracker.mapHost then -- in the map's quest log: the window on screen stays hidden
		return
	end
	-- The window covers header and list, so Edit Mode highlights all of it
	local collapsed = ns.charDB.collapsed
	Tracker.frame:SetHeight(Tracker.HEADER_HEIGHT
		+ (collapsed and 0 or Tracker.TabsHeight() + Tracker.GAP + math.max(view, 1)))
end

-- Fading the edges -------------------------------------------------------------------

local masked = setmetatable({}, { __mode = "k" }) -- textures that have the masks

-- Gives every texture under frame the two masks, and every text its alpha
local function fadeRegions(frame, top, bottom, fadeTop, fadeBottom)
	for _, region in ipairs({ frame:GetRegions() }) do
		local kind = region:GetObjectType()
		if kind == "Texture" and not masked[region] then
			masked[region] = true
			region:AddMaskTexture(Tracker.maskTop)
			region:AddMaskTexture(Tracker.maskBottom)
		elseif kind == "FontString" then
			local high, low = region:GetTop(), region:GetBottom()
			region:SetAlpha(high and low
				and Tracker.EdgeFade((high + low) / 2, top, bottom, fadeTop, fadeBottom, Tracker.EDGE) or 1)
		end
	end
	for _, child in ipairs({ frame:GetChildren() }) do
		fadeRegions(child, top, bottom, fadeTop, fadeBottom)
	end
end

-- Places the masks (out of the list when an edge has nothing past it) and fades the text
function Tracker.FadeEdges()
	local list, body = Tracker.list, Tracker.body
	if not (list and Tracker.maskBottom) then
		return
	end
	local scroll, view, content = list:GetVerticalScroll(), list:GetHeight(), body:GetHeight()
	local fadeTop, fadeBottom = scroll > 0.5, scroll < content - view - 0.5
	local band = Tracker.EDGE
	local maskTop, maskBottom = Tracker.maskTop, Tracker.maskBottom
	maskBottom:ClearAllPoints()
	maskBottom:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", -20, fadeBottom and 0 or -band)
	maskBottom:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", 20, fadeBottom and 0 or -band)
	maskTop:ClearAllPoints()
	maskTop:SetPoint("TOPLEFT", list, "TOPLEFT", -20, fadeTop and 0 or band)
	maskTop:SetPoint("TOPRIGHT", list, "TOPRIGHT", 20, fadeTop and 0 or band)
	local top, bottom = list:GetTop(), list:GetBottom()
	if top and bottom then
		fadeRegions(body, top, bottom, fadeTop, fadeBottom)
	end
end

local function scrollBy(delta)
	if ns.Items and ns.Items.Busy() then
		return -- an item button on show can't move in combat
	end
	local list = Tracker.list
	local content, view = Tracker.body:GetHeight(), list:GetHeight()
	list:SetVerticalScroll(Tracker.ClampScroll(list:GetVerticalScroll() - delta * Tracker.SCROLL_STEP, content, view))
	Tracker.FadeEdges()
end

-- Resizing in Edit Mode -------------------------------------------------------------
-- Grips on the right edge (width), the bottom edge (height) and the corner
-- (both). While dragging, the window's top left corner stays in place; when
-- done, its place is saved again from the layout's anchor point, as Edit
-- Mode would, and Tracker.onResized (set by UI/EditMode.lua) refreshes the
-- panel's sliders.

local grips = {}

local function startResize(grip)
	local frame = Tracker.frame
	local scale = frame:GetEffectiveScale()
	local x, y = GetCursorPosition()
	local left, top = frame:GetLeft(), frame:GetTop()
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
	local start = { x = x / scale, y = y / scale, width = Tracker.Width(), height = maxHeight() }
	grip:SetScript("OnUpdate", function()
		local nx, ny = GetCursorPosition()
		if grip.width then
			current.width = Tracker.ClampWidth(start.width + nx / scale - start.x)
		end
		if grip.height then
			current.height = Tracker.ClampHeight(start.height + start.y - ny / scale, room())
		end
		Tracker.Layout()
	end)
end

local function stopResize(grip)
	grip:SetScript("OnUpdate", nil)
	grip.dragging = false
	Tracker.SavePlace()
	Tracker.Layout()
	if Tracker.onResized then
		Tracker.onResized()
	end
end

-- A grip: a gold bar (a corner mark for both) with a dark outline, brighter
-- under the mouse, with a tooltip saying what it does
local function newGrip(frame, width, height)
	local grip = CreateFrame("Frame", nil, frame)
	grip.width, grip.height = width, height
	grip:SetFrameLevel(frame:GetFrameLevel() + 50) -- above Edit Mode's selection
	grip:EnableMouse(true)
	local marks = {}
	local function bar(w, h)
		local outline = grip:CreateTexture(nil, "ARTWORK")
		outline:SetColorTexture(0, 0, 0, 0.8)
		outline:SetSize(w + 2, h + 2)
		local mark = grip:CreateTexture(nil, "OVERLAY")
		mark:SetColorTexture(unpack(ns.T().grip.normal))
		mark:SetSize(w, h)
		marks[#marks + 1] = mark
		return outline, mark
	end
	local tip
	if width and height then
		grip:SetSize(20, 20)
		grip:SetPoint("BOTTOMRIGHT", 6, -6)
		-- an "L" turned around: the bottom right corner
		local o1, m1 = bar(14, 4)
		local o2, m2 = bar(4, 14)
		for _, t in ipairs({ o1, m1 }) do t:SetPoint("BOTTOMRIGHT", -3, 3) end
		for _, t in ipairs({ o2, m2 }) do t:SetPoint("BOTTOMRIGHT", -3, 3) end
		tip = L.EDIT_GRIP_SIZE
	elseif width then
		grip:SetPoint("TOPRIGHT", 7, -Tracker.HEADER_HEIGHT)
		grip:SetPoint("BOTTOMRIGHT", 7, 20)
		grip:SetWidth(12)
		local o, m = bar(4, 60)
		o:SetPoint("CENTER")
		m:SetPoint("CENTER")
		tip = L.EDIT_GRIP_WIDTH
	else
		grip:SetPoint("BOTTOMLEFT", 0, -7)
		grip:SetPoint("BOTTOMRIGHT", -20, -7)
		grip:SetHeight(12)
		local o, m = bar(60, 4)
		o:SetPoint("CENTER")
		m:SetPoint("CENTER")
		tip = L.EDIT_GRIP_HEIGHT
	end
	local function light(on)
		for _, mark in ipairs(marks) do
			mark:SetColorTexture(unpack(on and ns.T().grip.active or ns.T().grip.normal))
		end
	end
	grip:SetScript("OnEnter", function(self)
		light(true)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(tip)
		GameTooltip:Show()
	end)
	grip:SetScript("OnLeave", function(self)
		if not self.dragging then
			light(false)
		end
		GameTooltip:Hide()
	end)
	grip:SetScript("OnMouseDown", function(self, button)
		if button == "LeftButton" then
			self.dragging = true
			startResize(self)
		end
	end)
	grip:SetScript("OnMouseUp", function(self)
		stopResize(self)
		light(self:IsMouseOver())
	end)
	grip:Hide()
	grips[#grips + 1] = grip
	return grip
end

-- The tracker's size (setting scale), keeping its top left corner where it is
ns.DEFAULTS.scale = 1

function Tracker.ApplyScale()
	local frame = Tracker.frame
	if not frame then
		return
	end
	local old, new = frame:GetScale(), ns.db.scale
	if old == new then
		return
	end
	local left, top = frame:GetLeft(), frame:GetTop()
	frame:SetScale(new)
	if left and top then
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * old / new, top * old / new)
		Tracker.SavePlace()
	end
	Tracker.Layout()
end

function Tracker.IsEditing()
	return editing
end

-- Edit Mode entered or left (UI/EditMode.lua)
function Tracker.SetEditing(on)
	editing = on
	for _, grip in ipairs(grips) do
		grip:SetShown(on)
	end
	if Tracker.frame then
		Tracker.Layout()
	end
end

-- Paints the header in the theme in use (again when it changes)
function Tracker.Paint()
	local header = Tracker.header
	if not header then
		return
	end
	local theme = ns.T()
	dress(header, theme.header, 14)
	Tracker.PaintCollapse(Tracker.frame.collapse, theme.collapse)
	Tracker.logo.first:SetTextColor(unpack(theme.logo.first))
	Tracker.logo.second:SetTextColor(unpack(theme.logo.second))
	Tracker.gear:GetNormalTexture():SetVertexColor(unpack(theme.icon))
	Tracker.details.glyph:SetVertexColor(unpack(theme.icon))
	-- the details and settings buttons in squares (#135: headerButtons, the image of its box)
	local box = theme.headerButtons
	for _, button in ipairs({ Tracker.gear, Tracker.details }) do
		button.box = button.box or button:CreateTexture(nil, "BACKGROUND")
		button.box:SetAllPoints()
		button.box:SetShown(box ~= nil)
		if box then
			button.box:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\" .. box)
		end
		local icon = button == Tracker.gear and button:GetNormalTexture() or button.glyph
		icon:ClearAllPoints()
		icon:SetPoint("TOPLEFT", box and 4 or 0, box and -4 or 0)
		icon:SetPoint("BOTTOMRIGHT", box and -4 or 0, box and 4 or 0)
	end
end

ns.Themes.OnChange("Tracker", Tracker.Paint)

-- In the map's quest log (#140): the tracker itself, from its tabs down,
-- moves into host (over QuestMapFrame) and back. Never in combat: its item
-- buttons can't move then (UI/MapLog.lua waits for the end of it).
Tracker.MIN_MAP_WIDTH = 200

function Tracker.MoveTo(host)
	local tabs, list = Tracker.tabs, Tracker.list
	if not (tabs and list) or Tracker.mapHost == host then
		return
	end
	Tracker.mapHost = host
	tabs:SetParent(host)
	tabs:ClearAllPoints()
	local side = Tracker.INSET + Tracker.MAP_ORNAMENT
	tabs:SetPoint("TOPLEFT", host, "TOPLEFT", side, -4)
	tabs:SetPoint("TOPRIGHT", host, "TOPRIGHT", -side, -4)
	tabs:SetShown(not Tracker.tabsHidden)
	list:SetParent(host)
	list:ClearAllPoints() -- as wide as the log
	list:SetPoint("TOPLEFT", tabs, "BOTTOMLEFT", -side, -Tracker.GAP)
	list:SetPoint("TOPRIGHT", tabs, "BOTTOMRIGHT", side, -Tracker.GAP)
	list:SetShown(true) -- folded on screen or not, the log shows its quests
	Tracker.frame:Hide()
	Tracker.Layout()
	if ns.Views then
		ns.Views.Refresh() -- its tabs closer, its cards its width
	end
end

function Tracker.MoveBack()
	local tabs, list = Tracker.tabs, Tracker.list
	if not Tracker.mapHost then
		return
	end
	Tracker.mapHost = nil
	tabs:SetParent(Tracker.header)
	tabs:ClearAllPoints()
	tabs:SetPoint("TOPLEFT", Tracker.header, "BOTTOMLEFT", 0, 0)
	tabs:SetPoint("TOPRIGHT", Tracker.header, "BOTTOMRIGHT", 0, 0)
	list:SetParent(Tracker.frame)
	list:ClearAllPoints() -- with its room for the ornaments again
	list:SetPoint("TOPLEFT", tabs, "BOTTOMLEFT", -Tracker.INSET - Tracker.ORNAMENT, -Tracker.GAP)
	list:SetPoint("TOPRIGHT", tabs, "BOTTOMRIGHT", Tracker.INSET + Tracker.ORNAMENT, -Tracker.GAP)
	local collapsed = ns.charDB.collapsed
	tabs:SetShown(not collapsed and not Tracker.tabsHidden)
	list:SetShown(not collapsed)
	Tracker.frame:Show()
	Tracker.Layout()
	if ns.Views then
		ns.Views.Refresh()
	end
	if ns.Fade then
		ns.Fade.Apply() -- fading again, as before
	end
end

local function create()
	local frame = CreateFrame("Frame", "QuestsTrackerFrame", UIParent)
	frame:Hide()
	frame:SetSize(Tracker.DEFAULT_WIDTH, Tracker.HEADER_HEIGHT)
	frame:SetMovable(true)
	frame:SetClampedToScreen(true)
	frame:SetFrameStrata("MEDIUM")

	local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	header:SetPoint("TOPLEFT")
	header:SetPoint("TOPRIGHT")
	header:SetHeight(Tracker.HEADER_HEIGHT)
	header:EnableMouse(true)

	local collapse = collapseButton(header)
	collapse:SetPoint("LEFT", 8, 0)
	collapse:SetScript("OnClick", function()
		Tracker.SetCollapsed(not ns.charDB.collapsed)
	end)
	frame.collapse = collapse

	logo(header):SetPoint("LEFT", collapse, "RIGHT", 10, 0)

	local gear = gearButton(header)
	gear:SetPoint("RIGHT", -10, 0)
	Tracker.gear = gear
	Tracker.details = detailsButton(header)
	Tracker.details:SetPoint("RIGHT", gear, "LEFT", -8, 0)

	-- The list: a scroll frame (it clips what doesn't fit) a little wider than
	-- the header, so the cards' frames have room; its child, the body, is
	-- where the views put their cards
	local list = CreateFrame("ScrollFrame", nil, frame)
	-- The views' tabs: a child of the header, so they fade with it
	local tabs = CreateFrame("Frame", nil, header)
	tabs:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
	tabs:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
	tabs:SetHeight(Tracker.TABS_HEIGHT)
	Tracker.tabs = tabs

	list:SetPoint("TOPLEFT", tabs, "BOTTOMLEFT", -Tracker.INSET - Tracker.ORNAMENT, -Tracker.GAP)
	list:SetPoint("TOPRIGHT", tabs, "BOTTOMRIGHT", Tracker.INSET + Tracker.ORNAMENT, -Tracker.GAP)
	list:SetHeight(1)
	list:EnableMouseWheel(true)
	list:SetScript("OnMouseWheel", function(_, delta)
		scrollBy(delta)
	end)
	local body = CreateFrame("Frame", nil, list)
	body:SetSize(Tracker.DEFAULT_WIDTH + (Tracker.INSET + Tracker.ORNAMENT) * 2, 1)
	list:SetScrollChild(body)
	-- The masks of the fading edges: opaque past their band (clamped), clear at the edge
	local masks = {}
	for key, file in pairs({ maskTop = "fadeup", maskBottom = "fadedown" }) do
		local mask = list:CreateMaskTexture()
		mask:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\" .. file, "CLAMP", "CLAMP")
		mask:SetHeight(Tracker.EDGE)
		masks[key] = mask
	end
	Tracker.maskTop, Tracker.maskBottom = masks.maskTop, masks.maskBottom

	newGrip(frame, true, false)
	newGrip(frame, false, true)
	newGrip(frame, true, true)

	Tracker.frame, Tracker.header, Tracker.list, Tracker.body = frame, header, list, body
	Tracker.Paint()
	return frame
end

ns.RegisterEvent("PLAYER_LOGIN", "Tracker", function()
	local frame = create()
	frame:SetScale(ns.db.scale)
	place(frame)
	Tracker.SetCollapsed(ns.charDB.collapsed)
	frame:Show()
	if ns.Views then
		ns.Views.Refresh()
	end
	C_Timer.After(0, Tracker.Layout) -- again once the game has placed it (its room on screen)
end)
