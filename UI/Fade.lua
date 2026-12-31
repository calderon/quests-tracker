-- Quests Tracker: fade the tracker when the mouse isn't over it.
--
-- So the player sees what's behind it while playing: without the mouse over
-- it, the header and the cards fade (setting fadeAlpha, 25% by default);
-- tracked quests stay fully visible, unless the player chose to fade them
-- too (fadeTracked). With the mouse over any part of it, all
-- of it is opaque again. The change is smooth both ways. Never faded in Edit
-- Mode. On by default (fade).
-- Each element has its own alpha (the window's would dim the tracked cards
-- too, since a child can't be more opaque than its parent).

local _, ns = ...

local Fade = {}
ns.Fade = Fade

ns.DEFAULTS.fade = true
ns.DEFAULTS.fadeAlpha = 0.25
ns.DEFAULTS.fadeTracked = false -- tracked quests stay fully visible unless this is on

Fade.SPEED = 4 -- alpha per second: from 25% to 100% in about a fifth of a second
Fade.CHECK = 0.05 -- how often the mouse is looked at, in seconds

-- Pure helpers (tested) ------------------------------------------------------------

-- How opaque the tracker should be now
function Fade.Target(enabled, mouseOver, editing, fadeAlpha)
	if not enabled or mouseOver or editing then
		return 1
	end
	return fadeAlpha
end

-- One step from the current alpha towards the target, after dt seconds
function Fade.Step(current, target, dt, speed)
	local move = dt * speed
	if current < target then
		return math.min(target, current + move)
	end
	return math.max(target, current - move)
end

-- Running ---------------------------------------------------------------------------

local alpha = 1

-- The alpha of a card: tracked ones stay opaque unless they fade too (pure: tested)
function Fade.CardAlpha(quest, faded, fadeTracked)
	if quest and quest.tracked and not fadeTracked then
		return 1
	end
	return faded
end

-- Gives the header and each card the current alpha
function Fade.Apply()
	local tracker = ns.Tracker
	if not (tracker and tracker.header) then
		return
	end
	if tracker.mapHost then -- in the map's quest log: opaque (#140)
		alpha = 1
	end
	tracker.header:SetAlpha(alpha)
	if ns.Cards then
		ns.Cards.Each(function(card)
			card:SetAlpha(Fade.CardAlpha(card.quest, alpha, ns.db.fadeTracked))
		end)
	end
end

local function target()
	local tracker, db = ns.Tracker, ns.db
	-- in the map's quest log (#140) it never fades: the player is looking at it
	return Fade.Target(db.fade and not tracker.mapHost, tracker.frame:IsMouseOver(), tracker.IsEditing(), db.fadeAlpha)
end

ns.RegisterEvent("PLAYER_LOGIN", "Fade", function()
	local watcher = CreateFrame("Frame")
	local since = 0
	watcher:SetScript("OnUpdate", function(_, elapsed)
		since = since + elapsed
		if since < Fade.CHECK then
			return
		end
		local want = target()
		if want ~= alpha then
			alpha = Fade.Step(alpha, want, since, Fade.SPEED)
			Fade.Apply()
		end
		since = 0
	end)
end)
