-- Quests Tracker: the Quests Tracker theme (#77–#79), in relief: the default
-- one once the options have themes (#23).
--
-- Only what changes from Flat (UI/Themes.lua): parchment backgrounds per
-- difficulty, frames in relief, round buttons in relief, the item frame;
-- the header, the tabs, the sections and the New quest banner.
-- Its art is Daniel's (docs/design/*-textured.png), in Media/queststracker/.
-- Until the options have themes (#23): /qt theme queststracker.

local _, ns = ...

local function parchment(color)
	return { texture = "queststracker/card_" .. color }
end

ns.Themes.Register("queststracker", {
	name = "Quests Tracker",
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
			normal = "queststracker/frame_normal",
			dungeon = "queststracker/frame_dungeon",
			tracked = "queststracker/frame_tracked",
			trackedDungeon = "queststracker/frame_tracked_dungeon",
		},
		frameCorner = { 16, 64 },
		frameSize = 12,
	},
	-- the eye on a round button in relief, lit while tracked
	eye = { textures = { normal = "queststracker/button_round", on = "queststracker/button_round_active" } },
	item = { frame = "queststracker/item_frame" },
	-- the header, the tabs, the sections and the banner (#78)
	header = { slice = { file = "queststracker/header", corner = { 24, 512, 64 }, size = 16 } },
	collapse = { image = "queststracker/button_square_red" },
	tabs = { box = { slice = { file = "queststracker/tab_selected", corner = { 16, 128, 64 }, size = 8 } } },
	ready = { box = { slice = { file = "queststracker/ready_box", corner = { 16, 128, 64 }, size = 10 } } },
	banner = {
		box = {
			tile = "queststracker/parchment_cream",
			frame = { file = "queststracker/banner_frame", corner = { 32, 128 }, size = 20 },
		},
		action = { box = { slice = { file = "queststracker/button_red", corner = { 16, 256, 64 }, size = 10 } } },
	},
})
