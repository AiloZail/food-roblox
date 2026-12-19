--!strict
-- Specs for unboxing the shop (design/shop-unbox.md ✅ 5, 8, 14).
local Unbox = require("../src/shared/Core/Unbox")
local C = require("../src/shared/Config/GameConfig")
local L = require("../src/shared/Config/Layout")

local cfg = C.Unbox :: any
local spec = L.Shop.BoxPile :: any

return {
	["clicks follow the box size: small 6, mid 10, big 14"] = function()
		assert(Unbox.need(cfg, "Fridge") == 14 and Unbox.need(cfg, "Table3") == 14)
		assert(Unbox.need(cfg, "Grill1") == 10 and Unbox.need(cfg, "Counter2") == 10)
		assert(Unbox.need(cfg, "LuckyCat") == 6 and Unbox.need(cfg, "Board") == 6)
	end,
	["every box has a front sticker"] = function()
		assert(Unbox.sticker(cfg, "Grill1") == "Cook" and Unbox.sticker(cfg, "Table2") == "Table")
		assert(Unbox.sticker(cfg, "Fridge") == "Fridge" and Unbox.sticker(cfg, "Sink") == "Wash")
		assert(Unbox.sticker(cfg, "LuckyCat") == "Decor")
	end,
	["essentials left counts only what is not in the shop"] = function()
		assert(Unbox.left(cfg, {}) == 5)
		assert(Unbox.left(cfg, { Fridge = { 0, 0 }, Sink = { 0, 0 }, Trash = { 0, 0 } }) == 3)
	end,
	["the pile stacks big boxes first and never puts two in one place"] = function()
		local ids = { "LuckyCat", "Fridge", "Board" }
		for i = 1, 10 do
			table.insert(ids, `Table{i}`)
		end
		local at = Unbox.pile(cfg, spec, ids)
		local seen = {}
		for _, id in ids do
			local p = at[id]
			assert(p, id)
			local key = `{p[1]},{p[2]},{p[3]}`
			assert(not seen[key], key)
			seen[key] = true
			assert(math.abs(p[4]) <= spec.Yaw)
		end
		assert(at.Fridge[3] == 0, "big boxes are at the bottom")
		assert(at.LuckyCat[3] > 0, "the small ones sit on top")
	end,
	["clicks past the limit in one second are ignored"] = function()
		local t = {}
		for i = 1, 5 do
			assert(Unbox.allow(t, i * 0.01, 5))
		end
		assert(not Unbox.allow(t, 0.2, 5))
		assert(Unbox.allow(t, 1.5, 5), "a second later it counts again")
	end,
}
