--!strict
-- Blockout layout: every position in the placeholder map, as {x, y, z} studs.
-- Land is x < 0, sea is x > 0, the water surface is y = 0.
-- Section 3 replaces the look; services keep reading their anchors from here.

return {
	Spawn = { -30, 1, 46 },
	Land = { center = { -110, -2, 0 }, size = { 220, 4, 240 } },
	Sea = {
		minX = 0,
		maxX = 240,
		minZ = -120,
		maxZ = 120,
		bottom = -130,
		-- sea floor steps: { fromX, toX, floorY }
		floors = { { 0, 80, -25 }, { 80, 160, -65 }, { 160, 240, -115 } },
	},
	Boat = { 40, 1, 0 },
	Buoy = { 110, -28, 20 },
	FishBoxes = {
		Shallow = { min = { 10, -20, -60 }, max = { 75, -5, 60 } },
		Reef = { min = { 90, -58, -60 }, max = { 155, -32, 60 } },
	},
	CustomerDoor = { -55, 3, 40 },
	-- tonight's menu, black chalkboard on the kitchen side of the hatch wall (face z -9.27), above the stations
	ForecastBoard = { -26, 8.6, -9.5 },
	ForecastBoardSize = { 9, 5.5, 0.4 },
	ReadyBell = { -12, 2, 22 },
	-- the play-size shop (Shop5FullK, Thai pavilion with a closed kitchen) and what the player may arrange in it.
	-- Model metres (x, y) map to world studs as (Origin.x + 4.5x, Origin.z - 4.5y): turned 180° so the front faces +Z.
	Shop = {
		Model = "Shop5FullK",
		Origin = { -55, 0, 0 },
		FloorY = 2.7, -- deck top
		Cell = 1, -- arrange grid, studs; also the walk grid (a walkable cell keeps 1 cell clear all round)
		Zones = { -- {x0, z0, x1, z1} inside the walls, posts and rails
			Kitchen = { { -59.3, -26.8, -17, -9.2 } }, -- 17.6 deep: the 14-stud fridge turns
			Dining = { { -92.5, -8.8, -16.8, 27.4 }, { -92.5, -27.4, -59.7, -8.8 } },
		},
		Entries = { Kitchen = { -54.1, -10.5 }, Dining = { -55, 26 } }, -- kitchen door, top of the front steps
		-- must stay reachable from the entry: hatch and back door (kitchen); kitchen door, hatch, host stand (dining)
		Keep = {
			Kitchen = { { -39.25, -10.5 }, { -26.65, -25.3 } },
			Dining = { { -54.1, -7 }, { -39.25, -7 }, { -45.5, 25 } },
		},
		Blockers = { Dining = { { -43, 23.5, -39, 27 } } }, -- host stand
		-- the host stand: "จัดร้าน" prompt to start; clicking it while arranging finishes
		Host = { -41.05, 4.6, 25.2 },
		HostSize = { 3.6, 3.8, 2.7 },
		-- serving hatch shelf: plates wait here for whoever serves
		Pass = { x0 = -44.3, dx = 3.4, y = 7.1, z = -9 },
		-- kind -> footprint {w, d} studs (a table's footprint covers its seated guests) and the zone it may stand in
		Sizes = {
			Table = { 12, 12 },
			Grill = { 3, 3 },
			Wok = { 3, 3 },
			Trash = { 3, 3 },
			Fridge = { 14, 7 },
		},
		ZoneOf = {
			Table = "Dining",
			Grill = "Kitchen",
			Wok = "Kitchen",
			Trash = "Kitchen",
			Fridge = "Kitchen",
		},
		-- warm PointLight in every lantern panel (LT boxes wider than MinSize): the roof keeps the sky out
		Lamp = { Range = 18, Brightness = 1.8, MinSize = 0.4, Color = { 255, 205, 130 } },
		TableScale = 1.2, -- ShopTable model scale (GDD ✅)
		FridgeGap = 3.5, -- crate spacing in the 4 x 2 fridge
		-- where each item starts: { x, z, rot } (rot = quarter turns)
		Default = {
			Table1 = { -72, 17, 0 },
			Table2 = { -38, 17, 0 },
			Table3 = { -86, 17, 0 },
			Table4 = { -24, 17, 0 },
			Table5 = { -72, -1, 0 },
			Table6 = { -24, -1, 0 }, -- the hatch and kitchen door stay clear between these
			Table7 = { -86, -1, 0 },
			Table8 = { -86, -20, 0 },
			Table9 = { -72, -20, 0 },
			Table10 = { -55, 17, 0 }, -- on the runner, aisles either side
			Fridge = { -51, -23, 0 },
			Grill1 = { -41, -25, 0 },
			Grill2 = { -37.5, -25, 0 },
			Grill3 = { -34, -25, 0 },
			Grill4 = { -19, -25, 0 },
			Wok = { -19, -20, 0 },
			Trash = { -19, -15.5, 0 },
		},
	},
	-- morning shop: catalogue counters along a row
	ShopRow = { x0 = -110, y = 2, z = -50, dx = 5 },
	Market = { x = -125, y = 2, z0 = -6, dz = 6 },
	Garden = { x0 = -160, z0 = -20, dx = 8, dz = 10, cols = 2, y = 0.5 },
	Sign = { -40, 10, 40 },
}
