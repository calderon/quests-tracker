-- Quests Tracker: themes (#76).
--
-- Every color, texture and size the tracker draws comes from the theme in
-- use (ns.T()), so a new look is data, not code. The Flat theme is the look
-- of 1.0–1.2 (docs/design/*-flat.png); any other theme only gives what it
-- changes and takes the rest from Flat (Themes.Register merges them).
-- Switching theme (Themes.Set) tells every part that drew something with it
-- (Themes.OnChange) to draw it again, with no /reload.

local _, ns = ...
local L = ns.L

local Themes = {}
ns.Themes = Themes

ns.DEFAULTS.theme = "queststracker"

local GOLD = { 0.86, 0.66, 0.26 }
local TITLE_GOLD = { 1, 0.82, 0.25 }
local CREAM = { 1, 0.96, 0.88 }
local DARK_TEXT = { 0.25, 0.16, 0.06 }

-- The Flat theme: every key a theme can give
Themes.FLAT = {
	name = "Flat",
	-- the header: its box, the logo and the gear and details buttons
	header = { bg = { 0.17, 0.11, 0.06, 0.95 }, edge = GOLD },
	logo = { first = CREAM, second = TITLE_GOLD },
	icon = TITLE_GOLD,
	-- the square collapse buttons (header and section headers)
	collapse = { bg = { 0.55, 0.11, 0.08, 1 }, edge = GOLD, glyph = CREAM },
	-- the Edit Mode resize grips
	grip = { normal = GOLD, active = { 1, 0.9, 0.5 } },
	tabs = {
		box = { bg = { 0.08, 0.06, 0.04, 0.9 }, edge = { 0.08, 0.06, 0.04, 0.9 } }, -- the chosen tab's
		selected = { 0.55, 0.95, 0.45 },
		normal = { 1, 0.96, 0.88 },
		bar = { 0.86, 0.66, 0.26, 0.8 },
	},
	section = { text = TITLE_GOLD },
	-- the block of the quests ready to turn in: its header
	ready = {
		box = { bg = { 0.06, 0.13, 0.22, 0.92 }, edge = { 0.50, 0.78, 0.98 } },
		button = { bg = { 0.06, 0.13, 0.22, 0.92 }, edge = { 0.50, 0.78, 0.98 } },
		text = { 0.80, 0.91, 1 },
	},
	card = {
		-- background, title and text colors per difficulty (and for ready quests);
		-- light: a light background (dark accents on it). A theme may also give
		-- (#92): texture (a tiled background) or slice = { file, corner, size } (a
		-- background in nine pieces), done (the done objectives' color, else the
		-- text's dimmed) and speaker (the speaker's color, else the title's)
		styles = {
			impossible = { bg = { 0.42, 0.10, 0.07 }, title = { 1, 0.72, 0.62 }, text = CREAM },
			verydifficult = { bg = { 0.63, 0.26, 0.07 }, title = { 1, 0.82, 0.62 }, text = CREAM },
			difficult = { bg = { 0.88, 0.72, 0.22 }, title = { 0.17, 0.10, 0.03 }, text = DARK_TEXT, light = true },
			standard = { bg = { 0.17, 0.33, 0.12 }, title = { 0.62, 0.95, 0.50 }, text = CREAM },
			trivial = { bg = { 0.37, 0.35, 0.33 }, title = { 0.88, 0.88, 0.88 }, text = { 0.92, 0.92, 0.92 } },
			ready = { bg = { 0.55, 0.78, 0.93 }, title = { 0.07, 0.15, 0.25 }, text = { 0.12, 0.22, 0.33 }, light = true },
			-- a failed quest, whatever its level (#153)
			failed = { bg = { 0.20, 0.18, 0.17 }, title = { 0.922, 0.894, 0.855 }, text = { 0.922, 0.894, 0.855 },
				speaker = { 0.847, 0.816, 0.769 } },
		},
		-- the frame: green for dungeon quests, light for tracked ones, light green for both
		frames = {
			dungeon = { 0.25, 0.85, 0.40 },
			tracked = { 1, 0.97, 0.90 },
			trackedDungeon = { 0.65, 1, 0.70 },
			elite = { 0.90, 0.25, 0.18 }, -- elite quests with no ornaments (#87)
		},
		edge = { 0.55, 0.5, 0.45 }, -- the frame of the rest
		-- a theme with framed cards gives frameFiles, frameCorner, frameSize and
		-- frameOutset (how far the frame sticks out of the card, #92; frameRoom:
		-- how much of it shows, for the space between cards, #100); tileSize:
		-- how big a tiled background repeats (256 by default, #108)
	},
	-- a theme's difficulty bars (#97): meter = the path of its images without
	-- their number ("<folder>/meter_": 0-4 and ready); none here; check: the
	-- image before the objectives done (#98), none here
	-- a theme's elite ornament: elite = { wing, curl [, geometry] }; geometry
	-- changes UI/Cards.lua's Cards.WING (where its pieces are in the image, #92)
	eye = {
		fill = { 0.20, 0.15, 0.10 },
		on = { 1, 0.82, 0.25 }, -- ring and glyph while tracked
		ring = { 0.55, 0.45, 0.30 },
		glyph = { 0.75, 0.70, 0.60 },
	},
	speaker = { speaking = { 1, 0.82, 0.25 }, speakingLight = { 0.62, 0.13, 0.10 } },
	item = { back = { 0.08, 0.06, 0.04, 0.9 }, usable = GOLD, disabled = { 0.45, 0.43, 0.40 } },
	pin = { normal = "pin", lit = "pin_hover" }, -- Bridge's own pin
	-- inside a dungeon (#61): the cards of its quests missing from the log and of
	-- those done. A theme with art gives missing, done (images in nine pieces;
	-- the missing one's sides repeat), corner, size, and mark.icon / check.icon
	-- (white, tinted with their color); title and note are the texts' colors,
	-- tag the level's ("[30M]") per difficulty
	dungeon = {
		title = { 0.84, 0.80, 0.71 },
		note = { 0.70, 0.66, 0.58 },
		mark = { color = { 0.80, 0.76, 0.66 } },
		-- the header's buttons (#62): images (button, buttonOff) where the theme has them
		buttonText = { 1, 0.86, 0.45 },
		buttonOffText = { 0.66, 0.61, 0.50 },
		check = { color = { 0.56, 0.94, 0.42 } },
		tag = {
			impossible = { 1, 0.40, 0.35 }, verydifficult = { 1, 0.60, 0.25 }, difficult = { 1, 0.85, 0.30 },
			standard = { 0.55, 0.90, 0.40 }, trivial = { 0.70, 0.70, 0.70 },
		},
	},
	banner = {
		box = { bg = { 0.97, 0.94, 0.87 }, edge = GOLD },
		heading = { 0.55, 0.12, 0.08 },
		title = { 0.20, 0.13, 0.06 },
		link = { 0.55, 0.12, 0.08 },
		info = { box = { bg = { 0.24, 0.17, 0.10 }, edge = { 0.55, 0.42, 0.22 } }, text = { 0.97, 0.93, 0.85 }, heading = "ffd040" },
		action = { box = { bg = { 0.62, 0.13, 0.10 }, edge = GOLD }, text = { 1, 0.86, 0.45 } },
	},
}

-- A failed quest (#153, Daniel's FALLIDA.md): its tag, "X Failed", where the
-- objectives go (tag: its box in nine pieces, else a flat red; icon: the
-- white X; text), and the red edge on the card's left (edge); none here
Themes.FLAT.failed = { color = { 0.62, 0.14, 0.12 }, text = { 1, 1, 1 } }

-- A failed card's style and look from a theme's art folder (the same
-- colours in every theme with relief, temas.lua): sliced for the themes
-- whose backgrounds are in nine pieces
local FAILED_INK, FAILED_SPEAKER = { 0.922, 0.894, 0.855 }, { 0.847, 0.816, 0.769 }

function Themes.FailedStyle(folder, sliced)
	local style = { bg = { 0.20, 0.18, 0.17 }, title = FAILED_INK, text = FAILED_INK, speaker = FAILED_SPEAKER }
	if sliced then
		style.slice = { file = folder .. "/card_failed", corner = { 16, 64 }, size = 16 }
	else
		style.texture = folder .. "/card_failed"
	end
	return style
end

function Themes.FailedLook(folder)
	return {
		edge = { file = folder .. "/failed_edge", corner = { 16, 64 }, size = 16 },
		tag = { file = folder .. "/failed_tag", corner = { 8, 64, 32 }, size = 8 },
		icon = folder .. "/icon_failed",
		color = { 0.62, 0.14, 0.12 },
		text = { 1, 1, 1 },
	}
end

-- A theme's dungeon cards from its art folder and Daniel's colors (temas.lua):
-- { title, note, mark, check, tag = { gris, verde, amarillo, naranja, rojo } }
function Themes.DungeonLook(folder, colors)
	local tag = colors.tag
	return {
		missing = folder .. "/quest_missing",
		done = folder .. "/quest_done",
		corner = { 16, 64 },
		size = 12,
		title = colors.title,
		note = colors.note,
		mark = { icon = folder .. "/icon_missing", color = colors.mark },
		button = folder .. "/button_red",
		buttonOff = folder .. "/button_off",
		buttonText = colors.buttonText,
		buttonOffText = colors.buttonOffText,
		check = { icon = folder .. "/icon_check", color = colors.check },
		tag = {
			trivial = tag.gris, standard = tag.verde, difficult = tag.amarillo,
			verydifficult = tag.naranja, impossible = tag.rojo,
		},
	}
end

-- Pure helpers (tested) ------------------------------------------------------------

local function isColor(value)
	return type(value) == "table" and type(value[1]) == "number"
end

-- A theme with what over gives on top of base, deeply (a color is one value)
function Themes.Merge(base, over)
	local merged = {}
	for key, value in pairs(base) do
		merged[key] = value
	end
	for key, value in pairs(over or {}) do
		if type(value) == "table" and not isColor(value) and type(base[key]) == "table" and not isColor(base[key]) then
			merged[key] = Themes.Merge(base[key], value)
		else
			merged[key] = value
		end
	end
	return merged
end

-- Dressing a frame ------------------------------------------------------------------
-- Themes.Dress(frame, surface [, opts]) dresses a frame (a BackdropTemplate)
-- as a theme's surface. Its background, one of:
--   slice = { file, corner, size }: an image in nine pieces, center included
--   image = file: one image stretched over it
--   tile = file: an image repeated (parchment), every tileSize px (256 by default)
--   bg = color: a flat color
-- and its edge, one of:
--   frame = { file, corner, size }: an image in nine pieces, see-through center
--   edge = color: the game's rounded border (opts.tooltip = its size) or ours
--     (ns.Border, opts.thickness)
-- Files are in Media/; corner = { px, imageWidth [, imageHeight] } (UI/Slice.lua).

local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"
local TOOLTIP = "Interface\\Tooltips\\UI-Tooltip-Border"

function Themes.Dress(frame, surface, opts)
	opts = opts or {}
	local skin = frame.qtSkin or {}
	frame.qtSkin = skin
	for _, key in ipairs({ "slice", "frame", "border" }) do
		if skin[key] then
			skin[key]:SetShown(false)
		end
	end
	if skin.image then
		skin.image:Hide()
	end
	local inset = opts.inset or 3
	local backdrop
	if surface.slice then
		skin.slice = skin.slice or ns.Slice.Add(frame, "BACKGROUND")
		skin.slice:Set(MEDIA .. surface.slice.file, surface.slice.corner, surface.slice.size, true)
	elseif surface.image then
		skin.image = skin.image or frame:CreateTexture(nil, "BACKGROUND")
		skin.image:SetAllPoints()
		skin.image:SetTexture(MEDIA .. surface.image)
		skin.image:Show()
	elseif surface.tile then
		backdrop = { bgFile = MEDIA .. surface.tile, tile = true, tileSize = surface.tileSize or 256 }
	else
		backdrop = { bgFile = WHITE }
	end
	if backdrop and surface.edge and opts.tooltip and not surface.frame then
		backdrop.edgeFile, backdrop.edgeSize = TOOLTIP, opts.tooltip
	end
	if backdrop then
		backdrop.insets = { left = inset, right = inset, top = inset, bottom = inset }
		frame:SetBackdrop(backdrop)
		if surface.tile then
			frame:SetBackdropColor(1, 1, 1, 1)
		else
			local bg = surface.bg or { 0, 0, 0, 0 }
			frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
		end
		if backdrop.edgeFile then
			frame:SetBackdropBorderColor(unpack(surface.edge))
		end
	else
		frame:SetBackdrop(nil)
	end
	if surface.frame then
		skin.frame = skin.frame or ns.Slice.Add(frame, "BORDER")
		skin.frame:Set(MEDIA .. surface.frame.file, surface.frame.corner, surface.frame.size, false, surface.frame.outset)
	elseif surface.edge and not opts.tooltip and not surface.slice and not surface.image then
		skin.border = skin.border or ns.Border.Add(frame)
		skin.border:SetShown(true)
		skin.border:SetColor(unpack(surface.edge))
		skin.border:SetThickness(opts.thickness or 2)
	end
end

-- The list -------------------------------------------------------------------------
-- A theme is a style (Quests Tracker, the peoples'...), registered with what
-- it changes from the plain look, its ornaments included (elite = { wing, curl }):
--   Themes.Register(id, { name, art = {...} })
-- Two options apply to whichever theme is in use (#87, #110):
-- * db.noBackgrounds: no backgrounds: the cards (and the banner) lose their
--   parchment for the plain look's flat color of each difficulty;
-- * db.noOrnaments: no ornaments; elite quests get a red frame instead, as
--   they do in a theme with no ornaments at all.
-- The plain look itself (Themes.FLAT) is not a theme to choose: every theme
-- falls back on it.

ns.DEFAULTS.noBackgrounds = false
ns.DEFAULTS.noOrnaments = false

local themes = {}
Themes.ORDER = {}
local built = {} -- [id .. noBackgrounds .. noOrnaments] = the merged look

function Themes.Register(id, theme)
	if not themes[id] then
		Themes.ORDER[#Themes.ORDER + 1] = id
	end
	themes[id] = theme
	built = {}
end

-- A look without its backgrounds: flat colors on the cards and the banner
local function withoutBackgrounds(look)
	local card = Themes.Merge(look.card, {})
	card.styles = {}
	for key, style in pairs(look.card.styles) do
		local plain = Themes.Merge(style, {})
		plain.texture, plain.slice = nil, nil
		card.styles[key] = plain
	end
	local banner = Themes.Merge(look.banner, {})
	banner.box = Themes.Merge(banner.box, {})
	banner.box.tile = nil
	local copy = Themes.Merge(look, {})
	copy.card, copy.banner = card, banner
	return copy
end

-- The look of a theme with the two options (pure: tested)
function Themes.Build(id, noBackgrounds, noOrnaments)
	local key = tostring(id) .. ":" .. tostring(noBackgrounds) .. ":" .. tostring(noOrnaments)
	if built[key] then
		return built[key]
	end
	local theme = themes[id]
	local look = Themes.FLAT
	if theme then
		look = Themes.Merge(Themes.Merge(look, theme.art or {}), { name = theme.name })
	end
	if noBackgrounds then
		look = withoutBackgrounds(look)
	end
	-- no ornaments: the art's elite wing goes (elite quests get a red frame)
	if noOrnaments and look.elite then
		look = Themes.Merge(look, {})
		look.elite = nil
	end
	built[key] = look
	return look
end

-- The themes to choose, in order: { { id, name } }
function Themes.List()
	local list = {}
	for _, id in ipairs(Themes.ORDER) do
		list[#list + 1] = { id = id, name = themes[id].name or id }
	end
	return list
end

-- The id of the theme in use (the default for a saved one gone)
function Themes.InUse()
	local saved = ns.db and ns.db.theme
	return themes[saved] and saved or ns.DEFAULTS.theme
end

function Themes.Name(id)
	return themes[id] and themes[id].name or id
end

function Themes.Exists(id)
	return themes[id] ~= nil
end

-- The look in use
function Themes.Current()
	local db = ns.db
	if not db then
		return Themes.FLAT
	end
	local id = themes[db.theme] and db.theme or ns.DEFAULTS.theme
	return Themes.Build(id, db.noBackgrounds == true, db.noOrnaments == true)
end

ns.T = Themes.Current

-- Switching -----------------------------------------------------------------------

local listeners, order = {}, {}

-- fn() draws again what owner drew with the theme
function Themes.OnChange(owner, fn)
	if not listeners[owner] then
		order[#order + 1] = owner
	end
	listeners[owner] = fn
end

-- The tracker's font (#130): a theme's own (font: a file under Media/), else
-- the game's. Every text set with Themes.SetFont takes it again on a switch.
local fonts = setmetatable({}, { __mode = "k" }) -- font string -> { size, flags }

function Themes.FontFile(look)
	if type(look.font) == "string" then
		return MEDIA .. look.font
	end
	return (GameFontNormal:GetFont())
end

function Themes.SetFont(fontString, size, flags)
	fonts[fontString] = { size, flags or "" }
	fontString:SetFont(Themes.FontFile(ns.T()), size, flags or "")
end

-- Everything drawn again with the look in use
function Themes.Redraw()
	if next(fonts) then -- the texts in the new look's font
		local file = Themes.FontFile(ns.T())
		for fontString, spec in pairs(fonts) do
			fontString:SetFont(file, spec[1], spec[2])
		end
	end
	for _, owner in ipairs(order) do
		local ok, err = pcall(listeners[owner])
		if not ok then
			geterrorhandler()(err)
		end
	end
end

function Themes.Set(id)
	if not themes[id] then
		return false
	end
	ns.db.theme = id
	Themes.Redraw()
	return true
end

-- The two options: "noBackgrounds" or "noOrnaments", on or off
function Themes.SetOption(key, on)
	if key ~= "noBackgrounds" and key ~= "noOrnaments" then
		return false
	end
	ns.db[key] = on == true
	Themes.Redraw()
	return true
end

-- What earlier builds saved: the themes "flat" and "queststracker-flat" and
-- the Flat version option (flat) are now Quests Tracker and No backgrounds
ns.RegisterEvent("PLAYER_LOGIN", "Themes", function()
	local db = ns.db
	if db.theme == "queststracker-flat" then
		db.theme, db.noBackgrounds = nil, true
	elseif db.theme == "flat" then
		db.theme = nil
	end
	if rawget(db, "flat") ~= nil then
		db.noBackgrounds = db.flat == true or nil
		db.flat = nil
	end
end)

-- /qt theme [id | backgrounds | ornaments]: the themes and options, or switch
ns.RegisterCommand("theme", function(rest)
	local word = (rest or ""):lower()
	local db = ns.db
	if word == "backgrounds" then
		Themes.SetOption("noBackgrounds", not db.noBackgrounds)
	elseif word == "ornaments" then
		Themes.SetOption("noOrnaments", not db.noOrnaments)
	elseif word ~= "" and not Themes.Set(word) then
		ns.Print(L.THEME_UNKNOWN:format(word))
		return
	end
	local id = themes[db.theme] and db.theme or ns.DEFAULTS.theme
	ns.Print(L.THEME_LIST:format(table.concat(Themes.ORDER, ", "), id,
		db.noBackgrounds and L.OFF or L.ON, db.noOrnaments and L.OFF or L.ON))
end, "HELP_THEME")
