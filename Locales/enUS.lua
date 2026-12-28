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
	HELP_QUESTS = "list the quests as the tracker reads them (to check it)",
	VERSION = "version %s",
	-- The tracker
	TRACKER_SETTINGS = "Settings",
	TRACKER_RESIZE = "Drag to make the list taller or shorter",

	-- Quest cards
	CARD_READY = "Ready to turn in",
	CARD_FAILED = "Failed",
	CARD_TRACK = "Track",
	CARD_UNTRACK = "Stop tracking",
	CARD_ABANDON = "Abandon",
	CARD_ABANDON_CONFIRM = "Abandon \"%s\"?",
	CANCEL = "Cancel",

	UNKNOWN_COMMAND = "unknown command \"%s\". Type /qt help for the list.",
}

ns.L = setmetatable({}, {
	__index = function(_, key)
		return EN[key] or key
	end,
})
