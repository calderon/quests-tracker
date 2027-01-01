-- Quests Tracker: quest cards (flat style).
--
-- One card per quest: background by difficulty, "[level] Title" ("[levelM]"
-- for dungeon quests), a colored border for dungeon and tracked quests, its objectives (done ones dimmed),
-- "Ready to turn in" once complete, and the eye (track / untrack, lit while
-- tracked). Abandoning is done from the quest's details (a click on the card).
-- With Spoken Quests, a speaker on the right of the title (UI/Speaker.lua).
-- With the details hidden (the header's button, #59), a card is one row: the
-- title, the speaker and the eye side by side, with no objectives.
-- Cards.ShowRows(rows) stacks cards and section headers in the tracker's
-- body; the views (UI/Views.lua) decide which quests, in what order.

local _, ns = ...
local L = ns.L

local Cards = {}
ns.Cards = Cards

local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"
Cards.MEDIA = MEDIA -- for the inline images of other texts (the banner's bars, #97)
local WHITE = "Interface\\Buttons\\WHITE8x8"

Cards.GAP = 8 -- between cards
local PAD = 14 -- inside a card, left and right
local BUTTON = 26

-- Colors come from the theme in use (ns.T().card, UI/Themes.lua)

-- A quest's difficulty as bars (#97), in the themes that bring them
-- (meter = the images' path without the number: "colourblind/meter_"): 0
-- to 4 bars from trivial to impossible, the check when ready to turn in.
-- The image's path, or nil.
Cards.BARS = { trivial = 0, standard = 1, difficult = 2, verydifficult = 3, impossible = 4 }
Cards.METER_SIZE = 18

function Cards.MeterFile(theme, difficulty, ready, failed)
	local meter = theme.meter
	if type(meter) ~= "string" then
		return nil
	end
	if failed then -- in the band: the X instead of the bars; elsewhere none (#153)
		return theme.card.band and theme.failed and theme.failed.icon or nil
	end
	if ready then
		return meter .. "ready"
	end
	return meter .. (Cards.BARS[difficulty] or Cards.BARS.standard)
end

-- The card's style (background, title, text) for a difficulty, for the
-- block of the quests ready to turn in, or for a failed quest (first, #153)
function Cards.Style(difficulty, ready, failed)
	local styles = ns.T().card.styles
	return failed and styles.failed or ready and styles.ready or styles[difficulty] or styles.standard
end

-- The card's frame color (updated design, #41): green for dungeon quests,
-- light for tracked ones, light green for a tracked dungeon quest; nil for
-- the rest (the usual thin grey one)
function Cards.FrameColor(quest)
	local frames = ns.T().card.frames
	if quest.dungeon and quest.tracked then
		return frames.trackedDungeon
	elseif quest.dungeon then
		return frames.dungeon
	elseif quest.tracked then
		return frames.tracked
	end
	return nil
end

-- "[30] Title", "[28M] Title" for a dungeon quest
function Cards.Title(quest)
	return ("[%d%s] %s"):format(quest.level, quest.dungeon and "M" or "", quest.title)
end

-- The lines under the title: the objectives, or one line once it is complete
-- or failed. In the block of the quests ready to turn in (ready), their
-- objectives, all done. Each { text, done }.
function Cards.Lines(quest, ready)
	if quest.failed then
		return { { text = L.CARD_FAILED, done = false, failed = true } }
	elseif quest.complete and not (ready and quest.objectives and #quest.objectives > 0) then
		return { { text = L.CARD_READY, done = false } }
	elseif quest.timeEnd then -- a timed quest: the time left first (#148)
		local lines = { { text = Cards.TimerText(quest), done = false, timer = true } }
		for _, objective in ipairs(quest.objectives) do
			lines[#lines + 1] = objective
		end
		return lines
	end
	return quest.objectives
end

-- A timed quest's line: "Time left: 12:34", and how urgent (#148)
Cards.URGENCY = { warn = { 1, 0.55, 0.1 }, danger = { 1, 0.22, 0.18 } }

function Cards.TimerText(quest, now)
	local left = math.max(0, quest.timeEnd - (now or GetTime()))
	return L.CARD_TIME_LEFT:format(ns.Quests.Clock(left)), ns.Quests.Urgency(left)
end

-- A text after the theme's check (#98: done objectives, a ready quest's
-- title), drawn with its image in color (the game's font has no check
-- mark); the text alone in themes without one (check = its image's path)
function Cards.Checked(text, theme, color)
	if type(theme.check) ~= "string" then
		return text
	end
	return ("|T%s%s:12:12:0:0:64:64:0:64:0:64:%d:%d:%d|t %s"):format(MEDIA, theme.check,
		math.floor(color[1] * 255 + 0.5), math.floor(color[2] * 255 + 0.5), math.floor(color[3] * 255 + 0.5), text)
end

-- A card's title: ready to turn in, after its check, unless the theme's
-- bars say it (#97, #98)
function Cards.TitleText(quest, theme, style, ready)
	local title = theme.card and theme.card.band and quest.title or Cards.Title(quest) -- the band says its level (#101)
	if ready and not Cards.MeterFile(theme, quest.difficulty, ready) then
		return Cards.Checked(title, theme, style.title)
	end
	return title
end

-- One of a card's lines: a done objective after its check (#98)
function Cards.LineText(item, theme, style)
	if item.done then
		return Cards.Checked(item.text, theme, style.done or style.text)
	end
	return item.text
end

-- The eye's image (#99): what the quest is now, the open eye while tracked
-- and the crossed-out one while not, in the themes that bring them
-- (eye.glyphs = { on, off }); the plain eye otherwise
function Cards.EyeGlyph(theme, tracked)
	local glyphs = theme.eye and theme.eye.glyphs
	if glyphs then
		return tracked and glyphs.on or glyphs.off
	end
	return "eye"
end

-- The eye as a button with text (#134, the high contrast theme: eye.label =
-- { on, off } its boxes, and their texts' colors): "Tracking" filled, with the
-- open eye, or "Track" with the crossed-out one; with the details hidden, a
-- square with no text, as in the other themes
Cards.EYE_PAD = 10

function Cards.EyeText(tracked)
	return tracked and L.CARD_EYE_TRACKING or L.CARD_EYE_TRACK
end

function Cards.PaintEyeLabel(button, eye, tracked, compact)
	local label = eye.label
	local wide = label ~= nil and not compact
	if button.box then
		button.box:SetShown(wide)
	end
	if button.text then
		button.text:SetShown(wide)
	end
	if not wide then
		button:SetSize(BUTTON, BUTTON)
		button.glyph:ClearAllPoints()
		button.glyph:SetPoint("CENTER")
		button.glyph:SetSize(BUTTON * 0.62, BUTTON * 0.62)
		button.fill:Show()
		return
	end
	button.fill:Hide()
	button.ring:Hide()
	button.box = button.box or ns.Slice.Add(button, "BACKGROUND")
	button.box:Set(MEDIA .. (tracked and label.on or label.off), { 16, 64 }, 8, true)
	button.box:SetShown(true)
	if not button.text then
		button.text = button:CreateFontString(nil, "ARTWORK")
		ns.Themes.SetFont(button.text, 13)
	end
	button.text:SetText(Cards.EyeText(tracked))
	button.text:SetTextColor(unpack(tracked and label.textOn or label.text))
	button.text:Show()
	local glyph = 16
	button.glyph:ClearAllPoints()
	button.glyph:SetPoint("LEFT", Cards.EYE_PAD, 0)
	button.glyph:SetSize(glyph, glyph)
	button.text:ClearAllPoints()
	button.text:SetPoint("LEFT", button.glyph, "RIGHT", 6, 0)
	button:SetSize(Cards.EYE_PAD + glyph + 6 + button.text:GetStringWidth() + Cards.EYE_PAD + 2, BUTTON)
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
			if ns.Details.IsLinkClick() then
				ns.Details.Link(self.quest.id) -- shared in the chat (#145)
			else
				ns.Details.Open(self.quest.id)
			end
		end
	end)


	card.title = card:CreateFontString(nil, "ARTWORK")
	ns.Themes.SetFont(card.title, 14)
	card.title:SetJustifyH("LEFT")
	card.lines = {}

	card.eye = roundButton(card, "eye")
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
		ns.Themes.SetFont(line, 12)
		line:SetJustifyH("LEFT")
		card.lines[i] = line
	end
	return line
end

-- How far a theme's frames stick out of the cards, as the space between
-- cards counts it: what shows of them (frameRoom, #100: the colour-blind
-- frames' images have an empty margin outside), else frameOutset
function Cards.FrameRoom(theme, key)
	local rooms = theme.card.frameRooms -- per frame (#101: each image shows more or less of itself)
	return rooms and key and rooms[key] or theme.card.frameRoom or theme.card.frameOutset or 0
end

-- The room a row of the list takes around it for its frame: a quest card
-- the room of its own frame, anything else the theme's
local function roomOf(row, theme)
	if row.quest then
		local eliteFrame = row.quest.elite == true and theme.elite == nil
		return Cards.FrameRoom(theme, theme.card.frameFiles and Cards.FrameKey(row.quest, eliteFrame))
	end
	return Cards.FrameRoom(theme)
end

-- How far inside the card its background starts: none with a frame in
-- nine pieces that sits outside the card (frameOutset): the background
-- reaches it (#124); 3 px otherwise, for the plain look's thin border to
-- show and inside a frame drawn within the card, with its rounded corners
-- (the Quests Tracker theme, #132)
function Cards.BackgroundInset(theme)
	local card = theme.card
	return (card.frameFiles and (card.frameOutset or 0) > 0) and 0 or 3
end

-- The card's background and frame in the theme: a flat color or a parchment
-- (tiled), and the rounded tinted border or a frame in nine pieces
function Cards.PaintCard(card, quest, style, theme)
	-- a background in nine pieces (#92: fillMode "slice"), else tiled or flat
	if style.slice then
		if card.background ~= "slice" then
			card.background = "slice"
			card:SetBackdrop(nil)
		end
		card.bgSlice = card.bgSlice or ns.Slice.Add(card, "BACKGROUND")
		card.bgSlice:Set(MEDIA .. style.slice.file, style.slice.corner, style.slice.size, true)
	else
		if card.bgSlice then
			card.bgSlice:SetShown(false)
		end
		local background = style.texture and MEDIA .. style.texture or WHITE
		local tileSize = theme.card.tileSize or 256 -- how big the background repeats (#108)
		local inset = Cards.BackgroundInset(theme)
		if card.background ~= background or card.tileSize ~= tileSize or card.inset ~= inset then
			card.background, card.tileSize, card.inset = background, tileSize, inset
			card:SetBackdrop({
				bgFile = background,
				tile = style.texture ~= nil,
				tileSize = tileSize,
				insets = { left = inset, right = inset, top = inset, bottom = inset },
			})
		end
		if style.texture then
			card:SetBackdropColor(1, 1, 1, 1)
		else
			card:SetBackdropColor(style.bg[1], style.bg[2], style.bg[3], 1)
		end
	end
	local cardTheme = theme.card
	local frameColor = Cards.FrameColor(quest)
	-- with no wing (no ornaments, #87), an elite quest gets its red frame
	local eliteFrame = quest.elite == true and theme.elite == nil
	if cardTheme.frameFiles then
		local key = Cards.FrameKey(quest, eliteFrame)
		card.slice = card.slice or ns.Slice.Add(card, "OVERLAY")
		card.slice:Set(MEDIA .. (cardTheme.frameFiles[key] or cardTheme.frameFiles.normal), cardTheme.frameCorner,
			cardTheme.frameSize, false, cardTheme.frameOutset)
		card.border:SetShown(false)
		if card.inner then
			card.inner:SetShown(false)
		end
	else
		if card.slice then
			card.slice:SetShown(false)
		end
		-- an elite quest alone: a red frame; with another frame: a red line inside it
		local red = cardTheme.frames.elite
		card.border:SetShown(true)
		card.border:SetColor(unpack(eliteFrame and not frameColor and red or frameColor or cardTheme.edge))
		card.border:SetThickness((frameColor or eliteFrame) and 3 or 2)
		local inside = eliteFrame and frameColor ~= nil
		if inside and not card.inner then
			card.innerFrame = CreateFrame("Frame", nil, card)
			card.innerFrame:SetPoint("TOPLEFT", 3, -3)
			card.innerFrame:SetPoint("BOTTOMRIGHT", -3, 3)
			card.inner = ns.Border.Add(card.innerFrame)
		end
		if card.inner then
			card.inner:SetShown(inside)
			if inside then
				card.inner:SetColor(unpack(red))
				card.inner:SetThickness(2)
			end
		end
	end
end

-- Which frame image a card takes (pure: tested): normal, dungeon, tracked,
-- trackedDungeon, and each with "elite" before it for an elite quest with
-- no ornaments (eliteTracked...)
function Cards.FrameKey(quest, eliteFrame)
	local key = quest.dungeon and quest.tracked and "trackedDungeon" or quest.dungeon and "dungeon"
		or quest.tracked and "tracked" or "normal"
	if not eliteFrame then
		return key
	end
	return key == "normal" and "elite" or "elite" .. key:sub(1, 1):upper() .. key:sub(2)
end

-- The elite ornaments (#79): the dragon wing on the right side, its claws at
-- the bottom right and the curl at the top left, from the theme's art (the
-- wing image has the wing at its top and the claws at its bottom). Flat has
-- none. They stick out of the card, into the list's room for ornaments.
Cards.WING = {
	width = 64, imageWidth = 128, imageHeight = 256,
	wingRows = { 0, 140 }, clawRows = { 186, 256 },
	spine = 67, -- the column of the image where the wing's spine and the claws' stem are
}

-- The ornament's shape: Cards.WING, with what the art changes (#92)
function Cards.Geometry(art)
	if not art.geometry then
		return Cards.WING
	end
	local geometry = {}
	for key, value in pairs(Cards.WING) do
		geometry[key] = art.geometry[key] or value
	end
	return geometry
end

function Cards.PaintElite(card, quest, theme)
	local art = theme.elite
	local on = quest.elite == true and art ~= nil
	if not on then
		if card.elite then
			for _, texture in pairs(card.elite) do
				texture:Hide()
			end
		end
		return
	end
	local elite = card.elite
	if not elite then
		elite = {
			wing = card:CreateTexture(nil, "OVERLAY", nil, 2),
			claws = card:CreateTexture(nil, "OVERLAY", nil, 2),
			curl = card:CreateTexture(nil, "OVERLAY", nil, 2),
		}
		card.elite = elite
	end
	-- the art's shape: where its two pieces are in the image and its spine's column
	local w = Cards.Geometry(art)
	local scale = w.width / w.imageWidth
	local wing, claws, curl = elite.wing, elite.claws, elite.curl
	wing:SetTexture(MEDIA .. art.wing)
	wing:SetTexCoord(0, 1, w.wingRows[1] / w.imageHeight, w.wingRows[2] / w.imageHeight)
	wing:SetSize(w.width, (w.wingRows[2] - w.wingRows[1]) * scale)
	wing:ClearAllPoints()
	local onEdge = -w.spine * scale - 2 -- the spine just inside the card's right edge
	wing:SetPoint("TOPLEFT", card, "TOPRIGHT", onEdge, 18) -- its tip above the card
	claws:SetTexture(MEDIA .. art.wing)
	claws:SetTexCoord(0, 1, w.clawRows[1] / w.imageHeight, w.clawRows[2] / w.imageHeight)
	claws:SetSize(w.width, (w.clawRows[2] - w.clawRows[1]) * scale)
	claws:ClearAllPoints()
	claws:SetPoint("BOTTOMLEFT", card, "BOTTOMRIGHT", onEdge, -14) -- under the eye, which stays on top
	curl:SetTexture(MEDIA .. art.curl)
	curl:SetSize(36, 36)
	curl:ClearAllPoints()
	curl:SetPoint("TOPLEFT", card, "TOPLEFT", -12, 12)
	for _, texture in pairs(elite) do
		texture:Show()
	end
end

-- Fills a card with a quest and returns its height
-- The level band (#101, the high contrast theme: card.band = { file =
-- "<folder>/card_", corner, size, width, text }): a strip on the card's left
-- in the difficulty's colour, with the level, the bars, the route pin and
-- the items; the title without its level beside it. The level as the band
-- says it: "30", "26+" (elite), "28M" (dungeon), "30M+" (both: the M first,
-- as in the other themes' "[28M]", Daniel 2026-12-30).
Cards.BAND_COLORS = { impossible = "red", verydifficult = "orange", difficult = "yellow", standard = "green",
	trivial = "grey", ready = "blue", failed = "failed" }

function Cards.BandLevel(quest)
	return ("%d%s%s"):format(quest.level, quest.dungeon and "M" or "", quest.elite and "+" or "")
end

-- Draws the band (its left corners round, its right side straight: the
-- image's left pieces and middle), or hides it
local BAND_PIECES = { "topLeft", "left", "bottomLeft", "top", "middle", "bottom" }
local function paintBand(card, band, quest, ready)
	card.band = card.band or {}
	local pieces = card.band
	if not band then
		for _, name in ipairs(BAND_PIECES) do
			if pieces[name] then
				pieces[name]:Hide()
			end
		end
		if card.level then
			card.level:Hide()
		end
		return
	end
	local key = quest.failed and "failed" or ready and "ready" or quest.difficulty or "standard"
	local file = MEDIA .. band.file .. Cards.BAND_COLORS[key]
	local s, c, w = band.size, band.corner[1] / band.corner[2], band.width
	local layout = { -- name: left, top from the top (or -1: from the bottom), width, height (or 0: the rest), u1, u2, v1, v2
		topLeft = { 0, 0, s, s, 0, c, 0, c }, left = { 0, s, s, 0, 0, c, c, 1 - c },
		bottomLeft = { 0, -1, s, s, 0, c, 1 - c, 1 }, top = { s, 0, w - s, s, c, 1 - c, 0, c },
		middle = { s, s, w - s, 0, c, 1 - c, c, 1 - c }, bottom = { s, -1, w - s, s, c, 1 - c, 1 - c, 1 },
	}
	for _, name in ipairs(BAND_PIECES) do
		local at = layout[name]
		local piece = pieces[name] or card:CreateTexture(nil, "BACKGROUND", nil, 2) -- over the body
		pieces[name] = piece
		piece:SetTexture(file)
		piece:SetTexCoord(at[5], at[6], at[7], at[8])
		piece:ClearAllPoints()
		if at[2] == -1 then
			piece:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", at[1], 0)
			piece:SetSize(at[3], at[4])
		elseif at[4] == 0 then
			piece:SetPoint("TOPLEFT", card, "TOPLEFT", at[1], -at[2])
			piece:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", at[1], s)
			piece:SetWidth(at[3])
		else
			piece:SetPoint("TOPLEFT", card, "TOPLEFT", at[1], -at[2])
			piece:SetSize(at[3], at[4])
		end
		piece:Show()
	end
	if not card.level then
		card.level = card:CreateFontString(nil, "ARTWORK")
		ns.Themes.SetFont(card.level, 16)
		card.level:SetJustifyH("CENTER")
	end
	card.level:ClearAllPoints()
	card.level:SetPoint("TOP", card, "TOPLEFT", w / 2, -9)
	card.level:SetWidth(w - 4)
	card.level:SetText(Cards.BandLevel(quest))
	card.level:SetTextColor(unpack(band.text))
	card.level:Show()
end

-- A failed quest (#153): the red edge on the card's left, in nine pieces at
-- the card's size, under its frame
local function paintEdge(card, quest, theme)
	local edge = quest.failed and theme.failed and theme.failed.edge
	if edge then
		card.edge = card.edge or ns.Slice.Add(card, "BORDER")
		card.edge:Set(MEDIA .. edge.file, edge.corner, edge.size, true)
		card.edge:SetShown(true)
	elseif card.edge then
		card.edge:SetShown(false)
	end
end

-- The "X Failed" tag (#153): its box (in nine pieces, else flat red), the
-- white X and the text, bold; as wide as its text (other languages).
-- square: only the X, in a box of Cards.FAILED_SQUARE (no details)
Cards.FAILED_FONT = "fonts\\AtkinsonHyperlegible-Bold.ttf"
Cards.FAILED_TEXT = 15
Cards.FAILED_ICON = 12
Cards.FAILED_SQUARE = 24

function Cards.FailedTag(card, look, square)
	local tag = card.failedTag
	if not tag then
		tag = CreateFrame("Frame", nil, card)
		tag.box = ns.Slice.Add(tag, "BACKGROUND")
		tag.flat = tag:CreateTexture(nil, "BACKGROUND")
		tag.flat:SetAllPoints()
		tag.icon = tag:CreateTexture(nil, "ARTWORK")
		tag.text = tag:CreateFontString(nil, "ARTWORK")
		tag.text:SetFont(MEDIA .. Cards.FAILED_FONT, Cards.FAILED_TEXT, "")
		card.failedTag = tag
	end
	if look.tag then
		tag.box:Set(MEDIA .. look.tag.file, look.tag.corner, look.tag.size, true)
		tag.box:SetShown(true)
		tag.flat:Hide()
	else
		tag.box:SetShown(false)
		tag.flat:SetColorTexture(unpack(look.color))
		tag.flat:Show()
	end
	local ink = look.text
	tag.icon:ClearAllPoints()
	tag.text:ClearAllPoints()
	if look.icon then
		tag.icon:SetTexture(MEDIA .. look.icon)
		tag.icon:SetVertexColor(unpack(look.iconColor or ink))
	end
	tag.icon:SetShown(look.icon ~= nil)
	if square then
		local size = Cards.FAILED_SQUARE
		tag:SetSize(size, size)
		tag.icon:SetSize(Cards.FAILED_ICON + 1, Cards.FAILED_ICON + 1)
		tag.icon:SetPoint("CENTER")
		tag.text:SetText(look.icon and "" or "X")
		tag.text:SetPoint("CENTER")
	else
		local icon = look.icon and Cards.FAILED_ICON or 0
		tag.icon:SetSize(Cards.FAILED_ICON, Cards.FAILED_ICON)
		tag.icon:SetPoint("LEFT", 10, 0)
		tag.text:SetText(L.CARD_FAILED)
		tag.text:SetPoint("LEFT", 10 + icon + (look.icon and 7 or 0), 0)
		tag:SetSize(10 + icon + (look.icon and 7 or 0) + tag.text:GetStringWidth() + 11,
			math.max(icon, tag.text:GetStringHeight()) + 8)
	end
	tag.text:SetTextColor(unpack(ink))
	tag:Show()
	return tag
end

local function fill(card, quest, width, ready)
	local theme = ns.T()
	local style = Cards.Style(quest.difficulty, ready, quest.failed)
	card.quest = quest
	card:SetWidth(width)
	Cards.PaintCard(card, quest, style, theme)
	paintEdge(card, quest, theme)
	Cards.PaintElite(card, quest, theme)
	if card.failedTag then
		card.failedTag:Hide()
	end
	local band = theme.card.band
	paintBand(card, band, quest, ready)

	local compact = ns.charDB and ns.charDB.hideDetails == true
	local speaker = ns.Speaker and ns.Speaker.Attach(card, quest, style)
	-- the difficulty's bars (#97): beside the speaker, in its color
	local meterFile = Cards.MeterFile(theme, quest.difficulty, ready, quest.failed)
	if meterFile then
		card.meter = card.meter or card:CreateTexture(nil, "ARTWORK")
		card.meter:SetTexture(MEDIA .. meterFile)
		local size = band and band.meter or Cards.METER_SIZE
		card.meter:SetSize(size, size)
		card.meter:SetVertexColor(unpack(band and band.text or style.speaker or style.title))
		card.meter:Show()
	elseif card.meter then
		card.meter:Hide()
	end
	local itemSize = ns.Items and ns.Items.SIZE or 0
	-- The left column (#52): the route pin, and the item buttons under it
	local hasPin = ns.Route and ns.Route.Attach(card, quest)
	local column = math.max(itemSize, ns.Route and ns.Route.SIZE or 0)
	local titleLeft = band and band.width + 12 or hasPin and PAD + column + 8 or PAD
	local besideEye = speaker and theme.speaker.box and not compact -- at the bottom, beside the eye (#134)
	-- without details, a failed quest's square tag beside the title (#153; not in the band's theme)
	local squareTag = compact and quest.failed and not band and theme.failed
	local room = (speaker and not besideEye and (theme.speaker.box and ns.Speaker.BOX or ns.Speaker.SIZE) + 4 or 0)
		+ (compact and BUTTON + 6 or 0) + (squareTag and Cards.FAILED_SQUARE + 6 or 0)
		+ (meterFile and not band and Cards.METER_SIZE + 4 or 0) + (compact and band and hasPin and ns.Route.SIZE + 6 or 0)
	-- in the band: the level, then the bars, the pin and the items, one under the other
	local bandY = band and 9 + card.level:GetStringHeight() + 4 or 0
	if band and meterFile then
		card.meter:ClearAllPoints()
		card.meter:SetPoint("TOP", card, "TOPLEFT", band.width / 2, -bandY)
		bandY = bandY + band.meter + 6
	end
	card.title:ClearAllPoints()
	card.title:SetPoint("TOPLEFT", titleLeft, -10)
	card.title:SetWidth(width - titleLeft - PAD - room)
	card.title:SetText(Cards.TitleText(quest, theme, style, ready))
	card.title:SetTextColor(unpack(style.title))
	local y = 10 + card.title:GetStringHeight() + 6

	local tracked = quest.tracked
	local eye = theme.eye
	if eye.textures then -- a round button in relief, lit while tracked
		card.eye.fill:SetTexture(MEDIA .. (tracked and eye.textures.on or eye.textures.normal))
		card.eye.fill:SetVertexColor(1, 1, 1)
		card.eye.ring:Hide()
	else
		card.eye.fill:SetTexture(MEDIA .. "circle")
		card.eye.fill:SetVertexColor(unpack(eye.fill))
		card.eye.ring:Show()
		card.eye.ring:SetVertexColor(unpack(tracked and eye.on or eye.ring))
	end
	card.eye.glyph:SetTexture(MEDIA .. Cards.EyeGlyph(theme, tracked))
	card.eye.glyph:SetVertexColor(unpack(tracked and eye.on or eye.glyph))
	Cards.PaintEyeLabel(card.eye, eye, tracked, compact)
	card.eye:ClearAllPoints()

	if compact then
		if ns.Items then
			ns.Items.Attach(card, quest, true)
		end
		for _, line in ipairs(card.lines) do
			line:Hide()
		end
		local height = math.max(y + 4, BUTTON + 14, bandY + 4)
		card.eye:SetPoint("RIGHT", card, "TOPRIGHT", -8, -height / 2)
		if speaker then
			card.speaker:ClearAllPoints()
			card.speaker:SetPoint("RIGHT", card.eye, "LEFT", -6, 0)
		end
		if hasPin and band then -- in a row with the speaker and the eye (#101)
			card.pin:ClearAllPoints()
			card.pin:SetPoint("RIGHT", speaker and card.speaker or card.eye, "LEFT", -6, 0)
		elseif hasPin then
			card.pin:ClearAllPoints()
			card.pin:SetPoint("CENTER", card, "TOPLEFT", PAD + column / 2, -height / 2)
		end
		if meterFile and not band then
			card.meter:ClearAllPoints()
			card.meter:SetPoint("RIGHT", speaker and card.speaker or card.eye, "LEFT", -4, 0)
		end
		if squareTag then
			local tag = Cards.FailedTag(card, squareTag, true)
			tag:ClearAllPoints()
			tag:SetPoint("RIGHT", speaker and card.speaker or card.eye, "LEFT", -6, 0) -- after the title, before the buttons
		end
		card:SetHeight(height)
		return height
	end

	card.eye:SetPoint("BOTTOMRIGHT", -10, 8)
	if speaker and theme.speaker.box then -- in its square, beside the eye (#134)
		card.speaker:ClearAllPoints()
		card.speaker:SetPoint("RIGHT", card.eye, "LEFT", -6, 0)
	elseif speaker then
		card.speaker:ClearAllPoints()
		card.speaker:SetPoint("TOPRIGHT", -10, -8)
	end
	if meterFile and not band then
		card.meter:ClearAllPoints()
		if speaker then
			card.meter:SetPoint("RIGHT", card.speaker, "LEFT", -4, 0)
		else
			card.meter:SetPoint("TOPRIGHT", -10, -8)
		end
	end
	-- The pin and the items on the left (the items under the pin, or under
	-- the title without one); the title and the objectives beside them
	local pinBottom = 0
	local columnX = band and band.width / 2 or PAD + column / 2 -- in the band (#101), else on the left
	if hasPin then
		card.pin:ClearAllPoints()
		card.pin:SetPoint("TOP", card, "TOPLEFT", columnX, -(band and bandY or 8))
		pinBottom = (band and bandY or 8) + ns.Route.SIZE + 6
	end
	local itemTop = hasPin and pinBottom or band and bandY or y
	local items = ns.Items and ns.Items.Attach(card, quest, false, columnX - itemSize / 2, itemTop) or 0
	local left = band and titleLeft or (hasPin or items > 0) and PAD + column + 8 or PAD
	local lines = Cards.Lines(quest, ready)
	if card.timerBack then
		card.timerBack:Hide()
	end
	for i, item in ipairs(lines) do
		local line = lineAt(card, i)
		-- a failed quest (#153): the "X Failed" tag where the objectives go, or
		-- in the band's theme "Failed" big
		local failed = item.failed and theme.failed
		ns.Themes.SetFont(line, failed and failed.big or 12)
		line.timer = item.timer -- counted down every second (UI/Timers.lua, #148)
		if failed and not failed.big then
			local tag = Cards.FailedTag(card, failed, false)
			tag:ClearAllPoints()
			tag:SetPoint("TOPLEFT", card, "TOPLEFT", left, -y)
			line:Hide()
			y = y + tag:GetHeight() + 2
		else
			if item.timer then
				y = y + Cards.TIMER_PAD -- room for its dark box (#148)
			end
			line:ClearAllPoints()
			line:SetPoint("TOPLEFT", left, -y)
			line:SetWidth(width - left - PAD)
			-- a done objective: the theme's color for it, or the text's, dimmed; and its check (#98)
			local color = failed and failed.text or item.done and style.done or style.text
			line:SetText(Cards.LineText(item, theme, style))
			line:SetTextColor(color[1], color[2], color[3], item.done and not style.done and 0.55 or 1)
			line:Show()
			if item.timer then
				Cards.PaintTimer(line, quest)
			end
			y = y + line:GetStringHeight() + 2 + (item.timer and Cards.TIMER_PAD + 2 or 0)
		end
	end
	for i = #lines + 1, #card.lines do
		card.lines[i]:Hide()
	end
	if items > 0 then
		y = math.max(y, itemTop + items * (itemSize + 4))
	end
	y = math.max(y, pinBottom, bandY)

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
	-- The box of the block of the quests ready to turn in (shown only there)
	header.box = CreateFrame("Frame", nil, header, "BackdropTemplate")
	header.box:SetAllPoints()
	header.box:SetFrameLevel(header:GetFrameLevel())
	header.button = ns.Tracker.CollapseButton(header)
	header.button:SetSize(22, 22)
	header.button:EnableMouse(false) -- the whole row is the button
	header.label = header:CreateFontString(nil, "ARTWORK")
	header.label:SetPoint("LEFT", header.button, "RIGHT", 8, 0)
	header:SetScript("OnClick", function(self)
		if ns.Views then
			ns.Views.ToggleSection(self.section)
		end
	end)
	return header
end

-- A section header's look: gold on nothing, or the blue box of the quests ready to turn in
local function paintHeader(header, ready)
	local theme, button = ns.T(), header.button
	header.box:SetShown(ready == true)
	button:ClearAllPoints()
	if ready then
		local colors = theme.ready
		ns.Themes.Dress(header.box, colors.box, { thickness = 2, inset = 2 })
		button:SetPoint("LEFT", 8, 0)
		ns.Themes.Dress(button, colors.button, { tooltip = 10 })
		button.plus:SetColorTexture(unpack(colors.text))
		button.across:SetColorTexture(unpack(colors.text))
		ns.Themes.SetFont(header.label, 14)
		header.label:SetTextColor(unpack(colors.text))
	else
		button:SetPoint("LEFT", 2, 0)
		ns.Tracker.PaintCollapse(button, theme.collapse)
		ns.Themes.SetFont(header.label, 15)
		header.label:SetTextColor(unpack(theme.section.text))
	end
end

-- Stacks the rows in the tracker's body, top to bottom
function Cards.ShowRows(rows)
	local body = ns.Tracker and ns.Tracker.body
	if not body then
		return
	end
	if ns.Items and ns.Items.Busy() then
		-- An item button on show, in combat: nothing may move. The texts change
		-- in place, and the list is drawn again once combat ends.
		Cards.UpdateTexts(rows)
		ns.Items.WhenFree("cards", function()
			Cards.ShowRows(rows)
		end)
		return
	end
	if ns.Route then
		local quests = {}
		for _, row in ipairs(rows) do
			quests[#quests + 1] = row.quest
		end
		ns.Route.BeginDraw(quests) -- the game's places, once for every card
	end
	shown = rows
	local width, inset = ns.Tracker.Width(), ns.Tracker.INSET
	local left = inset + (ns.Tracker.Ornament and ns.Tracker.Ornament() or ns.Tracker.ORNAMENT or 0) -- room for the elite wing
	-- a theme's frames that stick out of the cards (#94) take their room from the gaps:
	-- what shows of each one (frameRoom, frameRooms: #100, #101), else all
	local theme = ns.T()
	local y, lastRoom = inset, nil
	local cards, sections, banner, missing, noted, headed = 0, 0, false, 0, false, false
	for _, row in ipairs(rows) do
		local room = roomOf(row, theme)
		y = y + (lastRoom and lastRoom + Cards.GAP or 0) + room -- this row's top
		lastRoom = room
		local item
		if row.banner then -- the New quest banner (UI/Banner.lua)
			local height
			item, height = ns.Banner.Place(body, row.banner, width)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			item.top, item.bottom = y, y + height
			y = y + height
			banner = true
		elseif row.dungeonHeader then -- the dungeon's name, ask and share (UI/Dungeon.lua, #62)
			local height
			item, height = ns.Dungeon.PlaceHeader(body, row.dungeonHeader, width)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			y = y + height
			headed = true
		elseif row.note then -- inside a dungeon with no quest left (UI/Dungeon.lua)
			local height
			item, height = ns.Dungeon.PlaceNote(body, row.note, width)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			y = y + height
			noted = true
		elseif row.missing then -- a quest of the dungeon not in the log (UI/Dungeon.lua)
			missing = missing + 1
			local height
			item, height = ns.Dungeon.Place(body, missing, row.missing, width, row.done)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			y = y + height
		elseif row.quest then
			cards = cards + 1
			item = pool[cards] or newCard(body)
			pool[cards] = item
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			y = y + fill(item, row.quest, width, row.ready)
		else
			sections = sections + 1
			item = headers[sections] or newHeader(body)
			headers[sections] = item
			item.section = row.section
			paintHeader(item, row.ready)
			item.label:SetText(row.title)
			item.button.plus:SetShown(row.collapsed)
			item:SetWidth(width)
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", body, "TOPLEFT", left, -y)
			y = y + Cards.HEADER_HEIGHT
		end
		item:Show()
	end
	for i = cards + 1, #pool do
		pool[i]:Hide()
	end
	if not banner and ns.Banner then
		ns.Banner.HideFrame()
	end
	if ns.Dungeon then
		ns.Dungeon.HideFrom(missing, noted)
		if not headed then
			ns.Dungeon.HideHeader()
		end
	end
	for i = sections + 1, #headers do
		headers[i]:Hide()
	end
	body:SetHeight(math.max(y + (lastRoom or 0) + inset, 1))
	ns.Tracker.Layout()
	if ns.Fade then
		ns.Fade.Apply() -- new cards start opaque
	end
end

-- The cards' texts from new rows, without moving anything (in combat): each
-- card on show takes its quest's new title and objectives, as long as it has
-- the same number of lines
function Cards.UpdateTexts(rows)
	local byID = {}
	for _, row in ipairs(rows) do
		if row.quest then
			byID[row.quest.id] = row
		end
	end
	for _, card in ipairs(pool) do
		local row = card:IsShown() and card.quest and byID[card.quest.id]
		if row then
			card.quest = row.quest
			local theme = ns.T()
			local style = Cards.Style(row.quest.difficulty, row.ready)
			card.title:SetText(Cards.TitleText(row.quest, theme, style, row.ready))
			local lines = Cards.Lines(row.quest, row.ready)
			local shownLines = 0
			for _, line in ipairs(card.lines) do
				if line:IsShown() then
					shownLines = shownLines + 1
				end
			end
			if shownLines == #lines then
				for i, item in ipairs(lines) do
					card.lines[i]:SetText(Cards.LineText(item, theme, style))
				end
			end
		end
	end
end

-- A timed quest's line, now: its time left, orange then red as it runs out,
-- on a dark box that makes it stand out on any card (#148)
Cards.TIMER_PAD = 3 -- the box around the text
Cards.TIMER_BACK = { 0, 0, 0, 0.6 }
Cards.TIMER_INK = { 1, 1, 1 } -- light on the dark box, whatever the card's text color

function Cards.PaintTimer(line, quest)
	local text, urgency = Cards.TimerText(quest)
	local color = Cards.URGENCY[urgency] or Cards.TIMER_INK
	line:SetText(text)
	line:SetTextColor(color[1], color[2], color[3], 1)
	local card = line:GetParent()
	local back = card.timerBack
	if not back then
		back = card:CreateTexture(nil, "ARTWORK", nil, -8) -- under the text, over the card
		back:SetColorTexture(unpack(Cards.TIMER_BACK))
		card.timerBack = back
	end
	local pad = Cards.TIMER_PAD
	back:ClearAllPoints()
	back:SetPoint("TOPLEFT", line, "TOPLEFT", -pad - 2, pad)
	back:SetSize(line:GetStringWidth() + (pad + 2) * 2, line:GetStringHeight() + pad * 2)
	back:Show()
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

-- The same rows again (the tracker's width changed)
function Cards.Redraw()
	Cards.ShowRows(shown)
end

-- A new theme: everything drawn again
ns.Themes.OnChange("Cards", function()
	Cards.Redraw()
end)
