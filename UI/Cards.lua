-- Quests Tracker: quest cards (flat style).
--
-- One card per quest: background by difficulty, "[level] Title" ("[levelM]"
-- for dungeon quests), a colored border for dungeon and tracked quests, its objectives (done ones dimmed),
-- "Ready to turn in" once complete, and two buttons: the eye (track /
-- untrack, lit while tracked) and the X (abandon, after a confirmation).
-- With Spoken Quests, a speaker on the right of the title (UI/Speaker.lua).
-- Cards.ShowRows(rows) stacks cards and section headers in the tracker's
-- body; the views (UI/Views.lua) decide which quests, in what order.

local _, ns = ...
local L = ns.L

local Cards = {}
ns.Cards = Cards

local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"

Cards.GAP = 8 -- between cards
local PAD = 14 -- inside a card, left and right
local BUTTON = 26

local CREAM = { 1, 0.96, 0.88 }
local DARK_TEXT = { 0.25, 0.16, 0.06 }
local GOLD = { 0.86, 0.66, 0.26 }
local EDGE = { 0.55, 0.5, 0.45 }

-- Flat style per difficulty (prototype, docs/design/states-flat.png):
-- background, title and text colors
Cards.STYLES = {
	impossible = { bg = { 0.42, 0.10, 0.07 }, title = { 1, 0.72, 0.62 }, text = CREAM },
	verydifficult = { bg = { 0.63, 0.26, 0.07 }, title = { 1, 0.82, 0.62 }, text = CREAM },
	difficult = { bg = { 0.88, 0.72, 0.22 }, title = { 0.17, 0.10, 0.03 }, text = DARK_TEXT, light = true },
	standard = { bg = { 0.17, 0.33, 0.12 }, title = { 0.62, 0.95, 0.50 }, text = CREAM },
	trivial = { bg = { 0.37, 0.35, 0.33 }, title = { 0.88, 0.88, 0.88 }, text = { 0.92, 0.92, 0.92 } },
}

-- The card's border color (updated design, #41): green for dungeon quests,
-- light for tracked ones, light green for a tracked dungeon quest; nil for
-- the rest (the usual thin grey one)
Cards.FRAMES = {
	dungeon = { 0.25, 0.85, 0.40 },
	tracked = { 1, 0.97, 0.90 },
	trackedDungeon = { 0.65, 1, 0.70 },
}


function Cards.FrameColor(quest)
	if quest.dungeon and quest.tracked then
		return Cards.FRAMES.trackedDungeon
	elseif quest.dungeon then
		return Cards.FRAMES.dungeon
	elseif quest.tracked then
		return Cards.FRAMES.tracked
	end
	return nil
end

-- "[30] Title", "[28M] Title" for a dungeon quest
function Cards.Title(quest)
	return ("[%d%s] %s"):format(quest.level, quest.dungeon and "M" or "", quest.title)
end

-- The lines under the title: the objectives, or one line once it is complete
-- or failed. Each { text, done }.
function Cards.Lines(quest)
	if quest.failed then
		return { { text = L.CARD_FAILED, done = false } }
	elseif quest.complete then
		return { { text = L.CARD_READY, done = false } }
	end
	return quest.objectives
end

-- Actions ------------------------------------------------------------------------

local function log()
	return C_QuestLog or {}
end

local function toggleTrack(questID)
	if log().GetQuestWatchType and log().GetQuestWatchType(questID) ~= nil then
		log().RemoveQuestWatch(questID)
	else
		log().AddQuestWatch(questID)
	end
end

local function canAbandon(questID)
	local api = log()
	return api.SetSelectedQuest ~= nil and api.SetAbandonQuest ~= nil and api.AbandonQuest ~= nil
		and (api.CanAbandonQuest == nil or api.CanAbandonQuest(questID) == true)
end

local function abandonNow(questID)
	local api = log()
	local old = api.GetSelectedQuest and api.GetSelectedQuest()
	api.SetSelectedQuest(questID)
	api.SetAbandonQuest()
	api.AbandonQuest()
	if old and old ~= questID and old ~= 0 then
		api.SetSelectedQuest(old)
	end
end

-- Our own confirmation (the game's StaticPopup would be tainted by an addon
-- opening it): "Abandon «title»?" with Abandon and Cancel
local dialog

local function buildDialog()
	dialog = CreateFrame("Frame", "QuestsTrackerAbandonDialog", UIParent, "BackdropTemplate")
	dialog:SetSize(320, 110)
	dialog:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
	dialog:SetFrameStrata("DIALOG")
	dialog:EnableMouse(true)
	dialog:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	dialog.text = dialog:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	dialog.text:SetPoint("TOP", 0, -22)
	dialog.text:SetWidth(280)
	local yes = CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
	yes:SetSize(120, 24)
	yes:SetPoint("BOTTOMRIGHT", dialog, "BOTTOM", -6, 18)
	yes:SetText(L.CARD_ABANDON)
	yes:SetScript("OnClick", function()
		dialog:Hide()
		abandonNow(dialog.questID)
	end)
	local no = CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
	no:SetSize(120, 24)
	no:SetPoint("BOTTOMLEFT", dialog, "BOTTOM", 6, 18)
	no:SetText(L.CANCEL)
	no:SetScript("OnClick", function()
		dialog:Hide()
	end)
	table.insert(UISpecialFrames, "QuestsTrackerAbandonDialog") -- Escape closes it
	dialog:Hide()
