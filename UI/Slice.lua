-- Quests Tracker: a frame drawn from one image, in nine pieces (9-slice).
--
-- The image's corners stay as they are and its sides stretch to the frame's
-- size; the center is left out unless asked for (frames have it see-through).
-- For the Textured theme's frames, header and banner (#77, #78).
--   local slice = ns.Slice.Add(frame)
--   slice:Set(file, { cornerPx, imageWidth [, imageHeight] }, size [, center [, outset [, tiled]]])
--     size: how big the corners are drawn on screen; outset: how far the
--     image sticks out of the frame on each side (#92); tiled: the sides
--     repeat their middle instead of stretching it (a dashed border, #61)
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
		local side = name == "TOP" or name == "BOTTOM" or name == "LEFT" or name == "RIGHT"
		texture:SetShown(on == true and (name ~= "CENTER" or self.center) and not (side and self.tiled))
	end
	for _, texture in ipairs(self.tiles or {}) do
		texture:SetShown(on == true and self.tiled == true and texture.used == true)
	end
end

-- The tiles of the sides of a tiled slice: copies of each side's middle, one
-- after the other, the last one cut to fit
local function tile(self, file, us, vs, size)
	self.tiles = self.tiles or {}
	local frame, used = self.frame, 0
	local segment = size * (us[2][2] - us[2][1]) / (us[1][2] - us[1][1]) -- the middle's length on screen
	local width, height = frame:GetWidth() - size * 2, frame:GetHeight() - size * 2
	local function piece(u1, u2, v1, v2, point, x, y, w, h)
		used = used + 1
		local texture = self.tiles[used]
		if not texture then
			texture = frame:CreateTexture(nil, self.layer)
			self.tiles[used] = texture
		end
		texture:SetTexture(file)
		texture:SetTexCoord(u1, u2, v1, v2)
		texture:ClearAllPoints()
		texture:SetPoint(point, frame, point, x, y)
		texture:SetSize(w, h)
		texture.used = true
	end
	for along = 0, math.max(width, 0) - 0.5, segment do
		local w = math.min(segment, width - along)
		local u2 = us[2][1] + (us[2][2] - us[2][1]) * w / segment
		piece(us[2][1], u2, vs[1][1], vs[1][2], "TOPLEFT", size + along, 0, w, size)
		piece(us[2][1], u2, vs[3][1], vs[3][2], "BOTTOMLEFT", size + along, 0, w, size)
	end
	for along = 0, math.max(height, 0) - 0.5, segment do
		local h = math.min(segment, height - along)
		local v2 = vs[2][1] + (vs[2][2] - vs[2][1]) * h / segment
		piece(us[1][1], us[1][2], vs[2][1], v2, "TOPLEFT", 0, -size - along, size, h)
		piece(us[3][1], us[3][2], vs[2][1], v2, "TOPRIGHT", 0, -size - along, size, h)
	end
	for i = used + 1, #self.tiles do
		self.tiles[i].used = nil
	end
end

-- file: the image; corner: { its corners' size in pixels, its width [, its
-- height] }; size: the corners' size on screen; center: draw the middle too;
-- outset: how far it sticks out of the frame on each side
function methods:Set(file, corner, size, center, outset, tiled)
	local out = outset or 0
	self.tiled = tiled == true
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
	if self.tiled then
		tile(self, file, us, vs, size)
	end
	self:SetShown(true)
end

function Slice.Add(frame, layer)
	local slice = { frame = frame, pieces = {}, layer = layer or "BORDER" }
	for key, value in pairs(methods) do
		slice[key] = value
	end
	for _, spec in ipairs(PIECES) do
		slice.pieces[spec[1]] = frame:CreateTexture(nil, layer or "BORDER")
	end
	slice:SetShown(false)
	return slice
end
