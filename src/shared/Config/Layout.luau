--!strict
-- Blockout layout: every position in the placeholder map, as {x, y, z} studs.
-- Land is x < 0, sea is x > 0, the water surface is y = 0.
-- Section 3 replaces the look; services keep reading their anchors from here.

local Sea = {
	minX = 0,
	maxX = 240,
	minZ = -120,
	maxZ = 120,
	bottom = -130,
	-- sea floor steps: { fromX, toX, floorY }
	floors = { { 0, 80, -25 }, { 80, 160, -65 }, { 160, 240, -115 } },
}

return {
	Spawn = { -30, 1, 46 },
	Land = { center = { -110, -2, 0 }, size = { 220, 4, 240 } },
	Sea = Sea,
	-- the bay beach (layout A, GDD 11: the shoreline bows in toward the land in the middle, the pier stands out
	-- from the middle of the bay beside the shop). Terrain sand written voxel by voxel; shape in Core/Beach.
	Beach = {
		ShoreMid = 12, -- x of the water line at z = 0 (the middle of the bay)
		ShoreEnd = 34, -- x of the water line at z = ZMin / ZMax
		ZMin = Sea.minZ,
		ZMax = Sea.maxZ,
		LandX = -16, -- where the terrain beach starts (the Land part ends at x = 0, top y = 0)
		MaxX = 80, -- where the written region ends (the first sea floor step)
		Top = 8, -- written region top y (above the highest sand)
		Bottom = Sea.bottom - 2, -- written region bottom y (on the 4-stud grid)
		DryTop = 0.5, -- sand height at LandX
		WetTop = 0.15, -- sand height WetBand studs before the water line
		WetBand = 4,
		LagoonFloor = -10, -- reached LagoonAt studs past the water line
		LagoonAt = 20,
		SeaFloor = Sea.floors[1][3], -- blends into the shallow sea floor over SeaBlend studs past the lagoon
		SeaBlend = 24,
		Noise = { Scale = 18, Seed = 2.7, Amp = 0.6 }, -- ripples on the wet and underwater sand
		Res = 4, -- terrain voxel size
		-- a partial voxel resting on a full one shows its surface Lift studs above bottom + Res * occupancy
		Lift = 2,
		RowsPerYield = 4, -- task.wait() every this many x rows while building the voxel grid
		-- sand bank from the beach up to the shore end of the pier deck: no stairs, no jump
		Ramp = {
			Top = 3.9, -- just under the planks (deck top 4.5): the last 0.6 is a normal step
			FromX = -8, -- where it starts rising (at DryTop)
			HalfWidth = 5, -- full height within |z| <= HalfWidth, fading out over Fade studs
			Fade = 4,
			Flat = 2, -- studs of flat bank under the deck past its shore end
			Blend = 5, -- then down into the beach over this many studs
		},
	},
	-- the long pier (models/pierlong.py, stud model, approved 2026-12-12; the short `Pier` it replaced stays in
	-- Shared.Models) and the long-tail boat moored beside its lower landing. Model metres map to world studs as
	-- (Root.x - 4.5x, 4.5z, 4.5y). Neither model carries Collide data: invisible walk boxes (top = plank top) walk.
	Pier = {
		Model = "PierLong",
		Root = { 35.5, 0, 0 },
		Deck = { 8.5, 62.5, -5.4, 5.4, 4.5 }, -- x0, x1, z0, z1, top
		Landing = { 52.15, 60.25, -10.35, -5.58, 2.25 }, -- the lower landing on the -z side near the sea end
		CollideThick = 0.6,
		Boat = {
			Model = "LongtailBoat",
			Clip = "Bob", -- its idle (rocking on the water) is called Bob, not Idle
			Centre = { 58.4, -14.5 }, -- x, z of its bounding box: along the pier by the landing, in deep water
			Yaw = 90, -- degrees: turned to run along the pier
			-- the boat hold (deposit prompt + hanging sign): invisible anchor box over the hull, centre y and size
			HoldY = 1.5,
			HoldSize = { 14, 1, 5 },
		},
	},
	-- where a diver comes back up (dive start, oxygen blackout): on the pier deck by the boat
	Boat = { 56, 4.5, -2.5 },
	Buoy = { 110, -28, 20 },
	FishBoxes = {
		Shallow = { min = { 10, -20, -60 }, max = { 75, -5, 60 } },
		Reef = { min = { 90, -58, -60 }, max = { 155, -32, 60 } },
	},
	CustomerDoor = { -55, 3, 40 },
	-- tonight's menu, black chalkboard on the kitchen side of the hatch wall (face z -6.8), above the stations
	ForecastBoard = { -26, 8.6, -7.0 },
	ForecastBoardSize = { 9, 5.5, 0.4 },
	ReadyBell = { -12, 2, 22 },
	-- the play-size shop and what the player may arrange in it.
	-- Greybox for now (user 2026-12-15 "ทำเป็น greybox ไปก่อนจะได้เปลี่ยนทีเดียว"): plain floor, rails, roof and the
	-- kitchen room of layout A (48 x 20) in the same place as the Thai pavilion Shop5FullK, which comes back in one go
	-- with the shop redesign (HANDOFF TODO). Set Model = "Shop5FullK" to use the pavilion again (its kitchen is
	-- the old 42 x 17.6). Model metres (x, y) map to world studs as (Origin.x + 4.5x, Origin.z - 4.5y).
	Shop = {
		Model = nil :: string?,
		Origin = { -55, 0, 0 },
		-- greybox, world studs: {x0, z0, x1, z1}; heights are world y
		Greybox = {
			Deck = { -95.5, -29.25, -14.5, 29.25 }, -- top at FloorY
			Roof = 18, -- underside
			Rail = 2.9, -- height above the deck
			Wall = 0.5, -- thickness
			FrontSteps = { -64.9, -45.1 }, -- gap in the front rail (z 29.25), customers come up here
			BackSteps = { -32.5, -20.8 }, -- gap in the back rail (z -29.25), out to the garden
			StepRise = 0.675,
			StepRun = 1.2,
			Kitchen = { -65.125, -27, -16.75, -6.525 }, -- wall lines
			Door = { -57.7, -50.5, 11.7 }, -- x0, x1, top: from the dining floor
			Hatch = { -46, -32.5, 6.3, 10.35 }, -- x0, x1, sill, top: the pass shelf (Pass) sits on the sill
			BackDoor = { -32.5, -20.8, 11.7 },
			LampY = 15,
			Lamps = { -- x, z: the pavilion's lantern rows
				{ -84.25, 17.1 },
				{ -64.9, 17.1 },
				{ -45.1, 17.1 },
				{ -25.75, 17.1 },
				{ -84.25, 3.6 },
				{ -64.9, 3.6 },
				{ -45.1, 3.6 },
				{ -25.75, 3.6 },
				{ -84.25, -17 },
				{ -56, -17 },
				{ -42, -17 },
				{ -28, -17 },
			},
		},
		FloorY = 2.7, -- deck top
		Cell = 1, -- arrange grid, studs; also the walk grid (a walkable cell keeps 1 cell clear all round)
		Zones = { -- {x0, z0, x1, z1} inside the walls, posts and rails
			-- layout A, 48 x 20 (design/kitchen-steps.md): front wall z -6.5, left wall x -65.1
			Kitchen = { { -64.9, -26.8, -17, -6.7 } },
			Dining = { { -92.5, -6.3, -16.8, 27.4 }, { -92.5, -27.4, -65.3, -6.3 } },
		},
		Entries = { Kitchen = { -54.1, -8 }, Dining = { -55, 26 } }, -- kitchen door, top of the front steps
		-- must stay reachable from the entry: hatch and back door (kitchen); kitchen door, hatch, host stand (dining)
		Keep = {
			Kitchen = { { -39.25, -8 }, { -26.65, -25.3 } },
			Dining = { { -54.1, -4.5 }, { -39.25, -4.5 }, { -45.5, 25 } },
		},
		Blockers = { Dining = { { -43, 23.5, -39, 27 } } }, -- host stand
		-- the host stand: "จัดร้าน" prompt to start; clicking it while arranging finishes
		Host = { -41.05, 4.6, 25.2 },
		HostSize = { 3.6, 3.8, 2.7 },
		-- serving hatch shelf: plates wait here for whoever serves
		Pass = { x0 = -44.3, dx = 3.4, y = 7.1, z = -6.525 },
		-- kind -> footprint {w, d} studs (a table's footprint covers its seated guests) and the zone it may stand in
		Sizes = {
			Table = { 12, 12 },
			Grill = { 6, 4 }, -- the Grill model, 5.45 x 3.47
			Wok = { 4, 4 }, -- the WokStove model, 3.91 x 3.2
			Pot = { 4, 4 }, -- the same stove with the soup pot on it
			Trash = { 3, 3 },
			Fridge = { 5, 5 }, -- the two-door Fridge model, 4.14 x 4.81
			LuckyCat = { 3, 3 }, -- the waving cat on its stand (approved design/refs/greet/luckycat-A.jpg)
			-- grilled prawns (design/kitchen-port.md): each comes on its own counter until counter tops can be arranged
			Board = { 7, 4 }, -- skewer the prawns
			PlateStation = { 7, 4 }, -- the cooked skewer goes onto a plate
			RiceCooker = { 7, 4 }, -- steamed rice onto its own plate
			SpiceRack = { 7, 4 }, -- the condiments, on their own counter
		},
		ZoneOf = {
			Table = "Dining",
			Grill = "Kitchen",
			Wok = "Kitchen",
			Pot = "Kitchen",
			Trash = "Kitchen",
			Fridge = "Kitchen",
			LuckyCat = "Kitchen", -- it tells the cook guests have come in, so it stands where the cook looks
			Board = "Kitchen",
			PlateStation = "Kitchen",
			RiceCooker = "Kitchen",
			SpiceRack = "Kitchen",
		},
		-- warm PointLight in every lantern panel (LT boxes wider than MinSize): the roof keeps the sky out
		Lamp = { Range = 18, Brightness = 1.8, MinSize = 0.4, Color = { 255, 205, 130 } },
		TableScale = 1.2, -- ShopTable model scale (GDD ✅)
		-- where each item starts: { x, z, rot } (rot = quarter turns)
		Default = {
			Table1 = { -72, 17, 0 },
			Table2 = { -38, 17, 0 },
			Table3 = { -86, 17, 0 },
			Table4 = { -24, 17, 0 },
			Table5 = { -72, -1, 0 },
			Table6 = { -24, 0, 0 }, -- the hatch and kitchen door stay clear between these
			Table7 = { -86, -1, 0 },
			Table8 = { -86, -20, 0 },
			Table9 = { -72, -20, 0 },
			Table10 = { -55, 17, 0 }, -- on the runner, aisles either side
			-- kitchen, layout A (design/kitchen-steps.md): back row = prep (fridge, board), front row by the hatch = fire and
			-- plates; only a starting point, the player moves everything
			Fridge = { -61, -23.5, 2 }, -- doors to the room
			Board = { -48, -24.8, 2 }, -- the counter's front to the room (user 2026-12-15 "โต๊ะหันกลับด้าน")
			PlateStation = { -29, -8.8, 0 }, -- right of the hatch
			RiceCooker = { -55, -24.8, 2 }, -- between the fridge and the board
			Grill1 = { -22, -8.8, 0 },
			Grill2 = { -19.1, -14, 1 }, -- along the right wall
			Grill3 = { -19.1, -20.5, 1 },
			Grill4 = { -61.5, -8.8, 0 }, -- left of the kitchen door
			Wok = { -42.4, -24.7, 2 }, -- knobs to the room, like the board beside it
			SpiceRack = { -36.8, -24.8, 2 }, -- right of the wok, in its reach
			Pot = { -31.2, -24.7, 2 }, -- right of the rack; the back door stays clear
			Trash = { -48.3, -8.4, 0 }, -- between the kitchen door and the hatch
			-- in front of the back door, where the cook sees it from the grills
			LuckyCat = { -28, -21, 1 },
		},
		Lab = { -41, 2.7, -16 }, -- Studio only: where the kitchen lab puts the cook (middle of the room)
		-- the condiment rack (Core.Rack): how far it slides along its counter from the middle, how far back it stands; from the
		-- stove it is reached this far sideways and front to back (middle to middle)
		Rack = { Slide = 1.8, Back = 1.1, Reach = 5, Deep = 1.5 },
		CounterTop = 3.72, -- the Counter model's top above the floor (Board, PlateStation stand on it)
		-- stations drawn with their real model: an invisible box of the model's size carries the prompt and collides,
		-- the model stands on the floor at the item's spot (sizes measured from the built models, studs)
		Bodies = {
			CharcoalGrill = { Model = "Grill", Size = { 5.4, 3.6, 3.4 } }, -- the skewer lies on its top
			Wok = { Model = "WokStove", Size = { 3.9, 4.5, 3.2 } },
			Pot = { Model = "WokStove", Size = { 3.9, 4.5, 3.2 } }, -- its wok taken off (KitchenService:_newSlot)
			Trash = { Model = "TrashBin", Size = { 2, 3.3, 1.8 } },
			Fridge = { Model = "Fridge", Size = { 4.1, 6.8, 4.8 } }, -- opens -Z (model front)
		} :: { [string]: { Model: string, Size: { number } } },
	},
	-- morning shop: catalogue counters along a row
	ShopRow = { x0 = -110, y = 2, z = -50, dx = 5 },
	Market = { x = -125, y = 2, z0 = -6, dz = 6 },
	Garden = { x0 = -160, z0 = -20, dx = 8, dz = 10, cols = 2, y = 0.5 },
	Sign = { -40, 10, 40 },
}
