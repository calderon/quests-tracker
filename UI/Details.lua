-- Quests Tracker: clicking a quest shows its details.
--
--   * With MapScout (2.11 on, MapScoutAPI:ShowQuestDetails): its quest card,
--     in the world map's side panel.
--   * Otherwise: the game's own quest details, in the world map. In Forever
--     an addon must not open them directly (QuestMapFrame_OpenToQuestDetails
--     leaves the map tainted for the session): the quest is selected
--     (C_QuestLog.SetSelectedQuest) and the map opened on its map, and the
--     game itself shows the selected quest.
-- Not in combat (the map can't be opened then), nor with the controller UI
-- (opening it from an addon breaks the controller's bindings).

local _, ns = ...
local L = ns.L

local Details = {}
ns.Details = Details

-- The map a quest is on, else the player's
local function mapOf(questID)
	local questMap = rawget(_G, "GetQuestUiMapID")
	local id = questMap and questMap(questID)
	if id and id > 0 then
		return id
	end
	return C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
end

local function gamepadUI()
	local input = rawget(_G, "InputUtil")
	return input and input.IsGamepadUIEnabled and input.IsGamepadUIEnabled() == true
end

-- Shows a quest's details. Returns how: "mapscout", "game", or nil (and why
-- in the chat) when it can't now.
function Details.Open(questID)
	local api = rawget(_G, "MapScoutAPI")
	if type(api) == "table" and api.ShowQuestDetails and api:ShowQuestDetails(questID) then
		return "mapscout"
	end
	if InCombatLockdown() then
		ns.Print(L.DETAILS_IN_COMBAT)
		return nil
	end
	if gamepadUI() then
		ns.Print(L.DETAILS_GAMEPAD)
		return nil
	end
	C_QuestLog.SetSelectedQuest(questID)
	local mapID = mapOf(questID)
	if OpenWorldMap then
		OpenWorldMap(mapID)
	end
	return "game"
end
