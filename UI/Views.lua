-- Quests Tracker: the views of the quests.
--
-- Three views, chosen with the tabs under the header (saved per character):
--
-- The Log view: the tracked quests first, without a heading, then "In your
-- zone" (the quests of the zone the player is in, or that the game puts on
-- the map) and "Rest of the world", each with its collapse button. A section
-- with no quest isn't shown. Within each, quests go by level (highest first)
-- and then by title. Collapsed sections are saved per character.
-- The By level view: the tracked quests first, then all the rest by level
-- (highest first) and title, with no sections.
-- The By zone view: the classic quest log, each quest under its zone (see
-- Views.ZoneRows).
-- In every view, the quests ready to turn in leave their sections and go
-- first, in a block of their own, folded by default (#58: see Views.WithReady).
-- The view is drawn again when the quests change and when the player changes
-- zone.

local _, ns = ...
local L = ns.L

local Views = {}
ns.Views = Views

ns.CHAR_DEFAULTS.sections = {} -- [section key] = true while collapsed
ns.CHAR_DEFAULTS.view = "log" -- the chosen tab: "log", "level" or "zone"

-- Quests by level, highest first, then by title A to Z (ignoring case and,
-- with the game's comparison, accents)
local function before(a, b)
	if a.level ~= b.level then
		return a.level > b.level
	end
	local compare = rawget(_G, "strcmputf8i")
	if compare then
		return compare(a.title, b.title) < 0
	end
	return a.title:lower() < b.title:lower()
end

function Views.Sort(quests)
	table.sort(quests, before)
	return quests
end

-- The same, with the tracked quests first
function Views.SortTrackedFirst(quests)
	table.sort(quests, function(a, b)
		if (a.tracked == true) ~= (b.tracked == true) then
			return a.tracked == true
		end
		return before(a, b)
	end)
	return quests
end

-- The rows of the Log view (pure: tested). Each group (tracked, your zone,
-- rest of the world) goes by level and then by title. zone: the zone's name as the quest
-- log's headers write it; collapsed: [section key] = true.
function Views.LogRows(quests, zone, collapsed)
	local tracked, rest = {}, {}
	for _, quest in ipairs(quests) do
		if quest.tracked then
			tracked[#tracked + 1] = quest
		else
			rest[#rest + 1] = quest
		end
	end
	local here, elsewhere = ns.Quests.SplitByZone(rest, zone)
	Views.Sort(tracked)
	Views.Sort(here)
	Views.Sort(elsewhere)
	local rows = {}
	for _, quest in ipairs(tracked) do
		rows[#rows + 1] = { quest = quest }
	end
	for _, section in ipairs({
		{ key = "here", title = L.SECTION_HERE, quests = here },
		{ key = "rest", title = L.SECTION_REST, quests = elsewhere },
	}) do
		if #section.quests > 0 then
			local isCollapsed = collapsed[section.key] == true
			rows[#rows + 1] = { section = section.key, title = section.title, collapsed = isCollapsed }
			if not isCollapsed then
				for _, quest in ipairs(section.quests) do
					rows[#rows + 1] = { quest = quest }
				end
			end
		end
	end
	return rows
end

-- The rows of the By level view (pure: tested): the tracked quests first,
-- then the rest, each by level (highest first) and then by title; no sections
function Views.LevelRows(quests)
	local tracked, rest = {}, {}
	for _, quest in ipairs(quests) do
		if quest.tracked then
			tracked[#tracked + 1] = quest
		else
			rest[#rest + 1] = quest
		end
	end
	local rows = {}
	for _, group in ipairs({ Views.Sort(tracked), Views.Sort(rest) }) do
		for _, quest in ipairs(group) do
			rows[#rows + 1] = { quest = quest }
		end
	end
	return rows
end

-- The rows of the By zone view (pure: tested): like the classic quest log,
-- each quest under its zone's heading (the quest log's zone or dungeon name),
-- tracked ones too. First the player's zone ("In your zone (Wetlands)": its
-- quests and those the game puts on this map), then every other zone, A to Z.
-- Within each zone, the tracked quests first, then by level and title. A
-- zone's collapsed state is
-- saved under "zone:<name>".
local function titleBefore(a, b)
	local compare = rawget(_G, "strcmputf8i")
	if compare then
		return compare(a, b) < 0
	end
	return a:lower() < b:lower()
end

function Views.ZoneRows(quests, zone, collapsed)
	local here, rest = ns.Quests.SplitByZone(quests, zone)
	local byZone, names = {}, {}
	for _, quest in ipairs(rest) do
		local name = quest.zone or L.ZONE_OTHER
		if not byZone[name] then
			byZone[name] = {}
			names[#names + 1] = name
		end
		table.insert(byZone[name], quest)
	end
	table.sort(names, titleBefore)
	local groups = {}
	if #here > 0 then
		groups[1] = {
			key = "zone:" .. (zone or ""),
			title = zone and L.SECTION_HERE_NAMED:format(zone) or L.SECTION_HERE,
			quests = here,
		}
	end
	for _, name in ipairs(names) do
		groups[#groups + 1] = { key = "zone:" .. name, title = name, quests = byZone[name] }
	end
	local rows = {}
	for _, group in ipairs(groups) do
		local isCollapsed = collapsed[group.key] == true
		rows[#rows + 1] = { section = group.key, title = group.title, collapsed = isCollapsed }
		if not isCollapsed then
			for _, quest in ipairs(Views.SortTrackedFirst(group.quests)) do
				rows[#rows + 1] = { quest = quest }
			end
		end
	end
	return rows
end

-- The quests ready to turn in (complete, not failed) and the rest (pure: tested)
function Views.SplitReady(quests)
	local ready, rest = {}, {}
	for _, quest in ipairs(quests) do
		if quest.complete and not quest.failed then
			ready[#ready + 1] = quest
		else
			rest[#rest + 1] = quest
		end
	end
	return ready, rest
end

-- The block of the quests ready to turn in, then the view's own rows for the
-- rest (pure: tested). The block is folded unless the player unfolded it:
-- sections.ready = true while it is open (the other way round from the other
-- sections, which are open by default).
function Views.WithReady(quests, sections, rowsOf)
	local ready, rest = Views.SplitReady(quests)
	local rows = {}
	if #ready > 0 then
		local folded = sections.ready ~= true
		local title = #ready == 1 and L.READY_ONE or L.READY_MANY:format(#ready)
		rows[1] = { section = "ready", title = title, collapsed = folded, ready = true }
		if not folded then
			for _, quest in ipairs(Views.Sort(ready)) do
				rows[#rows + 1] = { quest = quest, ready = true }
			end
		end
	end
	for _, row in ipairs(rowsOf(rest)) do
		rows[#rows + 1] = row
	end
	return rows
end

-- The views, in the tabs' order
Views.LIST = {
	{ key = "log", title = function() return L.VIEW_LOG end, rows = function(quests, zone, collapsed)
		return Views.LogRows(quests, zone, collapsed)
	end },
	{ key = "level", title = function() return L.VIEW_LEVEL end, rows = function(quests)
		return Views.LevelRows(quests)
	end },
	{ key = "zone", title = function() return L.VIEW_ZONE end, rows = function(quests, zone, collapsed)
		return Views.ZoneRows(quests, zone, collapsed)
	end },
}

local function chosen()
	for _, view in ipairs(Views.LIST) do
		if view.key == ns.charDB.view then
			return view
		end
	end
	return Views.LIST[1]
end

local function currentZone()
	return GetRealZoneText and GetRealZoneText() or nil
end

local tabs = {} -- [view key] = tab button
local bars = {} -- the "|" between them

-- The most quests the game allows in the log, or nil when it doesn't say
function Views.MaxQuests()
	local log = rawget(_G, "C_QuestLog")
	local max = log and log.GetMaxNumQuestsCanAccept and log.GetMaxNumQuestsCanAccept()
	if type(max) ~= "number" then
		max = rawget(_G, "MAX_QUESTS")
	end
	return type(max) == "number" and max > 0 and max or nil
end

-- The Log tab's text (#73): "Log 12/25", the count in red with the log full
-- (pure: tested)
function Views.LogTitle(count, max)
	if not max then
		return L.VIEW_LOG
	end
	local text = ("%d/%d"):format(count, max)
	if count >= max then
		text = "|cffff5040" .. text .. "|r"
	end
	return L.VIEW_LOG .. " " .. text
end

-- Each tab in a box, the chosen one in its own (#135: the high contrast
-- theme's tabs.idleBox), with no bars between them; else only the chosen
-- one on its box, the bars between them
Views.TAB_PAD, Views.BOX_PAD = 20, 28
Views.MAP_TIGHTER = 10 -- in the map's quest log, tabs this much narrower (#140)

local function paintTabs()
	local colors = ns.T().tabs
	local boxed = colors.idleBox ~= nil
	for key, tab in pairs(tabs) do
		local selected = key == chosen().key
		tab.back:SetShown(selected or boxed)
		tab.label:SetTextColor(unpack(selected and colors.selected or colors.normal))
		ns.Themes.Dress(tab.back, selected and colors.box or colors.idleBox or colors.box, { tooltip = 10, inset = 2 })
	end
	for _, bar in ipairs(bars) do
		bar:SetTextColor(unpack(colors.bar))
		bar:SetShown(not boxed) -- with boxes, only the gap where it stood between them
	end
	local log = tabs.log
	if log then
		log.label:SetText(Views.LogTitle(#ns.Quests.All(), Views.MaxQuests()))
	end
	local map = ns.Tracker and ns.Tracker.mapHost ~= nil -- in the map's quest log, closer (#140)
	for _, tab in pairs(tabs) do
		tab:SetWidth(tab.label:GetStringWidth() + (boxed and Views.BOX_PAD or Views.TAB_PAD) - (map and Views.MAP_TIGHTER or 0))
	end
end

-- Draws the chosen view again with the current quests and zone
function Views.Refresh()
	if ns.Cards and ns.charDB then
		local zone, sections, quests = currentZone(), ns.charDB.sections, ns.Quests.All()
		local rows = ns.Banner and ns.Banner.Rows(quests) or {} -- the New quest banner first (#69)
		-- inside a dungeon, only its quests (#61); else the chosen view
		local inside = ns.Dungeon and ns.Dungeon.ViewRows(quests)
		if ns.Tracker.SetTabsHidden then
			ns.Tracker.SetTabsHidden(inside ~= nil) -- inside a dungeon, only its view (#62)
		end
		for _, row in ipairs(inside or Views.WithReady(quests, sections, function(rest)
			return chosen().rows(rest, zone, sections)
		end)) do
			rows[#rows + 1] = row
		end
		ns.Cards.ShowRows(rows)
		paintTabs()
	end
end

function Views.Choose(key)
	ns.charDB.view = key
	Views.Refresh()
end

-- The tabs under the header: "Log | By level"; the chosen one on a dark
-- rounded background, in green
local function buildTabs(parent)
	local previous
	for _, view in ipairs(Views.LIST) do
		if previous then
			local bar = parent:CreateFontString(nil, "ARTWORK")
			ns.Themes.SetFont(bar, 13)
			bar:SetText("|")
			bars[#bars + 1] = bar
			bar:SetPoint("LEFT", previous, "RIGHT", 4, 0)
			previous = bar
		end
		local tab = CreateFrame("Button", nil, parent)
		tab:SetHeight(24)
		tab.label = tab:CreateFontString(nil, "ARTWORK")
		ns.Themes.SetFont(tab.label, 13)
		tab.label:SetText(view.title())
		tab.label:SetPoint("CENTER")
		tab:SetWidth(tab.label:GetStringWidth() + 20)
		tab.back = CreateFrame("Frame", nil, tab, "BackdropTemplate")
		tab.back:SetAllPoints()
		tab.back:SetFrameLevel(tab:GetFrameLevel())
		local glow = tab:CreateTexture(nil, "HIGHLIGHT")
		glow:SetColorTexture(1, 1, 1, 0.08)
		glow:SetAllPoints()
		if previous then
			tab:SetPoint("LEFT", previous, "RIGHT", 4, 0)
		else
			tab:SetPoint("LEFT", 2, 0)
		end
		tab:SetScript("OnClick", function()
			Views.Choose(view.key)
		end)
		tabs[view.key] = tab
		previous = tab
	end
	paintTabs()
end

ns.RegisterEvent("PLAYER_LOGIN", "Views", function()
	if ns.Tracker.tabs then
		buildTabs(ns.Tracker.tabs)
	end
end)

function Views.ToggleSection(key)
	local sections = ns.charDB.sections
	sections[key] = not sections[key] or nil
	Views.Refresh()
end

ns.Quests.OnChange("Views", Views.Refresh)

for _, event in ipairs({ "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }) do
	ns.RegisterEvent(event, "Views", function()
		Views.Refresh()
	end)
end

ns.Themes.OnChange("Views", paintTabs) -- the cards are drawn again by UI/Cards.lua
