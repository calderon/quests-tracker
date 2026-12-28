-- UI/Speaker.lua: the speaker on a card, with Spoken Quests.

-- A frame that takes any call; textures remember their color
local function fakeFrame()
	local frame = { scripts = {}, shown = false }
	function frame:SetScript(name, fn) self.scripts[name] = fn end
	function frame:GetScript(name) return self.scripts[name] end
	function frame:Show() self.shown = true end
	function frame:Hide() self.shown = false end
	function frame:CreateTexture()
		local texture = {}
		function texture.SetVertexColor(t, r, g, b) t.color = { r, g, b } end
		function texture.SetTexture(t, path) t.path = path end
		return setmetatable(texture, { __index = function() return function() end end })
	end
	return setmetatable(frame, { __index = function() return function() end end })
end

-- Spoken Quests' QuestOverlayUI, voicing the quests in `voiced`
local function overlay(voiced, calls)
	local ui = { states = {} }
	function ui:ShowsTrackerButton(questID) return voiced[questID] == true end
	function ui:BindPlayButton(button, questID, title)
		table.insert(calls, { questID, title })
		button.questID = questID
	end
	function ui:StateOf(questID) return self.states[questID] or "play" end
	function ui:QueuedLine(questID) return self.states[questID] and { questID = questID } or nil end
	return ui
end

local function load(ui, loadedAddons)
	loadedAddons = loadedAddons or { Spoken = true, Spoken_Quests = true }
	StubGlobals({
		C_AddOns = { IsAddOnLoaded = function(name) return loadedAddons[name] == true end },
		VoiceOver = ui and { QuestOverlayUI = ui } or false, -- false: not there
	})
	local ns = LoadAddonFile("Core/Init.lua") -- its event frame is the helper's
	LoadAddonFile("UI/Themes.lua", ns)
	StubGlobals({ CreateFrame = function() return fakeFrame() end })
	return LoadAddonFile("UI/Speaker.lua", ns)
end

local STYLE = { title = { 0.6, 0.9, 0.5 } }
local LIGHT = { title = { 0.2, 0.1, 0.0 }, light = true }

describe("speaker", function()
	before_each(ResetWoW)

	it("is there only with Spoken and Spoken Quests loaded", function()
		local ui = overlay({}, {})
		assert.is_true(load(ui).Speaker.Available())
		assert.is_false(load(ui, { Spoken = true }).Speaker.Available())
		assert.is_false(load(nil).Speaker.Available())
	end)

	it("shows on a voiced quest, bound to it with its title", function()
		local calls = {}
		local ns = load(overlay({ [1131] = true }, calls))
		local card = {}
		assert.is_true(ns.Speaker.Attach(card, { id = 1131, title = "Metaleador" }, STYLE))
		assert.is_true(card.speaker.shown)
		assert.are.same({ { 1131, "Metaleador" } }, calls)
	end)

	it("is bound again only when the card shows another quest", function()
		local calls = {}
		local ns = load(overlay({ [1131] = true, [2841] = true }, calls))
		local card = {}
		ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE)
		ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE)
		ns.Speaker.Attach(card, { id = 2841, title = "B" }, STYLE)
		assert.are.same({ { 1131, "A" }, { 2841, "B" } }, calls)
	end)

	it("hides on a quest without a voice", function()
		local ns = load(overlay({ [1131] = true }, {}))
		local card = {}
		ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE)
		assert.is_false(ns.Speaker.Attach(card, { id = 99, title = "B" }, STYLE))
		assert.is_false(card.speaker.shown)
	end)

	it("hides when Spoken Quests fails, with no Lua error", function()
		local ui = overlay({ [1131] = true }, {})
		function ui:BindPlayButton() error("changed") end
		local ns = load(ui)
		local card = {}
		assert.is_false(ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE))
		assert.is_false(card.speaker.shown)
		function ui:ShowsTrackerButton() error("changed") end
		assert.is_false(ns.Speaker.Has(1131))
	end)

	it("is gold while its quest speaks, and follows the queue", function()
		local ui = overlay({ [1131] = true }, {})
		local ns = load(ui)
		local card = {}
		ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE)
		assert.are.same(STYLE.title, card.speaker.glyph.color)
		ui.states[1131] = "stop"
		card.speaker.setPlayState(card.speaker, true) -- as Spoken calls it
		assert.are.same(ns.T().speaker.speaking, card.speaker.glyph.color)
		assert.are.equal("stop", card.speaker.state)
		assert.matches("stop$", card.speaker.glyph.path)
		ui.states[1131] = "replay" -- stopped: the speaker again, to play it again
		card.speaker.setPlayState(card.speaker, false)
		assert.matches("speaker$", card.speaker.glyph.path)
	end)

	it("stops the quest speaking when another one starts", function()
		local ui = overlay({ [1131] = true, [2841] = true }, {})
		local played = {}
		function ui:BindPlayButton(button, questID)
			button:SetScript("OnClick", function() table.insert(played, questID) end)
		end
		local ns = load(ui)
		ns.Quests = { All = function() return { { id = 1131 }, { id = 2841 } } end }
		local removed = {}
		StubGlobals({ Spoken = { Remove = function(_, clip) table.insert(removed, clip.questID) end } })
		local card = {}
		ns.Speaker.Attach(card, { id = 2841, title = "B" }, STYLE)
		ui.states[1131] = "stop" -- the first one speaks
		card.speaker:GetScript("OnClick")(card.speaker)
		assert.are.same({ 1131 }, removed)
		assert.are.same({ 2841 }, played)
	end)

	it("doesn't stop the others when stopping its own quest", function()
		local ui = overlay({ [1131] = true }, {})
		local ns = load(ui)
		ns.Quests = { All = function() return { { id = 1131 }, { id = 2841 } } end }
		local removed = {}
		StubGlobals({ Spoken = { Remove = function(_, clip) table.insert(removed, clip.questID) end } })
		local card = {}
		ns.Speaker.Attach(card, { id = 1131, title = "A" }, STYLE)
		ui.states[1131], ui.states[2841] = "stop", "queued"
		card.speaker:GetScript("OnClick")(card.speaker)
		assert.are.same({}, removed)
	end)

	it("is red while speaking on a light card", function()
		local ns = load(overlay({}, {}))
		assert.are.same(ns.T().speaker.speakingLight, ns.Speaker.Color(LIGHT, true))
		assert.are.same(LIGHT.title, ns.Speaker.Color(LIGHT, false))
	end)

	it("draws the cards again when Spoken's packs or buttons change", function()
		local registered = {}
		local ns = load(overlay({}, {}))
		StubGlobals({ Spoken = { RegisterCallback = function(_, event) table.insert(registered, event) end } })
		FireEvent("PLAYER_LOGIN")
		assert.are.same({ "VOICE_PACKS_LOADED", "PART_SWITCHED", "PLAY_BUTTONS_SWITCHED" }, registered)
		assert.is_table(ns.Speaker)
	end)
end)
