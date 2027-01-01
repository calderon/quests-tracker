-- Core/Quests.lua: the model of the player's quests.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	return LoadAddonFile("Core/Quests.lua", ns)
end

local ELWYNN = { isHeader = true, title = "Elwynn Forest" }
local function quest(id, fields)
	local e = { questID = id, title = "Quest " .. id, level = 30 }
	for k, v in pairs(fields or {}) do
		e[k] = v
	end
	return e
end

describe("difficulty", function()
	before_each(ResetWoW)

	it("follows the quest log's colors", function()
		local Q = load().Quests
		assert.are.equal("impossible", Q.Difficulty(35, 30, 8))
		assert.are.equal("verydifficult", Q.Difficulty(33, 30, 8))
		assert.are.equal("difficult", Q.Difficulty(32, 30, 8))
		assert.are.equal("difficult", Q.Difficulty(28, 30, 8))
		assert.are.equal("standard", Q.Difficulty(27, 30, 8))
		assert.are.equal("standard", Q.Difficulty(22, 30, 8))
		assert.are.equal("trivial", Q.Difficulty(21, 30, 8))
	end)

	it("uses the game's gray range when it gives one", function()
		StubGlobals({ UnitQuestTrivialLevelRange = function() return 5 end })
		local Q = load().Quests
		assert.are.equal(5, Q.TrivialGap())
	end)
end)

describe("the game's own color", function()
	before_each(ResetWoW)

	it("comes first from the content difficulty, by the game's names", function()
		StubGlobals({
			Enum = { RelativeContentDifficulty = { Trivial = 0, Easy = 1, Fair = 2, Difficult = 3, Impossible = 4 } },
			C_PlayerInfo = { GetContentDifficultyQuestForPlayer = function(id) return id end },
		})
		local Q = load().Quests
		assert.are.same({ "trivial", "content" }, { Q.GameDifficulty(0, 20) })
		assert.are.same({ "standard", "content" }, { Q.GameDifficulty(1, 20) })
		assert.are.same({ "difficult", "content" }, { Q.GameDifficulty(2, 20) })
		assert.are.same({ "verydifficult", "content" }, { Q.GameDifficulty(3, 20) })
		assert.are.same({ "impossible", "content" }, { Q.GameDifficulty(4, 20) })
	end)

	it("else from the game's color for the level", function()
		local colors = { trivial = {}, standard = {}, difficult = {}, header = {} }
		StubGlobals({
			QuestDifficultyColors = colors,
			GetQuestDifficultyColor = function(level) return level < 25 and colors.standard or colors.difficult end,
		})
		local Q = load().Quests
		assert.are.same({ "standard", "color" }, { Q.GameDifficulty(1, 21) })
		assert.are.same({ "difficult", "color" }, { Q.GameDifficulty(1, 30) })
	end)

	it("is used by the model instead of the formula", function()
		StubGlobals({
			C_PlayerInfo = { GetContentDifficultyQuestForPlayer = function() return 1 end },
			C_QuestLog = FakeQuestLog({ quest(1, { level = 21 }) }),
		})
		local q = load().Quests.Read()[1]
		assert.are.equal("standard", q.difficulty) -- the formula would say trivial at level 30
		assert.are.equal("content", q.difficultySource)
	end)
end)

describe("tags", function()
	before_each(ResetWoW)

	it("tells dungeon and elite quests", function()
		local Q = load().Quests
		assert.are.same({ true, false }, { Q.Tags({ tagID = 81 }) })
		assert.are.same({ true, false }, { Q.Tags({ tagID = 85 }) })
		assert.are.same({ false, true }, { Q.Tags({ tagID = 1 }) })
		assert.are.same({ true, true }, { Q.Tags({ tagID = 81, isElite = true }) })
		assert.are.same({ false, false }, { Q.Tags({ tagID = 62 }) })
		assert.are.same({ false, false }, { Q.Tags(nil) })
	end)
end)

