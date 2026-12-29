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
		assert.is_false(ns.db.flat)
		assert.is_false(ns.db.noOrnaments)
		local look = ns.T()
		assert.are.equal("Quests Tracker", look.name)
		assert.are.equal("queststracker/card_green", look.card.styles.standard.texture)
		assert.are.same(ns.Themes.FLAT.card.styles.standard.title, look.card.styles.standard.title) -- the rest from the plain look
		assert.are.equal("queststracker/elite_wing", look.elite.wing)
	end)

	it("take the theme's flat art with the flat version", function()
		local ns = withQuestsTracker()
		ns.Themes.SetOption("flat", true)
		assert.are.equal("queststracker-flat/card_green", ns.T().card.styles.standard.texture)
		assert.are.equal("queststracker-flat/elite_wing", ns.T().elite.wing)
	end)

	it("leave the ornaments out with no ornaments, keeping the elite frames", function()
		local ns = withQuestsTracker()
		ns.Themes.SetOption("noOrnaments", true)
		assert.is_nil(ns.T().elite)
		assert.are.equal("queststracker/frame_elite_tracked", ns.T().card.frameFiles.eliteTracked)
	end)

	it("fall back on the plain look for a theme with no flat art", function()
		local ns = load()
		ns.Themes.Register("night", { name = "Night", relief = { icon = { 1, 1, 1 } } })
		ns.db.theme = "night"
		assert.are.same({ 1, 1, 1 }, ns.T().icon)
		ns.db.flat = true
		assert.are.same(ns.Themes.FLAT.icon, ns.T().icon)
		assert.are.equal(ns.Themes.FLAT.card.styles, ns.T().card.styles)
	end)

	it("list the themes to choose, with their names, and the one in use", function()
		local ns = withQuestsTracker()
		assert.are.same({ { id = "queststracker", name = "Quests Tracker" } }, ns.Themes.List())
		assert.are.equal("queststracker", ns.Themes.InUse())
		ns.db.theme = "gone"
		assert.are.equal("queststracker", ns.Themes.InUse())
		assert.are.equal("Quests Tracker", ns.Themes.Name("queststracker"))
	end)

	it("have the Horde: its art, its colors and its axe, no flat art", function()
		local ns = load()
		LoadAddonFile("UI/ThemeWorld.lua", ns)
		ns.db.theme = "horde"
		local look = ns.T()
		assert.are.equal("Horde", look.name)
		assert.are.equal("horde/card_red", look.card.styles.impossible.texture)
		assert.are.same({ 0.855, 0.804, 0.729 }, look.card.styles.trivial.done)
		assert.is_true(look.card.styles.difficult.light) -- kept from the plain look
		assert.are.equal(5, look.card.frameOutset)
		assert.are.equal(8, look.banner.box.frame.outset)
		assert.are.equal(128, look.card.tileSize) -- backgrounds at half their size (#108)
		assert.are.equal(128, look.banner.box.tileSize)
		assert.are.equal("horde/elite_wing", look.elite.wing)
		ns.db.flat = true
		assert.are.equal(ns.Themes.FLAT.card.styles, ns.T().card.styles) -- the plain look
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
		assert.is_true(ns.Themes.SetOption("flat", true))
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

	it("turn 1.3's first themes into Quests Tracker with its options", function()
		local ns = withQuestsTracker()
		ns.db.theme = "queststracker-flat"
		FireEvent("PLAYER_LOGIN")
		assert.is_nil(rawget(ns.db, "theme"))
		assert.is_true(ns.db.flat)
	end)

	it("say and switch the options with /qt theme", function()
		local ns = withQuestsTracker()
		SlashCmdList.QUESTSTRACKER("theme")
		assert.matches("queststracker", ChatLog()[1])
		SlashCmdList.QUESTSTRACKER("theme flat")
		assert.is_true(ns.db.flat)
		SlashCmdList.QUESTSTRACKER("theme ornaments")
		assert.is_true(ns.db.noOrnaments)
		assert.matches("Flat version: on. Ornaments: off.", ChatLog()[3])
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
