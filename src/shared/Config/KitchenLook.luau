--!strict
-- How the grilled prawn skewer looks in the real kitchen (design/kitchen-port.md), taken from the kitchen lab
-- (design/mock/skewer_play_lab.client.luau, prawn_cook_lab.luau).

local KitchenLook = {
	-- cooked / burnt colour per part code (the prawn's part name without its side letter P/N), picked from
	-- design/refs/food/states-2-prawn-fish.jpg; raw is the model's own colour
	Cooked = {
		B1 = "b4472d",
		B2 = "e67856",
		B3 = "8f3a24",
		BK = "6a2c1c",
		YL = "e0a188",
		SP = "6a2c1c",
		UB = "f1dbd6",
		LG = "e67856",
		LJ = "b4472d",
		AN = "e67856",
		AD = "b4472d",
	} :: { [string]: string },
	Burnt = {
		B1 = "3c271d",
		B2 = "614638",
		B3 = "201510",
		BK = "201510",
		YL = "4b3429",
		SP = "201510",
		UB = "8f7a6b",
		LG = "4b3429",
		LJ = "361b10",
		AN = "3c271d",
		AD = "201510",
	} :: { [string]: string },
	Curl = { abd1 = 16, abd2 = 22, abd3 = 26, fan = 14 } :: { [string]: number }, -- degrees, a prawn bent for the skewer
	PrawnX = { -1.0, -0.2, 0.6 }, -- along the skewer from its pivot (tip end -1.30, handle end 1.37)
	BoardTop = 0.62, -- the Board model's cutting surface above the counter top
	AxisAbove = 0.18, -- the skewer lies this far above the surface (a prawn on its side is 0.35 tall)
	-- in the hand (lab, user 2026-12-14 "ไม้ถือไว้ปลายแหลมไว้ด้านบนสิเป็นมุมทะแยงอะ"): camera space, tip up and left
	HandTipDir = Vector3.new(-0.45, 0.88, -0.15),
	HandAt = Vector3.new(1.15, -1.1, -2.7), -- the skewer's middle from the eye
	FlipSeconds = 0.28,
	-- grill close-up (lab: camera 3.6 up and 3.4 back, looking down about 45 degrees)
	ZoomUp = 3.6,
	ZoomBack = 3.4,
	ZoomFov = 62, -- narrower than walking, as in the lab
	-- fridge close-up (design/prompts/37-fridge-pick.md, A): looking straight in, doors hidden, the stock on the shelves.
	-- the raw ingredients in the hands (Ui/HandItems), camera space
	HandItems = {
		At = CFrame.new(0.2, -1.45, -2.3) * CFrame.Angles(0.8, 0, 0), -- the first one, at the left
		Step = 0.85,
		Room = Vector3.new(0.95, 0.8, 0.95), -- each is scaled down to fit this
	},
	-- Fridge model space (studs, front = -Z): four levels top to bottom, two items each
	FridgeEye = Vector3.new(0, 6.1, -6.2), -- above the top shelf: flat items on the high rows show their tops
	FridgeLook = Vector3.new(0, 3.5, 0),
	FridgeCols = { 0.72, -0.72 }, -- +X is on the left as seen from the front
	FridgeRows = { { 5.18, 0.95 }, { 4.29, 0.75 }, { 2.70, 1.3 }, { 1.31, 1.3 } }, -- {bottom, room above}
	FridgeSlot = Vector3.new(1.3, 0, 1.9), -- width and depth an item may fill
	FridgeZ = -0.3, -- items sit a little toward the door
	FridgeCountOut = 0.8, -- the stock count stands this far in front of its item
	-- items stand a little turned and off their spot (user 2026-12-15 "การวางไม่ต้องเป็นระเบียบก็ได้"), the same
	-- way every time the fridge opens
	FridgeMess = { Turn = 25, Shift = 0.15 }, -- degrees, studs (at most, either way)
	-- the model's own food inside to hide while open: parts centred in this box (model space), smaller than a shelf,
	-- not lining (IW), lights (LT) or the cabinet (B1)
	FridgeInside = {
		Mid = Vector3.new(0, 3.75, -0.15),
		Half = Vector3.new(1.45, 2.45, 1.25),
		Shelf = 2.6,
		Keep = { "IW", "LT", "B1" },
	},
	DragPixels = 40, -- a press that moves further than this off where it started is a drag (take), else a tap (flip)
	-- the salted fish (Ui/FishModel, Ui/FishGame; models/saltsnapper.py), studs. On the board it lies with its head +X and
	-- its belly toward the cook
	Fish = {
		Middle = Vector3.new(0, 0.96, 0.135), -- the body's middle in the standing model
		Half = Vector2.new(1.5, 0.75), -- half length and half height: where rubbing counts
		Thin = 0.3, -- half thickness bare (it rests this high)
		Thick = 0.86, -- thickness packed in salt
		-- the salt is cut in stretches head to tail (BINS, BIN in the model file)
		Stretches = 6,
		StretchLong = 0.45,
		HeadX = 1.485,
		-- the side that faced the fire: half cooked, cooked, burnt, by part code (COOK in the model file, from
		-- design/refs/food/fish-cook-states.webp); codes left out keep their raw colour
		Cook = {
			{
				SC = "f1e9d8",
				SD = "e2d6bf",
				SB = "ece2cd",
				CH = "efe0c0",
				CS = "e8cf9f",
				CK = "f1e9d8",
				FS = "e9dfcb",
				EY = "a9a6a2",
				RM = "b9977c",
			},
			{
				SC = "f4efe3",
				SD = "e3d9c5",
				SB = "ece4d3",
				CH = "d9b06c",
				CS = "3a2a20",
				CK = "f4efe3",
				FS = "dedad0",
				EY = "f4f1ea",
				RM = "b58a5e",
			},
			{
				SC = "5a4132",
				SD = "e9e3d8",
				SB = "a8693c",
				CH = "6e4529",
				CS = "1d1613",
				CK = "120d0b",
				FS = "7a4526",
				EY = "f4f1ea",
				RM = "1d1613",
				MO = "120d0b",
			},
		} :: { { [string]: string } },
		-- in the hand, camera space: head up and left, side 1 to the eye, belly down
		HandHead = Vector3.new(-0.9, 0.42, -0.15),
		HandAt = Vector3.new(1.1, -1.25, -3.1),
		-- the board close-up (board space x, z)
		BundleAt = Vector2.new(-2.45, 0.45), -- the herb bundle waits on the counter left of the board
		BundleTurn = 0.6, -- radians
		HeapAt = Vector2.new(2.4, 0.5), -- the salt heap, right of it
		Grab = 0.6, -- a press this close to the bundle picks it up
		Lift = 0.9,
		Belly = Vector2.new(0.1, 0.5),
		BellyReach = 0.85, -- let go this close to the belly: it goes in
		SlideTime = 0.2,
		TurnTime = 0.4,
		TurnLift = 0.7,
	},
	-- the marks that show what to do (Ui/Guide); sizes are shares of the screen's height
	Guide = {
		Color = Color3.fromRGB(255, 200, 40),
		Good = Color3.fromRGB(80, 230, 110),
		No = Color3.fromRGB(230, 60, 50),
		Edge = Color3.fromRGB(30, 22, 18),
		Ring = 0.11,
		Open = 1.4, -- a closing ring starts this much wider
		Line = 0.007,
		Arrow = 0.045,
		Arrows = 4,
		RunSeconds = 1,
		BreathSeconds = 1,
		Flick = 0.25,
		Above = 1.2, -- studs over a station to walk to
		Off = 1.8, -- studs the arrows run from the grill toward the cook
	},
	-- skewering on the board (Ui/BoardGame, kitchen-steps ✅ "ผู้เล่นลงมือเอง", numbers from the lab
	-- design/mock/skewer_play_lab.client.luau). Board space, studs: origin the board's top centre, +Z toward the cook,
	-- the stick lies along X with its tip toward -X
	Board = {
		R = 1.05, -- usable radius of the round board
		WaitX = -2.55, -- the raw prawns wait on the counter left of the board, in a column
		WaitZ = { -1.45, -0.3, 0.85 },
		LaneX = { -0.7, 0, 0.7 }, -- where the marks say to put each prawn on the board
		RestTip = Vector3.new(0.95, 0, 0.8), -- the stick at rest on the counter (front right): its tip
		AimTipX = 1.45, -- tip x before the stab
		ThrustTipX = -1.35, -- and after
		PierceY = 0.18, -- the stick's height above the board (a prawn on its side is 0.35 tall)
		AimRangeZ = 1.0,
		LaneSnap = 0.22, -- a prawn let go within this of another's line joins that line
		EdgePull = 0.45, -- let go this close outside the board's edge: pulled onto it
		Grab = 0.6, -- a press this close to a prawn picks it
		HeldLift = 0.45,
		DragPixels = 8, -- a prawn pressed and moved further than this is dragged, else turned a quarter
		ThrustTime = 0.13,
		LiftTime = 0.45,
		ShowTime = 1.3,
		BackTime = 0.35, -- missed: the stick slides back out
		TipLocal = -1.30, -- the skewer model's tip end on its local X
		Dashes = 14,
		DashGap = 0.22,
		Dash = Color3.fromRGB(255, 244, 200),
		Good = Color3.fromRGB(80, 230, 110), -- across the body and centred
		Ok = Color3.fromRGB(250, 205, 60), -- the edge, or lengthwise
		-- hidden while a shrimp is on the board (colour codes of the Board and Counter models): the knife, the herbs and
		-- the pink pieces on the board, the red towel on the counter; they lay over the prawns
		Hide = {
			ST = true,
			SL = true,
			SD = true,
			HD = true,
			HN = true,
			GN = true,
			GL = true,
			FP = true,
			FW = true,
			RB = true,
			RD = true,
		},
	},
	-- the stir-fry (Ui/SquidGame, WokGame, WokFood, PourGame, PrepPlate; models/basilkit.py), studs unless said
	Basil = {
		FallSeconds = 4, -- food that fell lies this long
		-- colours by part code (COOK in models/basilkit.py, from design/refs/food/basil-squid-wok-states.webp)
		Cook = {
			squid = {
				RG = "f4e8ca",
				RS = "dccaa2",
				RT = "c28d52",
				TG = "b87294",
				TS = "8c4c70",
				HG = "c98aa8",
				FE = "dccaa2",
			},
			squidburnt = {
				RG = "9a683a",
				RS = "6e4526",
				RT = "3a2416",
				TG = "6a4038",
				TS = "3c2420",
				HG = "6a4038",
				FE = "6e4526",
			},
			leaf = { LF = "3f8a42", LD = "2f6b34", LV = "9aa24a" },
			leafburnt = { LF = "23201a", LD = "15130f", LV = "2e281c" },
			bits = { CB = "cf2c1e", CD = "9c1f14", GB = "eec05c", GD = "cf953a" },
			bitsburnt = { CB = "3a1a12", CD = "24120c", GB = "4a3018", GD = "2c1c10" },
			poolfry = { PO = "e27f26", PB = "f2b04a" },
			poolsauce = { PO = "8f5526", PB = "ab7038" },
			poolburnt = { PO = "2a1c14", PB = "3a281c" },
		} :: { [string]: { [string]: string } },
		TossTime = 0.55, -- seconds in the air
		TossHigh = 2.1,
		TossOut = 0.7, -- over the far lip
		TossSpin = 1.9, -- radians the food has turned round the wok after a toss
		DropHigh = 1.3,
		-- slicing and pounding, board space (Board); the squid lies along X, its arms to -X
		Slice = {
			Rings = 6, -- as the model has
			RingLong = 0.2,
			From = -0.5, -- the first cut
			HeadHalf = 0.14,
			ArmsBack = 0.42, -- the arms' middle behind the first cut
			ArmsHigh = 0.16,
			RingHigh = 0.26, -- a ring's axis above the board
			AxisHigh = 0.26,
			Gap = 0.06, -- a cut opens this much
			Line = Vector3.new(0.03, 0.03, 0.75),
			LineHigh = 0.56,
			Beat = { Period = 0.75, Window = 0.15 }, -- Core.Beat, seconds: each cut and each pound
			WindowMost = 0.3, -- the sharp knife widens the window, at most to this
			ChopTime = 0.2,
			KnifeHigh = 0.75, -- its edge above the board
			Edge = 0.6, -- the model's edge above its pivot
			KnifeZ = 0.55,
			KnifeRest = Vector2.new(-0.2, 0.85), -- laid by afterwards, on the counter
			KnifeFlat = 0.1,
			KnifeTurn = 0.1,
			ChiliAt = Vector2.new(-2.55, -0.75),
			ChiliScale = 0.75,
			GarlicAt = Vector2.new(-2.5, 0.55),
			LeafAt = Vector2.new(-1.75, 1.45),
			MortarAt = Vector2.new(2.35, 0.15),
			PestleAt = Vector3.new(0.06, 0.48, 0.06), -- in the mortar's frame, as the model stands
			PestleHigh = 0.45,
			Bowl = 0.5, -- the bottom of the bowl
			InScale = 0.85, -- what is dropped in is heaped up smaller
			PasteFrom = 0.6, -- the paste's size after the first tap
			Hits = 5,
			PoundTime = 0.16,
			Lift = 0.9,
			DropReach = 0.2, -- screen heights, as the next two
			Grab = 0.14,
			GrabMortar = 0.22,
			TakeHalf = Vector2.new(1.5, 0.9),
		},
		-- the prep plate: each item's pieces {model bone, x, y, z, turn} on it
		Prep = {
			Scale = 1.5,
			HandAt = CFrame.new(0.95, -1.02, -2) * CFrame.Angles(0.55, 0, 0), -- camera space
			Lay = {
				Paste = { { "paste", -0.5, 0.24, -0.4 } },
				Squid = {
					{ "ring1", 0.15, 0.24, -0.55 },
					{ "ring2", 0.62, 0.24, -0.35 },
					{ "ring3", 0.38, 0.24, 0.05 },
					{ "ring4", 0.75, 0.24, 0.18 },
					{ "ring5", 0.4, 0.44, -0.36 },
					{ "ring6", 0.6, 0.44, 0.02 },
					{ "armsR", 0.25, 0.24, 0.55, 0.5 },
				},
				Basil = {
					{ "leaf1", -0.55, 0.24, 0.3, 0.4 },
					{ "leaf2", -0.3, 0.26, 0.5, 1.9 },
					{ "leaf3", -0.75, 0.28, 0.1, 2.6 },
					{ "leaf4", -0.5, 0.32, 0.45, 2.9 },
					{ "leaf5", -0.4, 0.35, 0.25, 1.2 },
					{ "leaf6", -0.65, 0.38, 0.35, 0.9 },
					{ "leaf7", -0.35, 0.41, 0.4, 2.3 },
					{ "leaf8", -0.55, 0.44, 0.3, 0.1 },
				},
			} :: { [string]: { { any } } },
		},
		Wok = {
			Top = -0.46, -- the wok's floor on the burner, below the top of the stove's box
			Turn = 0.5, -- the handle comes out a little to the right of the cook
			ZoomUp = 3.5, -- the close-up camera from that floor: up, back, and where it looks
			ZoomBack = 4.2,
			ZoomLook = Vector3.new(-0.5, 0.2, 0.5),
			PlateAt = CFrame.new(-2.2, -1.15, -4.5) * CFrame.Angles(0.75, 0, 0), -- the prep plate, camera space
			HandleHigh = 0.6,
			Grab = 0.12, -- screen heights
			GrabWok = 0.24,
			CarryHigh = 1.1, -- an ingredient in the hand, above the wok's floor
			DropReach = 1.7, -- let go this near the middle: it goes in
			-- flicking the handle
			SmoothSeconds = 0.03,
			FlickEnd = 0.6, -- the flick is over when the hand slows to this share of its fastest
			PullUp = 4,
			PullBack = 1.5,
			PullSide = 4,
			PullTilt = 1.6, -- radians per screen height
			GuessSeconds = 0.8, -- trust our own toss this long before the server's word
			-- the sauce bottle on the stove's front corner, its way over the wok
			SauceAt = Vector3.new(-1.3, -0.42, 1.05),
			SaucePour = Vector3.new(-0.9, 1.6, -0.3),
			SauceTip = 2.2,
			PourTime = 0.8,
			Flame = 6, -- the burst when the food is tossed
			FlameHeat = 14,
			FlameDown = -0.3,
			FlareSeconds = 0.35,
			SmokeColor = Color3.fromRGB(70, 66, 64),
		},
		HandScale = 0.55, -- the prep plate and the wok in the hands
		PanHand = CFrame.new(0.25, -1.05, -2.5)
			* CFrame.Angles(0.5, 0, 0)
			* CFrame.Angles(0, 0.7, 0), -- the wok in the hands, camera space
		Pour = { -- on the plate counter, the plate in the middle
			Rest = Vector2.new(2.4, -0.2),
			Floor = 0.1,
			High = 1.1,
			MinX = 1.15,
			PourX = 1.6, -- nearer to the plate than this it tips
			Tip = 1.05, -- radians
			Seconds = 1.1,
			FallSeconds = 0.3,
			Arc = 0.25,
			ShowSeconds = 0.45,
			Squeeze = 0.62, -- the food's spread in the wok, on the plate
			PlateHigh = 0.1,
			Grab = 0.12, -- screen heights
			GrabWok = 0.24,
			ZoomUp = 4.2,
			ZoomBack = 3.4,
			ZoomLook = Vector3.new(0.6, 0, 0.2),
		},
	},
	-- scooping rice (Ui/RiceGame): studs from the cooker's foot, z toward the cook
	Rice = {
		Pot = Vector3.new(0, 1, 0.25), -- the paddle in the open cooker
		Grab = 0.25, -- screen heights
		Seconds = 1.1, -- holding until the paddle is full
		Good = { 0.72, 1.15 }, -- let go between these
		Over = 1.35,
		Spill = 5,
		Dig = 0.08,
		PaddleRest = Vector3.new(-1.5, 0.12, 0.5),
		PaddleTilt = 0.15,
		PlateAt = Vector3.new(1.7, 0, 0.4),
		ServeHigh = 0.6,
		ServeSeconds = 0.5,
		ServeTilt = -2,
		ShowSeconds = 0.45,
		LidOpen = 1.7, -- radians
		ZoomUp = 2.9,
		ZoomBack = 2.9,
		ZoomLook = Vector3.new(0.1, 0.3, 0.2),
	},
}

return KitchenLook
