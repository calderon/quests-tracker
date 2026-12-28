-- Quests Tracker: the tracker window (flat style).
--
-- A header (collapse button, logo, settings gear) and, under it, the list:
-- a scroll frame whose child (the body) holds the views' cards. The mouse
-- wheel scrolls the list when the cards don't fit; a grip under it drags the
-- list's height. Collapsed, only the header shows. Dragging the header moves
-- the window. The collapsed state, the position and the list's height are
-- saved per character.

local _, ns = ...
local L = ns.L

local Tracker = {}
ns.Tracker = Tracker

Tracker.WIDTH = 300
Tracker.HEADER_HEIGHT = 40
Tracker.INSET = 4 -- room around the cards inside the list, for their frames
Tracker.GAP = 6 -- between the header and the list
Tracker.GRIP_HEIGHT = 12
Tracker.MIN_HEIGHT = 120 -- the shortest the list can be dragged
Tracker.SCREEN_MARGIN = 20 -- kept free under the list, at the bottom of the screen
Tracker.SCROLL_STEP = 40

ns.CHAR_DEFAULTS.collapsed = false
-- ns.charDB.position = { point, relativePoint, x, y } once the player moves it
-- ns.charDB.listHeight = the list's height once the player drags the grip
-- (until then, down to the bottom of the screen)

-- Pure helpers (tested) -------------------------------------------------------------

-- The list's height: what it shows of the cards, at most its maximum
function Tracker.ViewHeight(content, maximum)
	return math.max(0, math.min(content, maximum))
end

-- A scroll offset kept between the top and the last card
function Tracker.ClampScroll(offset, content, view)
	return math.max(0, math.min(offset, math.max(0, content - view)))
end

-- A height dragged with the grip, within the minimum and the room on screen
function Tracker.ClampHeight(height, room)
	return math.floor(math.max(Tracker.MIN_HEIGHT, math.min(height, math.max(Tracker.MIN_HEIGHT, room))) + 0.5)
end

