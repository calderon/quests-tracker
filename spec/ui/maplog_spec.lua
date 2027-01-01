-- UI/MapLog.lua: when the tracker moves into the map's quest log (#140)

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Tracker.lua", ns)
	return LoadAddonFile("UI/MapLog.lua", ns)
end

local function frame(shown, visible, width)
	return { IsShown = function() return shown end, IsVisible = function() return visible end,
		GetWidth = function() return width end }
end

describe("the map's quest log", function()
	before_each(ResetWoW)

	it("takes the tracker while the map shows its quest log, unfolded", function()
		local ns = load()
		local Wanted = ns.MapLog.Wanted
		assert.is_true(Wanted(frame(true, true), frame(true, true, 300)))
		assert.is_false(Wanted(frame(false, false), frame(true, false, 300))) -- the map closed
		assert.is_false(Wanted(frame(true, true), frame(true, true, 20))) -- its side panel folded
		assert.is_false(Wanted(frame(true, true), frame(true, false, 300))) -- the log hidden
		assert.is_false(Wanted(nil, nil)) -- the world map not loaded yet
	end)

	it("knows another tab or a quest's details cover the log", function()
		local ns = load()
		local log = { DetailsFrame = frame(true, false) }
		assert.is_false(ns.MapLog.Covered(log))
		log.DetailsFrame = frame(true, true)
		assert.is_true(ns.MapLog.Covered(log)) -- a quest's details
		log.DetailsFrame = frame(true, false)
		StubGlobals({ MapScoutSidePanel = frame(true, true) })
		assert.is_true(ns.MapLog.Covered(log)) -- MapScout's search tab
		StubGlobals({ MapScoutSidePanel = frame(true, false) })
		assert.is_false(ns.MapLog.Covered(log))
	end)

	it("replaces the map's quest log unless the player turns it off", function()
		local ns = load()
		assert.is_true(ns.DEFAULTS.replaceMapLog)
	end)

	it("gives the cards the log's width, the room for their frames and ornaments left out", function()
		local ns = load()
		local side = ns.Tracker.INSET + ns.Tracker.MAP_ORNAMENT -- little room for ornaments there
		assert.are.equal(math.floor(330 - side * 2), ns.Tracker.MapWidth(330))
		assert.are.equal(ns.Tracker.MIN_MAP_WIDTH, ns.Tracker.MapWidth(50)) -- never too narrow
	end)
end)
