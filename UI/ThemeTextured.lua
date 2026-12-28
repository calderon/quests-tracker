-- Quests Tracker: the Textured theme (#77–#79), in relief.
--
-- Only what changes from Flat (UI/Themes.lua): parchment backgrounds per
-- difficulty, frames in relief, round buttons in relief, the item frame.
-- Its art is Daniel's (docs/design/*-textured.png), in Media/textured/.
-- Until the options have themes (#23): /qt theme textured.

local _, ns = ...

local function parchment(color)
	return { texture = "textured/card_" .. color }
end

ns.Themes.Register("textured", {
	name = "Textured",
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
			normal = "textured/frame_normal",
			dungeon = "textured/frame_dungeon",
			tracked = "textured/frame_tracked",
			trackedDungeon = "textured/frame_tracked_dungeon",
		},
		frameCorner = { 16, 64 },
		frameSize = 12,
	},
	-- the eye on a round button in relief, lit while tracked
	eye = { textures = { normal = "textured/button_round", on = "textured/button_round_active" } },
	item = { frame = "textured/item_frame" },
})
