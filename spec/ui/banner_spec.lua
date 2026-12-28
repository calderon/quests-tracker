-- UI/Banner.lua: when the New quest banner shows, and what its buttons do.

local function load(watched, added, removed)
	StubGlobals({ C_QuestLog = {
		GetQuestWatchType = function(id) return watched[id] and 0 or nil end,
		AddQuestWatch = function(id) table.insert(added, id); watched[id] = true end,
		RemoveQuestWatch = function(id) table.insert(removed or {}, id); watched[id] = nil end,
	} })
	local ns = LoadAddonFile("Core/Init.lua")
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
