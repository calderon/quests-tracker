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
		assert.are.same({ { text = "Failed", done = false, failed = true } }, Cards.Lines({ failed = true, objectives = {} }))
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
		assert.are.equal(0, ns.Cards.BackgroundInset({ card = { frameFiles = { normal = "x/frame_normal" }, frameOutset = 5 } }))
		-- a frame drawn inside the card, with rounded corners: the background stays inside them (#132)
		assert.are.equal(3, ns.Cards.BackgroundInset({ card = { frameFiles = { normal = "x/frame_normal" } } }))
	end)

	it("leaves between cards the room a frame takes: what shows of it, else all it sticks out (#100)", function()
		local ns = load()
		assert.are.equal(0, ns.Cards.FrameRoom(ns.Themes.FLAT))
		assert.are.equal(5, ns.Cards.FrameRoom({ card = { frameOutset = 5 } }))
		assert.are.equal(10, ns.Cards.FrameRoom({ card = { frameOutset = 16, frameRoom = 10 } }))
		local each = { card = { frameOutset = 30, frameRoom = 3, frameRooms = { normal = 3, trackedDungeon = 24 } } }
		assert.are.equal(24, ns.Cards.FrameRoom(each, "trackedDungeon")) -- each frame its own (#101)
		assert.are.equal(3, ns.Cards.FrameRoom(each, "tracked")) -- one it doesn't give: the theme's
		assert.are.equal(3, ns.Cards.FrameRoom(each))
	end)
end)

describe("difficulty bars", function()
	before_each(ResetWoW)

	it("are 0 to 4 from trivial to impossible, the check when ready, only in themes that bring them (#97)", function()
		local ns = load()
		local theme = { meter = "colourblind/meter_" }
		assert.are.equal("colourblind/meter_0", ns.Cards.MeterFile(theme, "trivial"))
		assert.are.equal("colourblind/meter_1", ns.Cards.MeterFile(theme, "standard"))
		assert.are.equal("colourblind/meter_2", ns.Cards.MeterFile(theme, "difficult"))
		assert.are.equal("colourblind/meter_3", ns.Cards.MeterFile(theme, "verydifficult"))
		assert.are.equal("colourblind/meter_4", ns.Cards.MeterFile(theme, "impossible"))
		assert.are.equal("colourblind/meter_ready", ns.Cards.MeterFile(theme, "impossible", true))
		assert.is_nil(ns.Cards.MeterFile(ns.Themes.FLAT, "difficult"))
	end)
end)

describe("the New quest banner's title", function()
	before_each(ResetWoW)

	it("starts with the difficulty's bars in the title's color in themes that bring them (#97)", function()
		local ns = load()
		LoadAddonFile("UI/Banner.lua", ns)
		local quest = { id = 1131, title = "Metaleador", level = 30, difficulty = "difficult" }
		local plain = ns.Banner.TitleText(quest, ns.Themes.FLAT)
		assert.are.equal(ns.Cards.Title(quest), plain)
		local theme = ns.Themes.Merge(ns.Themes.FLAT, { meter = "colourblind/meter_", banner = { title = { 0, 0.5, 1 } } })
		local text = ns.Banner.TitleText(quest, theme)
		assert.are.equal("|T" .. ns.Cards.MEDIA .. "colourblind/meter_2:16:16:0:0:64:64:0:64:0:64:0:128:255|t "
			.. ns.Cards.Title(quest), text)
	end)
end)

describe("the check before a done objective", function()
	before_each(ResetWoW)

	it("is the theme's image in the text's color, and nothing without one (#98)", function()
		local ns = load()
		assert.are.equal("Cajón con agujeros: 1/1", ns.Cards.Checked("Cajón con agujeros: 1/1", ns.Themes.FLAT, { 1, 1, 1 }))
		assert.are.equal("|T" .. ns.Cards.MEDIA .. "colourblind/meter_ready:12:12:0:0:64:64:0:64:0:64:255:255:255|t "
			.. "Cajón con agujeros: 1/1",
			ns.Cards.Checked("Cajón con agujeros: 1/1", { check = "colourblind/meter_ready" }, { 1, 1, 1 }))
	end)
end)

describe("a ready quest's title", function()
	before_each(ResetWoW)

	it("goes after the check where the theme has no bars to say it (#98)", function()
		local ns = load()
		local quest = { id = 1, title = "Metaleador", level = 30, difficulty = "difficult" }
		local style = { title = { 1, 1, 1 }, text = { 1, 1, 1 } }
		local checked = { check = "x/check" }
		assert.are.equal(ns.Cards.Title(quest), ns.Cards.TitleText(quest, checked, style, false))
		assert.is_truthy(ns.Cards.TitleText(quest, checked, style, true):find("x/check", 1, true))
		local both = { check = "x/check", meter = "x/meter_" }
		assert.are.equal(ns.Cards.Title(quest), ns.Cards.TitleText(quest, both, style, true)) -- its bars' check says it
		assert.is_truthy(ns.Cards.LineText({ text = "A: 1/1", done = true }, checked, style):find("x/check", 1, true))
		assert.are.equal("A: 0/1", ns.Cards.LineText({ text = "A: 0/1", done = false }, checked, style))
	end)
end)