end

local function confirmAbandon(quest)
	if not dialog then
		buildDialog()
	end
	dialog.questID = quest.id
	dialog.text:SetText(L.CARD_ABANDON_CONFIRM:format(quest.title))
	dialog:Show()
end

-- Building a card ------------------------------------------------------------------

local function tooltip(button, text)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(type(text) == "function" and text(self) or text)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
end

-- A round button: a filled circle, a ring and a glyph on top
local function roundButton(parent, glyph)
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(BUTTON, BUTTON)
	button.fill = button:CreateTexture(nil, "BACKGROUND")
	button.fill:SetTexture(MEDIA .. "circle")
	button.fill:SetAllPoints()
	button.ring = button:CreateTexture(nil, "BORDER")
	button.ring:SetTexture(MEDIA .. "ring")
	button.ring:SetAllPoints()
	button.glyph = button:CreateTexture(nil, "ARTWORK")
	button.glyph:SetTexture(MEDIA .. glyph)
	button.glyph:SetPoint("CENTER")
	button.glyph:SetSize(BUTTON * 0.62, BUTTON * 0.62)
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetTexture(MEDIA .. "circle")
	glow:SetAllPoints()
	glow:SetVertexColor(1, 1, 1, 0.15)
	return button
end

local function newCard(parent)
	local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	-- The background stops inside the rounded border's corners (ns.Border)
	card:SetBackdrop({ bgFile = WHITE, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
	card.border = ns.Border.Add(card)

	-- A click on the card (not on its buttons) shows the quest's details
	card:EnableMouse(true)
	card.glow = card:CreateTexture(nil, "BORDER") -- shown by hand: a frame has no automatic highlight
	card.glow:SetColorTexture(1, 1, 1, 0.06)
	card.glow:SetPoint("TOPLEFT", 3, -3)
	card.glow:SetPoint("BOTTOMRIGHT", -3, 3)
	card.glow:Hide()
	card:SetScript("OnEnter", function(self)
		self.glow:Show()
	end)
	card:SetScript("OnLeave", function(self)
		self.glow:Hide()
	end)
	card:SetScript("OnMouseUp", function(self, button)
		if button == "LeftButton" and self:IsMouseOver() and self.quest and ns.Details then
			ns.Details.Open(self.quest.id)
		end
	end)


	local font = GameFontNormal:GetFont()
	card.title = card:CreateFontString(nil, "ARTWORK")
	card.title:SetFont(font, 14, "")
	card.title:SetJustifyH("LEFT")
	card.title:SetPoint("TOPLEFT", PAD, -10)
	card.lines = {}
	card.font = font

	card.close = roundButton(card, "close")
	card.close:SetPoint("BOTTOMRIGHT", -10, 8)
	card.close.fill:SetVertexColor(0.62, 0.13, 0.10)
	card.close.ring:SetVertexColor(unpack(GOLD))
	card.close.glyph:SetVertexColor(unpack(CREAM))
	card.close:SetScript("OnClick", function(self)
		confirmAbandon(self:GetParent().quest)
	end)
	tooltip(card.close, L.CARD_ABANDON)

	card.eye = roundButton(card, "eye")
	card.eye:SetPoint("RIGHT", card.close, "LEFT", -6, 0)
	card.eye.fill:SetVertexColor(0.20, 0.15, 0.10)
	card.eye:SetScript("OnClick", function(self)
		toggleTrack(self:GetParent().quest.id)
	end)
	tooltip(card.eye, function(self)
		return self:GetParent().quest.tracked and L.CARD_UNTRACK or L.CARD_TRACK
	end)
	return card
end

local function lineAt(card, i)
	local line = card.lines[i]
	if not line then
		line = card:CreateFontString(nil, "ARTWORK")
		line:SetFont(card.font, 12, "")
		line:SetJustifyH("LEFT")
		card.lines[i] = line
	end
	return line
end

-- Fills a card with a quest and returns its height
local function fill(card, quest, width)
	local style = Cards.STYLES[quest.difficulty] or Cards.STYLES.standard
	card.quest = quest
	card:SetWidth(width)
	card:SetBackdropColor(style.bg[1], style.bg[2], style.bg[3], 1)
	local frameColor = Cards.FrameColor(quest)
	card.border:SetColor(unpack(frameColor or EDGE))
	card.border:SetThickness(frameColor and 3 or 2)

	local speaker = ns.Speaker and ns.Speaker.Attach(card, quest, style)
	if speaker then
		card.speaker:ClearAllPoints()
		card.speaker:SetPoint("TOPRIGHT", -10, -8)
	end
	card.title:SetWidth(width - PAD * 2 - (speaker and ns.Speaker.SIZE + 4 or 0))
	card.title:SetText(Cards.Title(quest))
	card.title:SetTextColor(unpack(style.title))
	local y = 10 + card.title:GetStringHeight() + 6

	local lines = Cards.Lines(quest)
	for i, item in ipairs(lines) do
		local line = lineAt(card, i)
		line:ClearAllPoints()
		line:SetPoint("TOPLEFT", PAD, -y)
		line:SetWidth(width - PAD * 2)
		line:SetText(item.text)
		line:SetTextColor(style.text[1], style.text[2], style.text[3], item.done and 0.55 or 1)
		line:Show()
		y = y + line:GetStringHeight() + 2
	end
	for i = #lines + 1, #card.lines do
		card.lines[i]:Hide()
	end

	local tracked = quest.tracked
	card.eye.ring:SetVertexColor(unpack(tracked and { 1, 0.82, 0.25 } or { 0.55, 0.45, 0.30 }))
	card.eye.glyph:SetVertexColor(unpack(tracked and { 1, 0.82, 0.25 } or { 0.75, 0.70, 0.60 }))
	local abandonable = canAbandon(quest.id)
	card.close:SetEnabled(abandonable)
	card.close:SetAlpha(abandonable and 1 or 0.4)

	local height = y + 4 + BUTTON + 8
	card:SetHeight(height)
	return height
end

-- Showing a list ------------------------------------------------------------------
-- The views (UI/Views.lua) give rows: { quest = q } for a card, or
-- { section = key, title = text, collapsed = bool } for a section header.

local pool = {} -- cards
local headers = {} -- section headers
local shown = {} -- the rows last shown, to draw them again at a new width

Cards.HEADER_HEIGHT = 30

local function newHeader(body)
	local header = CreateFrame("Button", nil, body)
	header:SetHeight(Cards.HEADER_HEIGHT)
	header.button = ns.Tracker.CollapseButton(header)
	header.button:SetSize(22, 22)
	header.button:SetPoint("LEFT", 2, 0)
	header.button:EnableMouse(false) -- the whole row is the button
	header.label = header:CreateFontString(nil, "ARTWORK")
	header.label:SetFont(GameFontNormal:GetFont(), 15, "")
	header.label:SetTextColor(1, 0.82, 0.25)
	header.label:SetPoint("LEFT", header.button, "RIGHT", 8, 0)
	header:SetScript("OnClick", function(self)
		if ns.Views then
			ns.Views.ToggleSection(self.section)
		end
	end)
	return header
end

-- Stacks the rows in the tracker's body, top to bottom
function Cards.ShowRows(rows)
	local body = ns.Tracker and ns.Tracker.body
	if not body then
		return
	end
	shown = rows
	local width, inset = ns.Tracker.Width(), ns.Tracker.INSET
	local y = inset
	local cards, sections = 0, 0
	for _, row in ipairs(rows) do
		local item
		if row.quest then
			cards = cards + 1
			item = pool[cards] or newCard(body)
			pool[cards] = item
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", inset, -y)
			y = y + fill(item, row.quest, width) + Cards.GAP
		else
			sections = sections + 1
			item = headers[sections] or newHeader(body)
			headers[sections] = item
			item.section = row.section
			item.label:SetText(row.title)
			item.button.plus:SetShown(row.collapsed)
			item:SetWidth(width)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", inset, -y)
			y = y + Cards.HEADER_HEIGHT + Cards.GAP
		end
		item:Show()
	end
	for i = cards + 1, #pool do
		pool[i]:Hide()
	end
	for i = sections + 1, #headers do
		headers[i]:Hide()
	end
	body:SetHeight(math.max(y - Cards.GAP + inset, 1))
	ns.Tracker.Layout()
	if ns.Fade then
		ns.Fade.Apply() -- new cards start opaque
	end
end

-- One card per quest of the list, in its order
function Cards.Show(list)
	local rows = {}
	for i, quest in ipairs(list) do
		rows[i] = { quest = quest }
	end
	Cards.ShowRows(rows)
end

-- Calls fn(item) for each card and section header on show (a header has no quest)
function Cards.Each(fn)
	for _, list in ipairs({ pool, headers }) do
		for _, item in ipairs(list) do
			if item:IsShown() then
				fn(item)
			end
		end
	end
end

-- Whether a dialog of the cards is open (the abandon confirmation)
function Cards.DialogOpen()
	return dialog ~= nil and dialog:IsShown()
end

-- The same rows again (the tracker's width changed)
function Cards.Redraw()
	Cards.ShowRows(shown)
end
