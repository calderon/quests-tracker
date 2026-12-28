-- UI/Route.lua: where a quest's pin sends the player, and how.

local function load(globals)
	StubGlobals(globals or {})
	local ns = LoadAddonFile("Core/Init.lua")
	LoadAddonFile("UI/Themes.lua", ns)
	return LoadAddonFile("UI/Route.lua", ns)
end

local QUEST = { id = 1131, title = "Metaleador" }
local PLACE = { mapID = 1441, x = 0.172, y = 0.224, name = "Metaleador" }

-- The game's map: the player in 1441, inside 1414; Metaleador on 1414
local function gameMap(calls)
	return {
		C_Map = {
			GetBestMapForUnit = function() return 1441 end,
			GetMapInfo = function(id) return { parentMapID = id == 1441 and 1414 or 0 } end,
			CanSetUserWaypointOnMap = function(id) return id ~= 1441 end,
			SetUserWaypoint = function(point) table.insert(calls, { "pin", point.mapID, point.x, point.y }) end,
			HasUserWaypoint = function() return true end,
			ClearUserWaypoint = function() table.insert(calls, { "clear pin" }) end,
		},
		C_QuestLog = { GetQuestsOnMap = function(id)
			return id == 1414 and { { questID = 1131, x = 0.4, y = 0.6 } } or {}
		end },
		C_SuperTrack = {
			SetSuperTrackedUserWaypoint = function() table.insert(calls, { "follow pin" }) end,
			SetSuperTrackedQuestID = function(id) table.insert(calls, { "arrow", id }) end,
			GetSuperTrackedQuestID = function() return 1131 end,
		},
		UiMapPoint = { CreateFromCoordinates = function(mapID, x, y) return { mapID = mapID, x = x, y = y } end },
	}
end

describe("route pin", function()
	before_each(ResetWoW)

	it("asks MapScout first where to go", function()
		local R = load({ MapScoutAPI = { QuestPlace = function(_, id) return id == 1131 and PLACE or nil end } }).Route
		assert.are.equal(PLACE, R.PlaceOf(QUEST))
	end)

	it("else takes the game's place, on the player's map or one above it", function()
		local R = load(gameMap({})).Route
		assert.are.same({ mapID = 1414, x = 0.4, y = 0.6 }, R.PlaceOf(QUEST))
		assert.is_nil(R.PlaceOf({ id = 99, title = "Lejos" }))
	end)

	it("sets Bridge's route there, and clears it on a second click", function()
		local calls, stops = {}, {}
		local globals = gameMap(calls)
		globals.MapScoutAPI = { QuestPlace = function() return PLACE end }
		globals.BridgeAPI = {
			RouteTo = function(mapID, x, y, opts)
				table.insert(calls, { "route", mapID, x, y, opts.name, opts.source })
				stops[7] = { id = 7 }
				return 7
			end,
			GetStop = function(id) return stops[id] end,
			RemoveStop = function(id) stops[id] = nil; table.insert(calls, { "remove", id }) return true end,
		}
		local R = load(globals).Route
		assert.are.equal("bridge", R.Toggle(QUEST))
		assert.is_true(R.IsActive(1131))
		assert.are.equal("cleared", R.Toggle(QUEST))
		assert.is_false(R.IsActive(1131))
		assert.are.same({ { "route", 1441, 0.172, 0.224, "Metaleador", "Quests Tracker" }, { "remove", 7 } }, calls)
	end)

	it("is off once Bridge's stop is reached", function()
		local globals = gameMap({})
		local stop = { id = 7 }
		globals.BridgeAPI = { RouteTo = function() return 7 end, GetStop = function() return stop end }
		local R = load(globals).Route
		R.Go(QUEST)
		stop.reached = true
		assert.is_false(R.IsActive(1131))
	end)

	it("without Bridge, sets the game's map pin and follows it", function()
		local calls = {}
		local R = load(gameMap(calls)).Route
		assert.are.equal("pin", R.Go(QUEST))
		assert.are.same({ { "pin", 1414, 0.4, 0.6 }, { "follow pin" } }, calls)
	end)

	it("on a map with no pins, uses the game's quest arrow", function()
		local calls = {}
		local globals = gameMap(calls)
		globals.MapScoutAPI = { QuestPlace = function() return PLACE end } -- 1441 allows no pin
		local R = load(globals).Route
		assert.are.equal("arrow", R.Go(QUEST))
		assert.are.same({ { "arrow", 1131 } }, calls)
		R.Clear()
		assert.are.same({ "arrow", 0 }, calls[2])
	end)

	it("sends a dungeon quest to its dungeon's entrance, the first door with a place", function()
		local asked
		local R = load({ MapScoutAPI = {
			QuestPlace = function() return nil end,
			Search = function(_, text)
				asked = text
				return {
					{ provider = "places", name = "Horado Rajacieno", mapID = 1413, x = 0.1, y = 0.1 },
					{ provider = "dungeons", name = "Horado Rajacieno (por confirmar)" },
					{ provider = "dungeons", name = "Horado Rajacieno", mapID = 1413, x = 0.407, y = 0.945 },
				}
			end,
		} }).Route
		assert.are.same({ mapID = 1413, x = 0.407, y = 0.945, name = "Horado Rajacieno" },
			R.PlaceOf({ id = 1221, title = "Los tubérculos hojazul", zone = "Horado Rajacieno" }))
		assert.are.equal("Horado Rajacieno", asked)
		assert.is_nil(R.EntranceOf("Los Baldíos"))
	end)

	it("says so when no place is known", function()
		local R = load(gameMap({})).Route
		assert.is_nil(R.Go({ id = 99, title = "Lejos" }))
		assert.matches("Lejos", ChatLog()[1])
	end)

	it("shows with MapScout, or when the game has a place", function()
		local R = load(gameMap({})).Route
		R.BeginDraw({ QUEST, { id = 99 } })
		assert.is_true(R.Has(QUEST))
		assert.is_false(R.Has({ id = 99 }))
		StubGlobals({ MapScoutAPI = { QuestPlace = function() end } })
		assert.is_true(R.Has({ id = 99 }))
		StubGlobals({ MapScoutAPI = { Search = function() return {} end } }) -- an older MapScout
		assert.is_true(R.Has({ id = 99 }))
	end)
end)
