-- Quests Tracker: the item buttons on the cards (#51).
--
-- The items of a quest that can be used show their buttons on the left of
-- the card, under the title, one under the other, so they can be used without
-- opening the bags, also in combat: they are secure buttons (type "item").
-- They are the game's special item of the quest, if it has one, and the items
-- its objectives ask for that are in the bags and have a "Use:" (Forever
-- gives most old quests no special item: Blueleaf Tubers' crate and stick).
--
-- Combat: a secure button can't be created, shown, hidden or moved during
-- combat, nor can the frames it sits on (its card, the list). So while one is
-- on show and the player is in combat, whatever would redraw or move the list
-- waits for the end of combat (Items.WhenFree), and the list doesn't scroll.
-- What doesn't move anything still happens: the buttons' state (cooldown, out
-- of range) and the fading.
--
-- States: usable (gold frame), disabled (grey and dimmed: on cooldown or out
-- of range). With the details hidden, cards show no item buttons.

local _, ns = ...

local Items = {}
ns.Items = Items

Items.SIZE = 30
Items.CHECK = 0.25 -- how often the range is looked at, in seconds


-- Pure helpers (tested) ------------------------------------------------------------

-- The items a card shows for the quest: none with the details hidden; the
-- game's special item (once the quest is complete, only if the game keeps
-- it), then each item its objectives ask for that is in the bags and usable
-- (bag: { byID = { [itemID] = texture }, byName = { [name] = itemID } }).
-- Each { itemID, texture, link, logIndex (only the special one) }.
function Items.Of(quest, compact, bag)
	local list = {}
	if compact then
		return list
	end
	local seen = {}
	local special = quest.item
	if special and not (quest.complete and not special.whenComplete) then
		local id = tonumber(special.link:match("item:(%d+)"))
		list[1] = { itemID = id, texture = special.texture, link = special.link, logIndex = quest.logIndex,
			charges = special.charges }
		seen[id or 0] = true
	end
	if quest.complete or not bag then
		return list
	end
	for _, objective in ipairs(quest.objectives or {}) do
		local id = objective.itemID
		if not (id and bag.byID[id]) then
			id = objective.itemName and bag.byName[objective.itemName]
		end
		if id and bag.byID[id] and not seen[id] then
			seen[id] = true
			list[#list + 1] = { itemID = id, texture = bag.byID[id] }
		end
	end
	return list
end

-- Whether the button is usable now: not on cooldown (longer than the global
-- one) and not out of range (inRange: 1, 0 or nil when the item has no range)
function Items.Usable(start, duration, inRange)
	if inRange == 0 or inRange == false then
		return false
	end
	return not (start and duration and start > 0 and duration > 1.5)
end

-- Combat -------------------------------------------------------------------------

local buttons = {} -- every item button made, [button] = true

-- Whether an item button is on show
function Items.AnyShown()
	for button in pairs(buttons) do
		if button:IsShown() then
			return true
		end
	end
	return false
end

-- Whether the list can't be redrawn or moved now
function Items.Busy()
	return InCombatLockdown ~= nil and InCombatLockdown() and Items.AnyShown()
end

local pending, order = {}, {}
local waiter

-- Runs fn now, or once combat ends while Items.Busy(); one waiting call per key
-- (the last one wins)
function Items.WhenFree(key, fn)
	if not Items.Busy() then
		fn()
		return true
	end
	if not pending[key] then
		order[#order + 1] = key
	end
	pending[key] = fn
	if not waiter then
		waiter = CreateFrame("Frame")
		waiter:SetScript("OnEvent", function(self)
			self:UnregisterEvent("PLAYER_REGEN_ENABLED")
			local run, keys = pending, order
			pending, order = {}, {}
			for _, k in ipairs(keys) do
				local ok, err = pcall(run[k])
				if not ok then
					geterrorhandler()(err)
				end
			end
		end)
	end
	waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
	return false
end

-- The buttons -----------------------------------------------------------------------

local function call(name, ...)
	local fn = rawget(_G, name)
	if fn then
		local ok, a, b, c = pcall(fn, ...)
		if ok then
			return a, b, c
		end
	end
end

local function cooldownOf(button)
	if button.logIndex then
		return call("GetQuestLogSpecialItemCooldown", button.logIndex)
	end
	local container = rawget(_G, "C_Container")
	if container and container.GetItemCooldown then
		local ok, start, duration, enabled = pcall(container.GetItemCooldown, button.itemID)
		if ok then
			return start, duration, enabled
		end
	end
	return call("GetItemCooldown", button.itemID)
end

local function rangeOf(button)
	if button.logIndex then
		return call("IsQuestLogSpecialItemInRange", button.logIndex)
	end
	local inRange = call("IsItemInRange", button.itemID, "target")
	if inRange == nil then
		return nil
	end
	return inRange and 1 or 0
end

-- How a button in a relief frame looks (pure): { frame, desaturate, slash }.
-- Usable: its frame. Not now: the theme's frame for that (frameOff) with a
-- slash over it (#99), else its frame greyed.
function Items.FrameLook(colors, usable)
	if usable then
		return { frame = colors.frame, desaturate = false }
	end
	if colors.frameOff then
		return { frame = colors.frameOff, desaturate = false, slash = colors.slash }
	end
	return { frame = colors.frame, desaturate = true }
end

local function paint(button)
	local start, duration, enabled = cooldownOf(button)
	if button.cooldown and start and duration then
		button.cooldown:SetCooldown(start, duration, enabled)
	end
	local usable = Items.Usable(start, duration, rangeOf(button))
	button.icon:SetDesaturated(not usable)
	button.icon:SetAlpha(usable and 1 or 0.6)
	local colors = ns.T().item
	button.back:SetColorTexture(unpack(colors.back))
	if colors.frame then -- a frame in relief: dimmed with the icon when disabled, or its own (#99)
		local look = Items.FrameLook(colors, usable)
		button.border:SetShown(false)
		button.frame:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\" .. look.frame)
		button.frame:SetDesaturated(look.desaturate)
		button.frame:Show()
		button.slash:SetShown(look.slash ~= nil)
		if look.slash then
			button.slash:SetTexture("Interface\\AddOns\\QuestsTracker\\Media\\" .. look.slash)
		end
	else
		button.slash:Hide()
		button.frame:Hide()
		button.border:SetShown(true)
		button.border:SetColor(unpack(usable and colors.usable or colors.disabled))
	end
end

local function newButton(card)
	local button = CreateFrame("Button", nil, card, "SecureActionButtonTemplate")
	button:SetSize(Items.SIZE, Items.SIZE)
	button:RegisterForClicks("AnyUp", "AnyDown") -- the secure template uses the one the game's setting asks for
	button:SetAttribute("type", "item")
	local back = button:CreateTexture(nil, "BACKGROUND")
	back:SetPoint("TOPLEFT", 2, -2)
	back:SetPoint("BOTTOMRIGHT", -2, 2)
	button.back = back
	button.icon = button:CreateTexture(nil, "ARTWORK")
	button.icon:SetPoint("TOPLEFT", 3, -3)
	button.icon:SetPoint("BOTTOMRIGHT", -3, 3)
	button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	button.count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	button.count:SetPoint("BOTTOMRIGHT", -2, 2)
	button.frame = button:CreateTexture(nil, "OVERLAY")
	button.frame:SetAllPoints()
	button.slash = button:CreateTexture(nil, "OVERLAY", nil, 1) -- over the frame: not usable now (#99)
	button.slash:SetAllPoints()
	button.slash:Hide()
	button.border = ns.Border.Add(button)
	button.border:SetThickness(2)
	button.cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
	button.cooldown:SetPoint("TOPLEFT", 3, -3)
	button.cooldown:SetPoint("BOTTOMRIGHT", -3, 3)
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetColorTexture(1, 1, 1, 0.15)
	glow:SetPoint("TOPLEFT", 3, -3)
	glow:SetPoint("BOTTOMRIGHT", -3, 3)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		if GameTooltip.SetQuestLogSpecialItem and self.logIndex then
			GameTooltip:SetQuestLogSpecialItem(self.logIndex)
		elseif self.itemID then
			GameTooltip:SetItemByID(self.itemID)
		end
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	buttons[button] = true
	return button
end

-- The usable items in the bags, by id and by name ---------------------------------

local bag = { byID = {}, byName = {} }

local function itemSpell(itemID)
	local item = rawget(_G, "C_Item")
	if item and item.GetItemSpell then
		return item.GetItemSpell(itemID)
	end
	return call("GetItemSpell", itemID)
end

local function itemName(itemID)
	local item = rawget(_G, "C_Item")
	if item and item.GetItemNameByID then
		return item.GetItemNameByID(itemID)
	end
	return (call("GetItemInfo", itemID))
end

-- Reads the bags again; returns whether the usable items changed
function Items.ReadBags()
	local container = rawget(_G, "C_Container")
	if not (container and container.GetContainerNumSlots and container.GetContainerItemID) then
		return false
	end
	local byID, byName, key = {}, {}, {}
	for bagID = 0, 4 do
		for slot = 1, container.GetContainerNumSlots(bagID) or 0 do
			local id = container.GetContainerItemID(bagID, slot)
			if id and not byID[id] then
				local ok, spell = pcall(itemSpell, id)
				if ok and spell then
					local info = container.GetContainerItemInfo and container.GetContainerItemInfo(bagID, slot)
					byID[id] = info and info.iconFileID or true
					local nameOk, name = pcall(itemName, id)
					if nameOk and name then
						byName[name] = id
					end
					key[#key + 1] = id
				end
			end
		end
	end
	table.sort(key)
	local signature = table.concat(key, ",")
	local changed = signature ~= bag.signature
	bag = { byID = byID, byName = byName, signature = signature }
	return changed
end

function Items.Bag()
	return bag
end

-- The buttons on a card ---------------------------------------------------------------

-- Shows the card's item buttons for the quest, from (x, y) from its top left
-- downwards, and hides the rest. Only out of combat (the cards' layout waits
-- for it). Returns how many show.
function Items.Attach(card, quest, compact, x, y)
	card.items = card.items or {}
	if InCombatLockdown and InCombatLockdown() then
		local count = 0
		for _, button in ipairs(card.items) do
			count = count + (button:IsShown() and 1 or 0)
		end
		return count
	end
	local list = Items.Of(quest, compact, bag)
	for i, item in ipairs(list) do
		local button = card.items[i]
		if not button then
			button = newButton(card)
			card.items[i] = button
		end
		button.logIndex, button.itemID = item.logIndex, item.itemID
		button:SetAttribute("item", "item:" .. item.itemID)
		button.icon:SetTexture(type(item.texture) ~= "boolean" and item.texture or 134400) -- a question mark
		button.count:SetText(item.charges and item.charges > 1 and item.charges or "")
		button:ClearAllPoints()
		button:SetPoint("TOPLEFT", card, "TOPLEFT", x, -(y + (i - 1) * (Items.SIZE + 4)))
		button:Show()
		paint(button)
	end
	for i = #list + 1, #card.items do
		card.items[i]:Hide()
	end
	return #list
end

-- The buttons' state follows cooldowns and range
local function paintAll()
	for button in pairs(buttons) do
		if button:IsShown() then
			paint(button)
		end
	end
end

ns.RegisterEvent("PLAYER_LOGIN", "Items", function()
	local ticker = CreateFrame("Frame")
	local since = 0
	ticker:SetScript("OnUpdate", function(_, elapsed)
		since = since + elapsed
		if since >= Items.CHECK then
			since = 0
			paintAll()
		end
	end)
end)

for _, event in ipairs({ "BAG_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN" }) do
	ns.RegisterEvent(event, "Items", paintAll)
end

-- The bags change (or an item's name or spell arrives): the cards are drawn
-- again when their usable items did
local function bagsChanged()
	if Items.ReadBags() and ns.Views then
		ns.Views.Refresh()
	end
end

for _, event in ipairs({ "PLAYER_LOGIN", "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED" }) do
	ns.RegisterEvent(event, "ItemsBags", bagsChanged)
end
