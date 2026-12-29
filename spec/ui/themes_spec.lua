-- UI/Themes.lua: themes, their fallback to Flat, and switching.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	FireEvent("ADDON_LOADED", "QuestsTracker")
	return ns
end

describe("themes", function()
	before_each(ResetWoW)

	it("start with Flat, the look of 1.0", function()
		local ns = load()
		assert.are.equal("flat", ns.db.theme)
		assert.are.equal(ns.Themes.FLAT, ns.T())
		assert.are.same({ 0.17, 0.33, 0.12 }, ns.T().card.styles.standard.bg)
	end)

	it("take from Flat what a new theme leaves out", function()
		local ns = load()
		ns.Themes.Register("night", { card = { edge = { 0, 0, 0 } }, icon = { 1, 1, 1 } })
		local night = ns.Themes.Get("night")
		assert.are.same({ 0, 0, 0 }, night.card.edge)
		assert.are.same({ 1, 1, 1 }, night.icon)
		assert.are.equal(ns.Themes.FLAT.card.styles, night.card.styles) -- untouched
		assert.are.equal(ns.Themes.FLAT.banner, night.banner)
	end)

	it("replace a color whole, not number by number", function()
		local merged = load().Themes.Merge({ a = { 1, 2, 3, 4 } }, { a = { 5, 6, 7 } })
		assert.are.same({ 5, 6, 7 }, merged.a)
	end)

	it("draw everything again when switching, with no reload", function()
		local ns = load()
		ns.Themes.Register("night", {})
		local drawn = {}
		ns.Themes.OnChange("tracker", function() table.insert(drawn, "tracker") end)
		ns.Themes.OnChange("cards", function() table.insert(drawn, "cards") end)
		assert.is_true(ns.Themes.Set("night"))
		assert.are.equal("night", ns.db.theme)
		assert.are.same({ "tracker", "cards" }, drawn)
		assert.are.equal(ns.Themes.Get("night"), ns.T())
	end)

	it("refuse a theme that doesn't exist, and fall back to Flat for a saved one gone", function()
		local ns = load()
		assert.is_false(ns.Themes.Set("nope"))
		ns.db.theme = "gone"
		assert.are.equal(ns.Themes.FLAT, ns.T())
	end)

	it("list and switch with /qt theme", function()
		local ns = load()
		ns.Themes.Register("night", {})
		SlashCmdList.QUESTSTRACKER("theme")
		assert.matches("flat, night", ChatLog()[1])
		SlashCmdList.QUESTSTRACKER("theme night")
		assert.are.equal("night", ns.db.theme)
		SlashCmdList.QUESTSTRACKER("theme nope")
		assert.matches("nope", ChatLog()[3])
	end)

	it("have Quests Tracker: parchment cards in relief, with Flat's text colors", function()
		local ns = load()
		LoadAddonFile("UI/ThemeQuestsTracker.lua", ns)
		local textured = ns.Themes.Get("queststracker")
		assert.are.equal("queststracker/card_green", textured.card.styles.standard.texture)
		assert.are.same(ns.Themes.FLAT.card.styles.standard.title, textured.card.styles.standard.title)
		assert.are.equal("queststracker/frame_dungeon", textured.card.frameFiles.dungeon)
		assert.are.equal("queststracker/button_round_active", textured.eye.textures.on)
		assert.are.same(ns.Themes.FLAT.eye.on, textured.eye.on) -- the glyph's color stays
		assert.is_nil(ns.Themes.FLAT.card.frameFiles) -- Flat is untouched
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

	it("have Quests Tracker flat: the same pieces, with the flat art", function()
		local ns = load()
		LoadAddonFile("UI/ThemeQuestsTracker.lua", ns)
		local flat = ns.Themes.Get("queststracker-flat")
		assert.are.equal("queststracker-flat/card_green", flat.card.styles.standard.texture)
		assert.are.equal("queststracker-flat/banner_frame", flat.banner.box.frame.file)
		assert.are.equal("queststracker/banner_frame", ns.Themes.Get("queststracker").banner.box.frame.file)
		assert.are.same({ "flat", "queststracker", "queststracker-flat" }, ns.Themes.ORDER)
	end)

	it("give the elite wing to the Quests Tracker themes, each its own, and none to Flat", function()
		local ns = load()
		LoadAddonFile("UI/ThemeQuestsTracker.lua", ns)
		assert.are.equal("queststracker/elite_wing", ns.Themes.Get("queststracker").elite.wing)
		assert.are.equal("queststracker-flat/elite_wing", ns.Themes.Get("queststracker-flat").elite.wing)
		assert.is_nil(ns.Themes.FLAT.elite)
	end)
end)
