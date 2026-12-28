-- Quests Tracker: the tracker window (flat style).
--
-- A header (collapse button, logo, settings gear) and, under it, the body
-- where the views put their cards. Collapsed, only the header shows.
-- Dragging the header moves the window. Both the collapsed state and the
-- position are saved per character.

local _, ns = ...
local L = ns.L

local Tracker = {}
ns.Tracker = Tracker

Tracker.WIDTH = 300
Tracker.HEADER_HEIGHT = 40

ns.CHAR_DEFAULTS.collapsed = false
-- ns.charDB.position = { point, relativePoint, x, y } once the player moves it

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
	Tracker.body:SetShown(not collapsed)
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
	end)

	local collapse = collapseButton(header)
	collapse:SetPoint("LEFT", 8, 0)
	collapse:SetScript("OnClick", function()
		Tracker.SetCollapsed(not ns.charDB.collapsed)
	end)
	frame.collapse = collapse

	logo(header):SetPoint("LEFT", collapse, "RIGHT", 10, 0)

	gearButton(header):SetPoint("RIGHT", -10, 0)

	-- Where the views put their content, under the header
	local body = CreateFrame("Frame", nil, frame)
	body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
	body:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -6)
	body:SetHeight(1)

	Tracker.frame, Tracker.header, Tracker.body = frame, header, body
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
