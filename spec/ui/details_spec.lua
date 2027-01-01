-- UI/Details.lua: what a click on a quest opens.

local function load(globals)
	StubGlobals(globals)
	local ns = LoadAddonFile("Core/Init.lua")
	return LoadAddonFile("UI/Details.lua", ns)
end

local function gameAPI(calls)
	return {
		InCombatLockdown = function() return false end,
		C_QuestLog = { SetSelectedQuest = function(id) table.insert(calls, { "select", id }) end },
		C_Map = { GetBestMapForUnit = function() return 1440 end },
		GetQuestUiMapID = function(id) return id == 1131 and 1441 or 0 end,
		OpenWorldMap = function(mapID) table.insert(calls, { "map", mapID }) end,
	}
end

describe("quest details", function()
	before_each(ResetWoW)

	it("opens MapScout's card when MapScout can", function()
		local calls, asked = {}, {}
		local globals = gameAPI(calls)
		globals.MapScoutAPI = { ShowQuestDetails = function(_, id) table.insert(asked, id) return true end }
		local ns = load(globals)
		assert.are.equal("mapscout", ns.Details.Open(1131))
		assert.are.same({ 1131 }, asked)
		assert.are.same({}, calls)
	end)

	it("else selects the quest and opens the map on its map, for the game to show it", function()
		local calls = {}
		local ns = load(gameAPI(calls))
		assert.are.equal("game", ns.Details.Open(1131))
		assert.are.same({ { "select", 1131 }, { "map", 1441 } }, calls)
	end)

	it("opens the player's map for a quest without one", function()
		local calls = {}
		local ns = load(gameAPI(calls))
		ns.Details.Open(2841)
		assert.are.same({ { "select", 2841 }, { "map", 1440 } }, calls)
	end)

	it("falls back to the game when an older MapScout has no quest cards to open", function()
		local calls = {}
		local globals = gameAPI(calls)
		globals.MapScoutAPI = {}
		local ns = load(globals)
		assert.are.equal("game", ns.Details.Open(1131))
	end)

	it("doesn't open anything in combat, and says so", function()
		local calls = {}
		local globals = gameAPI(calls)
		globals.InCombatLockdown = function() return true end
		local ns = load(globals)
		assert.is_nil(ns.Details.Open(1131))
		assert.are.same({}, calls)
		assert.matches("combat", ChatLog()[1])
	end)

	it("doesn't open the map from the addon with the controller interface", function()
		local calls = {}
		local globals = gameAPI(calls)
		globals.InputUtil = { IsGamepadUIEnabled = function() return true end }
		local ns = load(globals)
		assert.is_nil(ns.Details.Open(1131))
		assert.are.same({}, calls)
	end)
	it("shares a quest in the chat box being written in, else opens one with it", function()
		local inserted, opened = {}, {}
		local globals = gameAPI({})
		globals.GetQuestLink = function(id) return id == 1131 and "|Hquest:1131:24|h[El asalto de Torek]|h" or nil end
		local writing = true
		globals.ChatEdit_InsertLink = function(link) if writing then table.insert(inserted, link) end return writing end
		globals.ChatFrame_OpenChat = function(text) table.insert(opened, text) end
		local ns = load(globals)
		assert.is_true(ns.Details.Link(1131))
		assert.are.same({ "|Hquest:1131:24|h[El asalto de Torek]|h" }, inserted)
		writing = false
		assert.is_true(ns.Details.Link(1131))
		assert.are.same({ "|Hquest:1131:24|h[El asalto de Torek]|h" }, opened)
		assert.is_false(ns.Details.Link(99)) -- no link: nothing
		assert.are.equal(1, #opened)
	end)

	it("tells the chat link click by the game's setting", function()
		local globals = gameAPI({})
		local shift = true
		globals.IsModifiedClick = function(what) return what == "CHATLINK" and shift end
		local ns = load(globals)
		assert.is_true(ns.Details.IsLinkClick())
		shift = false
		assert.is_false(ns.Details.IsLinkClick())
	end)
end)
