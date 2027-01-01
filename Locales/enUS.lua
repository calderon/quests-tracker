-- Quests Tracker: texts in English (the base: every key is defined here).
-- Other locales only override what they translate; a key missing everywhere
-- shows the key itself, so a forgotten text is visible, never an error.
-- To add a language: copy Locales/esES.lua, change the GetLocale() check,
-- translate, and add the file to QuestsTracker.toc after this one.

local _, ns = ...

local EN = {
	-- Slash commands
	HELP_TITLE = "commands (/queststracker or /qt):",
	HELP_HELP = "this list",
	HELP_VERSION = "show the version",
	HELP_NEW_VERSION = "show the new version notice, as if another player had <x.y.z>",
	VERSION_NEW = "a new version is out (%s). Update it from the CurseForge app.",
	HELP_SETTINGS = "open the settings (also /qt alone)",
	HELP_QUESTS = "list the quests as the tracker reads them (to check it)",
	HELP_DUNGEON = "preview the dungeon view's cards, or stop (until MapScout knows the dungeons' quests)",
	HELP_THEME = "the theme and its options; /qt theme backgrounds, /qt theme ornaments (on or off)",
	THEME_LIST = "themes: %s (in use: %s). Backgrounds: %s. Ornaments: %s.",
	SETTINGS_THEME = "Theme",
	THEME_HORDE = "Horde",
	DUNGEON_MISSING = "Not in your log: ask the group",
	DUNGEON_DONE = "Done",
	DUNGEON_HOW_TURN_IN = "Turn in «%s» to get it",
	DUNGEON_HOW_FIRST = "Do «%s» first",
	DUNGEON_HOW_ITEM_FROM = "From %s, dropped by %s",
	DUNGEON_HOW_ITEM = "From %s",
	DUNGEON_ASK = "Ask for",
	DUNGEON_SHARE = "Share",
	DUNGEON_ASK_TEXT = "Can someone share:",
	DUNGEON_JOURNAL = "Open the dungeon's journal",
	DUNGEON_NONE = "No quest of this dungeon left for you.",
	THEME_ALLIANCE = "Alliance",
	THEME_DWARVES = "Dwarves",
	THEME_UNDEAD = "Undead",
	THEME_COLOURBLIND = "Colour-blind",
	THEME_HIGH_CONTRAST = "High contrast",
	SETTINGS_NO_BACKGROUNDS = "No backgrounds",
	SETTINGS_NO_ORNAMENTS = "No ornaments",
	ON = "on",
	OFF = "off",
	THEME_UNKNOWN = "there is no theme \"%s\". Type /qt theme for the list.",
	VERSION = "version %s",
	-- The tracker
	TRACKER_SETTINGS = "Settings",
	EDIT_WIDTH = "Width",
	EDIT_LIST_HEIGHT = "List height",
	EDIT_GRIP_WIDTH = "Drag to make it wider or narrower",
	EDIT_GRIP_HEIGHT = "Drag to make the list taller or shorter",
	EDIT_GRIP_SIZE = "Drag to change its width and height",

	-- Views
	VIEW_LOG = "Log",
	VIEW_LEVEL = "By level",
	VIEW_ZONE = "By zone",
	SECTION_HERE_NAMED = "In your zone (%s)",
	ZONE_OTHER = "Other",
	SECTION_HERE = "In your zone",
	SECTION_REST = "Rest of the world",

	-- Quest cards
	CARD_READY = "Ready to turn in",
	DETAILS_HIDE = "Hide the quests' details",
	DETAILS_SHOW = "Show the quests' details",
	ROUTE_SET = "Show the way",
	ROUTE_CLEAR = "Stop showing the way",
	ROUTE_NO_PLACE = "no place known yet for «%s».",
	BANNER_TITLE = "New quest!",
	BANNER_TRACK = "Track",
	BANNER_UNTRACK = "Stop tracking",
	BANNER_MORE = "More information",
	BANNER_LESS = "Less information",
	BANNER_NEEDS = "You need",
	BANNER_ZONE = "Zone",
	BANNER_NOTHING = "Nothing more known yet.",
	READY_ONE = "1 quest ready to turn in",
	READY_MANY = "%d quests ready to turn in",
	CARD_FAILED = "Failed",
	CARD_TIME_LEFT = "Time left: %s",
	TIMER_WARNING = "«%s»: %s left",
	TIMER_MOCK = "«%s» now has %s to be done (a stand-in, to see the countdown).",
	TIMER_NO_QUEST = "No quest to time: accept one first.",
	HELP_TIMER = "give a quest a time limit of <seconds>, to see the countdown (again to stop)",
	CARD_TRACK = "Track",
	CARD_UNTRACK = "Stop tracking",
	CARD_EYE_TRACKING = "Tracking", -- the eye as a button with text (#134)
	CARD_EYE_TRACK = "Track",
	DETAILS_IN_COMBAT = "the quest's details can't be opened in combat: try again when it ends.",
	DETAILS_GAMEPAD = "with the controller interface, open the quest log with your controller.",
	CLOSE = "Close",

	-- Settings
	SETTINGS_ABOUT = "Move and resize the tracker in the game's Edit Mode.",
	SETTINGS_HIDE_GAME_TRACKER = "Hide the game's quest tracker",
	SETTINGS_REPLACE_MAP_LOG = "Replace the map's quest log",
	SETTINGS_NEW_VERSION = "Tell me when another player has a newer version",
	SETTINGS_FADE = "Fade when the mouse isn't over it",
	SETTINGS_FADE_TRACKED = "Fade the quests you track too",
	SETTINGS_FADE_ALPHA = "Opacity when faded",
	SETTINGS_SCALE = "Scale",
	SETTINGS_AFTER_COMBAT = "the settings will open when combat ends.",

	-- The other trackers
	QUESTIE_NOTICE = "Questie's quest tracker is on too, so you see two trackers. To keep only this one, untick \"Enable Tracker\" in Questie's options (Questie reloads the interface).",
	QUESTIE_NOTICE_OPEN = "Open Questie's options",
	QUESTIE_NOTICE_OFF = "Don't remind me",
	QUESTIE_NOTICE_BY_HAND = "Questie's options couldn't be opened from here: type /questie and untick \"Enable Tracker\" in its Tracker tab.",

	UNKNOWN_COMMAND = "unknown command \"%s\". Type /qt help for the list.",
}

ns.L = setmetatable({}, {
	__index = function(_, key)
		return EN[key] or key
	end,
})
