-- UI/Dungeon.lua: which quests the list shows inside a dungeon.

local function load(globals)
	StubGlobals(globals or {})
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("Core/Quests.lua", ns)
	LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Views.lua", ns)
	return LoadAddonFile("UI/Dungeon.lua", ns)
end

local A = { id = 1, title = "Las guerras de la plataforma", level = 35, zone = "Gnomeregan", dungeon = true }
local B = { id = 2, title = "Un buen lío", level = 30, zone = "Gnomeregan", complete = true }
local C = { id = 3, title = "Metaleador", level = 30, zone = "Los Baldíos" }

local KNOWN = {
	{ questID = 1, title = "Las guerras de la plataforma", level = 35 },
	{ questID = 10, title = "Artificiales esenciales", level = 30, faction = "Alliance" },
	{ questID = 11, title = "Rescate de datos", level = 30, faction = "Horde" },
	{ questID = 12, title = "¡Salvad a Robotec!", level = 26 },
	{ questID = 13, title = "Hecha ya", level = 25 },
}

describe("dungeon view", function()
	before_each(ResetWoW)

	it("is on only inside a dungeon or a raid", function()
		local D = load({ IsInInstance = function() return true, "party" end,
			GetInstanceInfo = function() return "Gnomeregan", "party", 1, "", 5, 0, false, 90 end }).Dungeon
		assert.are.same({ name = "Gnomeregan", id = 90 }, D.Current())
		StubGlobals({ IsInInstance = function() return true, "pvp" end })
		assert.is_nil(D.Current()) -- a battleground
		StubGlobals({ IsInInstance = function() return false end })
		assert.is_nil(D.Current())
	end)

	it("shows the dungeon's quests of the log, the ready ones in their light blue", function()
		local D = load().Dungeon
		local rows = D.Rows({ A, B, C }, { name = "Gnomeregan" }, nil, "Horde", function() return false end)
		assert.are.same({ 1, 2 }, { rows[1].quest.id, rows[2].quest.id })
		assert.is_nil(rows[1].ready)
		assert.is_true(rows[2].ready)
		assert.are.equal(2, #rows) -- nothing else without MapScout
	end)

	it("adds the missing ones, then those done: the player's faction or both, not in the log", function()
		local D = load().Dungeon
		local rows = D.Rows({ A, C }, { name = "Gnomeregan" }, KNOWN, "Horde", function(id) return id == 13 end)
		assert.are.equal(1, rows[1].quest.id)
		assert.are.same({ 11, 12 }, { rows[2].missing.id, rows[3].missing.id })
		assert.are.equal("Rescate de datos", rows[2].missing.title)
		assert.is_nil(rows[2].done)
		assert.are.same({ 13, true }, { rows[4].missing.id, rows[4].done })
		assert.are.equal(4, #rows)
	end)

	it("write the level in its difficulty's color and the title in the theme's", function()
		local D = load().Dungeon
		local look = { title = { 1, 1, 1 }, tag = { difficult = { 1, 0, 0 }, standard = { 0, 1, 0 } } }
		assert.are.equal("|cffff0000[30M]|r |cffffffffArtificiales|r",
			D.TitleText({ title = "Artificiales", level = 30 }, look, "difficult"))
		assert.are.equal("|cffffffffSin nivel|r", D.TitleText({ title = "Sin nivel" }, look, "standard"))
	end)

	it("says so when no quest of the dungeon is left", function()
		local D = load().Dungeon
		local rows = D.Rows({ C }, { name = "Gnomeregan" }, nil, "Horde", function() return true end)
		assert.are.same({ { note = "No quest of this dungeon left for you." } }, rows)
	end)

	it("asks MapScout for the dungeon's quests when it can tell them", function()
		local asked
		local D = load({ MapScoutAPI = { DungeonQuests = function(_, id, name) asked = { id, name } return KNOWN end } }).Dungeon
		assert.are.equal(KNOWN, D.Known({ id = 90, name = "Gnomeregan" }))
		assert.are.same({ 90, "Gnomeregan" }, asked)
		StubGlobals({ MapScoutAPI = {} }) -- an older MapScout
		assert.is_nil(D.Known({ id = 90, name = "Gnomeregan" }))
	end)
end)
