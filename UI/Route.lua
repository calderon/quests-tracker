-- Quests Tracker: the route pin on each card (#52).
--
-- The green pin on the left of a card sends the player to where the quest is
-- done (or turned in, once complete):
-- * the place: MapScout's (MapScoutAPI:QuestPlace, the one "Set route" on its
--   card uses), else the game's own, where it puts the quest on the map
--   around the player (the zone and the maps above it); for a dungeon quest
--   (none of them has a place: it is done inside), the dungeon's entrance,
--   as MapScout finds it by the name the quest log puts it under;
-- * the route: with Bridge, its route to that place (BridgeAPI.RouteTo, the
--   Temporary route); without it, the game's map pin and its arrow
--   (C_Map.SetUserWaypoint), or the game's own quest arrow on a map that
--   allows no pin.
-- Clicking the pin of the quest being guided to clears the route. The pin is
-- lit on hover and while its route is on (Bridge's pin and pin_hover). It shows when MapScout is
-- there (it knows most quests' places; asking it for every card on each
-- redraw would be slow) or when the game has a place for the quest.

local _, ns = ...
local L = ns.L

local Route = {}
ns.Route = Route

Route.SIZE = 26
Route.CHECK = 0.5 -- how often the route's state is looked at, in seconds

-- Bridge's own pin (Media/pin and pin_hover, the same art), for one look
local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"

-- Where to go ----------------------------------------------------------------------

local function mapScout()
	local api = rawget(_G, "MapScoutAPI")
	return type(api) == "table" and type(api.QuestPlace) == "function" and api or nil
end

-- The game's place of a quest: on the player's map or one above it
-- (quests: { [questID] = true } to look for; returns { [questID] = place })
function Route.GamePlaces(quests)
	local found = {}
	local log, map = rawget(_G, "C_QuestLog"), rawget(_G, "C_Map")
	if not (log and log.GetQuestsOnMap and map and map.GetBestMapForUnit) then
		return found
	end
	local mapID = map.GetBestMapForUnit("player")
	for _ = 1, 6 do
		if not mapID or mapID == 0 then
			break
		end
		for _, poi in ipairs(log.GetQuestsOnMap(mapID) or {}) do
			local id, x, y = poi.questID, poi.x, poi.y
			if id and quests[id] and not found[id] and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
				found[id] = { mapID = mapID, x = x, y = y }
			end
		end
		local info = map.GetMapInfo and map.GetMapInfo(mapID)
		mapID = info and info.parentMapID
	end
	return found
end

-- The entrance of the dungeon named so (the quest log's header of its
-- quests), as MapScout finds it: the first door with a place
function Route.EntranceOf(name)
	local api = rawget(_G, "MapScoutAPI")
	if type(name) ~= "string" or name == "" or type(api) ~= "table" or type(api.Search) ~= "function" then
		return nil
	end
	local ok, results = pcall(api.Search, api, name, { max = 20 })
	if not ok or type(results) ~= "table" then
		return nil
	end
	local wanted = name:lower()
	for _, result in ipairs(results) do
		local found = type(result.name) == "string" and result.name:lower()
		-- "Monasterio Escarlata (Biblioteca)": one result per door
		if result.provider == "dungeons" and found and found:sub(1, #wanted) == wanted
			and result.mapID and result.x and result.y then
			return { mapID = result.mapID, x = result.x, y = result.y, name = result.name }
		end
	end
	return nil
end

-- Where to go now for a quest, or nil
function Route.PlaceOf(quest)
	local api = mapScout()
	if api then
		local ok, place = pcall(api.QuestPlace, api, quest.id)
		if ok and type(place) == "table" and place.mapID and place.x and place.y then
			return place
		end
	end
	return Route.GamePlaces({ [quest.id] = true })[quest.id] or Route.EntranceOf(quest.zone)
end

-- The route ------------------------------------------------------------------------

local active -- { questID, stop (Bridge's id) or pin = true or arrow = true }

local function bridge()
	local api = rawget(_G, "BridgeAPI")
	return type(api) == "table" and type(api.RouteTo) == "function" and api or nil
end

-- Whether the route to the quest is still on
function Route.IsActive(questID)
	if not active or active.questID ~= questID then
		return false
	end
	if active.stop then
		local api = bridge()
		local ok, stop = pcall(api and api.GetStop or error, active.stop)
		return ok and stop ~= nil and not stop.reached
	end
	local map, track = rawget(_G, "C_Map"), rawget(_G, "C_SuperTrack")
	if active.pin then
		return map ~= nil and map.HasUserWaypoint ~= nil and map.HasUserWaypoint()
	end
	return track ~= nil and track.GetSuperTrackedQuestID ~= nil and track.GetSuperTrackedQuestID() == questID
end

function Route.Clear()
	if not active then
		return
	end
	if active.stop then
		local api = bridge()
		if api and api.RemoveStop then
			pcall(api.RemoveStop, active.stop)
		end
	elseif active.pin then
		local map = rawget(_G, "C_Map")
		if map and map.ClearUserWaypoint then
			map.ClearUserWaypoint()
		end
	elseif active.arrow then
		local track = rawget(_G, "C_SuperTrack")
		if track and track.SetSuperTrackedQuestID then
			track.SetSuperTrackedQuestID(0)
		end
	end
	active = nil
end

-- Sends the player to the quest's place; returns how ("bridge", "pin",
-- "arrow") or nil when there is no place
function Route.Go(quest)
	local place = Route.PlaceOf(quest)
	if not place then
		ns.Print(L.ROUTE_NO_PLACE:format(quest.title))
		return nil
	end
	Route.Clear()
	local api = bridge()
	if api then
		local ok, stop = pcall(api.RouteTo, place.mapID, place.x, place.y,
			{ name = place.name or quest.title, source = "Quests Tracker" })
		if ok and stop then
			active = { questID = quest.id, stop = stop }
			return "bridge"
		end
	end
	local map, track = rawget(_G, "C_Map"), rawget(_G, "C_SuperTrack")
	local point = rawget(_G, "UiMapPoint")
	if map and map.SetUserWaypoint and point and (not map.CanSetUserWaypointOnMap or map.CanSetUserWaypointOnMap(place.mapID)) then
		map.SetUserWaypoint(point.CreateFromCoordinates(place.mapID, place.x, place.y))
		if track and track.SetSuperTrackedUserWaypoint then
			track.SetSuperTrackedUserWaypoint(true)
		end
		active = { questID = quest.id, pin = true }
		return "pin"
	end
	if track and track.SetSuperTrackedQuestID then
		track.SetSuperTrackedQuestID(quest.id)
		active = { questID = quest.id, arrow = true }
		return "arrow"
	end
	return nil
end

-- The click on a pin: on, or off for the quest being guided to
function Route.Toggle(quest)
	if Route.IsActive(quest.id) then
		Route.Clear()
		return "cleared"
	end
	return Route.Go(quest)
end

-- The pins ---------------------------------------------------------------------------

local pins = {} -- every pin made, [pin] = true
local gamePlaces = {} -- the game's places, read once per redraw

-- Read again before drawing the cards (UI/Cards.lua)
function Route.BeginDraw(quests)
	local wanted = {}
	for _, quest in ipairs(quests) do
		wanted[quest.id] = true
	end
	gamePlaces = Route.GamePlaces(wanted)
end

-- Whether a quest gets a pin: MapScout is there (its quest places, or at
-- least its search, for a dungeon's entrance), or the game has a place
function Route.Has(quest)
	local api = rawget(_G, "MapScoutAPI")
	local scout = type(api) == "table" and (type(api.QuestPlace) == "function" or type(api.Search) == "function")
	return scout or gamePlaces[quest.id] ~= nil
end

-- pin_hover with the mouse over it, as Bridge's, and while its route is on
local function paint(pin)
	local lit = (pin.questID and Route.IsActive(pin.questID)) or pin:IsMouseOver()
	local textures = ns.T().pin
	pin.fill:SetTexture(MEDIA .. (lit and textures.lit or textures.normal))
end

local function newPin(card)
	local pin = CreateFrame("Button", nil, card)
	pin:SetSize(Route.SIZE, Route.SIZE)
	pin.fill = pin:CreateTexture(nil, "ARTWORK")
	pin.fill:SetTexture(MEDIA .. "pin")
	pin.fill:SetAllPoints()
	pin:SetScript("OnClick", function(self)
		local quest = self:GetParent().quest
		if quest then
			Route.Toggle(quest)
			paint(self)
		end
	end)
	pin:SetScript("OnEnter", function(self)
		paint(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(Route.IsActive(self.questID) and L.ROUTE_CLEAR or L.ROUTE_SET)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function(self)
		paint(self)
		GameTooltip:Hide()
	end)
	pins[pin] = true
	return pin
end

-- Shows the card's pin for the quest, or hides it. Returns whether it shows.
function Route.Attach(card, quest)
	local pin = card.pin
	if not Route.Has(quest) then
		if pin then
			pin:Hide()
		end
		return false
	end
	if not pin then
		pin = newPin(card)
		card.pin = pin
	end
	pin.questID = quest.id
	paint(pin)
	pin:Show()
	return true
end

-- The pins follow the route (reached, cleared in Bridge or on the map)
ns.RegisterEvent("PLAYER_LOGIN", "Route", function()
	local ticker = CreateFrame("Frame")
	local since = 0
	ticker:SetScript("OnUpdate", function(_, elapsed)
		since = since + elapsed
		if since >= Route.CHECK then
			since = 0
			for pin in pairs(pins) do
				if pin:IsShown() then
					paint(pin)
				end
			end
		end
	end)
end)
