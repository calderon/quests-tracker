-- Quests Tracker: the New quest banner (#69).
--
-- Right after accepting a quest, a banner at the top of the list says so:
-- "New quest!", the quest's title as on its card, and one button: Stop
-- tracking (Forever tracks every quest accepted: the banner offers to undo
-- it), or Track for a quest the game didn't track. Either closes the banner.
-- It closes by itself after Banner.SHOW_FOR seconds, leaving the quest as it
-- is. Quests accepted in a row wait their turn, one banner at a time. It
-- never fades with the tracker: it is there to be seen.
-- The banner is the first row of the list (UI/Views.lua, UI/Cards.lua), so it
-- scrolls and fades out at the edges like the cards. Flat style; its
-- textured look comes with the theme (1.3).

local _, ns = ...
local L = ns.L

local Banner = {}
ns.Banner = Banner

Banner.SHOW_FOR = 30 -- seconds before it closes by itself
Banner.SETTLE = 0.5 -- seconds after accepting, for the log (and its tracking) to settle

local CREAM = { 0.97, 0.94, 0.87 }
local GOLD = { 0.86, 0.66, 0.26 }
local RED = { 0.55, 0.12, 0.08 }
local INK = { 0.20, 0.13, 0.06 }

-- The queue ------------------------------------------------------------------------

local queue = {} -- { id, auto (the game tracked it on accepting it) } waiting, the first one on show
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
		if mine == shownAt and queue[1] then
			Banner.Close() -- the quest stays as it is
		end
	end)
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

local function button(parent, text, bg, edge)
	local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
	b:SetSize(120, 32)
	b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", insets = { left = 2, right = 2, top = 2, bottom = 2 } })
	b:SetBackdropColor(bg[1], bg[2], bg[3], 1)
	b.border = ns.Border.Add(b)
	b.border:SetColor(unpack(edge))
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
	frame:SetBackdropColor(CREAM[1], CREAM[2], CREAM[3], 1)
	frame.border = ns.Border.Add(frame)
	frame.border:SetColor(unpack(GOLD))
	frame.border:SetThickness(3)
	frame:EnableMouse(true)

	local font = GameFontNormal:GetFont()
	frame.heading = frame:CreateFontString(nil, "ARTWORK")
	frame.heading:SetFont(font, 20, "")
	frame.heading:SetTextColor(RED[1], RED[2], RED[3])
	frame.heading:SetText(L.BANNER_TITLE)
	frame.heading:SetPoint("TOP", 0, -16)
	frame.title = frame:CreateFontString(nil, "ARTWORK")
	frame.title:SetFont(font, 15, "")
	frame.title:SetTextColor(INK[1], INK[2], INK[3])
	frame.title:SetJustifyH("CENTER")
	frame.title:SetPoint("TOP", frame.heading, "BOTTOM", 0, -10)

	frame.action = button(frame, L.BANNER_UNTRACK, { 0.62, 0.13, 0.10 }, GOLD)
	frame.action:SetWidth(170)
	frame.action.label:SetTextColor(1, 0.86, 0.45)
	frame.action:SetScript("OnClick", Banner.Toggle)
	frame.action:SetPoint("BOTTOM", 0, 16)
	return frame
end

-- Puts the banner for the quest in the list's body; returns it and its height
function Banner.Place(body, quest, width)
	if not Banner.frame then
		Banner.frame = build(body)
	end
	local frame = Banner.frame
	frame:SetWidth(width)
	frame.title:SetWidth(width - 60)
	frame.title:SetText(ns.Cards.Title(quest))
	frame.action.label:SetText(quest.tracked and L.BANNER_UNTRACK or L.BANNER_TRACK)
	local height = 16 + frame.heading:GetStringHeight() + 10 + frame.title:GetStringHeight() + 18 + 32 + 16
	frame:SetHeight(height)
	frame:Show()
	return frame, height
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
