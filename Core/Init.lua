-- Quests Tracker: namespace, event dispatcher, saved settings and slash commands.
-- First code file loaded: every other module adds itself to the shared
-- namespace ns and listens to game events through ns.RegisterEvent.

local ADDON_NAME, ns = ...
local L = ns.L

-- Kept up to date by release-please (the game doesn't re-read the .toc on /reload)
ns.VERSION = "1.6.0" -- x-release-please-version
ns.NAME = ADDON_NAME

-- Chat output -------------------------------------------------------------

function ns.Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffffd200Quests Tracker|r: " .. tostring(msg))
end

-- Event dispatcher ---------------------------------------------------------
-- ns.RegisterEvent(event, owner, fn): fn(event, ...) is called for the event.
-- One function per owner and event: registering again replaces it. Lists are
-- copied on change, so a handler may register or unregister while an event
-- is being dispatched. An error in one handler is reported and the others
-- still run.

local eventFrame = CreateFrame("Frame")
local handlers = {} -- event -> { { owner = owner, fn = fn }, ... }

local function copyWithout(list, owner)
	local copy = {}
	for _, h in ipairs(list or {}) do
		if h.owner ~= owner then
			copy[#copy + 1] = h
		end
	end
	return copy
end

function ns.RegisterEvent(event, owner, fn)
	assert(type(event) == "string", "event must be a string")
	assert(owner ~= nil, "owner is required")
	assert(type(fn) == "function", "fn must be a function")
	local list = copyWithout(handlers[event], owner)
	list[#list + 1] = { owner = owner, fn = fn }
	if not handlers[event] then
		eventFrame:RegisterEvent(event)
	end
	handlers[event] = list
end

function ns.UnregisterEvent(event, owner)
	if not handlers[event] then
		return
	end
	local list = copyWithout(handlers[event], owner)
	if #list == 0 then
		handlers[event] = nil
		eventFrame:UnregisterEvent(event)
	else
		handlers[event] = list
	end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
	local list = handlers[event]
	if not list then
		return
	end
	for i = 1, #list do
		local ok, err = pcall(list[i].fn, event, ...)
		if not ok then
			geterrorhandler()(err)
		end
	end
end)

-- Saved settings -------------------------------------------------------------
-- ns.db (account) and ns.charDB (character) are ready from ADDON_LOADED on.
-- A setting missing from them reads its default, so a new setting needs no
-- migration.
-- Each module adds its own defaults to ns.DEFAULTS / ns.CHAR_DEFAULTS when
-- it loads (before ADDON_LOADED).

ns.DEFAULTS, ns.CHAR_DEFAULTS = {}, {}
local DEFAULTS, CHAR_DEFAULTS = ns.DEFAULTS, ns.CHAR_DEFAULTS

-- Defaults are read through, never written: only what the player changes is
-- saved, so a later change of a default reaches everyone who kept it. Tables
-- (like layouts) are made in the saved settings, since modules write in them.
local function fillDefaults(saved, defaults)
	for key, value in pairs(defaults) do
		if type(value) == "table" then
			if type(saved[key]) ~= "table" then
				saved[key] = {}
			end
			fillDefaults(saved[key], value)
		end
	end
	return setmetatable(saved, { __index = defaults })
end

ns.RegisterEvent("ADDON_LOADED", "Init", function(_, name)
	if name ~= ADDON_NAME then
		return
	end
	ns.UnregisterEvent("ADDON_LOADED", "Init")
	QuestsTrackerDB = fillDefaults(QuestsTrackerDB or {}, DEFAULTS)
	QuestsTrackerCharDB = fillDefaults(QuestsTrackerCharDB or {}, CHAR_DEFAULTS)
	ns.db, ns.charDB = QuestsTrackerDB, QuestsTrackerCharDB
end)

-- Slash commands -------------------------------------------------------------
-- ns.RegisterCommand(name, fn, help): /qt <name> [rest] calls fn(rest).
-- Subcommands are in English only; help is a key of ns.L.

local commands, order = {}, {}

function ns.RegisterCommand(name, fn, help)
	if not commands[name] then
		order[#order + 1] = name
	end
	commands[name] = { fn = fn, help = help }
end

ns.RegisterCommand("help", function()
	ns.Print(L.HELP_TITLE)
	for _, name in ipairs(order) do
		DEFAULT_CHAT_FRAME:AddMessage("  /qt " .. name .. " - " .. L[commands[name].help])
	end
end, "HELP_HELP")

ns.RegisterCommand("version", function()
	ns.Print(L.VERSION:format(ns.VERSION))
end, "HELP_VERSION")

SLASH_QUESTSTRACKER1 = "/queststracker"
SLASH_QUESTSTRACKER2 = "/qt"
SlashCmdList.QUESTSTRACKER = function(text)
	local name, rest = strtrim(text or ""):match("^(%S*)%s*(.-)$")
	name = (name or ""):lower()
	if name == "" then
		name = ns.OpenSettings and "settings" or "version" -- /qt alone: the settings page
	end
	local command = commands[name]
	if command then
		command.fn(rest)
	else
		ns.Print(L.UNKNOWN_COMMAND:format(name))
	end
end
