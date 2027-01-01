-- UI/Themes.lua: themes, their fallback to Flat, and switching.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	return ns
end

describe("themes", function()
	before_each(ResetWoW)

	local function withQuestsTracker()
		local ns = load()
		LoadAddonFile("UI/ThemeQuestsTracker.lua", ns)
		return ns
	end

	it("start with Quests Tracker, in relief, with its ornaments", function()
		local ns = withQuestsTracker()
		assert.are.equal("queststracker", ns.DEFAULTS.theme)
		assert.is_false(ns.db.noBackgrounds)
		assert.is_false(ns.db.noOrnaments)
		local look = ns.T()
		assert.are.equal("Quests Tracker", look.name)
		assert.are.equal("queststracker/card_green", look.card.styles.standard.texture)
		-- its colours, from Daniel's temas.lua (#119); the rest from the plain look
		assert.are.same({ 0.706, 0.961, 0.604 }, look.card.styles.standard.title)
		assert.are.same({ 0.353, 0.243, 0.063 }, look.card.styles.difficult.done)
		assert.are.same({ 1.000, 0.847, 0.290 }, look.section.text)
		assert.are.same({ 1.000, 0.886, 0.478 }, look.banner.action.text)
		assert.are.same(ns.Themes.FLAT.card.styles.difficult.light, look.card.styles.difficult.light)
		assert.are.equal("queststracker/elite_wing", look.elite.wing)
	end)

	it("draw the cards and the banner with flat colors with no backgrounds", function()
		local ns = withQuestsTracker()
		ns.Themes.SetOption("noBackgrounds", true)
		local look = ns.T()
		assert.is_nil(look.card.styles.standard.texture)
		assert.are.same(ns.Themes.FLAT.card.styles.standard.bg, look.card.styles.standard.bg)
		assert.is_nil(look.banner.box.tile)
		assert.are.equal("queststracker/frame_normal", look.card.frameFiles.normal) -- frames stay
		assert.are.equal("queststracker/elite_wing", look.elite.wing) -- ornaments too
		assert.are.equal("queststracker/card_green", ns.Themes.Build("queststracker", false, false).card.styles.standard.texture)
	end)

	it("leave the ornaments out with no ornaments, keeping the elite frames", function()
		local ns = withQuestsTracker()
		ns.Themes.SetOption("noOrnaments", true)
		assert.is_nil(ns.T().elite)
		assert.are.equal("queststracker/frame_elite_tracked", ns.T().card.frameFiles.eliteTracked)
	end)

	it("list the themes to choose, with their names, and the one in use", function()
		local ns = withQuestsTracker()
		assert.are.same({ { id = "queststracker", name = "Quests Tracker" } }, ns.Themes.List())
		assert.are.equal("queststracker", ns.Themes.InUse())
		ns.db.theme = "gone"
		assert.are.equal("queststracker", ns.Themes.InUse())
		assert.are.equal("Quests Tracker", ns.Themes.Name("queststracker"))
	end)

	it("have the Horde: its art, its colors and its axe", function()
		local ns = load()
		LoadAddonFile("UI/ThemeWorld.lua", ns)
		ns.db.theme = "horde"
		local look = ns.T()
		assert.are.equal("Horde", look.name)
		assert.are.equal("horde/card_red", look.card.styles.impossible.texture)
		assert.are.same({ 0.769, 0.722, 0.659 }, look.card.styles.trivial.done) -- temas.lua of 2026-12-30 (#120)
		assert.is_true(look.card.styles.difficult.light) -- kept from the plain look
		assert.are.equal(5, look.card.frameOutset)
		assert.are.equal(8, look.banner.box.frame.outset)
		assert.are.equal(128, look.card.tileSize) -- backgrounds at half their size (#108)
		assert.are.equal(128, look.banner.box.tileSize)
		assert.are.equal("horde/elite_wing", look.elite.wing)
		ns.db.noBackgrounds = true
		assert.is_nil(ns.T().card.styles.impossible.texture) -- its frames, flat colors
		assert.are.same({ 0.769, 0.722, 0.659 }, ns.T().card.styles.trivial.done)
	end)

	it("have the Alliance: its art and colors", function()
		local ns = load()
		LoadAddonFile("UI/ThemeWorld.lua", ns)
		ns.db.theme = "alliance"
		assert.are.equal("Alliance", ns.T().name)
		assert.are.equal("alliance/card_blue", ns.T().card.styles.ready.texture)
		assert.are.same({ 1.000, 0.843, 0.369 }, ns.T().section.text)
	end)

	it("have the Dwarves: their art and colors", function()
		local ns = load()
		LoadAddonFile("UI/ThemeWorld.lua", ns)
		ns.db.theme = "dwarves"
		assert.are.equal("Dwarves", ns.T().name)
		assert.are.equal("dwarves/card_green", ns.T().card.styles.standard.texture)
		assert.are.same({ 1.000, 0.722, 0.302 }, ns.T().section.text)
	end)

	it("have the Undead: their art and colors", function()
		local ns = load()
		LoadAddonFile("UI/ThemeWorld.lua", ns)
		ns.db.theme = "undead"
		assert.are.equal("Undead", ns.T().name)
		assert.are.equal("undead/card_grey", ns.T().card.styles.trivial.texture)
		assert.are.same({ 0.706, 0.937, 0.353 }, ns.T().section.text)
	end)

	it("have the colour-blind theme: cards in nine pieces, normal quests blue, its frames outside (#100)", function()
		local ns = load()
		LoadAddonFile("UI/ThemeColourBlind.lua", ns)
		ns.db.theme = "colourblind"
		local look = ns.T()
		assert.are.equal("Colour-blind", look.name)
		assert.are.same({ file = "colourblind/card_green", corner = { 16, 64 }, size = 16 }, look.card.styles.standard.slice)
		assert.are.same({ 0.086, 0.310, 0.592 }, look.card.styles.standard.bg) -- blue, not green
		assert.are.same({ 1, 1, 1 }, look.card.styles.standard.title)
		assert.is_true(look.card.styles.ready.light)
		assert.is_false(look.card.styles.standard.light)
		assert.are.same({ 32, 128, 32, 16 }, { look.card.frameCorner[1], look.card.frameCorner[2], look.card.frameSize,
			look.card.frameOutset })
		assert.are.equal("colourblind/meter_ready", look.dungeon.check.icon)
		assert.are.equal("colourblind/elite_wing", look.elite.wing)
		-- dark on the yellow tab and the white eye, white on the dark collapse button
		assert.are.same({ 0.043, 0.059, 0.078 }, look.tabs.selected)
		assert.are.same({ 0.043, 0.059, 0.078 }, look.eye.on)
		assert.are.same({ 1, 1, 1 }, look.collapse.glyph)
		ns.db.noBackgrounds = true
		local plain = ns.T().card.styles.standard
		assert.is_nil(plain.slice)
		assert.are.same({ 0.086, 0.310, 0.592 }, plain.bg) -- still blue with no backgrounds
	end)

	it("give the texts a theme's own font, again on a switch, else the game's (#130)", function()
		local ns = load()
		LoadAddonFile("UI/ThemeColourBlind.lua", ns)
		StubGlobals({ GameFontNormal = { GetFont = function() return "Fonts\\FRIZQT__.TTF", 12, "" end } })
		local set = {}
		local text = { SetFont = function(_, file, size) set[#set + 1] = file .. ":" .. size end }
		ns.Themes.SetFont(text, 14)
		assert.are.equal("Fonts\\FRIZQT__.TTF:14", set[1])
		ns.Themes.Set("colourblind")
		assert.are.equal("Interface\\AddOns\\QuestsTracker\\Media\\fonts\\AtkinsonHyperlegible-Bold.ttf:14", set[2])
		assert.are.equal("Fonts\\FRIZQT__.TTF", ns.Themes.FontFile(ns.Themes.FLAT))
	end)

	it("have the high contrast theme: black cards, a band per difficulty, no ornaments (#101)", function()
		local ns = load()
		LoadAddonFile("UI/ThemeHighContrast.lua", ns)
		ns.db.theme = "highcontrast"
		local look = ns.T()
		assert.are.equal("High contrast", look.name)
		assert.are.equal("highcontrast/card_body", look.card.styles.impossible.slice.file)
		assert.are.same({ 1, 1, 1 }, look.card.styles.difficult.title)
		assert.are.equal("highcontrast/card_", look.card.band.file)
		assert.is_nil(look.elite) -- elite quests: their red frame
		assert.are.same({ 46, 30, 3 }, { look.card.frameSize, look.card.frameOutset, look.card.frameRoom })
		assert.are.equal(24, look.card.frameRooms.trackedDungeon)
		assert.are.equal("fonts\\AtkinsonHyperlegible-Bold.ttf", look.font)
		assert.is_nil(look.dungeon.mark.icon) -- the "!"
		-- its buttons on the card (#134): the eye with text, the speaker in a square
		assert.are.equal("highcontrast/button_square_active", look.eye.label.on)
		assert.are.equal("highcontrast/button_square_red", look.speaker.box.normal)
		assert.is_nil(ns.Themes.FLAT.eye.label)
		assert.is_nil(ns.Themes.FLAT.speaker.box)
	end)

	it("replace a color whole, not number by number", function()
		local merged = load().Themes.Merge({ a = { 1, 2, 3, 4 } }, { a = { 5, 6, 7 } })
		assert.are.same({ 5, 6, 7 }, merged.a)
	end)

	it("draw everything again when switching theme or option, with no reload", function()
		local ns = load()
		ns.Themes.Register("night", { name = "Night" })
		local drawn = 0
		ns.Themes.OnChange("tracker", function() drawn = drawn + 1 end)
		assert.is_true(ns.Themes.Set("night"))
		assert.is_true(ns.Themes.SetOption("noBackgrounds", true))
		assert.is_false(ns.Themes.SetOption("nope", true))
		assert.are.equal(2, drawn)
		assert.are.equal("night", ns.db.theme)
	end)

	it("refuse a theme that doesn't exist, and use the default for a saved one gone", function()
		local ns = withQuestsTracker()
		assert.is_false(ns.Themes.Set("nope"))
		ns.db.theme = "gone"
		assert.are.equal("Quests Tracker", ns.T().name)
	end)

	it("turn earlier themes and the flat version into Quests Tracker with no backgrounds", function()
		local ns = withQuestsTracker()
		ns.db.theme = "queststracker-flat"
		FireEvent("PLAYER_LOGIN")
		assert.is_nil(rawget(ns.db, "theme"))
		assert.is_true(ns.db.noBackgrounds)
	end)

	it("say and switch the options with /qt theme", function()
		local ns = withQuestsTracker()
		SlashCmdList.QUESTSTRACKER("theme")
		assert.matches("queststracker", ChatLog()[1])
		SlashCmdList.QUESTSTRACKER("theme backgrounds")
		assert.is_true(ns.db.noBackgrounds)
		SlashCmdList.QUESTSTRACKER("theme ornaments")
		assert.is_true(ns.db.noOrnaments)
		assert.matches("Backgrounds: off. Ornaments: off.", ChatLog()[3])
		SlashCmdList.QUESTSTRACKER("theme nope")
		assert.matches("nope", ChatLog()[4])
	end)

	it("dress a frame as a flat surface, an image or a parchment with a frame", function()
		local ns = load()
		LoadAddonFile("UI/Slice.lua", ns)
		local function fakeFrame()
			local f = { calls = {} }
			function f:SetBackdrop(b) self.backdrop = b end
			function f:SetBackdropColor(...) self.bg = { ... } end
			function f:SetBackdropBorderColor(...) self.edge = { ... } end
			function f:CreateTexture()
				local t = {}
				function t.SetTexture(x, file) x.file = file end
				function t.SetShown(x, on) x.shown = on end
				function t.Show(x) x.shown = true end
				function t.Hide(x) x.shown = false end
				return setmetatable(t, { __index = function() return function() end end })
			end
			return f
		end
		local flat = fakeFrame()
		ns.Themes.Dress(flat, { bg = { 0.1, 0.2, 0.3, 1 }, edge = { 1, 0, 0 } }, { tooltip = 10 })
		assert.are.same({ 0.1, 0.2, 0.3, 1 }, flat.bg)
		assert.are.same({ 1, 0, 0 }, flat.edge)
		assert.are.equal(10, flat.backdrop.edgeSize)
		local image = fakeFrame()
		ns.Themes.Dress(image, { image = "queststracker/button_square_red", bg = { 0, 0, 0 } }, { tooltip = 10 })
		assert.is_nil(image.backdrop)
		assert.matches("button_square_red$", image.qtSkin.image.file)
		local parchment = fakeFrame()
		ns.Themes.Dress(parchment, { tile = "queststracker/parchment_cream", frame = { file = "queststracker/banner_frame", corner = { 32, 128 }, size = 20 } })
		assert.matches("parchment_cream$", parchment.backdrop.bgFile)
		assert.is_true(parchment.backdrop.tile)
		assert.is_table(parchment.qtSkin.frame)
		assert.is_nil(parchment.qtSkin.border)
	end)

end)

describe("failed quests (#153)", function()
	before_each(ResetWoW)

	it("have their own card and tag in every theme", function()
		local ns = load()
		for _, file in ipairs({ "UI/ThemeQuestsTracker.lua", "UI/ThemeWorld.lua", "UI/ThemeColourBlind.lua",
			"UI/ThemeHighContrast.lua" }) do
			LoadAddonFile(file, ns)
		end
		assert.are.equal(7, #ns.Themes.ORDER)
		for _, id in ipairs(ns.Themes.ORDER) do
			local look = ns.Themes.Build(id, false, false)
			local style = look.card.styles.failed
			assert.truthy(style and style.title and style.text, id)
			assert.truthy(look.failed and look.failed.text, id)
			if id == "highcontrast" then
				assert.is_nil(look.failed.tag) -- "Failed" big, in its band
				assert.are.equal("highcontrast/icon_failed", look.failed.icon)
			else
				assert.are.equal(id .. "/failed_tag", look.failed.tag.file, id)
				assert.are.equal(id .. "/failed_edge", look.failed.edge.file, id)
			end
			assert.truthy(ns.Themes.Build(id, true, false).card.styles.failed.bg, id) -- flat, without backgrounds
		end
	end)
end)
