-- Quests Tracker: the speaker on each card, with Spoken Quests.
--
-- Only when Spoken and Spoken_Quests are loaded. Spoken_Quests keeps its
-- environment in the global VoiceOver, and its QuestOverlayUI is what its own
-- tracker buttons use: ShowsTrackerButton(questID) says whether a pack voices
-- the quest (and the player wants the button), BindPlayButton gives our
-- button its click, and StateOf(questID) says whether it is speaking. It is
-- not a public API: every call is guarded, and the speaker hides if one fails.
-- While its quest speaks the speaker turns into a stop square, and starting
-- one quest stops the others first (Spoken:Remove, its public API).

local _, ns = ...

local Speaker = {}
ns.Speaker = Speaker

local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"

Speaker.SIZE = 20
Speaker.GOLD = { 1, 0.82, 0.25 } -- speaking
Speaker.RED = { 0.62, 0.13, 0.10 } -- speaking, on a light card

local function overlay()
	local voiceOver = rawget(_G, "VoiceOver")
	local ui = type(voiceOver) == "table" and rawget(voiceOver, "QuestOverlayUI")
	return type(ui) == "table" and ui or nil
end

local function loaded(name)
	local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or rawget(_G, "IsAddOnLoaded")
	return isLoaded ~= nil and isLoaded(name) and true or false
end

-- Whether Spoken Quests is there
function Speaker.Available()
	return loaded("Spoken") and loaded("Spoken_Quests") and overlay() ~= nil
end

-- Whether a quest gets a speaker: Spoken Quests voices it and the player wants it
function Speaker.Has(questID)
	if not Speaker.Available() then
		return false
	end
	local ui = overlay()
	local ok, shows = pcall(ui.ShowsTrackerButton, ui, questID)
	return ok and shows == true
end

-- Whether the quest's line is the one being spoken
function Speaker.Speaking(questID)
	local ui = overlay()
	if not ui then
		return false
	end
	local ok, state = pcall(ui.StateOf, ui, questID)
	return ok and state == "stop" -- "replay": stopped at the head, it plays again on a click
end

-- The glyph's color: the title's while quiet, gold (red on a light card) while speaking
function Speaker.Color(style, speaking)
	if not speaking then
		return style.title
	end
	return style.light and Speaker.RED or Speaker.GOLD
end

-- Stops the lines of every other quest of the log that are speaking or waiting
function Speaker.StopOthers(questID)
	local ui, spoken = overlay(), rawget(_G, "Spoken")
	if not ui or type(spoken) ~= "table" or not spoken.Remove or not ns.Quests then
		return
	end
	for _, quest in ipairs(ns.Quests.All()) do
		if quest.id ~= questID then
			local ok, clip = pcall(ui.QueuedLine, ui, quest.id)
			if ok and clip then
				pcall(spoken.Remove, spoken, clip)
			end
		end
	end
end

local function paint(button)
	local ui = overlay()
	local state
	if ui then
		local ok, value = pcall(ui.StateOf, ui, button.questID)
		state = ok and value or nil
	end
	button.state = state -- Spoken's tooltip reads it
	local style = button.style or {}
	local speaking = state == "stop"
	button.glyph:SetTexture(MEDIA .. (speaking and "stop" or "speaker"))
	local color = Speaker.Color(style, speaking)
	if color then
		button.glyph:SetVertexColor(color[1], color[2], color[3])
	end
end

local function newButton(card)
	local button = CreateFrame("Button", nil, card)
	button:SetSize(Speaker.SIZE, Speaker.SIZE)
	button.glyph = button:CreateTexture(nil, "ARTWORK")
	button.glyph:SetTexture(MEDIA .. "speaker")
	button.glyph:SetAllPoints()
	local glow = button:CreateTexture(nil, "HIGHLIGHT")
	glow:SetTexture(MEDIA .. "circle")
	glow:SetAllPoints()
	glow:SetVertexColor(1, 1, 1, 0.15)
	-- Spoken calls it when the queue changes: our own glyph follows
	button.setPlayState = paint
	return button
end

-- Shows the card's speaker for the quest, or hides it. Returns whether it shows.
function Speaker.Attach(card, quest, style)
	local button = card.speaker
	if not Speaker.Has(quest.id) then
		if button then
			button:Hide()
		end
		return false
	end
	if not button then
		button = newButton(card)
		card.speaker = button
	end
	button.style = style
	if button.boundTo ~= quest.id then
		local ui = overlay()
		button.soundData = nil -- the line of the quest it stood for before
		local ok = pcall(ui.BindPlayButton, ui, button, quest.id, quest.title, "Quests Tracker's Play button")
		if not ok then
			button.boundTo = nil
			button:Hide()
			return false
		end
		button.boundTo = quest.id
		-- Starting this quest stops the one speaking (stopping or replaying it doesn't)
		local click = button:GetScript("OnClick")
		button:SetScript("OnClick", function(self, ...)
			if not Speaker.Speaking(self.questID) then
				Speaker.StopOthers(self.questID)
			end
			if click then
				click(self, ...)
			end
		end)
	end
	button.questID = quest.id
	paint(button)
	button:Show()
	return true
end

-- Spoken's voice packs load, or the player turns the quests part or its buttons
-- on or off: the cards are drawn again
ns.RegisterEvent("PLAYER_LOGIN", "Speaker", function()
	local spoken = rawget(_G, "Spoken")
	if not Speaker.Available() or type(spoken) ~= "table" or not spoken.RegisterCallback then
		return
	end
	local function redraw()
		if ns.Cards then
			ns.Cards.Redraw()
		end
	end
	for _, event in ipairs({ "VOICE_PACKS_LOADED", "PART_SWITCHED", "PLAY_BUTTONS_SWITCHED" }) do
		pcall(spoken.RegisterCallback, spoken, event, redraw)
	end
end)
