-- Quests Tracker: one model of the player's quests for every view.
--
-- ns.Quests.All() gives the quests of the log, in log order, each as
--   { id, title, level, difficulty, dungeon, elite, objectives = { { text, done } },
--     complete, failed, zone, onMap, tracked, logIndex, item = { link, texture, charges, whenComplete },
--     timeEnd (a timed quest: GetTime() when its time runs out, #148) }
-- (zone: the log's header the quest is under, usually its zone or dungeon).
-- ns.Quests.OnChange(owner, fn) calls fn(quests) whenever the model changes.
--
-- Kept up to date on quest log events. The game sends them in bursts (a kill
-- can send several QUEST_LOG_UPDATE), so a burst schedules one rebuild, and
-- the views are only told when something they show actually changed.

local _, ns = ...

local Quests = {}
ns.Quests = Quests

-- Difficulty ---------------------------------------------------------------
-- How hard a quest is for the player, as the quest log colors it: a key of
-- the game's QuestDifficultyColors.

Quests.TRIVIAL_GAP = 8 -- gray quests, when the game doesn't say its own range

function Quests.TrivialGap()
	local gap = UnitQuestTrivialLevelRange and UnitQuestTrivialLevelRange("player")
	return gap or Quests.TRIVIAL_GAP
end

function Quests.Difficulty(questLevel, playerLevel, trivialGap)
	local above = questLevel - playerLevel
	if above >= 5 then
		return "impossible" -- red
	elseif above >= 3 then
		return "verydifficult" -- orange
	elseif above >= -2 then
		return "difficult" -- yellow
	elseif -above <= trivialGap then
		return "standard" -- green
	end
	return "trivial" -- gray
end

-- The game's own color for a quest, as its quest log shows it: from
-- C_PlayerInfo.GetContentDifficultyQuestForPlayer (modern clients), else from
-- GetQuestDifficultyColor. Returns the difficulty key and where it came from,
-- or nil when the game gives neither (then Quests.Difficulty is used).
local RELATIVE = { Trivial = "trivial", Easy = "standard", Fair = "difficult", Difficult = "verydifficult", Impossible = "impossible" }
local RELATIVE_BY_NUMBER = { [0] = "trivial", [1] = "standard", [2] = "difficult", [3] = "verydifficult", [4] = "impossible" }

function Quests.GameDifficulty(questID, level)
	local info = rawget(_G, "C_PlayerInfo")
	if info and info.GetContentDifficultyQuestForPlayer then
		local value = info.GetContentDifficultyQuestForPlayer(questID)
		local enum = Enum and Enum.RelativeContentDifficulty
		if enum and value ~= nil then
			for name, number in pairs(enum) do
				if number == value and RELATIVE[name] then
					return RELATIVE[name], "content"
				end
			end
		end
		if RELATIVE_BY_NUMBER[value] then
			return RELATIVE_BY_NUMBER[value], "content"
		end
	end
	local colorOf, colors = rawget(_G, "GetQuestDifficultyColor"), rawget(_G, "QuestDifficultyColors")
	if colorOf and type(colors) == "table" then
		local color = colorOf(level)
		for key, value in pairs(colors) do
			if value == color and key ~= "header" then
				return key, "color"
			end
		end
	end
	return nil
end

-- Tags -----------------------------------------------------------------------
-- C_QuestLog.GetQuestTagInfo: tagID 81 (Dungeon) and 85 (Heroic) are dungeon
-- quests; isElite, or tagID 1 (Group, shown as Elite in this client), elite.

local DUNGEON_TAGS = { [81] = true, [85] = true }
local ELITE_TAG = 1

function Quests.Tags(tag)
	if type(tag) ~= "table" then
		return false, false
	end
	return DUNGEON_TAGS[tag.tagID] == true, tag.isElite == true or tag.tagID == ELITE_TAG
end

-- Reading the log --------------------------------------------------------------

local function call(fn, ...)
	if fn then
		return fn(...)
	end
end

-- Until the client has the name of an objective's item or creature, the game
-- gives its text without it (" : 0/6"); the name comes a little later (seen in
-- Forever, 28/12/2026). Such an objective keeps only its progress ("0/6") and
-- is marked nameless, so the model asks for the quest and reads it again.
function Quests.Objective(text)
	local rest = text:match("^%s*:%s*(.*)$")
	if rest then
		return rest, true
	end
	return text, false
end

-- The item's name in an item objective's text: "Cajón con agujeros: 1/1"
function Quests.ItemName(text)
	local name = text:match("^(.-)%s*:%s*%d+%s*/%s*%d+%s*$")
	return name ~= "" and name or nil
end

local function objectivesOf(questID)
	local list, nameless = {}, false
	for _, objective in ipairs(call(C_QuestLog.GetQuestObjectives, questID) or {}) do
		if type(objective.text) == "string" and objective.text ~= "" then
			local text, missing = Quests.Objective(objective.text)
			local entry = { text = text, done = objective.finished == true }
			if objective.type == "item" and not missing then
				-- the item it asks for, to find it in the bags (UI/Items.lua)
				entry.itemName = Quests.ItemName(text)
				entry.itemID = type(objective.objectID) == "number" and objective.objectID > 0 and objective.objectID or nil
			end
			list[#list + 1] = entry
			nameless = nameless or missing
		end
	end
	return list, nameless
end

-- The item the quest gives to use (the game's "special item"), or nil:
-- { link, texture, charges, whenComplete (shown also once complete) }
function Quests.ItemOf(logIndex)
	local read = rawget(_G, "GetQuestLogSpecialItemInfo")
	if not read then
		return nil
	end
	local ok, link, texture, charges, whenComplete = pcall(read, logIndex)
	if not ok or type(link) ~= "string" or not link:match("item:%d+") then
		return nil
	end
	return { link = link, texture = texture, charges = charges, whenComplete = whenComplete == true or whenComplete == 1 }
end

-- Timed quests (#148) ----------------------------------------------------------
-- Some quests must be done in a time once accepted. The game says how long
-- (C_QuestLog.GetTimeAllowed: the time allowed and what has gone by); each
-- card counts down to timeEnd. Quests.mock stands for one while none is at
-- hand (/qt timer: they are rare), and fails it when its time is up.

Quests.mock = nil -- { questID, ends }

-- Seconds left of a quest's time, or nil when it has no time limit
function Quests.TimeLeft(questID)
	local mock = Quests.mock
	if mock and mock.questID == questID then
		return math.max(0, mock.ends - GetTime())
	end
	local allowed = C_QuestLog and C_QuestLog.GetTimeAllowed
	if allowed then
		local ok, total, elapsed = pcall(allowed, questID)
		if ok and type(total) == "number" and total > 0 and type(elapsed) == "number" then
			return math.max(0, total - elapsed)
		end
	end
	return nil
end

-- "12:34", "1:02:03" (pure)
function Quests.Clock(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	local hours, minutes, secs = math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60
	if hours > 0 then
		return ("%d:%02d:%02d"):format(hours, minutes, secs)
	end
	return ("%d:%02d"):format(minutes, secs)
end

Quests.WARN = 300 -- seconds: orange, and a warning
Quests.DANGER = 60 -- seconds: red, and the last warning

-- "danger" under a minute, "warn" under five, else nil (pure)
function Quests.Urgency(seconds)
	if seconds < Quests.DANGER then
		return "danger"
	elseif seconds < Quests.WARN then
		return "warn"
	end
	return nil
end

local function isComplete(questID, info)
	if C_QuestLog.IsComplete then
		return C_QuestLog.IsComplete(questID) == true
	end
	return info.isComplete == true or info.isComplete == 1
end

local function isFailed(questID, info)
	local mock = Quests.mock
	if mock and mock.questID == questID and mock.ends <= GetTime() then
		return true -- the stand-in's time is up: failed, as the game would
	end
	if C_QuestLog.IsFailed then
		return C_QuestLog.IsFailed(questID) == true
	end
	return info.isComplete == -1
end

-- The quests of the log, read from the game now, in log order
function Quests.Read()
	local list = {}
	if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
		return list
	end
	local playerLevel, gap = UnitLevel("player") or 1, Quests.TrivialGap()
	local header
	for i = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
		local info = C_QuestLog.GetInfo(i)
		if info and info.isHeader then
			header = info.title
		elseif info and not info.isHidden and info.questID and info.questID > 0 and info.title then
			local questID = info.questID
			local level = info.level and info.level > 0 and info.level or playerLevel
			local difficulty, source = Quests.GameDifficulty(questID, info.difficultyLevel or level)
			if not difficulty then
				difficulty, source = Quests.Difficulty(info.difficultyLevel or level, playerLevel, gap), "formula"
			end
			local tag = call(C_QuestLog.GetQuestTagInfo, questID)
			local dungeon, elite = Quests.Tags(tag)
			local objectives, nameless = objectivesOf(questID)
			local left = Quests.TimeLeft(questID)
			list[#list + 1] = {
				id = questID,
				title = info.title,
				level = level,
				difficulty = difficulty,
				difficultySource = source, -- content, color or formula (/qt quests)
				dungeon = dungeon,
				elite = elite,
				objectives = objectives,
				nameless = nameless or nil, -- some objective still waits for its name
				complete = isComplete(questID, info),
				failed = isFailed(questID, info),
				zone = header,
				onMap = info.isOnMap == true,
				tracked = call(C_QuestLog.GetQuestWatchType, questID) ~= nil,
				logIndex = i, -- for its item (UI/Items.lua)
				group = info.suggestedGroup, -- shown by /qt quests (how the game marks elite quests)
				tagID = type(tag) == "table" and tag.tagID or nil,
				item = Quests.ItemOf(i),
				timeEnd = left and GetTime() + left or nil,
			}
		end
	end
	return list
end

-- Everything a view shows of the quests, as one string: two models with the
-- same signature look the same
function Quests.Signature(list)
	local parts = {}
	for _, q in ipairs(list) do
		parts[#parts + 1] = table.concat({
			q.id, q.title, q.level, q.difficulty, tostring(q.dungeon), tostring(q.elite),
			tostring(q.complete), tostring(q.failed), q.zone or "", tostring(q.onMap), tostring(q.tracked),
			q.item and q.item.link or "", q.logIndex or 0, tostring(q.timeEnd ~= nil),
		}, "\1")
		for _, o in ipairs(q.objectives) do
			parts[#parts + 1] = o.text .. "\1" .. tostring(o.done)
		end
	end
	return table.concat(parts, "\2")
end

-- Zones ----------------------------------------------------------------------
-- A quest is in the player's zone when its header is the zone's name, or when
-- the game puts it on the map the player is in.

function Quests.InZone(quest, zoneName)
	return quest.onMap or (zoneName ~= nil and quest.zone == zoneName)
end

-- The quests in the player's zone and the rest, each in the order given
function Quests.SplitByZone(list, zoneName)
	local here, rest = {}, {}
	for _, quest in ipairs(list) do
		if Quests.InZone(quest, zoneName) then
			here[#here + 1] = quest
		else
			rest[#rest + 1] = quest
		end
	end
	return here, rest
end

-- Keeping it up to date -------------------------------------------------------

local quests, signature = {}, nil
local listeners, order = {}, {}
local scheduled = false
local waiting = false -- some objective has no name yet
local retries = 0
local requested = {} -- quests already asked for
Quests.MAX_RETRIES = 30 -- once a second, while some name is missing

function Quests.All()
	return quests
end

function Quests.OnChange(owner, fn)
	if not listeners[owner] then
		order[#order + 1] = owner
	end
	listeners[owner] = fn
end

local schedule -- defined below

-- Asks the game for the quests with a nameless objective, and reads the log
-- again in a second while names are missing (up to MAX_RETRIES times)
local function waitForNames(list)
	waiting = false
	for _, quest in ipairs(list) do
		if quest.nameless then
			waiting = true
			if not requested[quest.id] then
				requested[quest.id] = true
				call(C_QuestLog.RequestLoadQuestByID, quest.id)
			end
		end
	end
	if not waiting then
		retries = 0
	elseif retries < Quests.MAX_RETRIES then
		retries = retries + 1
		schedule(1)
	end
end

function Quests.Rebuild()
	scheduled = false
	local list = Quests.Read()
	waitForNames(list)
	local sig = Quests.Signature(list)
	if sig == signature then
		return
	end
	quests, signature = list, sig
	for _, owner in ipairs(order) do
		local ok, err = pcall(listeners[owner], quests)
		if not ok then
			geterrorhandler()(err)
		end
	end
end

schedule = function(seconds)
	if not scheduled then
		scheduled = true
		C_Timer.After(seconds or 0.1, Quests.Rebuild)
	end
end

for _, event in ipairs({
	"PLAYER_LOGIN", "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN",
	"QUEST_WATCH_LIST_CHANGED", "UNIT_QUEST_LOG_CHANGED", "PLAYER_LEVEL_UP",
}) do
	ns.RegisterEvent(event, "Quests", function(_, unit)
		if event == "UNIT_QUEST_LOG_CHANGED" and unit ~= "player" then
			return
		end
		schedule()
	end)
end

-- What the game sends when it gets a quest or an item it was missing: only
-- worth a new read while some objective waits for its name
for _, event in ipairs({ "QUEST_DATA_LOAD_RESULT", "GET_ITEM_INFO_RECEIVED" }) do
	ns.RegisterEvent(event, "Quests", function()
		if waiting then
			schedule()
		end
	end)
end

-- /qt quests: what the model has, to check it against the game ---------

ns.RegisterCommand("quests", function()
	Quests.Rebuild()
	ns.Print(#quests .. " quests")
	for _, q in ipairs(quests) do
		local flags = (q.dungeon and " dungeon" or "") .. (q.elite and " elite" or "")
			.. (q.complete and " complete" or "") .. (q.failed and " failed" or "")
			.. (q.tracked and " tracked" or "") .. (q.onMap and " onMap" or "")
		DEFAULT_CHAT_FRAME:AddMessage(("  [%d] %s (%d, %s by %s) %s%s group:%s tag:%s"):format(q.level, q.title, q.id,
			q.difficulty, q.difficultySource, q.zone or "-", flags, tostring(q.group), tostring(q.tagID)))
		for _, o in ipairs(q.objectives) do
			DEFAULT_CHAT_FRAME:AddMessage("      " .. (o.done and "done: " or "") .. o.text)
		end
	end
end, "HELP_QUESTS")
