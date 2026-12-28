-- Quests Tracker: the other quest trackers.
--
-- * The game's objective tracker (ObjectiveTrackerFrame) is hidden while ours
--   is on (setting hideGameTracker, on by default). Forever shows it again
--   during combat updates and parts of it are protected: it is made invisible
--   at once (alpha is never protected) and hidden for good once out of combat.
--   Turning the setting off gives it back the same way.
-- * Questie's tracker is never changed by us: when it is on, both stay, and
--   at login a window says so, with a button that opens Questie's options
--   right at its "Enable Tracker" checkbox (its options window has a search
--   box: we search for that option's title) and a "Don't remind me" checkbox.

local _, ns = ...
local L = ns.L

local OtherTrackers = {}
ns.OtherTrackers = OtherTrackers

ns.DEFAULTS.hideGameTracker = true
ns.DEFAULTS.questieNoticeOff = false -- "Don't remind me"

-- The game's tracker --------------------------------------------------------------

local hiding = false
local hooked = false
local waiter -- a frame waiting for the end of combat

local function gameTracker()
	return rawget(_G, "ObjectiveTrackerFrame")
end

local function apply()
	local frame = gameTracker()
	if not frame then
		return
	end
	if hiding then
		frame:SetAlpha(0)
	end
	if InCombatLockdown() and (not hiding or frame:IsProtected()) then
		waiter:RegisterEvent("PLAYER_REGEN_ENABLED") -- again when combat ends
		return
	end
	waiter:UnregisterEvent("PLAYER_REGEN_ENABLED")
	if hiding then
		frame:Hide()
	else
		frame:SetAlpha(1)
		frame:Show()
	end
end

-- Hides (true) or gives back (false) the game's tracker
function OtherTrackers.HideGameTracker(hide)
	local frame = gameTracker()
	if not frame then
		return
	end
	if not waiter then
		waiter = CreateFrame("Frame")
		waiter:SetScript("OnEvent", apply)
	end
	if hide and not hooked then
		hooked = true
		frame:HookScript("OnShow", function()
			if hiding then
				apply()
			end
		end)
	end
	if hide ~= hiding then
		hiding = hide
		apply()
	end
end

-- Questie's tracker ----------------------------------------------------------------

-- Whether Questie is loaded with its tracker on
function OtherTrackers.QuestieTrackerOn()
	local questie = rawget(_G, "Questie")
	local profile = type(questie) == "table" and questie.db and questie.db.profile
	return type(profile) == "table" and profile.trackerEnabled == true
end

-- Opens Questie's options at its "Enable Tracker" checkbox. Returns whether it could.
function OtherTrackers.OpenQuestieTrackerOption()
	local loader = rawget(_G, "QuestieLoader")
	if type(loader) ~= "table" or not loader.ImportModule then
		return false
	end
	return pcall(function()
		local engine = loader:ImportModule("QuestieOptionsEngine")
		local l10n = loader:ImportModule("l10n")
		engine:ShowFrame()
		engine:SetSearchText(l10n("Enable Tracker"))
	end) == true
end

local notice

local function buildNotice()
	notice = CreateFrame("Frame", "QuestsTrackerQuestieNotice", UIParent, "BackdropTemplate")
	notice:SetSize(380, 190)
	notice:SetPoint("CENTER", UIParent, "CENTER", 0, 140)
	notice:SetFrameStrata("DIALOG")
	notice:EnableMouse(true)
	notice:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	local title = notice:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOP", 0, -20)
	title:SetText("Quests Tracker")
	local text = notice:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	text:SetPoint("TOP", title, "BOTTOM", 0, -10)
	text:SetWidth(330)
	text:SetText(L.QUESTIE_NOTICE)

	local remind = CreateFrame("CheckButton", nil, notice, "UICheckButtonTemplate")
	remind:SetSize(24, 24)
	remind:SetPoint("BOTTOMLEFT", 22, 48)
	local remindText = remind:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	remindText:SetPoint("LEFT", remind, "RIGHT", 2, 0)
	remindText:SetText(L.QUESTIE_NOTICE_OFF)
	remind:SetScript("OnClick", function(self)
		ns.db.questieNoticeOff = self:GetChecked() == true
	end)

	local open = CreateFrame("Button", nil, notice, "UIPanelButtonTemplate")
	open:SetSize(200, 24)
	open:SetPoint("BOTTOMLEFT", 22, 18)
	open:SetText(L.QUESTIE_NOTICE_OPEN)
	open:SetScript("OnClick", function()
		notice:Hide()
		if not OtherTrackers.OpenQuestieTrackerOption() then
			ns.Print(L.QUESTIE_NOTICE_BY_HAND)
		end
	end)

	local close = CreateFrame("Button", nil, notice, "UIPanelButtonTemplate")
	close:SetSize(120, 24)
	close:SetPoint("BOTTOMRIGHT", -22, 18)
	close:SetText(L.CLOSE)
	close:SetScript("OnClick", function()
		notice:Hide()
	end)

	table.insert(UISpecialFrames, "QuestsTrackerQuestieNotice") -- Escape closes it
	notice:Hide()
end

-- Shows the window about Questie's tracker, when it is on and not silenced
function OtherTrackers.CheckQuestie()
	if ns.db.questieNoticeOff or not OtherTrackers.QuestieTrackerOn() then
		return false
	end
	if not notice then
		buildNotice()
	end
	notice:Show()
	return true
end

-- At login ----------------------------------------------------------------------------

ns.RegisterEvent("PLAYER_LOGIN", "OtherTrackers", function()
	OtherTrackers.HideGameTracker(ns.db.hideGameTracker)
	-- Questie sets up its settings during login: look a little later
	C_Timer.After(3, OtherTrackers.CheckQuestie)
end)
