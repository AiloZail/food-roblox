--!strict
-- Toasts are picture cards encoded as "Act:Item:Num" (GDD 4: no words).
local Toast = require("../src/shared/Core/Toast")

return {
	["format then parse gives the same three parts"] = function()
		local a, i, n = Toast.parse(Toast.format("No", "Bag", 3))
		assert(a == "No" and i == "Bag" and n == 3)
	end,
	["missing parts read as nothing"] = function()
		local a, i, n = Toast.parse(Toast.format("No", nil, nil))
		assert(a == "No" and i == nil and n == nil)
		a, i, n = Toast.parse(Toast.format(nil, "Shrimp", nil))
		assert(a == nil and i == "Shrimp" and n == nil)
		a, i, n = Toast.parse("Ready")
		assert(a == "Ready" and i == nil and n == nil)
	end,
}
