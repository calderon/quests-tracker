-- UI/Banner.lua: when the New quest banner shows, and what its buttons do.

local function load(watched, added, removed)
	StubGlobals({ C_QuestLog = {
		GetQuestWatchType = function(id) return watched[id] and 0 or nil end,
		AddQuestWatch = function(id) table.insert(added, id); watched[id] = true end,
		RemoveQuestWatch = function(id) table.insert(removed or {}, id); watched[id] = nil end,
	} })
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	return LoadAddonFile("UI/Banner.lua", ns)
end

local A = { id = 1131, title = "Metaleador", level = 30 }
local B = { id = 2841, title = "Gnogaína", level = 27 }

describe("New quest banner", function()
	before_each(ResetWoW)

	it("shows a moment after accepting a quest, as the first row", function()
		local B_ = load({}, {}).Banner
		FireEvent("QUEST_ACCEPTED", 1131)
		assert.is_nil(B_.Current())
		RunTimers() -- the moment for the log to settle
		assert.are.equal(1131, B_.Current())
		assert.are.same({ { banner = A } }, B_.Rows({ B, A }))
	end)

	it("takes the quest's ID also where the event gives its log index first", function()
		local B_ = load({}, {}).Banner
		FireEvent("QUEST_ACCEPTED", 4, 2841)
		RunTimers()
		assert.are.equal(2841, B_.Current())
	end)

	it("shows for a quest the game tracked by itself, and its button untracks it", function()
		local watched, added, removed = { [1131] = true }, {}, {}
		local B_ = load(watched, added, removed).Banner
		assert.is_true(B_.Add(1131))
		assert.are.same({ { banner = { id = 1131, title = "A", level = 1, tracked = true } } },
			B_.Rows({ { id = 1131, title = "A", level = 1, tracked = true } }))
		B_.Toggle()
		assert.are.same({ 1131 }, removed)
		assert.are.same({}, added)
	end)

	it("leaves the quest as it is when it closes by itself", function()
		local watched, added, removed = { [1131] = true }, {}, {}
		local B_ = load(watched, added, removed).Banner
		B_.Add(1131)
		RunTimers()
		assert.is_nil(B_.Current())
		assert.are.same({}, added)
		assert.are.same({}, removed)
	end)

	it("shows one at a time, the next after", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		B_.Add(2841)
		B_.Add(1131) -- already waiting
		assert.are.equal(1131, B_.Current())
		B_.Close()
		assert.are.equal(2841, B_.Current())
		B_.Close()
		assert.is_nil(B_.Current())
	end)

	it("tracks with its button a quest the game didn't track", function()
		local added = {}
		local B_ = load({}, added).Banner
		B_.Add(1131)
		B_.Toggle()
		assert.are.same({ 1131 }, added)
		assert.is_nil(B_.Current())
	end)

	it("closes by itself after a while, and an old timer closes nothing", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		B_.Close() -- closed by hand
		B_.Add(2841)
		RunTimers() -- both timers come due: only the second banner's counts
		assert.is_nil(B_.Current())
	end)

	it("leaves when its quest leaves the log", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		B_.Add(2841)
		FireEvent("QUEST_REMOVED", 2841)
		FireEvent("QUEST_REMOVED", 1131)
		assert.is_nil(B_.Current())
	end)

	it("closes when its quest gets tracked by hand meanwhile", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		assert.are.same({}, B_.Rows({ { id = 1131, title = "Metaleador", level = 30, tracked = true } }))
		RunTimers()
		assert.is_nil(B_.Current())
	end)
end)

describe("New quest banner, more information", function()
	before_each(ResetWoW)

	it("says what the quest needs and its zone", function()
		local B_ = load({}, {}).Banner
		local quest = { objectives = { { text = "Planos de la plataforma: 0/1" }, { text = "Caja fuerte: 0/1" } } }
		assert.are.equal("|cffffd040You need|r\nPlanos de la plataforma: 0/1\nCaja fuerte: 0/1\n\n|cffffd040Zone|r\nGnomeregan, Dun Morogh",
			B_.InfoText(quest, "Gnomeregan, Dun Morogh"))
		assert.are.equal("Nothing more known yet.", B_.InfoText({ objectives = {} }, nil))
	end)

	it("gives a dungeon quest's zone with where its entrance is", function()
		local ns = load({}, {})
		ns.Route = { EntranceOf = function(name) return name == "Gnomeregan" and { mapID = 1426 } or nil end }
		StubGlobals({ C_Map = { GetMapInfo = function(id) return id == 1426 and { name = "Dun Morogh" } or nil end } })
		assert.are.equal("Gnomeregan, Dun Morogh", ns.Banner.ZoneText({ zone = "Gnomeregan", dungeon = true }))
		assert.are.equal("Los Baldíos", ns.Banner.ZoneText({ zone = "Los Baldíos" }))
		assert.are.equal("Horado", ns.Banner.ZoneText({ zone = "Horado", dungeon = true })) -- entrance unknown
	end)

	it("doesn't close by itself while unfolded; folded again, its time starts over", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		B_.SetUnfolded(true)
		RunTimers() -- the 30 seconds come
		assert.are.equal(1131, B_.Current())
		B_.SetUnfolded(false)
		RunTimers()
		assert.is_nil(B_.Current())
	end)

	it("starts folded for the next quest", function()
		local B_ = load({}, {}).Banner
		B_.Add(1131)
		B_.Add(2841)
		B_.SetUnfolded(true)
		B_.Close()
		assert.is_false(B_.IsUnfolded())
	end)
end)
