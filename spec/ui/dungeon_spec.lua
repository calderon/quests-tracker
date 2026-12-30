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
		assert.are.equal("Gnomeregan", rows[1].dungeonHeader.name)
		assert.are.same({ 1, 2 }, { rows[2].quest.id, rows[3].quest.id })
		assert.is_nil(rows[2].ready)
		assert.is_true(rows[3].ready)
		assert.are.equal(3, #rows) -- nothing else without MapScout
	end)

	it("adds the missing ones, then those done: the player's faction or both, not in the log", function()
		local D = load().Dungeon
		local rows = D.Rows({ A, C }, { name = "Gnomeregan" }, KNOWN, "Horde", function(id) return id == 13 end,
			function(id) return id == 1 end)
		assert.are.equal(1, rows[2].quest.id)
		assert.are.same({ 11, 12 }, { rows[3].missing.id, rows[4].missing.id })
		assert.are.equal("Rescate de datos", rows[3].missing.title)
		assert.is_nil(rows[3].done)
		assert.are.same({ 13, true }, { rows[5].missing.id, rows[5].done })
		assert.are.equal(5, #rows)
		-- the header asks for the missing ones and shares those that can be shared
		local header = rows[1].dungeonHeader
		assert.are.same({ 11, 12 }, { header.ask[1].id, header.ask[2].id })
		assert.are.same({ 1 }, header.share)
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
		assert.are.same({ note = "No quest of this dungeon left for you." }, rows[2])
		assert.are.equal(2, #rows)
	end)

	it("asks MapScout for the dungeon's quests when it can tell them", function()
		local asked
		local D = load({ MapScoutAPI = { DungeonQuests = function(_, id, name) asked = { id, name } return KNOWN end } }).Dungeon
		assert.are.equal(KNOWN, D.Known({ id = 90, name = "Gnomeregan" }))
		assert.are.same({ 90, "Gnomeregan" }, asked)
		StubGlobals({ MapScoutAPI = {} }) -- an older MapScout
		assert.is_nil(D.Known({ id = 90, name = "Gnomeregan" }))
	end)

	it("asks the group in as many chat lines as the quest links need", function()
		local D = load().Dungeon
		local quests = {}
		for i = 1, 6 do
			quests[i] = { id = 2840 + i, level = 30, title = "Una misión bastante larga " .. i }
		end
		local lines = D.AskLines(quests, 150)
		assert.is_true(#lines > 1)
		for _, line in ipairs(lines) do
			assert.is_true(#line <= 150)
			assert.matches("^Can someone share:", line)
		end
		assert.matches("|Hquest:2841:30|h%[Una misión bastante larga 1%]|h", lines[1])
	end)

	it("asks in the dungeon finder's chat, a raid's or a party's, and not alone", function()
		local D = load({ IsInGroup = function(category) return category == nil or category == 2 end,
			LE_PARTY_CATEGORY_INSTANCE = 2, IsInRaid = function() return false end }).Dungeon
		assert.are.equal("INSTANCE_CHAT", D.GroupChannel())
		StubGlobals({ IsInGroup = function(category) return category == nil end })
		assert.are.equal("PARTY", D.GroupChannel())
		StubGlobals({ IsInGroup = function() return false end })
		assert.is_nil(D.GroupChannel())
	end)

	it("shares what the game lets share, ready ones too, and says no number with none", function()
		local D = load().Dungeon
		local rows = D.Rows({ A, B }, { name = "Gnomeregan" }, nil, "Horde", function() return false end,
			function(id) return id == 2 end) -- A started from an item: the game won't share it
		assert.are.same({ 2 }, rows[1].dungeonHeader.share)
		assert.are.equal("Ask for 3", D.ButtonText("Ask for", 3))
		assert.are.equal("Ask for", D.ButtonText("Ask for", 0))
	end)

	it("asks MapScout again a while after a reload, until it knows the dungeon's quests (#115)", function()
		local known
		local ns = load({ IsInInstance = function() return true, "party" end,
			GetInstanceInfo = function() return "Gnomeregan", "party", 1, "", 5, 0, false, 90 end,
			MapScoutAPI = { DungeonQuests = function() return known end } })
		local refreshed = 0
		ns.Views.Refresh = function() refreshed = refreshed + 1 end
		ns.Dungeon.ViewRows({})
		assert.are.equal(1, PendingTimers())
		ns.Dungeon.ViewRows({}) -- one wait at a time
		assert.are.equal(1, PendingTimers())
		RunTimers()
		assert.are.equal(1, refreshed)
		known = KNOWN -- MapScout has loaded
		local rows = ns.Dungeon.ViewRows({})
		assert.are.equal(0, PendingTimers())
		assert.is_true(#rows > 2)
	end)

	it("says how to get a missing quest, and asks only for those that can be asked for (#116)", function()
		local D = load().Dungeon
		local wisdom = { id = 95664, title = "Sabiduría ancestral", level = 31, zone = "Excavación", complete = true }
		local known = {
			{ questID = 98823, title = "Eco terráneo", level = 31 },
			{ questID = 95810, title = "Transporte de reliquia perdida", level = 31 },
			{ questID = 95772, title = "En busca de Filosón", level = 31 },
		}
		local hows = {
			[98823] = { after = { { questID = 95664, title = "Sabiduría ancestral" } } },
			[95810] = { item = { itemID = 1, name = "Reliquia titánica", from = { { name = "Guardián de reliquias" } } } },
		}
		local rows = D.Rows({ wisdom }, { name = "Excavación" }, known, "Horde", function() return false end, nil,
			function(id) return hows[id] end)
		local by = {}
		for _, row in ipairs(rows) do
			if row.missing then
				by[row.missing.id] = row.missing.how or false
			end
		end
		assert.are.equal("Turn in «Sabiduría ancestral» to get it", by[98823])
		assert.are.equal("From Reliquia titánica, dropped by Guardián de reliquias", by[95810])
		assert.is_false(by[95772]) -- nothing known: the usual note
		assert.are.same({ 95772 }, { rows[1].dungeonHeader.ask[1].id }) -- only the one that can be asked for
		assert.are.equal(1, #rows[1].dungeonHeader.ask)
		wisdom.complete = false
		assert.are.equal("Do «Sabiduría ancestral» first", D.HowText(hows[98823], { [95664] = wisdom }))
		assert.are.equal("Do «Sabiduría ancestral» first", D.HowText(hows[98823], {})) -- not taken yet
	end)
end)
