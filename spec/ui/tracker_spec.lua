-- UI/Tracker.lua: what can be checked outside the game (the window itself is
-- checked in game).

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	return LoadAddonFile("UI/Tracker.lua", ns)
end

describe("tracker settings", function()
	before_each(ResetWoW)

	it("start expanded, with no saved position", function()
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.is_false(ns.charDB.collapsed)
		assert.is_nil(ns.charDB.position)
	end)

	it("keep what the character saved", function()
		StubGlobals({ QuestsTrackerCharDB = { collapsed = true, position = { "CENTER", "CENTER", 10, 20 } } })
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.is_true(ns.charDB.collapsed)
		assert.are.same({ "CENTER", "CENTER", 10, 20 }, ns.charDB.position)
	end)
end)

describe("list size and scroll", function()
	before_each(ResetWoW)

	it("shows all the cards when they fit, else up to its maximum", function()
		local T = load().Tracker
		assert.are.equal(200, T.ViewHeight(200, 500))
		assert.are.equal(500, T.ViewHeight(900, 500))
		assert.are.equal(0, T.ViewHeight(0, 500))
	end)

	it("scrolls between the top and the last card", function()
		local T = load().Tracker
		assert.are.equal(0, T.ClampScroll(-40, 900, 500))
		assert.are.equal(120, T.ClampScroll(120, 900, 500))
		assert.are.equal(400, T.ClampScroll(1000, 900, 500))
		assert.are.equal(0, T.ClampScroll(80, 300, 500)) -- everything fits: no scroll
	end)

	it("keeps a dragged height between the minimum and the room on screen", function()
		local T = load().Tracker
		assert.are.equal(T.MIN_HEIGHT, T.ClampHeight(10, 700))
		assert.are.equal(350, T.ClampHeight(350.2, 700))
		assert.are.equal(700, T.ClampHeight(900, 700))
		assert.are.equal(T.MIN_HEIGHT, T.ClampHeight(300, 50)) -- no room: the minimum
	end)
end)
