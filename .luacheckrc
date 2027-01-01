-- luacheck settings (all warnings are checked: see scripts/check-lua.sh)
-- Add here every WoW API global the addon uses. A name missing from both lists
-- makes the check fail: either it is a typo, or it has to be added here.
std = "lua51"
max_line_length = false
exclude_files = { "node_modules/", ".release/", "dev/", "Libs/" } -- Libs: embedded, unmodified

ignore = {
	"212/self",  -- unused self in methods (common in WoW frame handlers)
	"212/event", -- unused event argument of event handlers
	"211/_.*",   -- unused variables named _ or _something (on purpose)
	"212/_.*",   -- unused arguments named _ or _something (on purpose)
	"212/%.%.%.", -- unused vararg (the addon name and namespace in every file)
}

-- Unit tests (busted): its globals, and the helpers defined in spec/helpers/wow.lua
local testHelpers = { "LoadAddonFile", "NewNamespace", "ResetWoW", "StubGlobals", "FireEvent", "ChatLog", "ReportedErrors", "RunTimers", "PendingTimers", "FakeQuestLog" }
files["spec/"] = {
	std = "+busted",
	read_globals = testHelpers,
}
files["spec/helpers/"] = {
	globals = {
		"LoadAddonFile", "NewNamespace", "ResetWoW", "StubGlobals", "FireEvent", "ChatLog", "ReportedErrors", "RunTimers", "PendingTimers", "FakeQuestLog",
		-- WoW API stubs
		"GetLocale", "CreateFrame", "DEFAULT_CHAT_FRAME", "geterrorhandler", "strtrim", "C_Timer", "SlashCmdList",
		"QuestsTrackerDB", "QuestsTrackerCharDB", "LibStub", "CopyTable", "UIParent", "ObjectiveTrackerFrame", "InCombatLockdown", "Questie", "QuestieLoader", "Settings", "C_Map", "GetQuestUiMapID", "OpenWorldMap", "MapScoutAPI", "InputUtil", "C_QuestLog", "UnitLevel", "UnitQuestTrivialLevelRange",
		"Enum", "C_PlayerInfo", "QuestDifficultyColors", "GetQuestDifficultyColor",
		"C_AddOns", "IsAddOnLoaded", "VoiceOver", "Spoken", "GetQuestLogSpecialItemInfo", "BridgeAPI", "C_SuperTrack", "UiMapPoint",
		"IsInInstance", "GetInstanceInfo", "UnitFactionGroup", "IsInGroup", "IsInRaid", "SendChatMessage", "LE_PARTY_CATEGORY_INSTANCE",
	},
}

-- Globals Quests Tracker defines
globals = {
	"QuestsTrackerDB",
	"QuestsTrackerFrame",
	"QuestsTrackerCharDB",
	"SLASH_QUESTSTRACKER1",
	"SLASH_QUESTSTRACKER2",
	"SlashCmdList",
}

-- WoW API and Blizzard UI globals Quests Tracker reads
read_globals = {
	-- Lua extensions of the game
	"strsplit", "strjoin", "strtrim", "strlower", "strupper", "format", "tinsert", "tremove", "wipe",
	"max", "min", "floor", "ceil", "abs", "date", "time", "debugprofilestop", "GetBuildInfo",
	"geterrorhandler", "hooksecurefunc",
	-- Namespaces
	"C_AddOns", "C_Map", "C_QuestLog", "C_Timer", "Enum", "OpenWorldMap",
	-- Functions
	"CreateFrame", "GetLocale", "GetTime", "InCombatLockdown", "UnitLevel", "GetRealZoneText", "UnitQuestTrivialLevelRange",
	"IsInInstance", "GetInstanceInfo", "UnitFactionGroup", "IsInGroup", "IsInRaid", "SendChatMessage",
	"C_ChatInfo", "IsInGuild", "LE_PARTY_CATEGORY_INSTANCE",
	"GetQuestLink", "ChatEdit_InsertLink", "ChatFrame_OpenChat", "IsModifiedClick", "IsShiftKeyDown",
	-- Frames and UI
	"UIParent", "DEFAULT_CHAT_FRAME", "UIErrorsFrame", "GameTooltip", "GameFontNormal", "UISpecialFrames", "LibStub", "CopyTable", "GetCursorPosition", "GameFontNormalLarge", "Settings", "MinimalSliderWithSteppersMixin",
}
