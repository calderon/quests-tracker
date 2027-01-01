-- Quests Tracker: the tracker in the map's quest log (#140).
--
-- While the world map shows its quest log (QuestMapFrame, the side panel),
-- the tracker itself, from its tabs down, moves into a frame of ours over it
-- (UI/Tracker.lua: Tracker.MoveTo), which hides the game's list behind it;
-- closing the log or the map puts the tracker back on screen. The game's
-- frames are only an anchor and are never written to (no taint); they are
-- watched with HookScript and, while the map is open, a light check a few
-- times a second (folding the side panel leaves QuestMapFrame shown: its
-- width says it). Shown only with the game's quest list on show: under
-- another tab of the panel (MapScout's search, which lies over the list
-- without hiding it) or a quest's details, it hides until that closes. Never in combat: the tracker's
-- item buttons can't move then, so it waits for the end of it.

local _, ns = ...

local MapLog = {}
ns.MapLog = MapLog

MapLog.CHECK = 0.25 -- seconds between checks while the map is open
MapLog.MIN_WIDTH = 100 -- narrower, the side panel is folded
MapLog.LEVEL = 8000 -- its frame's level: the game's rows go high (the most is 10000)

-- Other addons' panels that, shown, take the quest log's place (their tab is
-- the chosen one): the game's list stays shown under them
MapLog.COVERS = { "MapScoutSidePanel" }

ns.DEFAULTS.replaceMapLog = true -- off: the game's quest log, as it is (#141)

local host, ticker

-- Whether the map's quest log is there to take the tracker (pure)
function MapLog.Wanted(map, log)
	return map ~= nil and map:IsShown() == true and log ~= nil and log:IsVisible() == true
		and (log:GetWidth() or 0) > MapLog.MIN_WIDTH
end

-- The frames that change what's in the log's place tell at once when they
-- show or hide, so the switch has no moment with the game's list (the
-- regular check would come up to a quarter of a second late)
local watched = {}
local function watch(other)
	if type(other) ~= "table" or watched[other] or not other.HookScript then
		return
	end
	watched[other] = true
	other:HookScript("OnShow", function()
		MapLog.Check()
	end)
	other:HookScript("OnHide", function()
		MapLog.Check()
	end)
end

-- Is something else on show in the quest log's place?
function MapLog.Covered(log)
	local details = log and log.DetailsFrame
	watch(details)
	watch(log and log.QuestsFrame)
	if type(details) == "table" and details.IsVisible and details:IsVisible() then
		return true
	end
	for _, name in ipairs(MapLog.COVERS) do
		local other = rawget(_G, name)
		watch(other)
		if type(other) == "table" and other.IsVisible and other:IsVisible() then
			return true
		end
	end
	return false
end

local function ensureHost()
	if host then
		return host
	end
	local log = rawget(_G, "QuestMapFrame")
	-- over the list's own place (its scroll frame), not the whole panel with its borders
	local list = log.QuestsFrame or rawget(_G, "QuestScrollFrame") or log
	host = CreateFrame("Frame", "QuestsTrackerMapLog", log)
	host:SetAllPoints(list)
	host:SetFrameStrata(log:GetFrameStrata() or "HIGH")
	host:SetFrameLevel(MapLog.LEVEL) -- over every row of the game's list, whatever its level
	host:EnableMouse(true) -- the game's list behind it gets no clicks
	host:EnableMouseWheel(true)
	local back = host:CreateTexture(nil, "BACKGROUND")
	back:SetAllPoints()
	back:SetColorTexture(0.05, 0.04, 0.03, 1) -- dark and opaque: nothing of the game's list shows through
	host:Hide()
	return host
end

-- Moves the tracker in or out as the map's quest log is or isn't there.
-- While the map shows the log unfolded, the tracker stays in it, also under
-- another tab or a quest's details (then hidden, not back on screen: the
-- player is still looking at the map).
function MapLog.Check()
	local Tracker = ns.Tracker
	if not (Tracker and Tracker.MoveTo) then
		return
	end
	local log, map = rawget(_G, "QuestMapFrame"), rawget(_G, "WorldMapFrame")
	local list = log and (log.QuestsFrame or rawget(_G, "QuestScrollFrame"))
	local want = ns.db ~= nil and ns.db.replaceMapLog ~= false and MapLog.Wanted(map, list)
	local show = want and not MapLog.Covered(log)
	local moved = Tracker.mapHost ~= nil
	if want == moved and (not want or host:IsShown() == show) then
		return
	end
	if InCombatLockdown and InCombatLockdown() then
		return -- after combat (PLAYER_REGEN_ENABLED, or the next check)
	end
	if want then
		local frame = ensureHost()
		frame:SetShown(show)
		if not moved then
			Tracker.MoveTo(frame)
		end
	else
		Tracker.MoveBack()
		if host then
			host:Hide()
		end
	end
end

local function startWatching()
	if ticker then
		return
	end
	ticker = C_Timer.NewTicker(MapLog.CHECK, MapLog.Check)
	-- the first look waits two frames: other addons choose their tab as the map
	-- opens, a frame later (MapScout opens on its search), and the log shown
	-- for a moment, then taken away, would flicker
	C_Timer.After(0, function()
		C_Timer.After(0, MapLog.Check)
	end)
end

local function stopWatching()
	if ticker then
		ticker:Cancel()
		ticker = nil
	end
	MapLog.Check() -- the map closed: the tracker goes back
end

local hooked = false
local function hook()
	local map = rawget(_G, "WorldMapFrame")
	if hooked or not (map and rawget(_G, "QuestMapFrame")) then
		return
	end
	hooked = true
	map:HookScript("OnShow", startWatching)
	map:HookScript("OnHide", stopWatching)
	if map:IsShown() then
		startWatching()
	end
end

ns.RegisterEvent("PLAYER_LOGIN", "MapLog", hook)
ns.RegisterEvent("ADDON_LOADED", "MapLog", hook) -- the world map may load later
ns.RegisterEvent("PLAYER_REGEN_ENABLED", "MapLog", MapLog.Check)
