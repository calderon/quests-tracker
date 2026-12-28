-- Locales: every translated key exists in English, with the same placeholders.

local function placeholders(text)
	local list = {}
	for p in text:gmatch("%%[%d%.]*[sd]") do
		list[#list + 1] = p
	end
	return table.concat(list, " ")
end

describe("locales", function()
	before_each(ResetWoW)

	it("Spanish only translates keys that exist in English, keeping their placeholders", function()
		local english = NewNamespace().L
		-- What esES.lua sets, read without the English fallback
		local spanish = {}
		local ns = { L = setmetatable({}, { __newindex = function(_, k, v) spanish[k] = v end }) }
		StubGlobals({ GetLocale = function() return "esES" end })
		assert(loadfile("Locales/esES.lua"))("QuestsTracker", ns)
		assert.is_true(next(spanish) ~= nil)
		for key, text in pairs(spanish) do
			assert.are_not.equal(key, english[key], "missing in English: " .. key)
			assert.are.equal(placeholders(english[key]), placeholders(text), "placeholders differ: " .. key)
		end
	end)

	it("shows the key itself for a text missing everywhere", function()
		assert.are.equal("NO_SUCH_KEY", NewNamespace().L.NO_SUCH_KEY)
	end)
end)
