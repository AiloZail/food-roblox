--!strict
-- How the storeroom looks (Lib/Storeroom): studs, the doorway's middle on the floor at 0, the room toward -Z.

local V = Vector3.new
local C = Color3.fromRGB

local Storeroom = {
	Width = 20, -- boards and planks are 2 studs, so no stud is cut
	Depth = 14.5,
	Height = 12,
	Wall = 0.5,
	FloorThick = 2.7, -- down to the sand
	FloorLift = 0.03, -- over the deck it covers
	Board = 2,
	Plank = 2,
	Joints = { 0.3, 0.62, 0.45 },
	Planks = { C(150, 92, 52), C(138, 82, 45), C(160, 100, 58), C(144, 87, 48) },
	Floor = { C(176, 116, 70), C(164, 106, 62), C(184, 124, 77) },
	Post = C(112, 68, 38),

	Rack = V(2.2, 0, -12.7),
	-- each row from the floor up, seen from the door right to left (the rack is turned round); "" = an empty pallet
	Boxes = {
		{ "Paste", "Milk", "", "Garlic" },
		{ "HolyBasil", "Lime", "Chili", "Mushroom" },
		{ "Paste", "Milk", "Lemongrass", "Garlic" },
	} :: { { string } },
	-- from how many pieces in stock each of them is there: the basket (or the open box of milk and paste) shows the first ones
	BoxFrom = { { 1, 1, 0, 9 }, { 5, 5, 5, 5 }, { 5, 5, 5, 5 } },
	Holds = 4, -- pieces a basket shows until it is full
	BoxX = { -4.45, -1.6, 1.6, 4.45 },
	Levels = { 0, 3.4, 6.6 },
	PalletTop = 0.35,
	OpenFloor = 0.95,

	Shelf = V(-8.7, 0, -6.2),
	Baskets = { "Garlic", "Lemongrass", "Mushroom", "Chili", "Lime", "HolyBasil" },
	-- the baskets overlap a little: the middle ones stand 0.02 higher so their rims are not level (z-fighting)
	BasketAt = {
		{ -1.95, 2.6, 0 },
		{ 0, 2.62, 0 },
		{ 1.95, 2.6, 0 },
		{ -1.95, 0.55, -0.6 },
		{ 0, 0.57, -0.6 },
		{ 1.95, 0.55, -0.6 },
	},
	BasketFloor = 0.5,
	BasketWide = 0.85,

	Picture = 1.5,
	PictureY = 0.88,
	PictureZ = -0.98,

	-- heap: {x, y, z, turn, tilt} on the container's inside floor
	Food = {
		Garlic = {
			model = "GarlicPile",
			scale = 1.15,
			heap = { { -0.35, 0, -0.3, 0 }, { 0.35, 0, 0.25, 120 }, { 0, 0.25, 0, 60 } },
		},
		Lemongrass = {
			model = "TomYumBits/stalk",
			scale = 0.95,
			heap = {
				{ -0.35, 0.3, -0.4, 12, 8 },
				{ -0.1, 0.35, -0.4, -6, 8 },
				{ 0.15, 0.3, -0.4, 8, 8 },
				{ 0.4, 0.3, -0.4, -10, 8 },
				{ 0.02, 0.52, -0.4, 22, 8 },
			},
		},
		Mushroom = {
			model = "TomYumBits/whole1",
			scale = 1.6,
			heap = {
				{ -0.4, 0, -0.35, 0 },
				{ 0.2, 0, -0.45, 40 },
				{ 0.45, 0, 0.15, 80 },
				{ -0.1, 0, 0.4, 10 },
				{ -0.5, 0, 0.2, 60 },
				{ 0, 0.3, 0, 30 },
				{ 0.3, 0.25, -0.2, 0 },
			},
		},
		Chili = {
			model = "ChiliPile",
			scale = 0.85,
			heap = { { -0.25, 0, -0.25, 0 }, { 0.25, 0, 0.25, 130 }, { 0, 0.25, 0, 70 } },
		},
		Lime = {
			model = "Limes",
			scale = 0.8,
			heap = {
				{ -0.3, 0, -0.35, 0 },
				{ 0.3, 0, 0.3, 180 },
				{ -0.25, 0, 0.4, 90 },
				{ 0.4, 0, -0.35, 200 },
				{ 0, 0.3, 0, 30 },
			},
		},
		HolyBasil = {
			model = "BasilBunch",
			scale = 0.45,
			heap = { { -0.35, -0.2, -0.3, 0 }, { 0.35, -0.2, -0.2, 120 }, { 0, -0.2, 0.35, 60 } },
		},
		Milk = {
			model = "TomYumBits/can",
			scale = 1,
			heap = { { -0.45, 0, -0.35 }, { 0.1, 0, -0.35 }, { -0.45, 0, 0.3 }, { 0.1, 0, 0.3 } },
		},
		Paste = {
			model = "TomYumBits/jar",
			scale = 1,
			heap = {
				{ -0.42, 0, -0.35 },
				{ 0.42, 0, -0.35 },
				{ -0.42, 0, 0.35 },
				{ 0.42, 0, 0.35 },
			},
		},
	} :: { [string]: { model: string, scale: number, heap: { { number } } } },

	-- turn, tilt, roll in degrees
	Stand = {
		{
			model = "Storeroom/sack",
			item = "Rice",
			from = 1,
			at = V(-8.2, 0, -1.3),
			turn = 0,
			scale = 1,
		},
		{
			model = "Storeroom/sack",
			item = "Rice",
			from = 5,
			at = V(-8.1, 0, -12.9),
			turn = 0,
			scale = 1,
		},
		{
			model = "SaltJar",
			item = "Salt",
			from = 1,
			at = V(-5.9, 0, -13),
			turn = 180,
			scale = 1.8,
		},
		{ model = "FoamCooler", at = V(7.2, 0, -5), turn = 90, scale = 1.25 },
		{
			model = "Snapper",
			item = "SeaBass",
			from = 1,
			at = V(7.2, 1.5, -5),
			turn = 180,
			roll = 90,
			scale = 0.5,
			mid = true,
		},
		{
			model = "Squid",
			item = "Squid",
			from = 1,
			at = V(7.2, 1.5, -5.85),
			turn = 100,
			scale = 0.6,
			mid = true,
		},
		{
			model = "PrawnRaw",
			item = "Shrimp",
			from = 1,
			at = V(6.85, 1.5, -4.1),
			turn = 70,
			scale = 0.75,
			mid = true,
		},
		{
			model = "PrawnRaw",
			item = "Shrimp",
			from = 3,
			at = V(7.45, 1.5, -4.05),
			turn = 110,
			scale = 0.75,
			mid = true,
		},
		{ model = "FoamCooler", at = V(7.2, 0, -8.7), turn = 90, scale = 1.25 }, -- the basil meats (prompt 62)
		{
			model = "BasilPorkRaw",
			item = "Pork",
			from = 1,
			at = V(7.2, 1.5, -7.75),
			turn = 90,
			scale = 0.45,
			mid = true,
		},
		{
			model = "BasilChickenRaw",
			item = "Chicken",
			from = 1,
			at = V(7.2, 1.5, -8.4),
			turn = 90,
			scale = 0.45,
			mid = true,
		},
		{
			model = "BasilBeefRaw",
			item = "Beef",
			from = 1,
			at = V(7.2, 1.5, -9.05),
			turn = 90,
			scale = 0.45,
			mid = true,
		},
		{
			model = "BasilCrispyRaw",
			item = "CrispyPork",
			from = 1,
			at = V(7.2, 1.5, -9.7),
			turn = 90,
			scale = 0.45,
			mid = true,
		},
		{ model = "HangingLamp", at = V(0, 7.3, -5.5), turn = 0, scale = 1 },
	} :: {
		{
			model: string,
			at: Vector3,
			turn: number,
			roll: number?,
			scale: number,
			mid: boolean?,
			item: string?,
			from: number?,
		}
	},
	-- what a click hits for each item: middle, size
	Home = {
		Garlic = { V(-8.7, 3.3, -8.15), V(1.9, 1.4, 1.9) },
		Lemongrass = { V(-8.7, 3.3, -6.2), V(1.9, 1.4, 1.9) },
		Mushroom = { V(-8.7, 3.3, -4.25), V(1.9, 1.4, 1.9) },
		Chili = { V(-8.1, 1.2, -8.15), V(1.9, 1.3, 1.9) },
		Lime = { V(-8.1, 1.2, -6.2), V(1.9, 1.3, 1.9) },
		HolyBasil = { V(-8.1, 1.2, -4.25), V(1.9, 1.3, 1.9) },
		Paste = { V(6.65, 1.1, -12.65), V(2.2, 2, 2.2) },
		Milk = { V(3.8, 1.1, -12.65), V(2.2, 2, 2.2) },
		Rice = { V(-8.2, 1.1, -1.3), V(2, 2.3, 2) },
		Salt = { V(-5.9, 0.9, -13), V(1.9, 1.9, 1.9) },
		SeaBass = { V(7.2, 1.5, -5), V(1.9, 0.8, 1.1) },
		Squid = { V(7.2, 1.5, -5.95), V(1.9, 0.8, 0.8) },
		Shrimp = { V(7.2, 1.5, -4), V(1.9, 0.8, 0.9) },
		Pork = { V(7.2, 1.5, -7.75), V(1.9, 0.8, 0.6) },
		Chicken = { V(7.2, 1.5, -8.4), V(1.9, 0.8, 0.6) },
		Beef = { V(7.2, 1.5, -9.05), V(1.9, 0.8, 0.6) },
		CrispyPork = { V(7.2, 1.5, -9.7), V(1.9, 0.8, 0.6) },
	} :: { [string]: { Vector3 } },
	IceItems = { "Shrimp", "SeaBass", "Squid" }, -- the whole box glows for them, also with none left
	Ice = { at = V(7.2, 0.8, -5), size = V(1.7, 1.1, 2.7), color = C(214, 236, 248) },
	Solid = {
		{ V(2.2, 4.5, -12.8), V(12.6, 9, 3) },
		{ V(-8.8, 1.5, -6.2), V(2.2, 3, 6) },
		{ V(-8.2, 1, -1.3), V(1.8, 2, 1.8) },
		{ V(-7.6, 1, -13), V(3.6, 2, 1.9) },
		{ V(7.6, 1, -5), V(3.4, 2, 2.6) },
		{ V(7.6, 1, -8.7), V(3.4, 2, 2.6) },
	},
	Light = { at = V(0, 8.5, -6), range = 22, bright = 1.1, color = C(255, 214, 150) },
}

return Storeroom
