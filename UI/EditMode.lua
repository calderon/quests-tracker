-- Quests Tracker: the tracker in the game's Edit Mode (HUD Edit Mode).
--
-- Through LibEditMode (Libs/LibEditMode, embedded unmodified as its license
-- allows): in Edit Mode the tracker is selectable like the game's frames,
-- moves with the game's snapping, grips resize it (UI/Tracker.lua) and its
-- panel has sliders for the width and the list's height. Place and size are
-- saved per Edit Mode layout in
-- ns.db.layouts[layout name]. Without the library, the tracker stays at its
-- default place with the default height.

local _, ns = ...
local L = ns.L

local lib = LibStub and LibStub("LibEditMode", true)
if not lib then
	return
end

local Tracker = ns.Tracker

local function entry(layoutName)
	return Tracker.LayoutEntry(ns.db.layouts, layoutName)
end

-- Keeps the saved layouts in step with Edit Mode's: a copied layout starts
-- like its source, a renamed one keeps its entry, a deleted one loses it
local function followLayouts()
	lib:RegisterCallback("layout", function(layoutName)
		Tracker.SetLayout(entry(layoutName))
	end)
	lib:RegisterCallback("create", function(layoutName, _, sourceName)
		local source = sourceName and ns.db.layouts[sourceName]
		if source then
			ns.db.layouts[layoutName] = CopyTable(source)
		end
	end)
	lib:RegisterCallback("rename", function(oldName, newName)
		ns.db.layouts[newName], ns.db.layouts[oldName] = ns.db.layouts[oldName], nil
	end)
	lib:RegisterCallback("delete", function(layoutName)
		ns.db.layouts[layoutName] = nil
	end)
end

ns.RegisterEvent("PLAYER_LOGIN", "EditMode", function()
	local frame = Tracker.frame
	frame.editModeName = "Quests Tracker"
	lib:AddFrame(frame, function(_, layoutName, point)
		-- Saved anchored by the top edge (Tracker.SavePlace), wherever Edit
		-- Mode anchors it, so a taller or shorter list never moves the header
		-- First where it is now (Edit Mode has just put it there), then use it:
		-- applying the entry first would put it back where it was
		local saved = entry(layoutName)
		Tracker.SavePlace(point, saved)
		Tracker.SetLayout(saved)
	end, Tracker.DEFAULT_POSITION, "Quests Tracker")
	lib:AddFrameSettings(frame, {
		{
			name = L.EDIT_WIDTH,
			kind = lib.SettingType.Slider,
			default = Tracker.DEFAULT_WIDTH,
			minValue = Tracker.MIN_WIDTH,
			maxValue = Tracker.MAX_WIDTH,
			valueStep = 10,
			get = function(layoutName)
				return entry(layoutName).width or Tracker.DEFAULT_WIDTH
			end,
			set = function(layoutName, value)
				local saved = entry(layoutName)
				saved.width = value
				Tracker.SetLayout(saved)
			end,
		},
		{
			name = L.EDIT_LIST_HEIGHT,
			kind = lib.SettingType.Slider,
			default = Tracker.DEFAULT_HEIGHT,
			minValue = Tracker.MIN_HEIGHT,
			maxValue = Tracker.MAX_HEIGHT,
			valueStep = 10,
			get = function(layoutName)
				return entry(layoutName).height or Tracker.DEFAULT_HEIGHT
			end,
			set = function(layoutName, value)
				local saved = entry(layoutName)
				saved.height = value
				Tracker.SetLayout(saved)
			end,
		},
	})
	followLayouts()
	lib:RegisterCallback("enter", function()
		Tracker.SetEditing(true)
	end)
	lib:RegisterCallback("exit", function()
		Tracker.SetEditing(false)
	end)
	Tracker.onResized = function()
		lib:RefreshFrameSettings(frame)
	end
end)
