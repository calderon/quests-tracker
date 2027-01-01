-- Quests Tracker: the colour-blind theme, "Daltónicos" (#100).
--
-- Daniel's art (Media/colourblind/) and colours (his temas.lua, 2026-12-30):
-- colours told apart without red and green, normal quests blue instead of
-- green, dungeon quests with a blue double frame, the ready ones white. Its
-- cards are flat colours in nine pieces (fillMode "slice") inside a frame of
-- 128 px images, drawn at their size, that sticks out 16 px; the dragon
-- wing as ornament. The difficulty bars, the checks and the clearer eye and
-- item states come with #97–#99.

local _, ns = ...
local L = ns.L

local FOLDER = "colourblind"

local function art(file)
	return FOLDER .. "/" .. file
end

local DARK = { 0.043, 0.059, 0.078 }
local WHITE = { 1.000, 1.000, 1.000 }

-- Per difficulty: its card, its flat colour (the card's, for "No backgrounds"),
-- whether it is light, and its texts
local LEVELS = {
	impossible = { card = "red", bg = { 0.263, 0.039, 0.165 }, ink = WHITE },
	verydifficult = { card = "orange", bg = { 0.867, 0.427, 0.071 }, ink = DARK, light = true },
	difficult = { card = "yellow", bg = { 1.000, 0.875, 0.369 }, ink = DARK, light = true },
	standard = { card = "green", bg = { 0.086, 0.310, 0.592 }, ink = WHITE },
	trivial = { card = "grey", bg = { 0.663, 0.690, 0.722 }, ink = DARK, light = true },
	ready = { card = "blue", bg = { 1.000, 1.000, 1.000 }, ink = DARK, light = true },
}

local COLORS = {
	heading = { 1.000, 0.875, 0.369 }, active = { 1.000, 0.875, 0.369 }, text = WHITE, idle = WHITE,
	button = DARK,
}

local styles = {}
for difficulty, level in pairs(LEVELS) do
	styles[difficulty] = {
		slice = { file = art("card_" .. level.card), corner = { 16, 64 }, size = 16 },
		bg = level.bg, light = level.light or false,
		title = level.ink, text = level.ink, done = level.ink, speaker = level.ink,
	}
end

styles.failed = ns.Themes.FailedStyle(FOLDER, true) -- (#153)

local dungeon = ns.Themes.DungeonLook(FOLDER, {
	title = WHITE, note = { 0.835, 0.863, 0.890 }, mark = { 0.788, 0.820, 0.855 }, check = WHITE,
	buttonText = DARK, buttonOffText = { 0.663, 0.690, 0.722 },
	tag = { gris = WHITE, verde = WHITE, amarillo = WHITE, naranja = WHITE, rojo = WHITE },
})
dungeon.check.icon = art("meter_ready") -- the done mark: its check, white

ns.Themes.Register("colourblind", {
	name = L.THEME_COLOURBLIND,
	art = {
		failed = ns.Themes.FailedLook(FOLDER),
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
			frameCorner = { 32, 128 },
			frameSize = 32,
			frameOutset = 16,
			frameRoom = 10, -- what shows of it: its images' outer 6 px are empty
		},
		-- the eye dark on the white button while tracked, white on the dark one
		eye = { textures = { normal = art("button_round"), on = art("button_round_active") }, on = DARK, glyph = WHITE,
			glyphs = { on = art("icon_eye"), off = art("icon_eye_off") } }, -- open while tracked, crossed out while not (#99)
		-- not usable now: the grey frame with a slash (#99)
		item = { frame = art("item_frame"), frameOff = art("item_frame_off"), slash = art("item_slash") },
		dungeon = dungeon,
		font = "fonts\\AtkinsonHyperlegible-Bold.ttf", -- bold and easy to read (#130)
		meter = art("meter_"), -- the difficulty's bars (#97)
		check = art("meter_ready"), -- before the objectives done (#98)
		elite = { wing = art("elite_wing"), curl = art("elite_curl") },
		header = { slice = { file = art("header"), corner = { 24, 512, 64 }, size = 16 } },
		logo = { first = COLORS.text, second = COLORS.heading },
		collapse = { image = art("button_square_red"), glyph = WHITE }, -- the dark square: a white sign
		tabs = {
			box = { slice = { file = art("tab_selected"), corner = { 16, 128, 64 }, size = 8 } },
			selected = DARK, -- on the yellow box of the chosen tab
			normal = COLORS.idle,
			bar = COLORS.heading,
		},
		section = { text = COLORS.heading },
		ready = { box = { slice = { file = art("ready_box"), corner = { 16, 128, 64 }, size = 10 } } },
		banner = {
			box = {
				slice = { file = art("parchment_cream"), corner = { 20, 64 }, size = 20 },
				frame = { file = art("banner_frame"), corner = { 32, 128 }, size = 20, outset = 7 },
			},
			action = {
				box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } },
				text = COLORS.button,
			},
		},
	},
})
