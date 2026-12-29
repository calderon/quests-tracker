-- Quests Tracker: a frame drawn from one image, in nine pieces (9-slice).
--
-- The image's corners stay as they are and its sides stretch to the frame's
-- size; the center is left out unless asked for (frames have it see-through).
-- For the Textured theme's frames, header and banner (#77, #78).
--   local slice = ns.Slice.Add(frame)
--   slice:Set(file, { cornerPx, imageWidth [, imageHeight] }, size [, center [, outset]])
--     size: how big the corners are drawn on screen; outset: how far the
--     image sticks out of the frame on each side (#92)
--   slice:SetShown(on)

local _, ns = ...

local Slice = {}
ns.Slice = Slice

-- The pieces: name, horizontal part (1 left, 2 middle, 3 right), vertical
-- part, and their two anchors on the frame: point, frame's point, and the
-- offsets in corner sizes (s)
local PIECES = {
	{ "TOPLEFT", 1, 1, "TOPLEFT", "TOPLEFT", 0, 0, "BOTTOMRIGHT", "TOPLEFT", 1, -1 },
	{ "TOP", 2, 1, "TOPLEFT", "TOPLEFT", 1, 0, "BOTTOMRIGHT", "TOPRIGHT", -1, -1 },
	{ "TOPRIGHT", 3, 1, "TOPLEFT", "TOPRIGHT", -1, 0, "BOTTOMRIGHT", "TOPRIGHT", 0, -1 },
	{ "LEFT", 1, 2, "TOPLEFT", "TOPLEFT", 0, -1, "BOTTOMRIGHT", "BOTTOMLEFT", 1, 1 },
	{ "CENTER", 2, 2, "TOPLEFT", "TOPLEFT", 1, -1, "BOTTOMRIGHT", "BOTTOMRIGHT", -1, 1 },
	{ "RIGHT", 3, 2, "TOPLEFT", "TOPRIGHT", -1, -1, "BOTTOMRIGHT", "BOTTOMRIGHT", 0, 1 },
	{ "BOTTOMLEFT", 1, 3, "TOPLEFT", "BOTTOMLEFT", 0, 1, "BOTTOMRIGHT", "BOTTOMLEFT", 1, 0 },
	{ "BOTTOM", 2, 3, "TOPLEFT", "BOTTOMLEFT", 1, 1, "BOTTOMRIGHT", "BOTTOMRIGHT", -1, 0 },
	{ "BOTTOMRIGHT", 3, 3, "TOPLEFT", "BOTTOMRIGHT", -1, 1, "BOTTOMRIGHT", "BOTTOMRIGHT", 0, 0 },
}

-- The texture coordinates of each part (pure: tested): the corner over the
-- image's side, from 0 to 1
function Slice.Coords(cornerPx, imageSize)
	local c = cornerPx / imageSize
	return { { 0, c }, { c, 1 - c }, { 1 - c, 1 } }
end

local methods = {}

function methods:SetShown(on)
	for name, texture in pairs(self.pieces) do
		texture:SetShown(on == true and (name ~= "CENTER" or self.center))
	end
end

-- file: the image; corner: { its corners' size in pixels, its width [, its
-- height] }; size: the corners' size on screen; center: draw the middle too;
-- outset: how far it sticks out of the frame on each side
function methods:Set(file, corner, size, center, outset)
	local out = outset or 0
	local us, vs = Slice.Coords(corner[1], corner[2]), Slice.Coords(corner[1], corner[3] or corner[2])
	self.center = center == true
	local frame = self.frame
	for _, spec in ipairs(PIECES) do
		local texture = self.pieces[spec[1]]
		local h, v = spec[2], spec[3]
		texture:SetTexture(file)
		texture:SetTexCoord(us[h][1], us[h][2], vs[v][1], vs[v][2])
		texture:ClearAllPoints()
		-- the frame's edges, moved out by the outset (each point toward its own corner)
		local function out1(point)
			local dx = point:find("LEFT") and -out or point:find("RIGHT") and out or 0
			local dy = point:find("TOP") and out or point:find("BOTTOM") and -out or 0
			return dx, dy
		end
		local ax, ay = out1(spec[5])
		local bx, by = out1(spec[9])
		texture:SetPoint(spec[4], frame, spec[5], spec[6] * size + ax, spec[7] * size + ay)
		texture:SetPoint(spec[8], frame, spec[9], spec[10] * size + bx, spec[11] * size + by)
	end
	self:SetShown(true)
end

function Slice.Add(frame, layer)
	local slice = { frame = frame, pieces = {} }
	for key, value in pairs(methods) do
		slice[key] = value
	end
	for _, spec in ipairs(PIECES) do
		slice.pieces[spec[1]] = frame:CreateTexture(nil, layer or "BORDER")
	end
	slice:SetShown(false)
	return slice
end
