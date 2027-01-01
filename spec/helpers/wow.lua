-- Test helper (loaded by busted before the tests, see .busted).
-- Loads addon files the way the game does, and defines the few WoW API
-- functions that pure logic touches. Add stubs here only when a tested
-- module needs them; anything visual is tested in the game, not here.

local ADDON_NAME = "QuestsTracker"

-- A fresh addon namespace (the "ns" every addon file receives), with the
-- language files already loaded, as in the game (they come first in the .toc).
function NewNamespace()
	local ns = {}
	for _, path in ipairs({ "Locales/enUS.lua", "Locales/esES.lua" }) do
		assert(loadfile(path))(ADDON_NAME, ns)
	end
	return ns
end

-- Runs an addon file like the game does: with the addon name and the
-- shared namespace as its "..." arguments. Returns the namespace.
function LoadAddonFile(path, ns)
	ns = ns or NewNamespace()
	assert(loadfile(path))(ADDON_NAME, ns)
	return ns
end

-- Frames: CreateFrame returns a fake that remembers its events and scripts.
-- FireEvent(event, ...) sends a game event to every frame registered for it.
local frames = {}

local function newFrame()
	local frame = { events = {}, scripts = {} }
	function frame:RegisterEvent(event)
		self.events[event] = true
	end
	function frame:UnregisterEvent(event)
		self.events[event] = nil
	end
	function frame:SetScript(name, fn)
		self.scripts[name] = fn
	end
	function frame:GetScript(name)
		return self.scripts[name]
	end
	frames[#frames + 1] = frame
	return frame
end

function FireEvent(event, ...)
	for _, frame in ipairs(frames) do
		if frame.events[event] and frame.scripts.OnEvent then
			frame.scripts.OnEvent(frame, event, ...)
		end
	end
end

-- Chat: what the addon printed, without colour codes, one line per entry
local chat = {}

function ChatLog()
	return chat
end

-- Errors passed to the game's error handler
local errors = {}

function ReportedErrors()
	return errors
end

-- Timers don't run by themselves: a test runs them with RunTimers(), the
-- way time passing would.
local timers = {}

function RunTimers()
	local due = timers
	timers = {}
	for _, timer in ipairs(due) do
		if not timer.cancelled then
			timer.callback()
		end
	end
end

function PendingTimers()
	return #timers
end

-- FakeQuestLog(entries): a quest log made of entries like the game's
-- C_QuestLog.GetInfo gives ({ isHeader = true, title = "Elwynn Forest" } or
-- { questID, title, level }), with extra fields the fake reads for the other
-- calls: objectives, complete, failed, tag, tracked.
function FakeQuestLog(entries)
	local byID = {}
	for _, e in ipairs(entries) do
		if e.questID then
			byID[e.questID] = e
		end
	end
	C_QuestLog = {
		GetNumQuestLogEntries = function()
			return #entries
		end,
		GetInfo = function(i)
			return entries[i]
		end,
		GetQuestObjectives = function(id)
			return byID[id].objectives or {}
		end,
		IsComplete = function(id)
			return byID[id].complete == true
		end,
		IsFailed = function(id)
			return byID[id].failed == true
		end,
		GetQuestTagInfo = function(id)
			return byID[id].tag
		end,
		GetTimeAllowed = function(id) -- a timed quest: { total, elapsed } (#148)
			local time = byID[id].time
			if time then
				return time[1], time[2]
			end
		end,
		GetQuestWatchType = function(id)
			return byID[id].tracked and 0 or nil
		end,
		requested = {}, -- the quests RequestLoadQuestByID was called for, in order
		RequestLoadQuestByID = function(id)
			table.insert(C_QuestLog.requested, id)
		end,
	}
	return C_QuestLog
end

-- Puts the WoW stubs back as they start, with no frames, chat or errors.
-- Call it in each spec's before_each.
function ResetWoW()
	frames, chat, errors, timers = {}, {}, {}, {}
	GetLocale = function()
		return "enUS"
	end
	CreateFrame = newFrame
	DEFAULT_CHAT_FRAME = {
		AddMessage = function(_, msg)
			chat[#chat + 1] = (tostring(msg):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
		end,
	}
	geterrorhandler = function()
		return function(err)
			errors[#errors + 1] = err
		end
	end
	strtrim = function(s)
		return (s:gsub("^%s+", ""):gsub("%s+$", ""))
	end
	C_Timer = {
		After = function(seconds, callback)
			timers[#timers + 1] = { seconds = seconds, callback = callback }
		end,
	}
	SlashCmdList = {}
	UnitLevel = function()
		return 30
	end
	UnitQuestTrivialLevelRange = nil
	C_QuestLog = nil
	Enum, C_PlayerInfo, QuestDifficultyColors, GetQuestDifficultyColor = nil, nil, nil, nil
	LibStub, CopyTable, UIParent = nil, nil, nil
	ObjectiveTrackerFrame, InCombatLockdown, Questie, QuestieLoader = nil, nil, nil, nil
	Settings = nil
	C_Map, GetQuestUiMapID, OpenWorldMap, MapScoutAPI, InputUtil = nil, nil, nil, nil, nil
	QuestsTrackerDB, QuestsTrackerCharDB = nil, nil
	C_AddOns, IsAddOnLoaded, VoiceOver, Spoken = nil, nil, nil, nil
	GetQuestLogSpecialItemInfo, BridgeAPI, C_SuperTrack, UiMapPoint = nil, nil, nil, nil
	IsInInstance, GetInstanceInfo, UnitFactionGroup, IsInGroup, IsInRaid, SendChatMessage = nil, nil, nil, nil, nil, nil
	LE_PARTY_CATEGORY_INSTANCE = nil
end

-- StubGlobals({ name = value, ... }): replaces WoW globals for one test
-- (ResetWoW puts the usual ones back before the next).
function StubGlobals(list)
	for name, value in pairs(list) do
		_G[name] = value
	end
end

ResetWoW()
