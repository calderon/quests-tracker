-- UI/OtherTrackers.lua: the game's tracker and Questie's.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/OtherTrackers.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	return ns
end

-- A fake of the game's tracker: what was done to it, in order
local function fakeGameTracker(protected)
	local frame = { calls = {}, alpha = 1, shown = true }
	function frame:SetAlpha(a) self.alpha = a end
	function frame:Hide() self.shown = false; table.insert(self.calls, "Hide") end
	function frame:Show() self.shown = true; table.insert(self.calls, "Show") end
	function frame:IsProtected() return protected end
	function frame:HookScript(_, fn) self.onShow = fn end
	return frame
end

describe("the game's tracker", function()
	before_each(ResetWoW)

	it("is hidden at login by default", function()
		local frame = fakeGameTracker(false)
		StubGlobals({ ObjectiveTrackerFrame = frame, InCombatLockdown = function() return false end })
		load()
		FireEvent("PLAYER_LOGIN")
		assert.are.equal(0, frame.alpha)
		assert.is_false(frame.shown)
	end)

	it("stays when the setting is off", function()
		local frame = fakeGameTracker(false)
		StubGlobals({ ObjectiveTrackerFrame = frame, InCombatLockdown = function() return false end,
			QuestsTrackerDB = { hideGameTracker = false } })
		load()
		FireEvent("PLAYER_LOGIN")
		assert.are.equal(1, frame.alpha)
		assert.are.same({}, frame.calls)
	end)

	it("in combat, a protected tracker turns invisible now and is hidden when combat ends", function()
		local frame = fakeGameTracker(true)
		local combat = true
		StubGlobals({ ObjectiveTrackerFrame = frame, InCombatLockdown = function() return combat end })
		load()
		FireEvent("PLAYER_LOGIN")
		assert.are.equal(0, frame.alpha)
		assert.is_true(frame.shown)
		combat = false
		FireEvent("PLAYER_REGEN_ENABLED")
		assert.is_false(frame.shown)
	end)

	it("is hidden again when the game shows it", function()
		local frame = fakeGameTracker(false)
		StubGlobals({ ObjectiveTrackerFrame = frame, InCombatLockdown = function() return false end })
		load()
		FireEvent("PLAYER_LOGIN")
		frame.shown, frame.alpha = true, 1
		frame.onShow()
		assert.is_false(frame.shown)
		assert.are.equal(0, frame.alpha)
	end)

	it("comes back when turned off", function()
		local frame = fakeGameTracker(false)
		StubGlobals({ ObjectiveTrackerFrame = frame, InCombatLockdown = function() return false end })
		local ns = load()
		FireEvent("PLAYER_LOGIN")
		ns.OtherTrackers.HideGameTracker(false)
		assert.are.equal(1, frame.alpha)
		assert.is_true(frame.shown)
	end)
end)

describe("Questie's tracker", function()
	before_each(ResetWoW)

	it("is on when Questie's profile says so", function()
		local ns = load()
		assert.is_false(ns.OtherTrackers.QuestieTrackerOn())
		StubGlobals({ Questie = { db = { profile = { trackerEnabled = false } } } })
		assert.is_false(ns.OtherTrackers.QuestieTrackerOn())
		StubGlobals({ Questie = { db = { profile = { trackerEnabled = true } } } })
		assert.is_true(ns.OtherTrackers.QuestieTrackerOn())
	end)

	it("gets no notice when off or when the player said not to remind", function()
		local ns = load()
		assert.is_false(ns.OtherTrackers.CheckQuestie())
		StubGlobals({ Questie = { db = { profile = { trackerEnabled = true } } } })
		ns.db.questieNoticeOff = true
		assert.is_false(ns.OtherTrackers.CheckQuestie())
	end)

	it("opens Questie's options searching for its Enable Tracker option, in the game's language", function()
		local shown, searched
		local engine = {
			ShowFrame = function() shown = true end,
			SetSearchText = function(_, text) searched = text end,
		}
		local l10n = setmetatable({}, { __call = function(_, key) return key == "Enable Tracker" and "Activar rastreador" end })
		StubGlobals({ QuestieLoader = { ImportModule = function(_, name)
			return name == "l10n" and l10n or engine
		end } })
		local ns = load()
		assert.is_true(ns.OtherTrackers.OpenQuestieTrackerOption())
		assert.is_true(shown)
		assert.are.equal("Activar rastreador", searched)
	end)

	it("says it couldn't open them without Questie's loader", function()
		local ns = load()
		assert.is_false(ns.OtherTrackers.OpenQuestieTrackerOption())
	end)
end)
