-- Quests Tracker: the New quest banner (#69).
--
-- Right after accepting a quest, a banner at the top of the list says so:
-- "New quest!", the quest's title as on its card, and one button: Stop
-- tracking (Forever tracks every quest accepted: the banner offers to undo
-- it), or Track for a quest the game didn't track. Either closes the banner.
-- It closes by itself after Banner.SHOW_FOR seconds, leaving the quest as it
-- is. Quests accepted in a row wait their turn, one banner at a time. It
-- never fades with the tracker: it is there to be seen.
-- "More information" (#70) unfolds what the quest needs (its objectives) and
-- its zone: the quest log's header, and for a dungeon quest also where its
-- entrance is ("Gnomeregan, Dun Morogh", the entrance from MapScout). While
-- unfolded it doesn't close by itself; folded again, its 30 seconds start over.
-- The banner is the first row of the list (UI/Views.lua, UI/Cards.lua), so it
-- scrolls and fades out at the edges like the cards. Flat style; its
-- textured look comes with the theme (1.3).

local _, ns = ...
local L = ns.L

local Banner = {}
ns.Banner = Banner

Banner.SHOW_FOR = 30 -- seconds before it closes by itself
Banner.SETTLE = 0.5 -- seconds after accepting, for the log (and its tracking) to settle

-- Colors come from the theme in use (ns.T().banner, UI/Themes.lua)

-- The queue ------------------------------------------------------------------------

local queue = {} -- { id, auto (the game tracked it on accepting it) } waiting, the first one on show
local unfolded = false -- "More information" open on the banner on show
local shownAt = 0 -- a number per banner shown, so an old timer closes nothing

local function refresh()
	if ns.Views then
		ns.Views.Refresh()
	end
end

-- The quest on show, or nil
function Banner.Current()
	return queue[1] and queue[1].id
end

local function watched(questID)
	local log = rawget(_G, "C_QuestLog")
	return log ~= nil and log.GetQuestWatchType ~= nil and log.GetQuestWatchType(questID) ~= nil
end

local function startTimer()
	shownAt = shownAt + 1
	local mine = shownAt
	C_Timer.After(Banner.SHOW_FOR, function()
		if mine == shownAt and queue[1] and not unfolded then
			Banner.Close() -- the quest stays as it is
		end
	end)
end

-- More / Less information
function Banner.SetUnfolded(open)
	unfolded = open == true
	if not unfolded and queue[1] then
		startTimer() -- folded again: its time starts over
	end
	refresh()
end

function Banner.IsUnfolded()
	return unfolded
end

-- The quest's zone for the banner (pure but for the entrance: tested): the log's
-- header, and for a dungeon quest where its entrance is, "Gnomeregan, Dun Morogh"
function Banner.ZoneText(quest)
	local zone = quest.zone
	if not zone then
		return nil
	end
	local entrance = quest.dungeon and ns.Route and ns.Route.EntranceOf(zone)
	local map = rawget(_G, "C_Map")
	local info = entrance and map and map.GetMapInfo and map.GetMapInfo(entrance.mapID)
	if info and info.name and info.name ~= zone then
		return zone .. ", " .. info.name
	end
	return zone
end

-- A quest was accepted: its banner, now or after the ones waiting
function Banner.Add(questID)
	if type(questID) ~= "number" then
		return false
	end
	for _, entry in ipairs(queue) do
		if entry.id == questID then
			return false
		end
	end
	queue[#queue + 1] = { id = questID, auto = watched(questID) }
	if #queue == 1 then
		startTimer()
		refresh()
	end
	return true
end

-- Closes the banner on show, leaving the quest as it is (by itself); the
-- next one follows
function Banner.Close()
	if not queue[1] then
		return
	end
	table.remove(queue, 1)
	unfolded = false
	if queue[1] then
		startTimer()
	else
		shownAt = shownAt + 1
	end
	refresh()
end

-- The button: untracks the quest (tracks it, if it isn't) and closes its banner
function Banner.Toggle()
	local entry = queue[1]
	local log = rawget(_G, "C_QuestLog")
	if entry and log then
		if watched(entry.id) then
			if log.RemoveQuestWatch then
				log.RemoveQuestWatch(entry.id)
			end
		elseif log.AddQuestWatch then
			log.AddQuestWatch(entry.id)
		end
	end
	Banner.Close()
end

-- A quest no longer in the log (abandoned, turned in) leaves the queue
function Banner.Forget(questID)
	for i, entry in ipairs(queue) do
		if entry.id == questID then
			if i == 1 then
				Banner.Close()
			else
				table.remove(queue, i)
			end
			return
		end
	end
end

-- The rows of the list start with it (UI/Views.lua)
function Banner.Rows(quests)
	local entry = queue[1]
	if not entry then
		return {}
	end
	for _, quest in ipairs(quests) do
		if quest.id == entry.id then
			if quest.tracked and not entry.auto then -- tracked meanwhile, by hand: nothing to ask
				C_Timer.After(0, Banner.Close)
				return {}
			end
			return { { banner = quest } }
		end
	end
	return {} -- not read into the log yet: shown with the next redraw
end

-- The frame -------------------------------------------------------------------------

local function button(parent, text)
	local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
	b:SetSize(120, 32)
	b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", insets = { left = 2, right = 2, top = 2, bottom = 2 } })
	b.border = ns.Border.Add(b)
	b.border:SetThickness(2)
	b.label = b:CreateFontString(nil, "ARTWORK")
	b.label:SetFont(GameFontNormal:GetFont(), 14, "")
	b.label:SetPoint("CENTER")
	b.label:SetText(text)
	local glow = b:CreateTexture(nil, "HIGHLIGHT")
	glow:SetColorTexture(1, 1, 1, 0.12)
	glow:SetPoint("TOPLEFT", 3, -3)
	glow:SetPoint("BOTTOMRIGHT", -3, 3)
	return b
end

local function build(body)
	local frame = CreateFrame("Frame", nil, body, "BackdropTemplate")
	frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	frame.border = ns.Border.Add(frame)
	frame.border:SetThickness(3)
	frame:EnableMouse(true)

	local font = GameFontNormal:GetFont()
	frame.heading = frame:CreateFontString(nil, "ARTWORK")
	frame.heading:SetFont(font, 20, "")
	frame.heading:SetText(L.BANNER_TITLE)
	frame.heading:SetPoint("TOP", 0, -16)
	frame.title = frame:CreateFontString(nil, "ARTWORK")
	frame.title:SetFont(font, 15, "")
	frame.title:SetJustifyH("CENTER")
	frame.title:SetPoint("TOP", frame.heading, "BOTTOM", 0, -10)

	-- "More information": a link under the title
	frame.more = CreateFrame("Button", nil, frame)
	frame.more:SetHeight(20)
	frame.more.label = frame.more:CreateFontString(nil, "ARTWORK")
	frame.more.label:SetFont(font, 13, "")
	frame.more.label:SetPoint("CENTER")
	frame.more.line = frame.more:CreateTexture(nil, "ARTWORK")
	frame.more.line:SetHeight(1)
	frame.more.line:SetPoint("TOPLEFT", frame.more.label, "BOTTOMLEFT", 0, -1)
	frame.more.line:SetPoint("TOPRIGHT", frame.more.label, "BOTTOMRIGHT", 0, -1)
	frame.more:SetScript("OnClick", function()
		Banner.SetUnfolded(not unfolded)
	end)
	-- What it unfolds: a dark box with "You need" and "Zone"
	frame.info = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	frame.info:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", insets = { left = 2, right = 2, top = 2, bottom = 2 } })
	frame.info.border = ns.Border.Add(frame.info)
	frame.info.border:SetThickness(2)
	frame.info.text = frame.info:CreateFontString(nil, "ARTWORK")
	frame.info.text:SetFont(font, 13, "")
	frame.info.text:SetJustifyH("LEFT")
	frame.info.text:SetSpacing(3)
	frame.info.text:SetPoint("TOPLEFT", 12, -10)

	frame.action = button(frame, L.BANNER_UNTRACK)
	frame.action:SetWidth(170)
	frame.action:SetScript("OnClick", Banner.Toggle)
	frame.action:SetPoint("BOTTOM", 0, 16)
	return frame
end

-- Paints the banner in the theme in use
local function paint(frame)
	local colors = ns.T().banner
	frame:SetBackdropColor(colors.bg[1], colors.bg[2], colors.bg[3], 1)
	frame.border:SetColor(unpack(colors.edge))
	frame.heading:SetTextColor(unpack(colors.heading))
	frame.title:SetTextColor(unpack(colors.title))
	frame.more.label:SetTextColor(unpack(colors.link))
	local link = colors.link
	frame.more.line:SetColorTexture(link[1], link[2], link[3], 0.8)
	local info = colors.info
	frame.info:SetBackdropColor(info.bg[1], info.bg[2], info.bg[3], 1)
	frame.info.border:SetColor(unpack(info.edge))
	frame.info.text:SetTextColor(unpack(info.text))
	local action = colors.action
	frame.action:SetBackdropColor(action.bg[1], action.bg[2], action.bg[3], 1)
	frame.action.border:SetColor(unpack(action.edge))
	frame.action.label:SetTextColor(unpack(action.text))
end

-- Puts the banner for the quest in the list's body; returns it and its height
function Banner.Place(body, quest, width)
	if not Banner.frame then
		Banner.frame = build(body)
	end
	local frame = Banner.frame
	paint(frame)
	frame:SetWidth(width)
	frame.title:SetWidth(width - 60)
	frame.title:SetText(ns.Cards.Title(quest))
	frame.action.label:SetText(quest.tracked and L.BANNER_UNTRACK or L.BANNER_TRACK)
	local y = 16 + frame.heading:GetStringHeight() + 10 + frame.title:GetStringHeight() + 10
	frame.more.label:SetText(unfolded and L.BANNER_LESS or L.BANNER_MORE)
	frame.more:SetWidth(frame.more.label:GetStringWidth() + 8)
	frame.more:ClearAllPoints()
	frame.more:SetPoint("TOP", frame, "TOP", 0, -y)
	y = y + 20 + 10
	frame.info:SetShown(unfolded)
	if unfolded then
		frame.info.text:SetWidth(width - 60)
		frame.info.text:SetText(Banner.InfoText(quest, Banner.ZoneText(quest)))
		local infoHeight = frame.info.text:GetStringHeight() + 20
		frame.info:ClearAllPoints()
		frame.info:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -y)
		frame.info:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -y)
		frame.info:SetHeight(infoHeight)
		y = y + infoHeight + 12
	end
	local height = y + 32 + 16
	frame:SetHeight(height)
	frame:Show()
	return frame, height
end

-- What "More information" says (pure: tested): "You need" and the
-- objectives, then "Zone" and its zone, each heading in gold
function Banner.InfoText(quest, zone)
	local gold = "|cff" .. ns.T().banner.info.heading .. "%s|r"
	local parts = {}
	local lines = {}
	for _, objective in ipairs(quest.objectives or {}) do
		lines[#lines + 1] = objective.text
	end
	if #lines > 0 then
		parts[#parts + 1] = gold:format(L.BANNER_NEEDS) .. "\n" .. table.concat(lines, "\n")
	end
	if zone then
		parts[#parts + 1] = gold:format(L.BANNER_ZONE) .. "\n" .. zone
	end
	if #parts == 0 then
		return L.BANNER_NOTHING
	end
	return table.concat(parts, "\n\n")
end

function Banner.HideFrame()
	if Banner.frame then
		Banner.frame:Hide()
	end
end

-- Events ------------------------------------------------------------------------------

-- QUEST_ACCEPTED gives the quest's ID (older clients: its log index first)
ns.RegisterEvent("QUEST_ACCEPTED", "Banner", function(_, first, second)
	local questID = second or first
	-- a moment later: the game may track it by itself, and the log reads it
	C_Timer.After(Banner.SETTLE, function()
		Banner.Add(questID)
	end)
end)

ns.RegisterEvent("QUEST_REMOVED", "Banner", function(_, questID)
	Banner.Forget(questID)
end)
