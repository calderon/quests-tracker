-- Quests Tracker: the countdown of timed quests (#148).
--
-- While some quest of the log has a time limit (Core/Quests.lua: timeEnd),
-- once a second each card's time line is drawn again (UI/Cards.lua:
-- PaintTimer) and, at five minutes and at one minute left, a warning shows
-- in the middle of the screen and in the chat, once each. Timed quests are
-- rare: /qt timer <seconds> gives one a time limit (Quests.mock) to see it.

local _, ns = ...
local L = ns.L

local Timers = {}
ns.Timers = Timers

Timers.EVERY = 1 -- seconds between two redraws
Timers.MOCK_SECONDS = 330 -- /qt timer alone: the first warning comes in half a minute

local ticker
local warned = {} -- "questID:threshold" -> true

-- The thresholds a quest with this many seconds left has crossed and not
-- been warned of yet (pure: warned is the set above)
function Timers.Due(questID, left, warnedSet)
	local due = {}
	for _, threshold in ipairs({ ns.Quests.WARN, ns.Quests.DANGER }) do
		local key = questID .. ":" .. threshold
		if left > 0 and left <= threshold and not warnedSet[key] then
			due[#due + 1] = key
		end
	end
	return due
end

local function warn(quest, left)
	local text = L.TIMER_WARNING:format(quest.title, ns.Quests.Clock(left))
	local color = ns.Cards.URGENCY[ns.Quests.Urgency(left)] or ns.Cards.URGENCY.warn
	if UIErrorsFrame then
		UIErrorsFrame:AddMessage(text, color[1], color[2], color[3])
	end
	ns.Print(text)
end

function Timers.Tick()
	local now = GetTime()
	ns.Cards.Each(function(card)
		local quest = card.quest
		if quest and quest.timeEnd and card.lines then
			for _, line in ipairs(card.lines) do
				if line.timer and line:IsShown() then
					ns.Cards.PaintTimer(line, quest)
				end
			end
		end
	end)
	for _, quest in ipairs(ns.Quests.All()) do
		if quest.timeEnd and not quest.failed and not quest.complete then
			local left = quest.timeEnd - now
			local due = Timers.Due(quest.id, left, warned)
			for _, key in ipairs(due) do
				warned[key] = true
			end
			if #due > 0 then
				warn(quest, left) -- one message, though two thresholds went by at once
			end
			local mock = ns.Quests.mock
			if left <= 0 and mock and mock.questID == quest.id then
				ns.Quests.Rebuild() -- the stand-in's time is up: it fails
			end
		end
	end
end

-- Counting only while some quest is timed
local function follow(quests)
	local timed = false
	for _, quest in ipairs(quests) do
		if quest.timeEnd and not quest.failed and not quest.complete then
			timed = true
			break
		end
	end
	if timed and not ticker then
		ticker = C_Timer.NewTicker(Timers.EVERY, Timers.Tick)
	elseif not timed and ticker then
		ticker:Cancel()
		ticker = nil
	end
end
ns.Quests.OnChange("Timers", follow)

-- /qt timer [seconds]: a time limit for the first tracked quest (else the
-- first of the log), to see the countdown; again, it goes
ns.RegisterCommand("timer", function(rest)
	local Quests = ns.Quests
	if Quests.mock then
		Quests.mock = nil
		Quests.Rebuild()
		return
	end
	local chosen
	for _, quest in ipairs(Quests.All()) do
		if not quest.failed and not quest.complete and (quest.tracked or not chosen) then
			chosen = quest
			if quest.tracked then
				break
			end
		end
	end
	if not chosen then
		ns.Print(L.TIMER_NO_QUEST)
		return
	end
	local seconds = tonumber(rest) or Timers.MOCK_SECONDS
	Quests.mock = { questID = chosen.id, ends = GetTime() + seconds }
	for key in pairs(warned) do
		if key:match("^" .. chosen.id .. ":") then
			warned[key] = nil
		end
	end
	ns.Print(L.TIMER_MOCK:format(chosen.title, Quests.Clock(seconds)))
	Quests.Rebuild()
end, "HELP_TIMER")
