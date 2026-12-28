-- UI/Slice.lua: which part of the image each of the nine pieces takes.

describe("nine-piece frames", function()
	before_each(ResetWoW)

	it("keep the image's corners and stretch its middle", function()
		local ns = LoadAddonFile("Core/Init.lua")
		local Slice = LoadAddonFile("UI/Slice.lua", ns).Slice
		assert.are.same({ { 0, 0.25 }, { 0.25, 0.75 }, { 0.75, 1 } }, Slice.Coords(16, 64))
		assert.are.same({ { 0, 0.0625 }, { 0.0625, 0.9375 }, { 0.9375, 1 } }, Slice.Coords(32, 512))
	end)
end)
