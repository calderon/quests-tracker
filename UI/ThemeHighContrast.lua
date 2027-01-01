-- Quests Tracker: the high contrast theme, "Alto contraste" (#101).
--
-- Daniel's art (Media/highcontrast/) and colours (his temas.lua, 2026-12-30,
-- and his "Registro" and "Estados de alto contraste" sheets): black cards
-- with white text, a band on the left in the difficulty's colour with the
-- level in black ("30", "26+", "28M", "30M+"), the bars, the route pin and the items
-- (Cards: card.band); the bold font (#130); no ornaments: elite quests get
-- "+" after their level and a thick red frame. Its buttons on the card
-- (#134) and its header, tabs and banner (#135) come after.

local _, ns = ...
local L = ns.L

local FOLDER = "highcontrast"

local function art(file)
	return FOLDER .. "/" .. file
end

local BLACK = { 0, 0, 0 }
local WHITE = { 1, 1, 1 }
local YELLOW = { 1.000, 0.882, 0.290 }

-- Every card: the black body, white texts (the band says the difficulty)
local styles = {}
for _, difficulty in ipairs({ "impossible", "verydifficult", "difficult", "standard", "trivial", "ready" }) do
	styles[difficulty] = {
		slice = { file = art("card_body"), corner = { 20, 64 }, size = 20 },
		bg = BLACK, light = false,
		title = WHITE, text = WHITE, done = WHITE, speaker = WHITE,
	}
end

-- a failed quest (#153): the same black body; its band white with the level
-- in black, the X where the bars go, "Failed" big; no edge nor tag
styles.failed = styles.standard

local dungeon = ns.Themes.DungeonLook(FOLDER, {
	title = WHITE, note = WHITE, mark = WHITE, check = WHITE,
	buttonText = BLACK, buttonOffText = { 0.765, 0.784, 0.808 },
	tag = { rojo = { 1.000, 0.459, 0.514 }, naranja = { 1.000, 0.616, 0.169 }, amarillo = YELLOW,
		verde = { 0.435, 0.890, 0.416 }, gris = { 0.765, 0.784, 0.808 } },
})
dungeon.corner = { 16, 128 }
dungeon.button = art("button_yellow")
dungeon.mark.icon = nil -- no image for it: the "!"
dungeon.check.icon = art("meter_ready")

ns.Themes.Register("highcontrast", {
	name = L.THEME_HIGH_CONTRAST,
	art = {
		font = "fonts\\AtkinsonHyperlegible-Bold.ttf", -- bold and easy to read (#130)
		meter = art("meter_"), -- the difficulty's bars (#97), in the band
		check = art("meter_ready"), -- before the objectives done (#98)
		failed = { icon = art("icon_failed"), text = WHITE, big = 23 },
		card = {
			styles = styles,
			band = { file = art("card_"), corner = { 20, 64 }, size = 12, width = 64, text = BLACK, meter = 22 },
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
			frameCorner = { 46, 128 },
			frameSize = 46,
			frameOutset = 30,
			-- what shows of each frame outside the card (its image's empty margin left out)
			frameRoom = 3,
			frameRooms = { normal = 3, tracked = 12, dungeon = 15, trackedDungeon = 24, elite = 8, eliteTracked = 17,
				eliteDungeon = 20, eliteTrackedDungeon = 29 },
		},
		-- the eye on a square button, white while tracked; on the card, a button with text (#134)
		eye = {
			textures = { normal = art("button_square_red"), on = art("button_square_active") }, on = BLACK, glyph = WHITE,
			glyphs = { on = art("icon_eye"), off = art("icon_eye_off") },
			label = { on = art("button_square_active"), off = art("button_square_red"), textOn = BLACK, text = WHITE },
		},
		-- the speaker in a square, white while speaking (#134)
		speaker = { box = { normal = art("button_square_red"), on = art("button_square_active"), glyph = WHITE,
			glyphOn = BLACK } },
		item = { frame = art("item_frame"), frameOff = art("item_frame_off"), slash = art("item_slash") },
		dungeon = dungeon,
		header = { slice = { file = art("header"), corner = { 24, 512, 64 }, size = 16 } },
		headerButtons = art("button_square_red"), -- the details and settings buttons in squares (#135)
		icon = WHITE,
		logo = { first = WHITE, second = YELLOW },
		collapse = { image = art("button_square_red"), glyph = WHITE },
		-- every tab in a box, the chosen one filled in yellow (#135)
		tabs = {
			box = { slice = { file = art("tab_selected"), corner = { 16, 128, 64 }, size = 8 } },
			idleBox = { slice = { file = art("tab"), corner = { 16, 128, 64 }, size = 8 } },
			selected = BLACK,
			normal = WHITE,
			bar = YELLOW,
		},
		section = { text = YELLOW },
		ready = { box = { slice = { file = art("ready_box"), corner = { 20, 128, 64 }, size = 10 } } },
		-- the banner yellow with black text, its button black, "More information" in a black box (#135)
		banner = {
			box = {
				slice = { file = art("parchment_cream"), corner = { 20, 64 }, size = 20 },
			},
			heading = BLACK, title = BLACK, link = BLACK,
			info = { box = { bg = BLACK, edge = BLACK }, text = WHITE, heading = "ffe14a" },
			action = {
				box = { slice = { file = art("button_red"), corner = { 16, 256, 64 }, size = 10 } },
				text = WHITE,
			},
		},
	},
})
