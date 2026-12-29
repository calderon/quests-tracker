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

-- The rows inside the instance: its quests of the log (by level, the ready
-- ones in their light blue), then the missing ones, then those done
function Dungeon.Rows(quests, instance, known, faction, isDone)
	local rows = {}
	local mine = Dungeon.InLog(quests, instance.name)
	if ns.Views then
		ns.Views.Sort(mine)
	end
	for _, quest in ipairs(mine) do
		rows[#rows + 1] = { quest = quest, ready = quest.complete and not quest.failed or nil }
	end
	for _, missing in ipairs(Dungeon.Missing(known, quests, faction, isDone, false)) do
		rows[#rows + 1] = { missing = missing }
	end
	for _, done in ipairs(Dungeon.Missing(known, quests, faction, isDone, true)) do
		rows[#rows + 1] = { missing = done, done = true }
	end
	if #rows == 0 then -- nothing left here: say so, the list isn't broken
		rows[1] = { note = L.DUNGEON_NONE }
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

-- The rows for the list, or nil outside an instance (UI/Views.lua)
function Dungeon.ViewRows(quests)
	if Dungeon.preview then
		return Dungeon.Rows(quests, { name = "" }, PREVIEW, nil, function(id) return id < -1 end)
	end
	local instance = Dungeon.Current()
	if not instance then
		return nil
	end
	local faction = UnitFactionGroup and UnitFactionGroup("player")
	return Dungeon.Rows(quests, instance, Dungeon.Known(instance), faction, isDone)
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
	card.note:SetText(done and L.DUNGEON_DONE or L.DUNGEON_MISSING)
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
