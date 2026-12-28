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

	it("have Textured: parchment cards in relief, with Flat's text colors", function()
		local ns = load()
		LoadAddonFile("UI/ThemeTextured.lua", ns)
		local textured = ns.Themes.Get("textured")
		assert.are.equal("textured/card_green", textured.card.styles.standard.texture)
		assert.are.same(ns.Themes.FLAT.card.styles.standard.title, textured.card.styles.standard.title)
		assert.are.equal("textured/frame_dungeon", textured.card.frameFiles.dungeon)
		assert.are.equal("textured/button_round_active", textured.eye.textures.on)
		assert.are.same(ns.Themes.FLAT.eye.on, textured.eye.on) -- the glyph's color stays
		assert.is_nil(ns.Themes.FLAT.card.frameFiles) -- Flat is untouched
	end)
end)
