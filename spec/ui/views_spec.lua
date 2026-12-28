-- UI/Views.lua: the rows of the Log view.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("Core/Quests.lua", ns)
	LoadAddonFile("UI/Themes.lua", ns)
	return LoadAddonFile("UI/Views.lua", ns)
end

local function titles(rows)
	local out = {}
	for _, row in ipairs(rows) do
		out[#out + 1] = row.quest and row.quest.title or ("[" .. row.section .. (row.collapsed and "+" or "-") .. "]")
	end
	return out
end

local A = { title = "A", level = 30, zone = "Ashenvale", tracked = true }
local B = { title = "B", level = 30, zone = "Ashenvale" }
local C = { title = "C", level = 30, zone = "Desolace" }
local D = { title = "D", level = 30, zone = "Gnomeregan", onMap = true }
local E = { title = "E", level = 30, zone = "Desolace", tracked = true }

describe("Log view", function()
	before_each(ResetWoW)

	it("puts the tracked quests first, then your zone, then the rest of the world", function()
		local V = load().Views
		assert.are.same({ "A", "E", "[here-]", "B", "D", "[rest-]", "C" },
			titles(V.LogRows({ A, B, C, D, E }, "Ashenvale", {})))
	end)

	it("keeps a collapsed section's heading, without its quests", function()
		local V = load().Views
		assert.are.same({ "A", "E", "[here+]", "[rest-]", "C" },
			titles(V.LogRows({ A, B, C, D, E }, "Ashenvale", { here = true })))
	end)

	it("leaves out a section with no quest", function()
		local V = load().Views
		assert.are.same({ "A", "[rest-]", "B", "C" }, titles(V.LogRows({ A, B, C }, "Durotar", {})))
		assert.are.same({ "[here-]", "B" }, titles(V.LogRows({ B }, "Ashenvale", {})))
	end)

	it("moves quests between sections when the zone changes", function()
		local V = load().Views
		assert.are.same({ "[here-]", "C", "[rest-]", "B" }, titles(V.LogRows({ B, C }, "Desolace", {})))
	end)

	it("orders each group by level, highest first, then by title", function()
		local V = load().Views
		local quests = {
			{ title = "lobos", level = 22, zone = "Ashenvale" },
			{ title = "Arañas", level = 26, zone = "Ashenvale" },
			{ title = "Zarpas", level = 26, zone = "Ashenvale" },
			{ title = "Metaleador", level = 30, zone = "Desolace", tracked = true },
			{ title = "Kolkar", level = 32, zone = "Desolace", tracked = true },
			{ title = "Cubil", level = 29, zone = "Stonetalon" },
			{ title = "Ascuas", level = 29, zone = "Stonetalon" },
		}
		assert.are.same({ "Kolkar", "Metaleador", "[here-]", "Arañas", "Zarpas", "lobos", "[rest-]", "Ascuas", "Cubil" },
			titles(V.LogRows(quests, "Ashenvale", {})))
	end)

	it("names the sections in the player's language", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		local rows = load().Views.LogRows({ B, C }, "Ashenvale", {})
		assert.are.equal("En tu zona", rows[1].title)
		assert.are.equal("En el resto del mundo", rows[3].title)
	end)

	it("saves which sections are collapsed, per character", function()
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		ns.Views.ToggleSection("rest")
		assert.is_true(ns.charDB.sections.rest)
		ns.Views.ToggleSection("rest")
		assert.is_nil(ns.charDB.sections.rest)
	end)
end)

describe("By level view", function()
	before_each(ResetWoW)

	it("puts the tracked quests first, then all the rest by level and title, with no sections", function()
		local V = load().Views
		local quests = {
			{ title = "Zarpas", level = 26, zone = "Ashenvale" },
			{ title = "Metaleador", level = 30, zone = "Desolace", tracked = true },
			{ title = "Cubil", level = 29, zone = "Stonetalon" },
			{ title = "Kolkar", level = 32, zone = "Desolace", tracked = true },
			{ title = "Arañas", level = 26, zone = "Ashenvale" },
		}
		assert.are.same({ "Kolkar", "Metaleador", "Cubil", "Arañas", "Zarpas" }, titles(V.LevelRows(quests)))
	end)
end)

describe("choosing a view", function()
	before_each(ResetWoW)

	it("starts on the Log view and saves the chosen one, per character", function()
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.are.equal("log", ns.charDB.view)
		ns.Views.Choose("level")
		assert.are.equal("level", ns.charDB.view)
		assert.are.equal("level", rawget(_G.QuestsTrackerCharDB, "view"))
	end)

	it("names the tabs in the player's language", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		local V = load().Views
		assert.are.equal("Registro", V.LIST[1].title())
		assert.are.equal("Por nivel", V.LIST[2].title())
		assert.are.equal("Por zona", V.LIST[3].title())
	end)
end)

describe("By zone view", function()
	before_each(ResetWoW)

	local quests = {
		{ title = "Kolkar", level = 32, zone = "Desolace", tracked = true },
		{ title = "Talismanes", level = 24, zone = "Vallefresno" },
		{ title = "Paso", level = 25, zone = "Vallefresno", tracked = true },
		{ title = "Plataforma", level = 35, zone = "Gnomeregan" },
		{ title = "Carne", level = 31, zone = "Excavación: Los Humedales" },
		{ title = "Guano", level = 33, zone = "Horado Rajacieno", onMap = true },
	}

	it("starts with your zone and its name, then every other zone A to Z, tracked quests first in their zone", function()
		local V = load().Views
		assert.are.same({
			"[zone:Vallefresno-]", "Paso", "Guano", "Talismanes",
			"[zone:Desolace-]", "Kolkar",
			"[zone:Excavación: Los Humedales-]", "Carne",
			"[zone:Gnomeregan-]", "Plataforma",
		}, titles(V.ZoneRows(quests, "Vallefresno", {})))
		assert.are.equal("In your zone (Vallefresno)", V.ZoneRows(quests, "Vallefresno", {})[1].title)
	end)

	it("collapses each zone on its own", function()
		local V = load().Views
		assert.are.same({
			"[zone:Vallefresno-]", "Paso", "Guano", "Talismanes",
			"[zone:Desolace+]",
			"[zone:Excavación: Los Humedales-]", "Carne",
			"[zone:Gnomeregan-]", "Plataforma",
		}, titles(V.ZoneRows(quests, "Vallefresno", { ["zone:Desolace"] = true })))
	end)

	it("has no zone of yours when none of its quests is here", function()
		local V = load().Views
		local rows = V.ZoneRows({ quests[1], quests[4] }, "Durotar", {})
		assert.are.same({ "[zone:Desolace-]", "Kolkar", "[zone:Gnomeregan-]", "Plataforma" }, titles(rows))
	end)

	it("puts quests without a zone under Other", function()
		local V = load().Views
		assert.are.same({ "[zone:Other-]", "X" }, titles(V.ZoneRows({ { title = "X", level = 10 } }, "Durotar", {})))
	end)
end)

describe("quests ready to turn in", function()
	before_each(ResetWoW)

	local R1 = { title = "R1", level = 24, zone = "Ashenvale", complete = true, tracked = true }
	local R2 = { title = "R2", level = 40, zone = "Desolace", complete = true }
	local F = { title = "F", level = 30, zone = "Desolace", complete = true, failed = true }

	local function log(V, quests, sections)
		return V.WithReady(quests, sections, function(rest)
			return V.LogRows(rest, "Ashenvale", sections)
		end)
	end

	it("go first, in a folded block, out of their sections (tracked ones too)", function()
		local V = load().Views
		local rows = log(V, { A, B, R1, C, R2 }, {})
		assert.are.same({ "[ready+]", "A", "[here-]", "B", "[rest-]", "C" }, titles(rows))
		assert.are.equal("2 quests ready to turn in", rows[1].title)
		assert.is_true(rows[1].ready)
	end)

	it("show all of them, by level, once unfolded", function()
		local V = load().Views
		local rows = log(V, { A, R1, R2 }, { ready = true })
		assert.are.same({ "[ready-]", "R2", "R1", "A" }, titles(rows))
		assert.is_true(rows[2].ready)
	end)

	it("say one quest in the singular, in the player's language", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		local V = load().Views
		assert.are.equal("1 misión lista para entregar", log(V, { R2 }, {})[1].title)
	end)

	it("leave no block when there is none, and failed quests stay where they were", function()
		local V = load().Views
		assert.are.same({ "A", "[rest-]", "F" }, titles(log(V, { A, F }, {})))
	end)

	it("work in the other views too", function()
		local V = load().Views
		assert.are.same({ "[ready+]", "A", "B" }, titles(V.WithReady({ A, B, R2 }, {}, V.LevelRows)))
	end)
end)

describe("Log tab", function()
	before_each(ResetWoW)

	it("says how many quests are in the log, out of the most allowed", function()
		local V = load().Views
		assert.are.equal("Log 12/25", V.LogTitle(12, 25))
		assert.are.equal("Log", V.LogTitle(12, nil))
	end)

	it("shows the count in red with the log full", function()
		local V = load().Views
		assert.are.equal("Log |cffff504025/25|r", V.LogTitle(25, 25))
	end)

	it("asks the game for the most quests allowed", function()
		StubGlobals({ C_QuestLog = { GetMaxNumQuestsCanAccept = function() return 25 end } })
		assert.are.equal(25, load().Views.MaxQuests())
	end)

	it("reads in Spanish in a Spanish client", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		assert.are.equal("Registro 3/25", load().Views.LogTitle(3, 25))
	end)
end)
