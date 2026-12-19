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
	Spawn = { -62, 1, 48 },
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
	CustomerDoor = { -82.5, 3, 44 },
	-- tonight's menu, black chalkboard on the kitchen side of the hatch wall, facing +X, left of the hatch
	ForecastBoard = { -55.9, 11.2, -18 }, -- its bottom (8.45) clears the counters and the sink under it
	ForecastBoardSize = { 9, 5.5, 0.4 },
	ReadyBell = { -12, 2, 22 },
	-- the play-size shop and what the player may arrange in it: the long Thai timber pavilion (user 2026-12-16, prompt 49 B),
	-- plan C: dining on the left, the kitchen along the right side (refs/shop/plan-C.png). Looks in Config/ShopLook.
	Shop = {
		-- world studs: {x0, z0, x1, z1}; walls are planks 2 wide, so every gap edge is an even number of studs along its wall
		Build = {
			Deck = { -110.5, -33, -14.5, 33 }, -- top at FloorY
			Steps = { -90.5, -74.5 }, -- gap in the front rail, customers come up here
			Kitchen = { -56.5, -31, -16.5, 31 }, -- wall lines
			Door = { 17, 27, 11.7 }, -- z0, z1, top: from the dining floor
			Hatch = { -11, 13, 6.3, 10.7 }, -- z0, z1, sill, top: the pass shelf (Pass) sits on the sill
			BackDoor = { -32.5, -20.5, 11.7 }, -- x0, x1, top: into the storeroom (Config.StoreroomLook)
			Windows = {
				Right = { { -15, -3 }, { 3, 15 } },
				Front = { { -48.5, -38.5 }, { -34.5, -24.5 } },
			},
			Posts = { -109.5, -91.5, -73.5, -57.5 }, -- x along the front and the back
			PostsZ = { -16, 0, 16 }, -- z along the left side
			Lamps = { -- x, z
				Dining = { x = { -101.5, -84.5, -67.5 }, z = { -24, -8, 8, 24 } },
				Kitchen = { x = { -47, -27 }, z = { -20, 0, 20 } },
			},
			Pots = {
				{ -110.5, 35.5 },
				{ -92.2, 35.5 },
				{ -72.8, 35.5 },
				{ -57.5, 35.5 },
				{ -113, 0 },
			}, -- x, z: plants on the sand
		},
		FloorY = 2.7, -- deck top
		Cell = 1, -- arrange grid, studs; also the walk grid (a walkable cell keeps 1 cell clear all round)
		Zones = { -- {x0, z0, x1, z1} inside the walls, posts and rails
			Kitchen = { { -56, -30.6, -16.9, 30.6 } },
			Dining = { { -108.5, -31, -56.8, 31 } },
		},
		Entries = { Kitchen = { -54.1, 22 }, Dining = { -82.5, 29.5 } }, -- kitchen door, top of the front steps
		-- must stay reachable from the entry: hatch and back door (kitchen); kitchen door, hatch, host stand (dining)
		Keep = {
			Kitchen = { { -54.1, -5 }, { -26.5, -28.8 } },
			Dining = { { -58.8, 22 }, { -58.8, -5 }, { -93, 26 } },
		},
		Blockers = { Dining = { { -95, 27.25, -91, 31 } } }, -- host stand
		-- the host stand: "จัดร้าน" prompt to start; clicking it while arranging finishes
		Host = { -93, 4.6, 29 },
		HostSize = { 3.6, 3.8, 2.7 },
		-- the unbox pile on the sand below the front rail, morning only (shop-unbox.md): clicking it starts arranging.
		-- Inside, every free spot near the host stand is a table's default footprint, so it sits outside the zones.
		HostPileAt = { -99.5, 0, 36.5 }, -- x, ground y, z: west of the front steps and the potted plant (x -92.4)
		-- the pile's cells: Cols x Rows on the sand, Step studs apart, boxes stacked in each (Core.Unbox.pile);
		-- the stickers face the beach (+z) with a little Yaw wobble (✅ 4 "ซ้อนมั่วๆ")
		BoxPile = { Cols = 4, Rows = 2, Step = 3.1, Yaw = 12, Height = 2.46 }, -- Height: the ShopBox with its sticker (2.44 tall at most at scale 1) + a 0.02 gap
		-- serving hatch shelf: plates wait here for whoever serves
		Pass = { x = -56.5, y = 7.1, z0 = -9, dz = 3.4 },
		-- kind -> footprint {w, d} studs (a table's footprint covers its seated guests) and the zone it may stand in
		Sizes = {
			Table = { 12, 12 },
			Grill = { 6, 4 }, -- the Grill model, 5.45 x 3.47
			Wok = { 4, 4 }, -- the WokStove model, 3.91 x 3.2
			Pot = { 4, 4 }, -- the same stove with the soup pot on it
			Trash = { 3, 3 },
			Fridge = { 5, 5 }, -- the two-door Fridge model, 4.14 x 4.81
			LuckyCat = { 3, 3 }, -- the waving cat on its stand (approved design/refs/greet/luckycat-A.jpg)
			-- a bare counter (GDD ✅ "ช่องวางบนโต๊ะ"): the Counter model is 7.3 long, so 8 wide: two side by side never run into each other
			Counter = { 8, 4 },
			-- the gear stands in a counter's spot (Tops): its footprint is the spot, for the arrange ghost and its prompt box
			Board = { 3.6, 4 }, -- skewer the prawns
			PlateStation = { 3.6, 4 }, -- the cooked skewer goes onto a plate
			RiceCooker = { 3.6, 4 }, -- steamed rice onto its own plate
			DipStation = { 3.6, 4 }, -- the seafood dip's pot (prompt 79)
			DipBlender = { 3.6, 4 }, -- its blender, a piece of its own
			SpiceRack = { 3.6, 4 }, -- the condiments
			-- the plates (GDD 6)
			Sink = { 8, 4 },
			PlateShelf = { 4, 3 },
			DirtyRack = { 4, 3 },
			-- decorations (GameConfig.Decor, prompt 52); no ZoneOf entry, so they stand in any zone
			DecorCoconutPalm = { 3, 3 },
			DecorGlassFloats = { 2, 2 },
			DecorOarNet = { 4, 1 },
			DecorShellJar = { 1, 1 },
			DecorRopeLantern = { 3, 3 },
			DecorLongtail = { 4, 3 },
			DecorFrangipani = { 3, 3 },
			DecorFishMobile = { 2, 2 },
			DecorTeakPanel = { 4, 1 },
			DecorOrchidVase = { 1, 1 },
			DecorWaterJar = { 3, 3 },
			DecorBench = { 4, 3 },
			DecorBirdOfParadise = { 3, 3 },
			DecorOrchidBasket = { 2, 2 },
			DecorFernWall = { 4, 1 },
			DecorCactus = { 1, 1 },
			DecorLotusBowl = { 3, 3 },
			DecorArch = { 4, 3 },
		},
		DecorStart = { -82.5, 16, 0 }, -- a newly bought decoration tries here first (inside the front steps), then the nearest free spot
		ZoneOf = {
			Table = "Dining",
			Grill = "Kitchen",
			Wok = "Kitchen",
			Pot = "Kitchen",
			Trash = "Kitchen",
			Fridge = "Kitchen",
			LuckyCat = "Kitchen", -- it tells the cook guests have come in, so it stands where the cook looks
			Counter = "Kitchen",
			Sink = "Kitchen",
			PlateShelf = "Kitchen",
			DirtyRack = "Kitchen",
		},
		-- warm PointLight in every lantern panel (LT boxes wider than MinSize): the roof keeps the sky out
		Lamp = { Range = 18, Brightness = 1.8, MinSize = 0.4, Color = { 255, 205, 130 } },
		TableScale = 1.2, -- ShopTable model scale (GDD ✅)
		-- where each item starts: { x, z, rot } (rot = quarter turns)
		Default = {
			Table1 = { -101.5, 22, 0 }, -- either side of the front steps
			Table2 = { -67.5, 24, 0 },
			Table3 = { -84.5, 8, 0 },
			Table4 = { -67.5, 8, 0 }, -- an aisle to the hatch and the kitchen door
			Table5 = { -101.5, 6, 0 },
			Table6 = { -84.5, -8, 0 },
			Table7 = { -101.5, -9, 0 },
			Table8 = { -67.5, -24, 0 },
			Table9 = { -84.5, -24, 0 },
			Table10 = { -101.5, -24, 0 },
			-- kitchen: back wall = prep, an island facing the hatch = fire, the plates under the hatch. The right side stays
			-- free for more, the back left corner for the plates' wash. Only a starting point, the player moves everything
			Fridge = { -50, -28, 2 }, -- doors to the room
			-- bare counters: their front to the room (user 2026-12-15 "โต๊ะหันกลับด้าน"); Counter5 comes with the spice rack
			Counter1 = { -43.5, -28.6, 2 },
			Counter2 = { -35.5, -28.6, 2 },
			Counter3 = { -19.5, -18, 3 }, -- the free right wall of the kitchen
			Counter4 = { -54, 8.6, 3 }, -- under the hatch, right of the waiting plates
			Counter5 = { -38, -10, 1 }, -- beside the wok
			-- the gear (Tops): a point, not a spot; it takes the free counter spot nearest it
			RiceCooker = { -43.5, -28.6 },
			Board = { -35.5, -28.6 },
			DipStation = { -19.5, -16 },
			DipBlender = { -19.5, -20 },
			PlateStation = { -54, 8.6 },
			SpiceRack = { -38, -12 }, -- the end nearest the wok
			-- the plates' wash, back left corner
			Sink = { -54, -21.5, 3 },
			DirtyRack = { -54.5, -15.5, 3 },
			PlateShelf = { -54.5, -11.5, 3 },
			Trash = { -54.4, 14.6, 3 }, -- between the hatch and the kitchen door
			Wok = { -38, -16, 1 }, -- knobs to the hatch
			Pot = { -38, -4, 1 },
			Grill1 = { -38, 1.3, 1 },
			Grill2 = { -38, 7.4, 1 },
			Grill3 = { -38, 13.5, 1 },
			Grill4 = { -38, 19.6, 1 },
			-- over the island, where the cook sees it from the fire
			LuckyCat = { -32, 0, 1 },
		},
		Lab = { -46, 2.7, 0 }, -- Studio only: where the kitchen lab puts the cook (middle of the room)
		-- the condiment rack (Core.Rack): how far it slides along its counter from the middle, how far back it stands; from the
		-- stove it is reached this far sideways and front to back (middle to middle)
		Rack = { Slide = 0, Back = 1.1, Reach = 5, Deep = 1.5 }, -- Slide 0: it stands in its counter spot (Tops)
		-- counter spots (GDD ✅ "ช่องวางบนโต๊ะ"): bare counters (CountersBase, one more with the spice rack), each with a spot at
		-- these offsets along its length; the gear (Tops) stands in any free spot. A dropped piece takes the free spot within
		-- SpotReach studs of the pointer
		CountersBase = 4,
		CounterSpots = { -1.8, 1.8 },
		SpotReach = 4,
		Tops = {
			Board = true,
			PlateStation = true,
			RiceCooker = true,
			DipStation = true,
			DipBlender = true,
			SpiceRack = true,
		},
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
	-- the morning shop: one long cart (models/longcart.py) under the row, each slot's price card stands on its deck
	ShopRow = {
		x0 = -110,
		y = 2,
		z = -50,
		dx = 5,
		CartDown = 1.5,
		-- invisible box that stops players walking through the cart (stool to handle tips, ground to deck): its middle
		-- from the cart's pivot on world axes, and its size (measured on models/longcart.py, 2026-12-16)
		CartBumpAt = { 0, 1.5, -0.4 },
		CartBump = { 27.5, 4, 6 },
		-- the card stands to the right of what it prices, seen from the front (prompt 56 picture)
		CardFoot = { 1.5, 1.87, 1.2 },
		-- what is for sale: long side along the cart, scaled to fit W x D studs (at most Max times its size), its middle
		-- At { x, z } studs from the slot middle on the deck
		GoodsW = 3.0,
		GoodsD = 2.6,
		GoodsMax = 1.6,
		GoodsAt = { -0.7, -0.8 },
	},
	Market = {
		x = -125,
		y = 2,
		z0 = -6,
		dz = 4,
		-- the fresh market stall (models/freshmarket.py, prompt 61): one long counter, its front facing +X (the road),
		-- 13 slots of dz studs, the seafood at the z0 end. Heights are studs above Ground; x offsets from x, toward the front
		Ground = 0.5,
		Top = 3.38, -- greens and dry goods stand in the woven basket of their slot
		SeaTop = 3.76, -- seafood stands on the ice in its tray
		Veg = 10, -- the first Veg slots are the counter, the rest the seafood table (alphabetical: seafood last)
		-- what is for sale, scaled to fit W x D studs (at most Max times its size), at GoodsAt { x, z } from the slot
		GoodsW = 2.0,
		GoodsD = 1.6,
		GoodsMax = 1.6,
		GoodsAt = { 0.58, 0.6 },
		CardAt = { 1.2, -1.2 }, -- its price card, at the counter's front edge right of the goods (seen from the road)
	},
	Garden = { x0 = -160, z0 = -20, dx = 8, dz = 10, cols = 2, y = 0.5 },
}