-- Flat style colors (prototype, docs/design/*-flat.png)
local GOLD = { 0.86, 0.66, 0.26 }
local HEADER_BG = { 0.17, 0.11, 0.06, 0.95 }
local BUTTON_RED = { 0.55, 0.11, 0.08, 1 }
local CREAM = { 1, 0.96, 0.88 }
local TITLE_GOLD = { 1, 0.82, 0.25 }

local WHITE = "Interface\\Buttons\\WHITE8x8"
local BORDER = "Interface\\Tooltips\\UI-Tooltip-Border"

-- A frame with a flat background and the rounded gold border
local function dress(frame, bg, edgeSize)
	frame:SetBackdrop({
		bgFile = WHITE,
		edgeFile = BORDER,
		edgeSize = edgeSize,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	frame:SetBackdropColor(unpack(bg))
	frame:SetBackdropBorderColor(unpack(GOLD))
end

-- Position ---------------------------------------------------------------------

local DEFAULT_POSITION = { "TOPRIGHT", "TOPRIGHT", -90, -240 } -- under the minimap

local function place(frame)
	local pos = ns.charDB.position or DEFAULT_POSITION
	frame:ClearAllPoints()
	frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
end

local function savePosition(frame)
	local point, _, relativePoint, x, y = frame:GetPoint(1)
	ns.charDB.position = { point, relativePoint, x, y }
end

-- Collapse button: a red square with a minus (expanded) or a plus (collapsed),
-- drawn with two bars (the game's font has no proper minus sign)
local function collapseButton(parent)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(26, 26)
	dress(button, BUTTON_RED, 10)
	local across = button:CreateTexture(nil, "OVERLAY")
	across:SetColorTexture(unpack(CREAM))
	across:SetSize(12, 3)
	across:SetPoint("CENTER")
	local down = button:CreateTexture(nil, "OVERLAY")
	down:SetColorTexture(unpack(CREAM))
	down:SetSize(3, 12)
	down:SetPoint("CENTER")
	button.plus = down
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetColorTexture(1, 1, 1, 0.15)
	glow:SetPoint("TOPLEFT", 3, -3)
	glow:SetPoint("BOTTOMRIGHT", -3, 3)
	return button
end

-- The logo: our "Q" icon, then "uests" in cream and "Tracker" in gold
local function logo(parent)
	local font = GameFontNormal:GetFont()
	local q = parent:CreateTexture(nil, "ARTWORK")
	q:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\icon")
	q:SetSize(28, 28)
	local uests = parent:CreateFontString(nil, "ARTWORK")
	uests:SetFont(font, 20, "")
	uests:SetTextColor(unpack(CREAM))
	uests:SetText("uests")
	uests:SetPoint("BOTTOMLEFT", q, "BOTTOMRIGHT", -3, 3)
	local tracker = parent:CreateFontString(nil, "ARTWORK")
	tracker:SetFont(font, 20, "")
	tracker:SetTextColor(unpack(TITLE_GOLD))
	tracker:SetText("Tracker")
	tracker:SetPoint("BOTTOMLEFT", uests, "BOTTOMRIGHT", 6, 0)
	return q
end

local function gearButton(parent)
	local gear = CreateFrame("Button", nil, parent)
	gear:SetSize(24, 24)
	gear:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
	gear:GetNormalTexture():SetVertexColor(unpack(TITLE_GOLD))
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

-- The window ---------------------------------------------------------------------

function Tracker.SetCollapsed(collapsed)
	ns.charDB.collapsed = collapsed
	local frame = Tracker.frame
	frame.collapse.plus:SetShown(collapsed)
	Tracker.list:SetShown(not collapsed)
	Tracker.grip:SetShown(not collapsed and not Tracker.IsLocked())
end

-- Whether the window is locked (the settings, #22, lock it): no grip then
function Tracker.IsLocked()
	return ns.charDB and ns.charDB.locked == true
end

-- Room on screen for the list, from under the header to the bottom margin
local function room()
	local top = Tracker.frame:GetTop()
	if not top then
		return Tracker.MIN_HEIGHT
	end
	return top - Tracker.HEADER_HEIGHT - Tracker.GAP - Tracker.GRIP_HEIGHT - Tracker.SCREEN_MARGIN
end

local function maxHeight()
	return Tracker.ClampHeight(ns.charDB.listHeight or room(), room())
end

-- Sizes the list to its cards (body height), up to its maximum, and keeps the
-- scroll inside. Called by the views after they fill the body.
function Tracker.Layout()
	local list, body = Tracker.list, Tracker.body
	if not list then
		return
	end
	local content = body:GetHeight()
	local view = Tracker.ViewHeight(content, maxHeight())
	list:SetHeight(math.max(view, 1))
	list:SetVerticalScroll(Tracker.ClampScroll(list:GetVerticalScroll(), content, view))
end

local function scrollBy(delta)
	local list = Tracker.list
	local content, view = Tracker.body:GetHeight(), list:GetHeight()
	list:SetVerticalScroll(Tracker.ClampScroll(list:GetVerticalScroll() - delta * Tracker.SCROLL_STEP, content, view))
end

-- The grip: drag it up or down to change the list's height
local function newGrip(frame)
	local grip = CreateFrame("Frame", nil, frame)
	grip:SetHeight(Tracker.GRIP_HEIGHT)
	grip:EnableMouse(true)
	local bar = grip:CreateTexture(nil, "ARTWORK")
	bar:SetColorTexture(unpack(GOLD))
	bar:SetSize(48, 3)
	bar:SetPoint("CENTER")
	bar:SetAlpha(0.6)
	grip:SetScript("OnEnter", function()
		bar:SetAlpha(1)
		GameTooltip:SetOwner(grip, "ANCHOR_BOTTOM")
		GameTooltip:SetText(L.TRACKER_RESIZE)
		GameTooltip:Show()
	end)
	grip:SetScript("OnLeave", function()
		if not grip.dragging then
			bar:SetAlpha(0.6)
		end
		GameTooltip:Hide()
	end)
	grip:SetScript("OnMouseDown", function(_, button)
		if button ~= "LeftButton" then
			return
		end
		local scale = frame:GetEffectiveScale()
		local _, y = GetCursorPosition()
		grip.dragging = { y = y / scale, height = Tracker.list:GetHeight() } -- from what it shows now
		grip:SetScript("OnUpdate", function()
			local _, now = GetCursorPosition()
			local start = grip.dragging
			ns.charDB.listHeight = Tracker.ClampHeight(start.height + (start.y - now / scale), room())
			Tracker.Layout()
		end)
	end)
	grip:SetScript("OnMouseUp", function()
		grip.dragging = nil
		grip:SetScript("OnUpdate", nil)
		bar:SetAlpha(0.6)
	end)
	return grip
end

local function create()
	local frame = CreateFrame("Frame", "QuestsTrackerFrame", UIParent)
	frame:Hide()
	frame:SetSize(Tracker.WIDTH, Tracker.HEADER_HEIGHT)
	frame:SetMovable(true)
	frame:SetClampedToScreen(true)
	frame:SetFrameStrata("MEDIUM")

	local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	header:SetPoint("TOPLEFT")
	header:SetPoint("TOPRIGHT")
	header:SetHeight(Tracker.HEADER_HEIGHT)
	dress(header, HEADER_BG, 14)
	header:EnableMouse(true)
	header:RegisterForDrag("LeftButton")
	header:SetScript("OnDragStart", function()
		frame:StartMoving()
	end)
	header:SetScript("OnDragStop", function()
		frame:StopMovingOrSizing()
		savePosition(frame)
		Tracker.Layout() -- the room on screen changed
	end)

	local collapse = collapseButton(header)
	collapse:SetPoint("LEFT", 8, 0)
	collapse:SetScript("OnClick", function()
		Tracker.SetCollapsed(not ns.charDB.collapsed)
	end)
	frame.collapse = collapse

	logo(header):SetPoint("LEFT", collapse, "RIGHT", 10, 0)

	gearButton(header):SetPoint("RIGHT", -10, 0)

	-- The list: a scroll frame (it clips what doesn't fit) a little wider than
	-- the header, so the cards' frames have room; its child, the body, is
	-- where the views put their cards
	local list = CreateFrame("ScrollFrame", nil, frame)
	list:SetPoint("TOPLEFT", header, "BOTTOMLEFT", -Tracker.INSET, -Tracker.GAP)
	list:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", Tracker.INSET, -Tracker.GAP)
	list:SetHeight(1)
	list:EnableMouseWheel(true)
	list:SetScript("OnMouseWheel", function(_, delta)
		scrollBy(delta)
	end)
	local body = CreateFrame("Frame", nil, list)
	body:SetSize(Tracker.WIDTH + Tracker.INSET * 2, 1)
	list:SetScrollChild(body)

	local grip = newGrip(frame)
	grip:SetPoint("TOPLEFT", list, "BOTTOMLEFT", Tracker.INSET, 0)
	grip:SetPoint("TOPRIGHT", list, "BOTTOMRIGHT", -Tracker.INSET, 0)

	Tracker.frame, Tracker.header, Tracker.list, Tracker.body, Tracker.grip = frame, header, list, body, grip
	return frame
end

ns.RegisterEvent("PLAYER_LOGIN", "Tracker", function()
	local frame = create()
	place(frame)
	Tracker.SetCollapsed(ns.charDB.collapsed)
	frame:Show()
	if ns.Cards then
		ns.Cards.Show(ns.Quests.All())
	end
end)
