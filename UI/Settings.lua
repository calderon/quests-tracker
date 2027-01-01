-- Quests Tracker: the settings page, in the game's settings (Options >
-- AddOns > Quests Tracker). The header's gear and /qt open it.
--   * Hide the game's tracker (hideGameTracker)
--   * Fade when the mouse isn't over it (fade), the tracked quests too or not
--     (fadeTracked), and how much (fadeAlpha)
--   * Scale (scale)
--   * Theme (theme), and its two options: No backgrounds (noBackgrounds) and
--     No ornaments (noOrnaments) (#23, #110)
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

-- The theme: a dropdown of the themes (the game's menu dropdown; a label
-- with the theme's name where the client has none)
local function themeRow(parent, anchor)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(460, 32)
	row:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -12)
	local text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	text:SetPoint("LEFT", 4, 0)
	text:SetText(L.SETTINGS_THEME)
	local ok, dropdown = pcall(CreateFrame, "DropdownButton", nil, row, "WowStyle1DropdownTemplate")
	if ok and dropdown and dropdown.SetupMenu then
		dropdown:SetWidth(220)
		dropdown:SetPoint("LEFT", 200, 0)
		dropdown:SetupMenu(function(_, root)
			for _, theme in ipairs(ns.Themes.List()) do
				root:CreateRadio(theme.name, function()
					return ns.Themes.InUse() == theme.id
				end, function()
					ns.Themes.Set(theme.id)
				end)
			end
		end)
	else
		local name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		name:SetPoint("LEFT", 200, 0)
		row:SetScript("OnShow", function()
			name:SetText(ns.Themes.Name(ns.Themes.InUse()))
		end)
	end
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
	local mapLog = checkbox(frame, hide, L.SETTINGS_REPLACE_MAP_LOG,
		function() return ns.db.replaceMapLog end,
		function(on)
			ns.db.replaceMapLog = on
			ns.MapLog.Check()
		end)
	local newVersion = checkbox(frame, mapLog, L.SETTINGS_NEW_VERSION,
		function() return ns.db.newVersionNotice end,
		function(on) ns.db.newVersionNotice = on end)
	local fade = checkbox(frame, newVersion, L.SETTINGS_FADE,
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
	local scale = slider(frame, opacity, L.SETTINGS_SCALE, 50, 150, 5,
		function() return math.floor(ns.db.scale * 100 + 0.5) end,
		function(value)
			ns.db.scale = value / 100
			ns.Tracker.ApplyScale()
		end)

	local theme = themeRow(frame, scale)
	local backgrounds = checkbox(frame, theme, L.SETTINGS_NO_BACKGROUNDS,
		function() return ns.db.noBackgrounds end,
		function(on) ns.Themes.SetOption("noBackgrounds", on) end)
	checkbox(frame, backgrounds, L.SETTINGS_NO_ORNAMENTS,
		function() return ns.db.noOrnaments end,
		function(on) ns.Themes.SetOption("noOrnaments", on) end)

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
