-- Quests Tracker: a rounded border we can tint exactly.
--
-- The game's rounded borders (the tooltip's) are grey and see-through:
-- tinted, their color comes out dim. This one is white: four corners (a
-- quarter ring, Media/corner2 or corner3, flipped with texture coordinates)
-- and four solid sides, so SetColor gives exactly that color.
--   local border = ns.Border.Add(frame)
--   border:SetColor(r, g, b)
--   border:SetThickness(2 or 3)

local _, ns = ...

local Border = {}
ns.Border = Border

Border.RADIUS = 8
local MEDIA = "Interface\\AddOns\\QuestsTracker\\Media\\"

-- Texture coordinates of each corner, from the top left one
local CORNERS = {
	{ "TOPLEFT", 0, 1, 0, 1 },
	{ "TOPRIGHT", 1, 0, 0, 1 },
	{ "BOTTOMLEFT", 0, 1, 1, 0 },
	{ "BOTTOMRIGHT", 1, 0, 1, 0 },
}

local methods = {}

function methods:SetColor(r, g, b, a)
	for _, texture in ipairs(self.textures) do
		texture:SetVertexColor(r, g, b, a or 1)
	end
end

function methods:SetShown(on)
	for _, texture in ipairs(self.textures) do
		texture:SetShown(on)
	end
end

function methods:SetThickness(px)
	if self.thickness == px then
		return
	end
	self.thickness = px
	for _, corner in ipairs(self.corners) do
		corner:SetTexture(MEDIA .. "corner" .. px)
	end
	local r = Border.RADIUS
	local top, bottom, left, right = self.sides.top, self.sides.bottom, self.sides.left, self.sides.right
	local frame = self.frame
	top:ClearAllPoints()
	top:SetPoint("TOPLEFT", frame, "TOPLEFT", r, 0)
	top:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -r, -px)
	bottom:ClearAllPoints()
	bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", r, 0)
	bottom:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", -r, px)
	left:ClearAllPoints()
	left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -r)
	left:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", px, r)
	right:ClearAllPoints()
	right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -r)
	right:SetPoint("BOTTOMLEFT", frame, "BOTTOMRIGHT", -px, r)
end

function Border.Add(frame)
	local border = { frame = frame, textures = {}, corners = {}, sides = {} }
	for key, value in pairs(methods) do
		border[key] = value
	end
	for _, spec in ipairs(CORNERS) do
		local corner = frame:CreateTexture(nil, "OVERLAY")
		corner:SetSize(Border.RADIUS, Border.RADIUS)
		corner:SetPoint(spec[1])
		corner:SetTexCoord(spec[2], spec[3], spec[4], spec[5])
		table.insert(border.corners, corner)
		table.insert(border.textures, corner)
	end
	for _, side in ipairs({ "top", "bottom", "left", "right" }) do
		local texture = frame:CreateTexture(nil, "OVERLAY")
		texture:SetTexture("Interface\\Buttons\\WHITE8x8")
		border.sides[side] = texture
		table.insert(border.textures, texture)
	end
	border:SetThickness(2)
	return border
end
