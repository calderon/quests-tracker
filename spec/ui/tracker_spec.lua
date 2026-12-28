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
