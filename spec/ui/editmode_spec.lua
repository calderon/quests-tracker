-- UI/EditMode.lua: keeping the saved layouts in step with Edit Mode's, with a
-- fake LibEditMode (the real one is checked in game).

local function fakeLib()
	local lib = { callbacks = {}, SettingType = { Slider = 2 } }
	function lib:RegisterCallback(event, fn)
		self.callbacks[event] = fn
	end
	function lib:AddFrame(frame, callback, default, name)
		self.frame, self.moved, self.default, self.name = frame, callback, default, name
	end
	function lib:AddFrameSettings(_, settings)
		self.settings = settings
	end
	return lib
end

local function load(lib)
	StubGlobals({
		LibStub = function() return lib end,
		CopyTable = function(t)
			local copy = {}
			for k, v in pairs(t) do copy[k] = v end
			return copy
		end,
	})
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Tracker.lua", ns)
	LoadAddonFile("UI/EditMode.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	-- The window itself needs the game: a fake with its edges is enough here
	-- (from x 1500 to 1800, y 900 at the top to 400, on a 1920x1080 screen)
	ns.Tracker.frame = {
		GetLeft = function() return 1500 end, GetRight = function() return 1800 end,
		GetTop = function() return 900 end, GetBottom = function() return 400 end,
		ClearAllPoints = function() end, SetPoint = function() end, GetScale = function() return 1 end,
	}
	StubGlobals({ UIParent = { GetWidth = function() return 1920 end, GetHeight = function() return 1080 end } })
	ns.Tracker.SetLayout = function(entry) ns.applied = entry end
	ns.RegisterEvent("PLAYER_LOGIN", "Tracker", function() end)
	FireEvent("PLAYER_LOGIN")
	return ns
end

describe("Edit Mode", function()
	before_each(ResetWoW)

	it("registers the tracker with its default place and a height slider", function()
		local lib = fakeLib()
		local ns = load(lib)
		assert.are.equal(ns.Tracker.frame, lib.frame)
		assert.are.equal("Quests Tracker", lib.name)
		assert.are.same(ns.Tracker.DEFAULT_POSITION, lib.default)
		assert.are.equal(2, #lib.settings)
		assert.are.equal(ns.Tracker.DEFAULT_WIDTH, lib.settings[1].get("Modern"))
		assert.are.equal(ns.Tracker.DEFAULT_HEIGHT, lib.settings[2].get("Modern"))
	end)

	it("saves where the player moved it, anchored by the top edge, and the size, per layout", function()
		local lib = fakeLib()
		local ns = load(lib)
		lib.moved(lib.frame, "Modern", "RIGHT", 30, 40) -- Edit Mode anchored it by the right edge's middle
		lib.settings[1].set("Modern", 260)
		lib.settings[2].set("Modern", 350)
		assert.are.same({ point = "TOPRIGHT", x = -120, y = -180, width = 260, height = 350 }, ns.db.layouts.Modern)
		assert.are.equal(ns.db.layouts.Modern, ns.applied)
		assert.are.equal(ns.Tracker.DEFAULT_HEIGHT, lib.settings[2].get("Classic"))
	end)

	it("shows the grips while in Edit Mode", function()
		local lib = fakeLib()
		local ns = load(lib)
		local editing
		ns.Tracker.SetEditing = function(on) editing = on end
		lib.callbacks.enter()
		assert.is_true(editing)
		lib.callbacks.exit()
		assert.is_false(editing)
	end)

	it("saves the place where Edit Mode has just put it, before using the entry", function()
		local lib = fakeLib()
		local ns = load(lib)
		ns.db.layouts.Modern = { point = "TOPRIGHT", x = -90, y = -240 } -- where it was
		local savedWhenApplied
		ns.Tracker.SetLayout = function(e) savedWhenApplied = { x = e.x, y = e.y } end
		lib.moved(lib.frame, "Modern", "RIGHT", 30, 40) -- the fake window's edges: the new place
		assert.are.same({ x = -120, y = -180 }, savedWhenApplied)
	end)

	it("uses the entry of the layout Edit Mode switches to", function()
		local lib = fakeLib()
		local ns = load(lib)
		ns.db.layouts.Priest = { point = "CENTER", x = 1, y = 2 }
		lib.callbacks.layout("Priest", 3)
		assert.are.equal(ns.db.layouts.Priest, ns.applied)
	end)

	it("copies, renames and deletes entries with their layouts", function()
		local lib = fakeLib()
		local ns = load(lib)
		ns.db.layouts.Priest = { point = "CENTER", x = 1, y = 2 }
		lib.callbacks.create("Priest 2", 4, "Priest")
		assert.are.same({ point = "CENTER", x = 1, y = 2 }, ns.db.layouts["Priest 2"])
		assert.are_not.equal(ns.db.layouts.Priest, ns.db.layouts["Priest 2"])
		lib.callbacks.rename("Priest 2", "Healer", 4)
		assert.is_nil(ns.db.layouts["Priest 2"])
		assert.are.same({ point = "CENTER", x = 1, y = 2 }, ns.db.layouts.Healer)
		lib.callbacks.delete("Healer")
		assert.is_nil(ns.db.layouts.Healer)
	end)

	it("does nothing without the library", function()
		StubGlobals({ LibStub = function() return nil end })
		local ns = LoadAddonFile("Core/Init.lua")
		LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Tracker.lua", ns)
		assert.has_no.errors(function() LoadAddonFile("UI/EditMode.lua", ns) end)
	end)
end)
