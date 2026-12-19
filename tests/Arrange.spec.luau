--!strict
-- Specs for arranging the shop (GDD ✅: kitchen gear only in the kitchen, tables only outside it,
-- decor anywhere, and nobody may wall off a table or a door).
local Arrange = require("../src/shared/Core/Arrange")
local L = require("../src/shared/Config/Layout")

local spec = L.Shop :: any

local function item(id: string, x: number, z: number, rot: number?): Arrange.Item
	return { id = id, kind = Arrange.kindOf(id), x = x, z = z, rot = rot or 0 }
end

local function defaults(): { Arrange.Item }
	local out = {}
	for id, d in spec.Default do
		if not spec.Tops[id] then -- the gear stands in a counter spot, not on the floor
			table.insert(out, item(id, d[1], d[2], d[3]))
		end
	end
	return out
end

-- a small two-zone shop: dining 0..40 x 0..30, kitchen 0..40 x -15..0, entries on the far sides
local mini = {
	Cell = 1,
	Zones = { Dining = { { 0, 0, 40, 30 } }, Kitchen = { { 0, -15, 40, 0 } } },
	Entries = { Dining = { 20, 28 }, Kitchen = { 20, -2 } },
	Keep = {},
	Blockers = {},
	Sizes = { Table = { 8, 8 }, Grill = { 3, 3 }, Plant = { 2, 2 }, Wall = { 40, 4 } },
	ZoneOf = { Table = "Dining", Grill = "Kitchen", Plant = "Any", Wall = "Dining" },
} :: any

return {
	["every default spot in the real shop is allowed, all items at once"] = function()
		local all = defaults()
		for _, it in all do
			local ok, why = Arrange.check(spec, all, it)
			assert(ok, `{it.id} default refused: {why}`)
		end
	end,

	["a table cannot go in the kitchen and a grill cannot go in the dining room"] = function()
		local ok, why = Arrange.check(mini, {}, item("Table1", 20, -7))
		assert(not ok and why == "zone")
		ok, why = Arrange.check(mini, {}, item("Grill1", 20, 15))
		assert(not ok and why == "zone")
		assert((Arrange.check(mini, {}, item("Grill1", 20, -7))))
		assert((Arrange.check(mini, {}, item("Table1", 20, 15))))
	end,

	["decor may stand in either zone"] = function()
		assert(Arrange.zoneFor(mini, item("Plant1", 20, 15)) == "Dining")
		assert(Arrange.zoneFor(mini, item("Plant1", 20, -7)) == "Kitchen")
	end,

	["a footprint hanging over the zone edge is refused"] = function()
		local ok, why = Arrange.check(mini, {}, item("Table1", 2, 15)) -- 8 wide at x=2 -> -2..6
		assert(not ok and why == "zone")
	end,

	["two items may touch but not overlap"] = function()
		local t1 = item("Table1", 10, 15)
		assert((Arrange.check(mini, { t1 }, item("Table2", 18, 15)))) -- edges meet at x=14
		local ok, why = Arrange.check(mini, { t1 }, item("Table2", 17, 15))
		assert(not ok and why == "overlap")
	end,

	["moving an item onto its own old spot is not an overlap with itself"] = function()
		local t1 = item("Table1", 10, 15)
		assert((Arrange.check(mini, { t1 }, item("Table1", 11, 15))))
	end,

	["a row of items walling off the entry is refused"] = function()
		-- a 40-wide wall across the dining room cuts the far tables off from the door at z=28
		local far = item("Table1", 20, 5)
		local ok, why = Arrange.check(mini, { far }, item("Wall1", 20, 20))
		assert(not ok and why == "blocked")
	end,

	["a counter fits turned sideways in the middle of the kitchen"] = function()
		local ok, why = Arrange.check(spec, {}, item("Counter1", -48, -17, 1))
		assert(ok, `refused: {why}`)
	end,

	["a quarter turn swaps width and depth"] = function()
		local x0, z0, x1, z1 = Arrange.rect(spec, item("Counter1", 0, 0, 1))
		assert(x1 - x0 == 4 and z1 - z0 == 8)
	end,

	["the walk route goes round a table, never through it"] = function()
		local t = item("Table1", 20, 15)
		local route = Arrange.path(mini, { t }, "Dining", 20, 28, 20, 2)
		assert(#route >= 4, "no route")
		local x0, z0, x1, z1 = Arrange.rect(mini, t)
		for i = 1, #route - 2, 2 do -- every corner but the final target stays off the footprint
			local x, z = route[i], route[i + 1]
			assert(not (x > x0 and x < x1 and z > z0 and z < z1), `corner {x},{z} inside the table`)
		end
		assert(route[#route - 1] == 20 and route[#route] == 2)
	end,

	["a newly unlocked item finds a free spot when its default is taken"] = function()
		local t1 = item("Table1", 20, 15)
		local x, z = Arrange.findSpot(mini, { t1 }, item("Table2", 20, 15))
		assert(x and z, "no spot")
		assert((Arrange.check(mini, { t1 }, item("Table2", x :: number, z :: number))))
	end,

	["gear takes the free counter spot nearest it, and moves with its counter"] = function()
		local offs = { -1.8, 1.8 }
		local map: { [string]: { number } } = { Counter1 = { 10, 0, 0 }, Counter2 = { 30, 0, 1 } }
		local a = Arrange.freeSpot(offs, map, 7, 0) :: { number }
		assert(a[1] == 8.2 and a[2] == 0 and a[4] == 1 and a[5] == 1, "nearest spot")
		map.Board = a
		local b = Arrange.freeSpot(offs, map, 7, 0) :: { number }
		assert(b[4] == 1 and b[5] == 2, "the taken spot is skipped")
		map.Rice = b
		assert(
			Arrange.freeSpot(offs, map, 10, 0, nil, 4) == nil,
			"counter 1 full, counter 2 out of reach"
		)
		assert(
			(Arrange.freeSpot(offs, map, 10, 0, "Board", 4) :: { number })[5] == 1,
			"its own spot stays free to it"
		)
		assert(#Arrange.fromLayout(map) == 2, "gear is not a floor item")
		map.Counter1 = { 10, 5, 0 }
		assert(Arrange.settle(offs, map) and map.Board[2] == 5, "moved along with its counter")
		map.Counter1 = nil
		assert(
			Arrange.settle(offs, map) and map.Board == nil and map.Rice == nil,
			"gone with its counter"
		)
	end,
}
