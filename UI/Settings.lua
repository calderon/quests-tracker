-- Quests Tracker: the settings page, in the game's settings (Options >
-- AddOns > Quests Tracker). The header's gear and /qt open it.
--   * Hide the game's tracker (hideGameTracker)
--   * Fade when the mouse isn't over it (fade), the tracked quests too or not
--     (fadeTracked), and how much (fadeAlpha)
--   * Scale (scale)
-- Where it goes and its size are set in Edit Mode (UI/EditMode.lua).

local _, ns = ...
local L = ns.L

local Settings_ = {}
ns.Settings = Settings_

local frame, category, pendingOpen

local function checkbox(parent, anchor, label, get, set)
	local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	check:SetSize(26, 26)
	check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -10)
	local text = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	text:SetPoint("LEFT", check, "RIGHT", 4, 0)
	text:SetText(label)
	check:SetScript("OnShow", function(self)
		self:SetChecked(get())
	end)
	check:SetScript("OnClick", function(self)
		set(self:GetChecked() == true)
	end)
	check:SetChecked(get())
	return check
end

-- A slider of percentages, with the game's minimal slider (steppers, value)
local function slider(parent, anchor, label, minValue, maxValue, step, get, set)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(460, 32)
	row:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -12)
	local text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	text:SetPoint("LEFT", 4, 0)
	text:SetText(label)
	local bar = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
	bar:SetSize(220, 20)
	bar:SetPoint("LEFT", 200, 0)
	local formatters = {
		[MinimalSliderWithSteppersMixin.Label.Right] = function(value)
			return ("%d%%"):format(value + 0.5)
		end,
	}
	bar:Init(get(), minValue, maxValue, (maxValue - minValue) / step, formatters)
	bar:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
		set(value)
	end, row)
	row:SetScript("OnShow", function()
		bar:SetValue(get())
	end)
	return row
end

local function build()
	frame = CreateFrame("Frame", "QuestsTrackerSettings")
	frame:Hide()

	local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetText("Quests Tracker")
	local version = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	version:SetPoint("LEFT", title, "RIGHT", 10, 0)
	version:SetText(L.VERSION:format(ns.VERSION))
	local about = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	about:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
	about:SetPoint("RIGHT", frame, "RIGHT", -16, 0)
	about:SetJustifyH("LEFT")
	about:SetText(L.SETTINGS_ABOUT)

	local hide = checkbox(frame, about, L.SETTINGS_HIDE_GAME_TRACKER,
		function() return ns.db.hideGameTracker end,
		function(on)
			ns.db.hideGameTracker = on
			ns.OtherTrackers.HideGameTracker(on)
		end)
	local fade = checkbox(frame, hide, L.SETTINGS_FADE,
		function() return ns.db.fade end,
		function(on) ns.db.fade = on end)
	local fadeTracked = checkbox(frame, fade, L.SETTINGS_FADE_TRACKED,
		function() return ns.db.fadeTracked end,
		function(on)
			ns.db.fadeTracked = on
			ns.Fade.Apply()
		end)
	local opacity = slider(frame, fadeTracked, L.SETTINGS_FADE_ALPHA, 10, 100, 5,
		function() return math.floor(ns.db.fadeAlpha * 100 + 0.5) end,
		function(value) ns.db.fadeAlpha = value / 100 end)
	slider(frame, opacity, L.SETTINGS_SCALE, 50, 150, 5,
		function() return math.floor(ns.db.scale * 100 + 0.5) end,
		function(value)
			ns.db.scale = value / 100
			ns.Tracker.ApplyScale()
		end)

	category = Settings.RegisterCanvasLayoutCategory(frame, "Quests Tracker")
	Settings.RegisterAddOnCategory(category)
end

-- Opens the page, or after combat if the game is in combat lockdown
function Settings_.Open()
	if not category then
		return false
	end
	if InCombatLockdown() then
		if not pendingOpen then
			pendingOpen = true
			ns.Print(L.SETTINGS_AFTER_COMBAT)
			ns.RegisterEvent("PLAYER_REGEN_ENABLED", "Settings", function()
				ns.UnregisterEvent("PLAYER_REGEN_ENABLED", "Settings")
				pendingOpen = false
				Settings_.Open()
			end)
		end
		return false
	end
	Settings.OpenToCategory(category.GetID and category:GetID() or category.ID)
	return true
end

if rawget(_G, "Settings") and Settings.RegisterCanvasLayoutCategory then
	ns.OpenSettings = Settings_.Open
	ns.RegisterCommand("settings", Settings_.Open, "HELP_SETTINGS")
	ns.RegisterEvent("PLAYER_LOGIN", "Settings", build)
end
