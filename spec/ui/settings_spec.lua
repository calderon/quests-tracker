-- UI/Settings.lua: what opens the settings page (the page itself is checked
-- in game: it needs the game's widgets).

local function load(withSettings)
	StubGlobals({
		Settings = withSettings and { RegisterCanvasLayoutCategory = function() end } or nil,
		InCombatLockdown = function() return false end,
	})
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Settings.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	return ns
end

describe("settings page", function()
	before_each(ResetWoW)

	it("is what /qt alone opens, and /qt settings, when the game has settings pages", function()
		local ns = load(true)
		local opened = 0
		ns.RegisterCommand("settings", function() opened = opened + 1 end, "HELP_SETTINGS")
		SlashCmdList.QUESTSTRACKER("")
		SlashCmdList.QUESTSTRACKER("settings")
		assert.are.equal(2, opened)
		assert.are.same({}, ChatLog()) -- no version line
		assert.is_function(ns.OpenSettings)
	end)

	it("is not offered without them: /qt alone shows the version", function()
		local ns = load(false)
		assert.is_nil(ns.OpenSettings)
		SlashCmdList.QUESTSTRACKER("")
		assert.matches("version", ChatLog()[1])
	end)
end)
