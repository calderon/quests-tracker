-- UI/Cards.lua: the texts of a card (the card itself is checked in game).

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("Core/Quests.lua", ns)
	LoadAddonFile("UI/Border.lua", ns)
	LoadAddonFile("UI/Themes.lua", ns)
	LoadAddonFile("UI/Tracker.lua", ns)
	return LoadAddonFile("UI/Cards.lua", ns)
end

describe("card title", function()
	before_each(ResetWoW)

	it("shows the level, with M for dungeon quests", function()
		local Cards = load().Cards
		assert.are.equal("[30] Metaleador", Cards.Title({ level = 30, title = "Metaleador" }))
		assert.are.equal("[28M] Los tubérculos hojazul", Cards.Title({ level = 28, title = "Los tubérculos hojazul", dungeon = true }))
	end)
end)

describe("card lines", function()
	before_each(ResetWoW)

	it("are the objectives while the quest is going on", function()
		local Cards = load().Cards
		local objectives = { { text = "Wolf: 1/5", done = false } }
		assert.are.equal(objectives, Cards.Lines({ objectives = objectives }))
	end)

	it("say it is ready once complete", function()
		local Cards = load().Cards
		assert.are.same({ { text = "Ready to turn in", done = false } },
			Cards.Lines({ complete = true, objectives = { { text = "Wolf: 5/5", done = true } } }))
	end)

	it("in the block of the quests ready to turn in, are their objectives, all done", function()
		local Cards = load().Cards
		local objectives = { { text = "Wolf: 5/5", done = true } }
		assert.are.equal(objectives, Cards.Lines({ complete = true, objectives = objectives }, true))
		assert.are.same({ { text = "Ready to turn in", done = false } }, Cards.Lines({ complete = true, objectives = {} }, true))
	end)

	it("say it failed", function()
		local Cards = load().Cards
		assert.are.same({ { text = "Failed", done = false } }, Cards.Lines({ failed = true, objectives = {} }))
	end)

	it("are in Spanish in a Spanish client", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		local Cards = load().Cards
		assert.are.equal("Lista para entregar", Cards.Lines({ complete = true, objectives = {} })[1].text)
	end)
end)

describe("card styles", function()
	before_each(ResetWoW)

	it("cover every difficulty the model gives", function()
		local ns = load()
		for _, key in ipairs({ "impossible", "verydifficult", "difficult", "standard", "trivial" }) do
			assert.is_table(ns.T().card.styles[key], key)
			assert.are.equal(ns.T().card.styles[key], ns.Cards.Style(key))
		end
	end)
end)

describe("card frames", function()
	before_each(ResetWoW)

	it("are green for dungeon quests, light for tracked ones, light green for both, none otherwise", function()
		local ns = load()
		local Cards, frames = ns.Cards, ns.T().card.frames
		assert.are.equal(frames.dungeon, Cards.FrameColor({ dungeon = true }))
		assert.are.equal(frames.tracked, Cards.FrameColor({ tracked = true }))
		assert.are.equal(frames.trackedDungeon, Cards.FrameColor({ dungeon = true, tracked = true }))
		assert.is_nil(Cards.FrameColor({}))
	end)
end)

describe("card frame images", function()
	before_each(ResetWoW)

	it("add elite for an elite quest with no ornaments", function()
		local Cards = load().Cards
		assert.are.equal("tracked", Cards.FrameKey({ tracked = true }, false))
		assert.are.equal("elite", Cards.FrameKey({}, true))
		assert.are.equal("eliteTracked", Cards.FrameKey({ tracked = true }, true))
		assert.are.equal("eliteDungeon", Cards.FrameKey({ dungeon = true }, true))
		assert.are.equal("eliteTrackedDungeon", Cards.FrameKey({ dungeon = true, tracked = true }, true))
	end)
end)

describe("elite ornament shapes", function()
	before_each(ResetWoW)

	it("are the dragon wing's unless the art says otherwise", function()
		local Cards = load().Cards
		assert.are.equal(Cards.WING, Cards.Geometry({ wing = "w" }))
		local axe = Cards.Geometry({ wing = "axe", geometry = { spine = 60, wingRows = { 0, 150 } } })
		assert.are.equal(60, axe.spine)
		assert.are.same({ 0, 150 }, axe.wingRows)
		assert.are.same(Cards.WING.clawRows, axe.clawRows)
	end)
end)

describe("card background", function()
	before_each(ResetWoW)

	it("starts inside the plain look's thin border, and reaches a theme's frame (#124)", function()
		local ns = load()
		assert.are.equal(3, ns.Cards.BackgroundInset(ns.Themes.FLAT))
		assert.are.equal(0, ns.Cards.BackgroundInset({ card = { frameFiles = { normal = "x/frame_normal" } } }))
	end)

	it("leaves between cards the room a frame takes: what shows of it, else all it sticks out (#100)", function()
		local ns = load()
		assert.are.equal(0, ns.Cards.FrameRoom(ns.Themes.FLAT))
		assert.are.equal(5, ns.Cards.FrameRoom({ card = { frameOutset = 5 } }))
		assert.are.equal(10, ns.Cards.FrameRoom({ card = { frameOutset = 16, frameRoom = 10 } }))
	end)
end)
