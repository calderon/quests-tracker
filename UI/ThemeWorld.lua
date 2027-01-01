-- Quests Tracker: the themes of the world's peoples (#93–#96): Horde, Alliance, Dwarves, Undead.
--
-- Daniel's art (made with Claude design, Media/<id>/) with the same pieces
-- as the Quests Tracker theme, and its colors (his temas.lua; new cards and
-- colors of 2026-12-30, #120): per
-- difficulty, the title's, the objectives', the done objectives' and the
-- speaker's; and the interface's. Each has its own ornament for elite
-- quests (the Horde's axe).

local _, ns = ...
local L = ns.L

-- A theme from its art folder and colors:
--   levels = { [difficulty] = { title, objective, done, speaker } }
--   colors = { heading, active, text, idle, button }
--   dungeon = the dungeon cards' colors (#61): { title, note, mark, check, tag }
--   outset, bannerOutset: how far the card's and the banner's frames stick out
local function people(folder, name, levels, colors, outset, bannerOutset, dungeon)
	local function art(file)
		return folder .. "/" .. file
	end
	local cards = {
		impossible = "red", verydifficult = "orange", difficult = "yellow",
		standard = "green", trivial = "grey", ready = "blue",
	}
	local styles = {}
	for difficulty, color in pairs(cards) do
		local level = levels[difficulty]
		styles[difficulty] = {
			texture = art("card_" .. color),
			title = level.title, text = level.objective, done = level.done, speaker = level.speaker,
		}
	end
	styles.failed = ns.Themes.FailedStyle(folder) -- (#153)
	local relief = {
		failed = ns.Themes.FailedLook(folder),
		card = {
			styles = styles,
			frameFiles = {
				normal = art("frame_normal"),
				dungeon = art("frame_dungeon"),
				tracked = art("frame_tracked"),
				trackedDungeon = art("frame_tracked_dungeon"),
				elite = art("frame_elite"),
				eliteTracked = art("frame_elite_tracked"),
				eliteDungeon = art("frame_elite_dungeon"),
				eliteTrackedDungeon = art("frame_elite_tracked_dungeon"),
			},
			frameCorner = { 16, 64 },
			frameSize = 16,
			frameOutset = outset,
			tileSize = 128, -- the backgrounds at half their size, as in the design (#108)
		},
		eye = { textures = { normal = art("button_round"), on = art("button_round_active") } },
		item = { frame = art("item_frame") },
		dungeon = dungeon and ns.Themes.DungeonLook(folder, dungeon),
		elite = { wing = art("elite_wing"), curl = art("elite_curl") },
		header = { slice = { file = art("header"), corner = { 24, 512, 64 }, size = 16 } },
		logo = { first = colors.text, second = colors.heading },
		collapse = { image = art("button_square_red"), glyph = colors.button },
		tabs = {
			box = { slice = { file = art("tab_selected"), corner = { 16, 128, 64 }, size = 8 } },
			selected = colors.active,
			normal = colors.idle,
			bar = colors.heading,
		},
		section = { text = colors.heading },
		ready = { box = { slice = { file = art("ready_box"), corner = { 16, 128, 64 }, size = 10 } } },
		banner = {
			box = {
				tile = art("parchment_cream"),
				tileSize = 128,
				frame = { file = art("banner_frame"), corner = { 32, 128 }, size = 20, outset = bannerOutset },
			},
			action = {
				box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } },
				text = colors.button,
			},
		},
	}
	return { name = name, art = relief }
end

-- The Horde (#94): red and iron, the axe
ns.Themes.Register("horde", people("horde", L.THEME_HORDE, {
	trivial = { title = { 0.839, 0.808, 0.784 }, objective = { 0.941, 0.894, 0.839 }, done = { 0.769, 0.722, 0.659 }, speaker = { 0.929, 0.875, 0.792 } },
	standard = { title = { 0.863, 0.961, 0.627 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.886, 0.863, 0.737 }, speaker = { 0.929, 0.875, 0.792 } },
	difficult = { title = { 0.149, 0.043, 0.027 }, objective = { 0.149, 0.043, 0.027 }, done = { 0.208, 0.082, 0.039 }, speaker = { 0.149, 0.043, 0.027 } },
	verydifficult = { title = { 1.000, 0.863, 0.706 }, objective = { 1.000, 0.949, 0.886 }, done = { 0.965, 0.863, 0.761 }, speaker = { 0.929, 0.875, 0.792 } },
	impossible = { title = { 1.000, 0.737, 0.690 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.902, 0.769, 0.729 }, speaker = { 0.929, 0.875, 0.792 } },
	ready = { title = { 0.173, 0.059, 0.031 }, objective = { 0.173, 0.059, 0.031 }, done = { 0.329, 0.188, 0.110 }, speaker = { 0.173, 0.059, 0.031 } },
}, {
	heading = { 1.000, 0.635, 0.478 }, active = { 1.000, 0.635, 0.478 }, text = { 0.973, 0.925, 0.867 },
	idle = { 0.737, 0.678, 0.627 }, button = { 1.000, 0.925, 0.812 },
}, 5, 8, {
	title = { 0.839, 0.800, 0.714 }, note = { 0.702, 0.663, 0.576 }, mark = { 0.541, 0.510, 0.451 }, check = { 0.706, 0.863, 0.353 },
	buttonText = { 1.000, 0.925, 0.812 }, buttonOffText = { 0.737, 0.678, 0.627 },
	tag = { gris = { 0.769, 0.722, 0.690 }, verde = { 0.706, 0.863, 0.353 }, amarillo = { 0.910, 0.714, 0.478 }, naranja = { 1.000, 0.612, 0.306 }, rojo = { 1.000, 0.478, 0.408 } },
}))

-- The Alliance (#93): blue and gold
ns.Themes.Register("alliance", people("alliance", L.THEME_ALLIANCE, {
	trivial = { title = { 0.902, 0.922, 0.949 }, objective = { 0.969, 0.976, 0.992 }, done = { 0.847, 0.875, 0.914 }, speaker = { 0.902, 0.925, 0.965 } },
	standard = { title = { 0.043, 0.129, 0.267 }, objective = { 0.043, 0.129, 0.267 }, done = { 0.086, 0.188, 0.353 }, speaker = { 0.043, 0.129, 0.267 } },
	difficult = { title = { 0.839, 0.902, 1.000 }, objective = { 0.969, 0.976, 0.992 }, done = { 0.788, 0.851, 0.957 }, speaker = { 0.902, 0.925, 0.965 } },
	verydifficult = { title = { 0.063, 0.125, 0.247 }, objective = { 0.063, 0.125, 0.247 }, done = { 0.165, 0.165, 0.188 }, speaker = { 0.063, 0.125, 0.247 } },
	impossible = { title = { 1.000, 0.737, 0.796 }, objective = { 0.969, 0.976, 0.992 }, done = { 0.902, 0.776, 0.816 }, speaker = { 0.902, 0.925, 0.965 } },
	ready = { title = { 0.051, 0.141, 0.314 }, objective = { 0.051, 0.141, 0.314 }, done = { 0.173, 0.271, 0.435 }, speaker = { 0.051, 0.141, 0.314 } },
}, {
	heading = { 1.000, 0.843, 0.369 }, active = { 1.000, 0.843, 0.369 }, text = { 0.969, 0.976, 0.992 },
	idle = { 0.663, 0.725, 0.831 }, button = { 1.000, 0.941, 0.722 },
}, 5, 8, {
	title = { 0.839, 0.800, 0.714 }, note = { 0.702, 0.663, 0.576 }, mark = { 0.541, 0.510, 0.451 }, check = { 0.561, 0.878, 0.439 },
	buttonText = { 1.000, 0.941, 0.722 }, buttonOffText = { 0.663, 0.725, 0.831 },
	tag = { gris = { 0.765, 0.800, 0.847 }, verde = { 0.561, 0.824, 0.961 }, amarillo = { 0.553, 0.706, 1.000 }, naranja = { 1.000, 0.843, 0.369 }, rojo = { 1.000, 0.561, 0.659 } },
}))

-- The Dwarves (#95): stone and bronze
ns.Themes.Register("dwarves", people("dwarves", L.THEME_DWARVES, {
	trivial = { title = { 0.812, 0.784, 0.753 }, objective = { 0.925, 0.894, 0.847 }, done = { 0.722, 0.686, 0.643 }, speaker = { 0.918, 0.878, 0.824 } },
	standard = { title = { 0.875, 0.949, 0.659 }, objective = { 0.965, 0.937, 0.894 }, done = { 0.875, 0.871, 0.761 }, speaker = { 0.918, 0.878, 0.824 } },
	difficult = { title = { 0.141, 0.082, 0.047 }, objective = { 0.141, 0.082, 0.047 }, done = { 0.227, 0.165, 0.110 }, speaker = { 0.141, 0.082, 0.047 } },
	verydifficult = { title = { 0.141, 0.063, 0.039 }, objective = { 0.141, 0.063, 0.039 }, done = { 0.196, 0.090, 0.047 }, speaker = { 0.141, 0.063, 0.039 } },
	impossible = { title = { 1.000, 0.839, 0.690 }, objective = { 1.000, 0.941, 0.878 }, done = { 0.973, 0.824, 0.729 }, speaker = { 0.918, 0.878, 0.824 } },
	ready = { title = { 0.024, 0.141, 0.184 }, objective = { 0.024, 0.141, 0.184 }, done = { 0.047, 0.204, 0.259 }, speaker = { 0.024, 0.141, 0.184 } },
}, {
	heading = { 1.000, 0.722, 0.302 }, active = { 1.000, 0.722, 0.302 }, text = { 0.965, 0.937, 0.894 },
	idle = { 0.702, 0.663, 0.616 }, button = { 1.000, 0.902, 0.722 },
}, 5, 8, {
	title = { 0.839, 0.800, 0.714 }, note = { 0.702, 0.663, 0.576 }, mark = { 0.541, 0.510, 0.451 }, check = { 0.737, 0.847, 0.416 },
	buttonText = { 1.000, 0.902, 0.722 }, buttonOffText = { 0.702, 0.663, 0.616 },
	tag = { gris = { 0.769, 0.737, 0.698 }, verde = { 0.737, 0.847, 0.416 }, amarillo = { 0.925, 0.902, 0.847 }, naranja = { 0.949, 0.659, 0.471 }, rojo = { 1.000, 0.522, 0.322 } },
}))

-- The Undead (#96): purple and bone
ns.Themes.Register("undead", people("undead", L.THEME_UNDEAD, {
	trivial = { title = { 0.788, 0.776, 0.824 }, objective = { 0.902, 0.886, 0.824 }, done = { 0.725, 0.714, 0.659 }, speaker = { 0.835, 0.816, 0.737 } },
	standard = { title = { 0.075, 0.106, 0.016 }, objective = { 0.075, 0.106, 0.016 }, done = { 0.110, 0.153, 0.024 }, speaker = { 0.075, 0.106, 0.016 } },
	difficult = { title = { 0.110, 0.078, 0.141 }, objective = { 0.110, 0.078, 0.141 }, done = { 0.220, 0.188, 0.125 }, speaker = { 0.110, 0.078, 0.141 } },
	verydifficult = { title = { 0.890, 0.769, 1.000 }, objective = { 0.941, 0.925, 0.847 }, done = { 0.827, 0.765, 0.886 }, speaker = { 0.886, 0.863, 0.761 } },
	impossible = { title = { 1.000, 0.702, 0.769 }, objective = { 0.969, 0.925, 0.863 }, done = { 0.886, 0.737, 0.753 }, speaker = { 0.886, 0.863, 0.761 } },
	ready = { title = { 0.016, 0.188, 0.165 }, objective = { 0.016, 0.188, 0.165 }, done = { 0.024, 0.227, 0.200 }, speaker = { 0.016, 0.188, 0.165 } },
}, {
	heading = { 0.706, 0.937, 0.353 }, active = { 0.706, 0.937, 0.353 }, text = { 0.941, 0.925, 0.847 },
	idle = { 0.635, 0.608, 0.690 }, button = { 0.925, 0.980, 0.769 },
}, 5, 8, {
	title = { 0.839, 0.800, 0.714 }, note = { 0.702, 0.663, 0.576 }, mark = { 0.541, 0.510, 0.451 }, check = { 0.706, 0.937, 0.353 },
	buttonText = { 0.925, 0.980, 0.769 }, buttonOffText = { 0.635, 0.608, 0.690 },
	tag = { gris = { 0.725, 0.710, 0.776 }, verde = { 0.706, 0.937, 0.353 }, amarillo = { 0.937, 0.902, 0.769 }, naranja = { 0.788, 0.612, 1.000 }, rojo = { 1.000, 0.502, 0.600 } },
}))
