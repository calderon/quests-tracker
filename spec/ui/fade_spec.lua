-- UI/Fade.lua: when and how much the tracker fades.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Fade.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	return ns
end

describe("fading", function()
	before_each(ResetWoW)

	it("is on by default, to 25%", function()
		local ns = load()
		assert.is_true(ns.db.fade)
		assert.are.equal(0.25, ns.db.fadeAlpha)
	end)

	it("fades only without the mouse, outside Edit Mode and with no dialog open", function()
		local F = load().Fade
		assert.are.equal(0.35, F.Target(true, false, false, false, 0.35))
		assert.are.equal(1, F.Target(true, true, false, false, 0.35)) -- mouse over it
		assert.are.equal(1, F.Target(true, false, true, false, 0.35)) -- Edit Mode
		assert.are.equal(1, F.Target(true, false, false, true, 0.35)) -- the abandon dialog
		assert.are.equal(1, F.Target(false, false, false, false, 0.35)) -- turned off
	end)

	it("moves smoothly towards the target without passing it", function()
		local F = load().Fade
		assert.are.equal(0.8, F.Step(1, 0.35, 0.05, 4))
		assert.are.equal(0.35, F.Step(0.4, 0.35, 0.05, 4))
		assert.are.equal(0.55, F.Step(0.35, 1, 0.05, 4))
		assert.are.equal(1, F.Step(0.95, 1, 0.05, 4))
	end)

	it("keeps tracked quests visible unless the player fades them too", function()
		local ns = load()
		local F = ns.Fade
		assert.is_false(ns.db.fadeTracked)
		assert.are.equal(1, F.CardAlpha({ tracked = true }, 0.25, false))
		assert.are.equal(0.25, F.CardAlpha({ tracked = true }, 0.25, true))
		assert.are.equal(0.25, F.CardAlpha({}, 0.25, false))
		assert.are.equal(0.25, F.CardAlpha(nil, 0.25, false)) -- a section heading
	end)
end)