describe("the eye", function()
	before_each(ResetWoW)

	it("is open while tracked and crossed out while not, in themes that bring them (#99)", function()
		local ns = load()
		assert.are.equal("eye", ns.Cards.EyeGlyph(ns.Themes.FLAT, true))
		assert.are.equal("eye", ns.Cards.EyeGlyph(ns.Themes.FLAT, false))
		local theme = { eye = { glyphs = { on = "c/icon_eye", off = "c/icon_eye_off" } } }
		assert.are.equal("c/icon_eye", ns.Cards.EyeGlyph(theme, true))
		assert.are.equal("c/icon_eye_off", ns.Cards.EyeGlyph(theme, false))
	end)
end)

describe("the level band", function()
	before_each(ResetWoW)

	it("says the level, + for elite and M for dungeon, and the title goes without it (#101)", function()
		local ns = load()
		assert.are.equal("30", ns.Cards.BandLevel({ level = 30 }))
		assert.are.equal("26+", ns.Cards.BandLevel({ level = 26, elite = true }))
		assert.are.equal("28M", ns.Cards.BandLevel({ level = 28, dungeon = true }))
		assert.are.equal("30M+", ns.Cards.BandLevel({ level = 30, elite = true, dungeon = true }))
		local quest = { id = 1, title = "Metaleador", level = 30, difficulty = "difficult" }
		local banded = { card = { band = { file = "h/card_" } } }
		assert.are.equal("Metaleador", ns.Cards.TitleText(quest, banded, { title = { 1, 1, 1 } }, false))
		assert.are.equal("[30] Metaleador", ns.Cards.TitleText(quest, ns.Themes.FLAT, { title = { 1, 1, 1 } }, false))
	end)
end)

describe("the eye as a button with text", function()
	before_each(ResetWoW)

	it("says Tracking while tracked and Track while not (#134)", function()
		local ns = load()
		assert.are.equal(ns.L.CARD_EYE_TRACKING, ns.Cards.EyeText(true))
		assert.are.equal(ns.L.CARD_EYE_TRACK, ns.Cards.EyeText(false))
	end)
end)

describe("the banner's title with a level band", function()
	before_each(ResetWoW)

	it("says the level as the band does: [35M+] (#135)", function()
		local ns = load()
		LoadAddonFile("UI/Banner.lua", ns)
		local quest = { id = 1, title = "Las guerras de la plataforma", level = 35, dungeon = true, elite = true,
			difficulty = "difficult" }
		local theme = ns.Themes.Merge(ns.Themes.FLAT, { card = { band = { file = "h/card_" } } })
		assert.are.equal("[35M+] Las guerras de la plataforma", ns.Banner.TitleText(quest, theme))
	end)
end)

describe("a timed quest's card (#148)", function()
	before_each(ResetWoW)

	it("says the time left first, then the objectives", function()
		StubGlobals({ GetTime = function() return 1000 end })
		local Cards = load().Cards
		local lines = Cards.Lines({ timeEnd = 1754, objectives = { { text = "Wolf: 1/5", done = false } } })
		assert.are.same({ text = "Time left: 12:34", done = false, timer = true }, lines[1])
		assert.are.equal("Wolf: 1/5", lines[2].text)
		assert.are.same({ { text = "Failed", done = false, failed = true } }, Cards.Lines({ failed = true, timeEnd = 1000, objectives = {} }))
		local _, urgency = Cards.TimerText({ timeEnd = 1030 })
		assert.are.equal("danger", urgency)
	end)
end)

describe("a failed quest's card (#153)", function()
	before_each(ResetWoW)

	it("takes the failed style first, and no bars but the band's X", function()
		local ns = load()
		local Cards = ns.Cards
		local styles = ns.T().card.styles
		assert.are.equal(styles.failed, Cards.Style("impossible", true, true))
		assert.are.equal(styles.ready, Cards.Style("impossible", true, false))
		local bars = { meter = "colourblind/meter_", card = {}, failed = { icon = "colourblind/icon_failed" } }
		assert.is_nil(Cards.MeterFile(bars, "standard", false, true))
		bars.card.band = {}
		assert.are.equal("colourblind/icon_failed", Cards.MeterFile(bars, "standard", false, true))
		assert.are.equal("colourblind/meter_1", Cards.MeterFile(bars, "standard", false, false))
	end)
end)
