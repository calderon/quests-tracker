-- Quests Tracker: the themes of the world's peoples (#93–#96).
--
-- Daniel's art (made with Claude design, Media/<id>/) with the same pieces
-- as the Quests Tracker theme, and its colors (his temas.lua): per
-- difficulty, the title's, the objectives', the done objectives' and the
-- speaker's; and the interface's. Each has its own ornament for elite
-- quests (the Horde's axe). No flat art: the Flat version option uses the
-- plain look.

local _, ns = ...
local L = ns.L

-- A theme from its art folder and colors:
--   levels = { [difficulty] = { title, objective, done, speaker } }
--   colors = { heading, active, text, idle, button }
--   outset, bannerOutset: how far the card's and the banner's frames stick out
local function people(folder, name, levels, colors, outset, bannerOutset)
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
	local relief = {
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
		},
		eye = { textures = { normal = art("button_round"), on = art("button_round_active") } },
		item = { frame = art("item_frame") },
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
				frame = { file = art("banner_frame"), corner = { 32, 128 }, size = 20, outset = bannerOutset },
			},
			action = {
				box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } },
				text = colors.button,
			},
		},
	}
	return { name = name, relief = relief }
end

-- The Horde (#94): red and iron, the axe
ns.Themes.Register("horde", people("horde", L.THEME_HORDE, {
	trivial = { title = { 0.910, 0.886, 0.867 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.855, 0.804, 0.729 }, speaker = { 0.929, 0.875, 0.792 } },
	standard = { title = { 0.796, 0.933, 0.612 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.855, 0.804, 0.729 }, speaker = { 0.929, 0.875, 0.792 } },
	difficult = { title = { 0.149, 0.043, 0.027 }, objective = { 0.149, 0.043, 0.027 }, done = { 0.275, 0.141, 0.055 }, speaker = { 0.149, 0.043, 0.027 } },
	verydifficult = { title = { 1.000, 0.824, 0.651 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.925, 0.827, 0.722 }, speaker = { 0.929, 0.875, 0.792 } },
	impossible = { title = { 1.000, 0.737, 0.690 }, objective = { 0.973, 0.925, 0.867 }, done = { 0.855, 0.804, 0.729 }, speaker = { 0.929, 0.875, 0.792 } },
	ready = { title = { 0.055, 0.145, 0.188 }, objective = { 0.055, 0.145, 0.188 }, done = { 0.110, 0.235, 0.290 }, speaker = { 0.055, 0.145, 0.188 } },
}, {
	heading = { 1.000, 0.635, 0.478 }, active = { 1.000, 0.635, 0.478 }, text = { 0.973, 0.925, 0.867 },
	idle = { 0.737, 0.678, 0.627 }, button = { 1.000, 0.925, 0.812 },
}, 5, 8))
