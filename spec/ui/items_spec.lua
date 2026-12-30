-- UI/Items.lua: which item a card shows, and waiting for the end of combat.

local function load()
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	return LoadAddonFile("UI/Items.lua", ns)
end

local ITEM = { link = "|Hitem:6436::|h[Cajón]|h", texture = 1 }

describe("item buttons", function()
	before_each(ResetWoW)

	local BAG = { byID = { [5880] = 132763, [6684] = 134400 }, byName = { ["Cajón con agujeros"] = 5880, ["Vara de mando de Husmeador"] = 6684 } }
	local function ids(list)
		local out = {}
		for i, item in ipairs(list) do
			out[i] = item.itemID
		end
		return out
	end

	it("show the game's special item of the quest", function()
		local I = load().Items
		local list = I.Of({ item = ITEM, logIndex = 3, objectives = {} }, false, BAG)
		assert.are.same({ 6436 }, ids(list))
		assert.are.equal(3, list[1].logIndex)
	end)

	it("show the items its objectives ask for, found in the bags by id or by name", function()
		local I = load().Items
		local quest = { objectives = {
			{ text = "Tubérculo hojazul: 0/6", itemName = "Tubérculo hojazul" }, -- not usable
			{ text = "Cajón con agujeros: 1/1", itemName = "Cajón con agujeros" },
			{ text = "Vara: 1/1", itemName = "Vara", itemID = 6684 },
		} }
		assert.are.same({ 5880, 6684 }, ids(I.Of(quest, false, BAG)))
	end)

	it("show nothing with the details hidden", function()
		local I = load().Items
		assert.are.same({}, I.Of({ item = ITEM }, true, BAG))
	end)

	it("leave once the quest is complete, unless the game keeps its item", function()
		local I = load().Items
		local objectives = { { text = "Cajón con agujeros: 1/1", itemName = "Cajón con agujeros" } }
		assert.are.same({}, I.Of({ item = ITEM, complete = true, objectives = objectives }, false, BAG))
		local kept = { link = ITEM.link, whenComplete = true }
		assert.are.same({ 6436 }, ids(I.Of({ item = kept, complete = true, objectives = objectives }, false, BAG)))
	end)

	it("show an item only once", function()
		local I = load().Items
		local quest = { item = { link = "|Hitem:5880::|h[Cajón]|h" }, objectives = {
			{ text = "Cajón con agujeros: 1/1", itemName = "Cajón con agujeros" },
		} }
		assert.are.same({ 5880 }, ids(I.Of(quest, false, BAG)))
	end)

	it("are disabled on cooldown or out of range", function()
		local I = load().Items
		assert.is_true(I.Usable(0, 0, 1))
		assert.is_true(I.Usable(100, 1, nil)) -- the global cooldown
		assert.is_false(I.Usable(100, 30, 1))
		assert.is_false(I.Usable(0, 0, 0))
	end)

	it("run what would move the list now out of combat", function()
		local I = load().Items
		local ran = false
		assert.is_true(I.WhenFree("cards", function() ran = true end))
		assert.is_true(ran)
	end)

	it("make what would move the list wait for the end of combat, the last call only", function()
		local fighting = true
		StubGlobals({ InCombatLockdown = function() return fighting end })
		local ns = load()
		local I = ns.Items
		I.AnyShown = function() return true end -- a button on show
		local ran = {}
		assert.is_false(I.WhenFree("cards", function() table.insert(ran, "old") end))
		I.WhenFree("cards", function() table.insert(ran, "new") end)
		I.WhenFree("collapse", function() table.insert(ran, "collapse") end)
		assert.are.same({}, ran)
		fighting = false
		FireEvent("PLAYER_REGEN_ENABLED")
		assert.are.same({ "new", "collapse" }, ran)
	end)
end)

describe("an item button in a relief frame", function()
	before_each(ResetWoW)

	it("greys its frame when not usable now, or takes the theme's own frame with a slash (#99)", function()
		local ns = load()
		local plain = { frame = "q/item_frame" }
		assert.are.same({ frame = "q/item_frame", desaturate = false }, ns.Items.FrameLook(plain, true))
		assert.are.same({ frame = "q/item_frame", desaturate = true }, ns.Items.FrameLook(plain, false))
		local own = { frame = "c/item_frame", frameOff = "c/item_frame_off", slash = "c/item_slash" }
		assert.are.same({ frame = "c/item_frame", desaturate = false }, ns.Items.FrameLook(own, true))
		assert.are.same({ frame = "c/item_frame_off", desaturate = false, slash = "c/item_slash" },
			ns.Items.FrameLook(own, false))
	end)
end)
