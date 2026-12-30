-- Quests Tracker: the tracker inside a dungeon (#61).
--
-- Inside an instance (a dungeon or a raid), the list shows only its quests and
-- hides the others; leaving it brings back the chosen view.
-- * Its quests in the log: those the quest log puts under the instance's name
--   (its heading), as always (a ready one in light blue).
-- * Its quests missing from the log and those done: from MapScout, when it
--   knows the dungeon's quests (MapScoutAPI:DungeonQuests,
--   calderon/mapscout#744), of the player's faction (or both). A missing one
--   gets a card with a dashed border, a "!" and "Not in your log: ask the
--   group"; a done one, a check and "Done" (to look it up, or tell the group
--   where to get it: a quest no longer in the log can't be shared). Both in
--   the theme's art; a click opens the quest's details. Without MapScout, only
--   the quests in the log. With none left, a note says so.

local _, ns = ...
local L = ns.L

local Dungeon = {}
ns.Dungeon = Dungeon

-- Where the player is ----------------------------------------------------------------

-- The instance the player is in: { name, id } or nil (outside, or in a
-- battleground or an arena)
function Dungeon.Current()
	local inside, kind = false, nil
	if IsInInstance then
		inside, kind = IsInInstance()
	end
	if not inside or (kind ~= "party" and kind ~= "raid") then
		return nil
	end
	local name, _, _, _, _, _, _, id = GetInstanceInfo()
	if not name or name == "" then
		return nil
	end
	return { name = name, id = id }
end

-- Pure helpers (tested) ----------------------------------------------------------

-- The quests of the log that belong to the instance: under its name in the log
function Dungeon.InLog(quests, name)
	local list = {}
	for _, quest in ipairs(quests) do
		if quest.zone == name then
			list[#list + 1] = quest
		end
	end
	return list
end

-- The dungeon's quests not in the log, of the player's faction (or both):
-- those still to do (done = false) or those done (done = true). known:
-- { { questID, title, level, faction } }; isDone(questID) says whether it's done
function Dungeon.Missing(known, quests, faction, isDone, done)
	local inLog = {}
	for _, quest in ipairs(quests) do
		inLog[quest.id] = true
	end
	local list = {}
	for _, quest in ipairs(known or {}) do
		local id = quest.questID
		if id and not inLog[id] and (isDone(id) == true) == (done == true)
			and (quest.faction == nil or quest.faction == faction) then
			list[#list + 1] = { id = id, title = quest.title or ("#" .. id), level = quest.level }
		end
	end
	table.sort(list, function(a, b)
		if (a.level or 0) ~= (b.level or 0) then
			return (a.level or 0) > (b.level or 0)
		end
		return a.title < b.title
	end)
	return list
end

-- How to get a missing quest (#116), from MapScout's answer (QuestHowToGet):
-- "Turn in «X» to get it" when the quest before it is in the log and done,
-- "Do «X» first" otherwise, "From [item], dropped by [creature]" for one
-- started from an item; nil when nothing is known (pure: tested). byID: the
-- quests of the log by ID
function Dungeon.HowText(how, byID)
	if type(how) ~= "table" then
		return nil
	end
	local before = how.after and how.after[1]
	if before then
		local quest = byID[before.questID]
		if quest and quest.complete then
			return L.DUNGEON_HOW_TURN_IN:format(before.title)
		end
		return L.DUNGEON_HOW_FIRST:format(before.title)
	end
	local item = how.item
	if item and item.name then
		local from = item.from and item.from[1] and item.from[1].name
		return from and L.DUNGEON_HOW_ITEM_FROM:format(item.name, from) or L.DUNGEON_HOW_ITEM:format(item.name)
	end
	return nil
end

-- Whether the group can be asked for a quest: not one after another (they'd
-- need the one before) nor one started from an item (it can't be shared)
function Dungeon.Askable(how)
	return not (type(how) == "table" and ((how.after and #how.after > 0) or how.item))
end

-- The rows inside the instance: its header (#62: its name, the quests to ask
-- the group for and those to share), its quests of the log (by level, the
-- ready ones in their light blue), then the missing ones, then those done.
-- canShare(questID) says whether a quest of the log can be shared.
function Dungeon.Rows(quests, instance, known, faction, isDone, canShare, howToGet)
	local rows = {}
	local mine = Dungeon.InLog(quests, instance.name)
	if ns.Views then
		ns.Views.Sort(mine)
	end
	local missing = Dungeon.Missing(known, quests, faction, isDone, false)
	-- how to get each (#116), and which can be asked for
	local byID, ask = {}, {}
	for _, quest in ipairs(quests) do
		byID[quest.id] = quest
	end
	for _, quest in ipairs(missing) do
		local how = howToGet and howToGet(quest.id)
		quest.how = Dungeon.HowText(how, byID)
		if Dungeon.Askable(how) then
			ask[#ask + 1] = quest
		end
	end
	local share = {}
	for _, quest in ipairs(mine) do
		-- those the game lets share (ready to turn in too: a partner may still need it)
		if canShare and canShare(quest.id) then
			share[#share + 1] = quest.id
		end
	end
	rows[1] = { dungeonHeader = { name = instance.name, ask = ask, share = share } }
	for _, quest in ipairs(mine) do
		rows[#rows + 1] = { quest = quest, ready = quest.complete and not quest.failed or nil }
	end
	for _, quest in ipairs(missing) do
		rows[#rows + 1] = { missing = quest }
	end
	for _, done in ipairs(Dungeon.Missing(known, quests, faction, isDone, true)) do
		rows[#rows + 1] = { missing = done, done = true }
	end
	if #rows == 1 then -- nothing left here: say so, the list isn't broken
		rows[2] = { note = L.DUNGEON_NONE }
	end
	return rows
end

-- What MapScout knows of the dungeon's quests, or nil
function Dungeon.Known(instance)
	local api = rawget(_G, "MapScoutAPI")
	if type(api) ~= "table" or type(api.DungeonQuests) ~= "function" then
		return nil
	end
	local ok, list = pcall(api.DungeonQuests, api, instance.id, instance.name)
	return ok and type(list) == "table" and list or nil
end

local function canShare(questID)
	local log = rawget(_G, "C_QuestLog")
	return log ~= nil and log.IsPushableQuest ~= nil and log.IsPushableQuest(questID) == true
end

-- How to get a quest, as MapScout knows (#116), or nil
local function howToGet(questID)
	local api = rawget(_G, "MapScoutAPI")
	if type(api) ~= "table" or type(api.QuestHowToGet) ~= "function" then
		return nil
	end
	local ok, how = pcall(api.QuestHowToGet, api, questID)
	return ok and how or nil
end

local function isDone(questID)
	local log = rawget(_G, "C_QuestLog")
	return log ~= nil and log.IsQuestFlaggedCompleted ~= nil and log.IsQuestFlaggedCompleted(questID) == true
end

-- /qt dungeon: a preview of the dungeon cards, anywhere: three of them, one
-- missing and two done (until MapScout knows the dungeons' quests, #744)
Dungeon.preview = false
local PREVIEW = {
	{ questID = -1, title = "Artificiales esenciales", level = 30 },
	{ questID = -2, title = "El anillo mugriento", level = 29 },
	{ questID = -3, title = "El día después", level = 26 },
}

-- After a reload inside a dungeon the list is drawn before MapScout knows the
-- dungeon's quests (#115): while it knows none, ask again every RETRY seconds,
-- RETRIES times at most per dungeon
Dungeon.RETRY = 5
Dungeon.RETRIES = 24
local retried = { name = nil, count = 0, waiting = false }

local function retryLater(instance)
	if retried.name ~= instance.name then
		retried.name, retried.count = instance.name, 0
	end
	if retried.waiting or retried.count >= Dungeon.RETRIES then
		return
	end
	retried.waiting = true
	retried.count = retried.count + 1
	C_Timer.After(Dungeon.RETRY, function()
		retried.waiting = false
		if ns.Views then
			ns.Views.Refresh()
		end
	end)
end

-- The rows for the list, or nil outside an instance (UI/Views.lua)
function Dungeon.ViewRows(quests)
	if Dungeon.preview then
		return Dungeon.Rows(quests, { name = "Gnomeregan" }, PREVIEW, nil, function(id) return id < -1 end, canShare)
	end
	local instance = Dungeon.Current()
	if not instance then
		return nil
	end
	local faction = UnitFactionGroup and UnitFactionGroup("player")
	local known = Dungeon.Known(instance)
	if known == nil and type(rawget(_G, "MapScoutAPI")) == "table" then
		retryLater(instance) -- MapScout may still be loading its data
	end
	return Dungeon.Rows(quests, instance, known, faction, isDone, canShare, howToGet)
end

-- The cards of the missing and done quests ---------------------------------------------

local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"
local pool = {}

local function newCard(body)
	local card = CreateFrame("Frame", nil, body, "BackdropTemplate")
	card.slice = ns.Slice.Add(card, "BACKGROUND")
	card.border = ns.Border.Add(card) -- the plain look's frame
	card.dashes = {}
	for i = 1, 60 do
		local dash = card:CreateTexture(nil, "BORDER")
		dash:SetColorTexture(0.62, 0.58, 0.52, 0.9)
		card.dashes[i] = dash
	end
	card.icon = card:CreateTexture(nil, "ARTWORK")
	card.icon:SetSize(22, 22)
	card.icon:SetPoint("LEFT", 14, 0)
	local font = GameFontNormal:GetFont()
	card.mark = card:CreateFontString(nil, "ARTWORK")
	card.mark:SetFont(font, 24, "")
	card.mark:SetText("!")
	card.mark:SetPoint("CENTER", card.icon, "CENTER")
	card.title = card:CreateFontString(nil, "ARTWORK")
	card.title:SetFont(font, 14, "")
	card.title:SetJustifyH("LEFT")
	card.title:SetPoint("TOPLEFT", 44, -10)
	card.note = card:CreateFontString(nil, "ARTWORK")
	card.note:SetFont(font, 12, "")
	card.note:SetJustifyH("LEFT")
	card.note:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -4)
	-- a click shows the quest's details (MapScout's card)
	card:EnableMouse(true)
	card:SetScript("OnMouseUp", function(self, button)
		if button == "LeftButton" and self:IsMouseOver() and self.questID and ns.Details then
			ns.Details.Open(self.questID)
		end
	end)
	return card
end

-- A dashed border drawn with short marks, for the plain look
local function drawDashes(card, width, height, on)
	local step, long, thick, i = 10, 6, 2, 0
	local function mark(point, x, y, w, h)
		i = i + 1
		local dash = card.dashes[i]
		if dash then
			dash:ClearAllPoints()
			dash:SetPoint(point, card, point, x, y)
			dash:SetSize(w, h)
			dash:Show()
		end
	end
	if on then
		for x = 6, width - 6 - long, step do
			mark("TOPLEFT", x, 0, long, thick)
			mark("BOTTOMLEFT", x, 0, long, thick)
		end
		for y = 6, height - 6 - long, step do
			mark("TOPLEFT", 0, -y, thick, long)
			mark("TOPRIGHT", 0, -y, thick, long)
		end
	end
	for j = i + 1, #card.dashes do
		card.dashes[j]:Hide()
	end
end

-- "[30M] Title": the level in its difficulty's color, the title in the theme's
function Dungeon.TitleText(quest, look, difficulty)
	local title = look.title or { 1, 1, 1 }
	local text = ("|cff%02x%02x%02x%s|r"):format(title[1] * 255, title[2] * 255, title[3] * 255, quest.title)
	if not quest.level then
		return text
	end
	local tag = look.tag[difficulty] or look.tag.standard
	return ("|cff%02x%02x%02x[%dM]|r %s"):format(tag[1] * 255, tag[2] * 255, tag[3] * 255, quest.level, text)
end

-- Puts the card of a quest missing (or done) in the list's body; returns it and its height
function Dungeon.Place(body, index, missing, width, done)
	local card = pool[index]
	if not card then
		card = newCard(body)
		pool[index] = card
	end
	local look = ns.T().dungeon
	card.questID = missing.id > 0 and missing.id or nil -- not the preview's
	card:SetWidth(width)
	card.title:SetWidth(width - 60)
	local difficulty = missing.level and ns.Quests.Difficulty(missing.level, UnitLevel("player") or 1,
		ns.Quests.TrivialGap()) or "standard"
	card.title:SetText(Dungeon.TitleText(missing, look, difficulty))
	card.note:SetText(done and L.DUNGEON_DONE or missing.how or L.DUNGEON_MISSING)
	card.note:SetTextColor(unpack(look.note))
	local height = 10 + card.title:GetStringHeight() + 4 + card.note:GetStringHeight() + 10
	card:SetHeight(height)
	-- the theme's art, or the plain look: a dark card, dashed or framed
	local file = done and look.done or look.missing
	local sign = done and look.check or look.mark
	if file then
		card:SetBackdrop(nil)
		card.slice:Set(MEDIA .. file, look.corner, look.size, true, 0, not done)
		card.border:SetShown(false)
		drawDashes(card, width, height, false)
	else
		card.slice:SetShown(false)
		card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", insets = { left = 2, right = 2, top = 2, bottom = 2 } })
		card:SetBackdropColor(0.08, 0.07, 0.06, 0.92)
		card.border:SetShown(done == true)
		card.border:SetColor(0.62, 0.58, 0.52)
		drawDashes(card, width, height, not done)
	end
	local icon = sign.icon or (done and "queststracker/icon_check")
	card.icon:SetShown(icon ~= nil)
	card.mark:SetShown(icon == nil)
	if icon then
		card.icon:SetTexture(MEDIA .. icon)
		card.icon:SetVertexColor(unpack(sign.color))
	else
		card.mark:SetTextColor(unpack(sign.color))
	end
	card:Show()
	return card, height
end

-- Hides the cards from count + 1 on, and the note unless shown
function Dungeon.HideFrom(count, noteShown)
	for i = count + 1, #pool do
		pool[i]:Hide()
	end
	if Dungeon.note and not noteShown then
		Dungeon.note:Hide()
	end
end

-- The note when no quest of the dungeon is left: returns it and its height
function Dungeon.PlaceNote(body, text, width)
	local note = Dungeon.note
	if not note then
		note = CreateFrame("Frame", nil, body)
		note.text = note:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		note.text:SetPoint("TOP", 0, -8)
		note.text:SetJustifyH("CENTER")
		Dungeon.note = note
	end
	note:SetWidth(width)
	note.text:SetWidth(width - 20)
	note.text:SetText(text)
	note.text:SetTextColor(unpack(ns.T().section.text))
	local height = note.text:GetStringHeight() + 16
	note:SetHeight(height)
	note:Show()
	return note, height
end

-- The header: asking and sharing (#62) ---------------------------------------------------

Dungeon.LINE = 255 -- the most a chat line holds

-- The group's chat: the dungeon finder's instance chat, a raid, a party, or nil alone
function Dungeon.GroupChannel()
	if not (IsInGroup and IsInGroup()) then
		return nil
	end
	local instance = rawget(_G, "LE_PARTY_CATEGORY_INSTANCE")
	if instance and IsInGroup(instance) then
		return "INSTANCE_CHAT"
	end
	return IsInRaid and IsInRaid() and "RAID" or "PARTY"
end

-- A quest's chat link
function Dungeon.Link(quest)
	return ("|cffffff00|Hquest:%d:%d|h[%s]|h|r"):format(quest.id, quest.level or -1, quest.title)
end

-- The chat lines asking for the quests: "Can someone share: [a] [b]", as
-- many lines as they need (pure: tested)
function Dungeon.AskLines(quests, limit)
	limit = limit or Dungeon.LINE
	local lines, line = {}, L.DUNGEON_ASK_TEXT
	local empty = line
	for _, quest in ipairs(quests) do
		local link = Dungeon.Link(quest)
		if #line + 1 + #link > limit and line ~= empty then
			lines[#lines + 1] = line
			line = empty
		end
		line = line .. " " .. link
	end
	if line ~= empty then
		lines[#lines + 1] = line
	end
	return lines
end

function Dungeon.Ask(quests)
	local channel = Dungeon.GroupChannel()
	if not channel or #quests == 0 then
		return false
	end
	for _, line in ipairs(Dungeon.AskLines(quests)) do
		SendChatMessage(line, channel)
	end
	return true
end

Dungeon.SHARE_GAP = 0.5 -- seconds between quests shared (the game shares one at a time)

function Dungeon.Share(ids)
	local log = rawget(_G, "C_QuestLog")
	local push = rawget(_G, "QuestLogPushQuest")
	if not (Dungeon.GroupChannel() and log and log.SetSelectedQuest and push) or #ids == 0 then
		return false
	end
	for i, id in ipairs(ids) do
		C_Timer.After((i - 1) * Dungeon.SHARE_GAP, function()
			log.SetSelectedQuest(id)
			push()
		end)
	end
	return true
end

-- DungeonJournal's window on the dungeon, when it is loaded (its window only)
local function journal()
	local fdj = rawget(_G, "FDJ")
	return type(fdj) == "table" and type(fdj.OpenBossPage) == "function" and fdj or nil
end

function Dungeon.OpenJournal(name)
	local fdj = journal()
	if not fdj then
		return false
	end
	local frame = rawget(_G, "ForeverDungeonJournalFrame")
	if frame and not frame:IsShown() and fdj.ToggleJournal then
		pcall(fdj.ToggleJournal)
	end
	pcall(fdj.OpenBossPage, name)
	return true
end

local header

local function headerButton(parent)
	local button = CreateFrame("Button", nil, parent)
	button:SetHeight(32)
	button.slice = ns.Slice.Add(button, "BACKGROUND")
	button.label = button:CreateFontString(nil, "ARTWORK")
	button.label:SetFont(GameFontNormal:GetFont(), 14, "")
	button.label:SetPoint("CENTER")
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetColorTexture(1, 1, 1, 0.12)
	glow:SetPoint("TOPLEFT", 3, -3)
	glow:SetPoint("BOTTOMRIGHT", -3, 3)
	return button
end

local function buildHeader(body)
	header = CreateFrame("Frame", nil, body, "BackdropTemplate")
	header.name = header:CreateFontString(nil, "ARTWORK")
	header.name:SetFont(GameFontNormal:GetFont(), 16, "")
	header.name:SetJustifyH("LEFT")
	header.name:SetPoint("TOPLEFT", 16, -12)
	header.ask = headerButton(header)
	header.share = headerButton(header)
	header.ask:SetScript("OnClick", function(self)
		Dungeon.Ask(self.quests or {})
	end)
	header.share:SetScript("OnClick", function(self)
		Dungeon.Share(self.ids or {})
	end)
	header.journal = CreateFrame("Button", nil, header)
	header.journal:SetSize(26, 26)
	header.journal:SetPoint("TOPRIGHT", -14, -8)
	header.journal.icon = header.journal:CreateTexture(nil, "ARTWORK")
	header.journal.icon:SetAllPoints()
	header.journal.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
	header.journal:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	header.journal:SetScript("OnClick", function()
		Dungeon.OpenJournal(header.dungeon)
	end)
	header.journal:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(L.DUNGEON_JOURNAL)
		GameTooltip:Show()
	end)
	header.journal:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
end

local MEDIA_BUTTONS = { 16, 256, 64 }

-- "Ask for 3", or just "Ask for" with none (pure: tested)
function Dungeon.ButtonText(text, count)
	return count > 0 and ("%s %d"):format(text, count) or text
end

-- A button on or off, in the theme's art
local function paintButton(button, text, on, look)
	local file = on and look.button or look.buttonOff
	if file then
		button.slice:Set(MEDIA .. file, MEDIA_BUTTONS, 10, true)
	else
		button.slice:SetShown(false)
	end
	button.label:SetText(text)
	button.label:SetTextColor(unpack(on and look.buttonText or look.buttonOffText))
	button:SetEnabled(on)
end

-- Puts the dungeon's header in the list's body; returns it and its height
function Dungeon.PlaceHeader(body, info, width)
	if not header then
		buildHeader(body)
	end
	local theme = ns.T()
	local look = theme.dungeon
	header.dungeon = info.name
	header:SetWidth(width)
	-- a dark box with the dungeon's frame (the theme's), or the plain look's
	local files = theme.card.frameFiles
	ns.Themes.Dress(header, {
		bg = { 0.08, 0.07, 0.06, 0.92 },
		edge = theme.card.frames.dungeon,
		frame = files and { file = files.dungeon, corner = theme.card.frameCorner, size = theme.card.frameSize } or nil,
	}, { thickness = 2 })
	header.name:SetText(info.name)
	header.name:SetTextColor(unpack(theme.tabs.selected))
	header.name:SetWidth(width - 60)
	header.journal:SetShown(journal() ~= nil)
	local group = Dungeon.GroupChannel() ~= nil
	header.ask.quests, header.share.ids = info.ask, info.share
	local half = (width - 16 * 2 - 10) / 2
	header.ask:SetWidth(half)
	header.share:SetWidth(half)
	header.ask:ClearAllPoints()
	header.ask:SetPoint("TOPLEFT", 16, -42)
	header.share:ClearAllPoints()
	header.share:SetPoint("TOPRIGHT", -16, -42)
	paintButton(header.ask, Dungeon.ButtonText(L.DUNGEON_ASK, #info.ask), group and #info.ask > 0, look)
	paintButton(header.share, Dungeon.ButtonText(L.DUNGEON_SHARE, #info.share), group and #info.share > 0, look)
	local height = 42 + 32 + 14
	header:SetHeight(height)
	header:Show()
	return header, height
end

function Dungeon.HideHeader()
	if header then
		header:Hide()
	end
end

-- The group changes: the buttons turn on or off
ns.RegisterEvent("GROUP_ROSTER_UPDATE", "Dungeon", function()
	if header and header:IsShown() and ns.Views then
		ns.Views.Refresh()
	end
end)

-- Entering or leaving an instance: the list again
ns.RegisterEvent("PLAYER_ENTERING_WORLD", "Dungeon", function()
	if ns.Views then
		ns.Views.Refresh()
	end
end)

ns.RegisterCommand("dungeon", function()
	Dungeon.preview = not Dungeon.preview
	if ns.Views then
		ns.Views.Refresh()
	end
end, "HELP_DUNGEON")
