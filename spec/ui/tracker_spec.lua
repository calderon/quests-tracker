-- UI/Tracker.lua: what can be checked outside the game (the window itself is
-- checked in game).

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	return LoadAddonFile("UI/Tracker.lua", ns)
end

describe("tracker settings", function()
	before_each(ResetWoW)

	it("show the quests' details until hidden, per character", function()
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.is_false(ns.charDB.hideDetails)
		local redrawn = 0
		ns.Cards = { Redraw = function() redrawn = redrawn + 1 end }
		ns.Tracker.SetDetailsHidden(true)
		assert.is_true(ns.charDB.hideDetails)
		assert.are.equal(1, redrawn)
		assert.are.equal(true, QuestsTrackerCharDB.hideDetails)
	end)

	it("start expanded, with no saved layouts", function()
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.is_false(ns.charDB.collapsed)
		assert.are.same({}, ns.db.layouts)
	end)

	it("keep what was saved", function()
		StubGlobals({
			QuestsTrackerCharDB = { collapsed = true },
			QuestsTrackerDB = { layouts = { Mage = { point = "CENTER", x = 10, y = 20, height = 300 } } },
		})
		local ns = load()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.is_true(ns.charDB.collapsed)
		assert.are.same({ point = "CENTER", x = 10, y = 20, height = 300 }, ns.db.layouts.Mage)
	end)

	it("give each Edit Mode layout its own entry", function()
		local T = load().Tracker
		local layouts = {}
		local a = T.LayoutEntry(layouts, "Modern")
		a.height = 300
		assert.are.equal(a, T.LayoutEntry(layouts, "Modern"))
		assert.are_not.equal(a, T.LayoutEntry(layouts, "Classic"))
		assert.are.equal(300, layouts.Modern.height)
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

	it("fades out what is near an edge with more past it", function()
		local T = load().Tracker
		-- a list from y = 600 (top) to y = 100 (bottom), fading in a 40 px band
		assert.are.equal(1, T.EdgeFade(350, 600, 100, true, true, 40)) -- the middle
		assert.are.equal(0.5, T.EdgeFade(120, 600, 100, false, true, 40)) -- halfway into the bottom band
		assert.are.equal(0, T.EdgeFade(95, 600, 100, false, true, 40)) -- past the bottom
		assert.are.equal(1, T.EdgeFade(120, 600, 100, false, false, 40)) -- nothing more below: no fading
		assert.are.equal(0.25, T.EdgeFade(590, 600, 100, true, false, 40)) -- the top band, scrolled down
		assert.are.equal(1, T.EdgeFade(590, 600, 100, false, true, 40)) -- at the top: no fading there
	end)

	it("keeps the list's height between the minimum and the room on screen", function()
		local T = load().Tracker
		assert.are.equal(T.MIN_HEIGHT, T.ClampHeight(10, 700))
		assert.are.equal(350, T.ClampHeight(350.2, 700))
		assert.are.equal(700, T.ClampHeight(900, 700))
		assert.are.equal(T.MIN_HEIGHT, T.ClampHeight(300, 50)) -- no room: the minimum
	end)
end)

describe("resizing in Edit Mode", function()
	before_each(ResetWoW)

	it("keeps the width within its limits", function()
		local T = load().Tracker
		assert.are.equal(T.MIN_WIDTH, T.ClampWidth(100))
		assert.are.equal(321, T.ClampWidth(320.6))
		assert.are.equal(T.MAX_WIDTH, T.ClampWidth(900))
	end)

	it("saves the place again from the layout's anchor point", function()
		local T = load().Tracker
		-- a window from x 1500 to 1800 and y 900 (top) to 400 (bottom), on a 1920x1080 screen
		local function at(point) return { T.OffsetsFor(point, 1500, 1800, 900, 400, 1920, 1080) } end
		assert.are.same({ -120, -180 }, at("TOPRIGHT"))
		assert.are.same({ 1500, -180 }, at("TOPLEFT"))
		assert.are.same({ 1500, 400 }, at("BOTTOMLEFT"))
		assert.are.same({ -120, 400 }, at("BOTTOMRIGHT"))
		assert.are.same({ 690, 110 }, at("CENTER"))
		assert.are.same({ 690, -180 }, at("TOP"))
		assert.are.same({ -120, 110 }, at("RIGHT"))
	end)
end)

describe("anchoring", function()
	before_each(ResetWoW)

	it("always by the top edge, keeping the horizontal side", function()
		local T = load().Tracker
		assert.are.equal("TOPRIGHT", T.TopPoint("RIGHT"))
		assert.are.equal("TOPRIGHT", T.TopPoint("BOTTOMRIGHT"))
		assert.are.equal("TOPLEFT", T.TopPoint("LEFT"))
		assert.are.equal("TOP", T.TopPoint(""))
		assert.are.equal("TOP", T.TopPoint("CENTER"))
	end)
end)