describe("reading the log", function()
	before_each(ResetWoW)

	it("gives each quest with its header as zone, skipping headers and hidden quests", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({
			ELWYNN,
			quest(1, { level = 32, objectives = { { text = "Wolf: 2/5", finished = false }, { text = "Bear: 1/1", finished = true } } }),
			quest(2, { isHidden = true }),
			{ isHeader = true, title = "Gnomeregan" },
			quest(3, { level = 28, tag = { tagID = 81 }, tracked = true, complete = true }),
		}) })
		local list = load().Quests.Read()
		assert.are.equal(2, #list)
		assert.are.same({
			id = 1, title = "Quest 1", level = 32, difficulty = "difficult", difficultySource = "formula", dungeon = false, elite = false,
			objectives = { { text = "Wolf: 2/5", done = false }, { text = "Bear: 1/1", done = true } },
			complete = false, failed = false, zone = "Elwynn Forest", onMap = false, tracked = false, logIndex = 2,
		}, list[1])
		assert.are.equal("Gnomeregan", list[2].zone)
		assert.is_true(list[2].dungeon and list[2].tracked and list[2].complete)
	end)

	it("leaves out empty objectives", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1, { objectives = { { text = "" }, { text = "Ore: 0/6" } } }) }) })
		assert.are.equal(1, #load().Quests.Read()[1].objectives)
	end)

	it("gives the player's level to a quest without one", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1, { level = 0 }) }) })
		assert.are.equal(30, load().Quests.Read()[1].level)
	end)

	it("is empty without the quest log API", function()
		assert.are.same({}, load().Quests.Read())
	end)
end)

describe("zones", function()
	before_each(ResetWoW)

	it("splits the quests in the player's zone from the rest, keeping their order", function()
		local Q = load().Quests
		local a = { zone = "Elwynn Forest" }
		local b = { zone = "Westfall" }
		local c = { zone = "Gnomeregan", onMap = true }
		local d = { zone = "Elwynn Forest" }
		local here, rest = Q.SplitByZone({ a, b, c, d }, "Elwynn Forest")
		assert.are.same({ a, c, d }, here)
		assert.are.same({ b }, rest)
	end)
end)

describe("keeping it up to date", function()
	before_each(ResetWoW)

	it("rebuilds once per burst of events and tells the listeners", function()
		local log = FakeQuestLog({ ELWYNN, quest(1) })
		StubGlobals({ C_QuestLog = log })
		local Q = load().Quests
		local told = 0
		Q.OnChange("view", function() told = told + 1 end)
		FireEvent("QUEST_LOG_UPDATE")
		FireEvent("QUEST_LOG_UPDATE")
		FireEvent("UNIT_QUEST_LOG_CHANGED", "player")
		RunTimers()
		assert.are.equal(1, told)
		assert.are.equal(1, #Q.All())
	end)

	it("doesn't tell the listeners when nothing they show changed", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1) }) })
		local Q = load().Quests
		local told = 0
		Q.OnChange("view", function() told = told + 1 end)
		FireEvent("QUEST_LOG_UPDATE")
		RunTimers()
		FireEvent("QUEST_LOG_UPDATE")
		RunTimers()
		assert.are.equal(1, told)
	end)

	it("tells them when an objective moves", function()
		local entry = quest(1, { objectives = { { text = "Wolf: 1/5" } } })
		StubGlobals({ C_QuestLog = FakeQuestLog({ entry }) })
		local Q = load().Quests
		local told = 0
		Q.OnChange("view", function() told = told + 1 end)
		FireEvent("QUEST_LOG_UPDATE")
		RunTimers()
		entry.objectives = { { text = "Wolf: 2/5" } }
		FireEvent("QUEST_LOG_UPDATE")
		RunTimers()
		assert.are.equal(2, told)
		assert.are.equal("Wolf: 2/5", Q.All()[1].objectives[1].text)
	end)

	it("ignores quest log changes of other units", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1) }) })
		local Q = load().Quests
		local told = 0
		Q.OnChange("view", function() told = told + 1 end)
		FireEvent("UNIT_QUEST_LOG_CHANGED", "party1")
		RunTimers()
		assert.are.equal(0, told)
	end)

	it("keeps telling the other listeners when one fails", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1) }) })
		local Q = load().Quests
		local told = false
		Q.OnChange("bad", function() error("boom") end)
		Q.OnChange("good", function() told = true end)
		Q.Rebuild()
		assert.is_true(told)
		assert.are.equal(1, #ReportedErrors())
	end)
end)

