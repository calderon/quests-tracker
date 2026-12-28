-- Quests Tracker: the views of the quests.
--
-- The Log view: the tracked quests first, without a heading, then "In your
-- zone" (the quests of the zone the player is in, or that the game puts on
-- the map) and "Rest of the world", each with its collapse button. A section
-- with no quest isn't shown. Within each, quests go by level (highest first)
-- and then by title. Collapsed sections are saved per character.
-- The view is drawn again when the quests change and when the player changes
-- zone.

local _, ns = ...
local L = ns.L

local Views = {}
ns.Views = Views

ns.CHAR_DEFAULTS.sections = {} -- [section key] = true while collapsed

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

local function currentZone()
	return GetRealZoneText and GetRealZoneText() or nil
end

-- Draws the view again with the current quests and zone
function Views.Refresh()
	if ns.Cards and ns.charDB then
		ns.Cards.ShowRows(Views.LogRows(ns.Quests.All(), currentZone(), ns.charDB.sections))
	end
end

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
