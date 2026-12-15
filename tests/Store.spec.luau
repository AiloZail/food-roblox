--!strict
-- The storeroom: a click never takes more than there is or than fits, and the basket survives the trip as text.
local Store = require("../src/shared/Core/Store")

return {
	["a click takes a handful, what is left, or what still fits"] = function()
		assert(Store.grab(20, {}, 4, 12) == 4)
		assert(Store.grab(3, {}, 4, 12) == 3)
		assert(Store.grab(20, { Lime = 6, Chili = 4 }, 4, 12) == 2)
		assert(Store.grab(20, { Lime = 12 }, 4, 12) == 0)
		assert(Store.grab(0, {}, 4, 12) == 0)
	end,
	["the basket as text and back"] = function()
		assert(Store.pack({}) == nil and Store.pack({ Lime = 0 }) == nil)
		assert(Store.pack({ Shrimp = 4, Chili = 2 }) == "Chili:2,Shrimp:4")
		local load = Store.unpack("Chili:2,Shrimp:12")
		assert(load.Chili == 2 and load.Shrimp == 12 and Store.total(load) == 14)
	end,
	["the first thing missing"] = function()
		assert(Store.lacking(nil, {}) == nil)
		assert(Store.lacking({ "Garlic", "Milk" }, { Garlic = 1 }) == "Milk")
		assert(Store.lacking({ "Garlic" }, { Garlic = 1 }) == nil)
	end,
}
