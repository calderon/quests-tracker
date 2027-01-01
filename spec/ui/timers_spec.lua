-- UI/Timers.lua: when the countdown warns (#148)

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("Core/Quests.lua", ns)
	LoadAddonFile("UI/Border.lua", ns)
	LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Tracker.lua", ns)
	LoadAddonFile("UI/Cards.lua", ns)
	return LoadAddonFile("UI/Timers.lua", ns)
end

describe("the countdown's warnings", function()
	before_each(ResetWoW)

	it("come at five minutes and at one, once each", function()
		local Due = load().Timers.Due
		local warned = {}
		assert.are.same({}, Due(7, 301, warned))
		assert.are.same({ "7:300" }, Due(7, 299, warned))
		warned["7:300"] = true
		assert.are.same({}, Due(7, 200, warned)) -- told already
		assert.are.same({ "7:60" }, Due(7, 59, warned))
		assert.are.same({ "8:300", "8:60" }, Due(8, 40, {})) -- both at once: one message says it
		assert.are.same({}, Due(9, 0, {})) -- over: it fails, no warning
	end)
end)
