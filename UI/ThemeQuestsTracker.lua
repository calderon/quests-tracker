-- Quests Tracker: the Quests Tracker theme (#77–#79, #83, #87), the default.
--
-- Daniel's art (made with Claude design), in relief (Media/queststracker/),
-- with its elite ornament (the dragon wing), left out with the "No
-- ornaments" option.
-- Only what changes from the plain look (UI/Themes.lua): parchment
-- backgrounds per difficulty with their colours (#119), framed cards (elite frames for when there are
-- no ornaments), round buttons, the item frame, the header, the tabs, the
-- sections and the New quest banner.

local _, ns = ...

-- Its colours (Daniel's temas.lua, 2026-12-30, #119): per difficulty, the
-- title's, the objectives', the done objectives' and the speaker's; and the
-- interface's
local LEVELS = {
	trivial = { title = { 0.886, 0.871, 0.831 }, text = { 1.000, 0.953, 0.839 }, done = { 0.863, 0.839, 0.741 },
		speaker = { 0.941, 0.875, 0.722 } },
	standard = { title = { 0.706, 0.961, 0.604 }, text = { 1.000, 0.953, 0.839 }, done = { 0.863, 0.839, 0.741 },
		speaker = { 0.941, 0.875, 0.722 } },
	difficult = { title = { 0.165, 0.094, 0.020 }, text = { 0.165, 0.094, 0.020 }, done = { 0.353, 0.243, 0.063 },
		speaker = { 0.165, 0.094, 0.020 } },
	verydifficult = { title = { 1.000, 0.816, 0.627 }, text = { 1.000, 0.953, 0.839 }, done = { 0.925, 0.827, 0.722 },
		speaker = { 0.941, 0.875, 0.722 } },
	impossible = { title = { 1.000, 0.722, 0.639 }, text = { 1.000, 0.953, 0.839 }, done = { 0.863, 0.839, 0.741 },
		speaker = { 0.941, 0.875, 0.722 } },
	ready = { title = { 0.047, 0.165, 0.251 }, text = { 0.047, 0.165, 0.251 }, done = { 0.122, 0.271, 0.376 },
		speaker = { 0.047, 0.165, 0.251 } },
}
local COLORS = {
	heading = { 1.000, 0.847, 0.290 }, active = { 1.000, 0.847, 0.290 }, text = { 1.000, 0.953, 0.839 },
	idle = { 0.663, 0.612, 0.502 }, button = { 1.000, 0.886, 0.478 },
}

-- The look drawn with the art in Media/<folder>/
local function look(folder)
	local function art(file)
		return folder .. "/" .. file
	end
	local function parchment(color, difficulty)
		local level = LEVELS[difficulty]
		return { texture = art("card_" .. color), title = level.title, text = level.text, done = level.done,
			speaker = level.speaker }
	end
	return {
		card = {
			styles = {
				impossible = parchment("red", "impossible"),
				verydifficult = parchment("orange", "verydifficult"),
				difficult = parchment("yellow", "difficult"),
				standard = parchment("green", "standard"),
				trivial = parchment("grey", "trivial"),
				ready = parchment("blue", "ready"),
				failed = ns.Themes.FailedStyle(folder), -- (#153)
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
		failed = ns.Themes.FailedLook(folder),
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
		logo = { first = COLORS.text, second = COLORS.heading },
		collapse = { image = art("button_square_red"), glyph = COLORS.button },
		tabs = {
			box = { slice = { file = art("tab_selected"), corner = { 16, 128, 64 }, size = 8 } },
			selected = COLORS.active,
			normal = COLORS.idle,
			bar = COLORS.heading,
		},
		section = { text = COLORS.heading },
		ready = { box = { slice = { file = art("ready_box"), corner = { 16, 128, 64 }, size = 10 } } },
		banner = {
			box = {
				tile = art("parchment_cream"),
				frame = { file = art("banner_frame"), corner = { 32, 128 }, size = 20 },
			},
			action = {
				box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } },
				text = COLORS.button,
			},
		},
	}
end

ns.Themes.Register("queststracker", {
	name = "Quests Tracker",
	art = look("queststracker"),
})
