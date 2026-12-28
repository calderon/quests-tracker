-- Core/Init.lua: event dispatcher, saved settings and slash commands.

local function loadInit()
	return LoadAddonFile("Core/Init.lua")
end

describe("event dispatcher", function()
	before_each(ResetWoW)

	it("calls every handler of an event with its arguments", function()
		local ns = loadInit()
		local got = {}
		ns.RegisterEvent("QUEST_ACCEPTED", "a", function(event, id)
			got[#got + 1] = "a:" .. event .. ":" .. id
		end)
		ns.RegisterEvent("QUEST_ACCEPTED", "b", function(_, id)
			got[#got + 1] = "b:" .. id
		end)
		FireEvent("QUEST_ACCEPTED", 42)
		assert.are.same({ "a:QUEST_ACCEPTED:42", "b:42" }, got)
	end)

	it("keeps one handler per owner and event", function()
		local ns = loadInit()
		local calls = 0
		ns.RegisterEvent("QUEST_REMOVED", "a", function() calls = calls + 10 end)
		ns.RegisterEvent("QUEST_REMOVED", "a", function() calls = calls + 1 end)
		FireEvent("QUEST_REMOVED")
		assert.are.equal(1, calls)
	end)

	it("stops calling a handler once unregistered", function()
		local ns = loadInit()
		local calls = 0
		ns.RegisterEvent("QUEST_REMOVED", "a", function() calls = calls + 1 end)
		ns.UnregisterEvent("QUEST_REMOVED", "a")
		FireEvent("QUEST_REMOVED")
		assert.are.equal(0, calls)
	end)

	it("reports an error and still runs the other handlers", function()
		local ns = loadInit()
		local ran = false
		ns.RegisterEvent("QUEST_REMOVED", "bad", function() error("boom") end)
		ns.RegisterEvent("QUEST_REMOVED", "good", function() ran = true end)
		FireEvent("QUEST_REMOVED")
		assert.is_true(ran)
		assert.are.equal(1, #ReportedErrors())
	end)

	it("lets a handler unregister itself while the event is dispatched", function()
		local ns = loadInit()
		local calls = 0
		ns.RegisterEvent("QUEST_REMOVED", "once", function()
			calls = calls + 1
			ns.UnregisterEvent("QUEST_REMOVED", "once")
		end)
		FireEvent("QUEST_REMOVED")
		FireEvent("QUEST_REMOVED")
		assert.are.equal(1, calls)
	end)
end)

describe("saved settings", function()
	before_each(ResetWoW)

	it("are ready after the addon's own ADDON_LOADED, not another's", function()
		local ns = loadInit()
		FireEvent("ADDON_LOADED", "Questie")
		assert.is_nil(ns.db)
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.are.equal(_G.QuestsTrackerDB, ns.db)
		assert.are.equal(_G.QuestsTrackerCharDB, ns.charDB)
	end)

	it("read their defaults without saving them, so a new default reaches everyone", function()
		local ns = loadInit()
		ns.DEFAULTS.opacity = 0.85
		ns.DEFAULTS.layouts = {}
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.are.equal(0.85, ns.db.opacity)
		assert.is_nil(rawget(_G.QuestsTrackerDB, "opacity")) -- not written to the saved file
		assert.is_table(rawget(_G.QuestsTrackerDB, "layouts")) -- tables are, to write in them
		ns.db.opacity = 0.5
		assert.are.equal(0.5, rawget(_G.QuestsTrackerDB, "opacity")) -- what the player sets is
	end)

	it("keep what was saved", function()
		StubGlobals({ QuestsTrackerDB = { kept = 1 } })
		local ns = loadInit()
		FireEvent("ADDON_LOADED", "QuestsTracker")
		assert.are.equal(1, ns.db.kept)
	end)
end)

describe("slash commands", function()
	before_each(ResetWoW)

	it("/qt alone shows the version", function()
		local ns = loadInit()
		SlashCmdList.QUESTSTRACKER("")
		assert.are.same({ "Quests Tracker: version " .. ns.VERSION }, ChatLog())
	end)

	it("/qt help lists the commands", function()
		loadInit()
		SlashCmdList.QUESTSTRACKER("help")
		assert.are.same({
			"Quests Tracker: commands (/queststracker or /qt):",
			"  /qt help - this list",
			"  /qt version - show the version",
		}, ChatLog())
	end)

	it("ignores case and spaces", function()
		local ns = loadInit()
		SlashCmdList.QUESTSTRACKER("  VERSION  ")
		assert.are.same({ "Quests Tracker: version " .. ns.VERSION }, ChatLog())
	end)

	it("says so for an unknown command", function()
		loadInit()
		SlashCmdList.QUESTSTRACKER("foo bar")
		assert.are.same({ 'Quests Tracker: unknown command "foo". Type /qt help for the list.' }, ChatLog())
	end)

	it("answers in Spanish in a Spanish client", function()
		StubGlobals({ GetLocale = function() return "esES" end })
		loadInit()
		SlashCmdList.QUESTSTRACKER("")
		assert.matches("versión", ChatLog()[1])
	end)
end)
