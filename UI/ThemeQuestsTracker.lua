-- Quests Tracker: the Quests Tracker theme (#77–#79, #83, #87), the default.
--
-- Daniel's art (made with Claude design), in relief (Media/queststracker/),
-- with its elite ornament (the dragon wing), left out with the "No
-- ornaments" option.
-- Only what changes from the plain look (UI/Themes.lua): parchment
-- backgrounds per difficulty, framed cards (elite frames for when there are
-- no ornaments), round buttons, the item frame, the header, the tabs, the
-- sections and the New quest banner.

local _, ns = ...

-- The look drawn with the art in Media/<folder>/
local function look(folder)
	local function art(file)
		return folder .. "/" .. file
	end
	local function parchment(color)
		return { texture = art("card_" .. color) }
	end
	return {
		card = {
			styles = {
				impossible = parchment("red"),
				verydifficult = parchment("orange"),
				difficult = parchment("yellow"),
				standard = parchment("green"),
				trivial = parchment("grey"),
				ready = parchment("blue"),
			},
			-- frames in nine pieces: the image's corners are 16 px of 64, drawn 12 px
			frameFiles = {
				normal = art("frame_normal"),
				dungeon = art("frame_dungeon"),
				tracked = art("frame_tracked"),
				trackedDungeon = art("frame_tracked_dungeon"),
				-- elite quests with no ornaments: a red frame, or a red line inside the others
				elite = art("frame_elite"),
				eliteTracked = art("frame_elite_tracked"),
				eliteDungeon = art("frame_elite_dungeon"),
				eliteTrackedDungeon = art("frame_elite_tracked_dungeon"),
			},
			frameCorner = { 16, 64 },
			frameSize = 12,
		},
		-- the eye on a round button, lit while tracked
		eye = { textures = { normal = art("button_round"), on = art("button_round_active") } },
		item = { frame = art("item_frame") },
		dungeon = ns.Themes.DungeonLook(folder, {
			title = { 0.839, 0.800, 0.714 }, note = { 0.702, 0.663, 0.576 },
			mark = { 0.541, 0.510, 0.451 }, check = { 0.561, 0.941, 0.416 },
			buttonText = { 1.000, 0.886, 0.478 }, buttonOffText = { 0.663, 0.612, 0.502 },
			tag = { gris = { 0.769, 0.753, 0.714 }, verde = { 0.561, 0.878, 0.439 }, amarillo = { 1.000, 0.847, 0.290 },
				naranja = { 1.000, 0.659, 0.376 }, rojo = { 1.000, 0.541, 0.439 } },
		}),
		-- the elite quests' dragon wing, its claws and the curl (#79)
		elite = { wing = art("elite_wing"), curl = art("elite_curl") },
		-- the header, the tabs, the sections and the banner (#78)
		header = { slice = { file = art("header"), corner = { 24, 512, 64 }, size = 16 } },
		collapse = { image = art("button_square_red") },
		tabs = { box = { slice = { file = art("tab_selected"), corner = { 16, 128, 64 }, size = 8 } } },
		ready = { box = { slice = { file = art("ready_box"), corner = { 16, 128, 64 }, size = 10 } } },
		banner = {
			box = {
				tile = art("parchment_cream"),
				frame = { file = art("banner_frame"), corner = { 32, 128 }, size = 20 },
			},
			action = { box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } } },
		},
	}
end

ns.Themes.Register("queststracker", {
	name = "Quests Tracker",
	art = look("queststracker"),
})
