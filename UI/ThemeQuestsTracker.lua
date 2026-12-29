-- Quests Tracker: the Quests Tracker themes (#77, #78, #83).
--
-- Two themes drawn from Daniel's art (made with Claude design), the same
-- pieces in two looks:
-- * Quests Tracker (queststracker): in relief, Media/queststracker/; the
--   default one once the options have themes (#23);
-- * Quests Tracker flat (queststracker-flat): flat, with flat ornaments,
--   Media/queststracker-flat/.
-- (The third theme, Flat, has no art at all: UI/Themes.lua.)
-- Only what changes from Flat: parchment backgrounds per difficulty, framed
-- cards, round buttons, the item frame, the header, the tabs, the sections
-- and the New quest banner. Until the options have themes (#23):
-- /qt theme queststracker, /qt theme queststracker-flat.

local _, ns = ...

-- The theme drawn with the art in Media/<folder>/
local function theme(folder, name)
	local function art(file)
		return folder .. "/" .. file
	end
	local function parchment(color)
		return { texture = art("card_" .. color) }
	end
	return {
		name = name,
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
			},
			frameCorner = { 16, 64 },
			frameSize = 12,
		},
		-- the eye on a round button, lit while tracked
		eye = { textures = { normal = art("button_round"), on = art("button_round_active") } },
		item = { frame = art("item_frame") },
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

ns.Themes.Register("queststracker", theme("queststracker", "Quests Tracker"))
ns.Themes.Register("queststracker-flat", theme("queststracker-flat", "Quests Tracker flat"))