describe("objectives without a name yet", function()
	before_each(ResetWoW)

	it("keep only their progress", function()
		local Q = load().Quests
		assert.are.same({ "0/6", true }, { Q.Objective(" : 0/6") })
		assert.are.same({ "0/6", true }, { Q.Objective(": 0/6") })
		assert.are.same({ "Wolf: 0/6", false }, { Q.Objective("Wolf: 0/6") })
		assert.are.same({ "Explore the hut.", false }, { Q.Objective("Explore the hut.") })
	end)

	it("make the model ask for the quest once and read it again until the name comes", function()
		local entry = quest(1, { objectives = { { text = " : 0/6" } } })
		local log = FakeQuestLog({ entry, quest(2) })
		StubGlobals({ C_QuestLog = log })
		local Q = load().Quests
		local told = 0
		Q.OnChange("view", function() told = told + 1 end)
		FireEvent("QUEST_LOG_UPDATE")
		RunTimers()
		assert.are.equal("0/6", Q.All()[1].objectives[1].text)
		assert.is_true(Q.All()[1].nameless)
		assert.are.same({ 1 }, log.requested)
		assert.are.equal(1, PendingTimers()) -- tries again in a second
		RunTimers() -- still nameless: asked only once, nothing new for the views
		assert.are.same({ 1 }, log.requested)
		assert.are.equal(1, told)
		entry.objectives = { { text = "Sentinel core: 0/6" } }
		RunTimers()
		assert.are.equal("Sentinel core: 0/6", Q.All()[1].objectives[1].text)
		assert.is_nil(Q.All()[1].nameless)
		assert.are.equal(2, told)
		assert.are.equal(0, PendingTimers()) -- stops trying
	end)

	it("stop trying after a while", function()
		StubGlobals({ C_QuestLog = FakeQuestLog({ quest(1, { objectives = { { text = " : 0/6" } } }) }) })
		local Q = load().Quests
		Q.Rebuild()
		for _ = 1, Q.MAX_RETRIES + 5 do
			RunTimers()
		end
		assert.are.equal(0, PendingTimers())
	end)

	it("read the log again when the game gets an item, only while a name is missing", function()
		local entry = quest(1, { objectives = { { text = "Wolf: 0/6" } } })
		StubGlobals({ C_QuestLog = FakeQuestLog({ entry }) })
		local Q = load().Quests
		Q.Rebuild()
		FireEvent("GET_ITEM_INFO_RECEIVED", 123)
		assert.are.equal(0, PendingTimers())
		Q.MAX_RETRIES = 0 -- no retry timer, to see the event's own
		entry.objectives = { { text = " : 0/6" } }
		Q.Rebuild()
		assert.are.equal(0, PendingTimers())
		FireEvent("GET_ITEM_INFO_RECEIVED", 123)
		assert.are.equal(1, PendingTimers())
	end)
end)

describe("quest items", function()
	before_each(ResetWoW)

	it("are the item the game gives the quest to use", function()
		StubGlobals({ GetQuestLogSpecialItemInfo = function(index)
			if index == 4 then
				return "|cffffffff|Hitem:6436::::::::|h[Cajón]|h|r", 134400, 3, 1
			end
		end })
		local Quests = load().Quests
		assert.are.same({ link = "|cffffffff|Hitem:6436::::::::|h[Cajón]|h|r", texture = 134400, charges = 3, whenComplete = true },
			Quests.ItemOf(4))
		assert.is_nil(Quests.ItemOf(5))
	end)

	it("are nothing on a client without them", function()
		assert.is_nil(load().Quests.ItemOf(1))
	end)
end)

describe("item objectives", function()
	before_each(ResetWoW)

	it("give the name of the item they ask for", function()
		local Quests = load().Quests
		assert.are.equal("Cajón con agujeros", Quests.ItemName("Cajón con agujeros: 1/1"))
		assert.are.equal("Tubérculo hojazul", Quests.ItemName("Tubérculo hojazul: 0/6"))
		assert.is_nil(Quests.ItemName("Ready"))
	end)
end)

describe("timed quests (#148)", function()
	before_each(ResetWoW)

	it("end when the game says, and only those with a time limit", function()
		StubGlobals({ GetTime = function() return 1000 end,
			C_QuestLog = FakeQuestLog({ quest(1, { time = { 900, 100 } }), quest(2) }) })
		local list = load().Quests.Read()
		assert.are.equal(1800, list[1].timeEnd) -- 800 seconds from now
		assert.is_nil(list[2].timeEnd)
	end)

	it("read as a clock, orange under five minutes and red under one", function()
		local Quests = load().Quests
		assert.are.equal("12:34", Quests.Clock(754.6))
		assert.are.equal("0:05", Quests.Clock(5))
		assert.are.equal("1:02:03", Quests.Clock(3723))
		assert.are.equal("0:00", Quests.Clock(-3))
		assert.is_nil(Quests.Urgency(300))
		assert.are.equal("warn", Quests.Urgency(299))
		assert.are.equal("danger", Quests.Urgency(59))
	end)

	it("can be stood in for, and the stand-in fails when its time is up", function()
		local now = 1000
		StubGlobals({ GetTime = function() return now end, C_QuestLog = FakeQuestLog({ quest(1) }) })
		local Quests = load().Quests
		Quests.mock = { questID = 1, ends = 1060 }
		local q = Quests.Read()[1]
		assert.are.same({ 1060, false }, { q.timeEnd, q.failed })
		now = 1061
		assert.is_true(Quests.Read()[1].failed)
	end)
end)
