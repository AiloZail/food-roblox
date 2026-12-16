--!strict
-- How the grilled prawn skewer looks in the real kitchen (design/kitchen-port.md), taken from the kitchen lab
-- (design/mock/skewer_play_lab.client.luau, prawn_cook_lab.luau).

local GRIP = CFrame.Angles(math.pi / 2, 0, 0) -- a hand pointing ahead, palm inward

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
	-- where a bone's loose piece turns and lies (Ui/Pieces.piece), from the bone's own head: the prawn's head by its
	-- underside, nose to +X
	PiecePivot = {
		PrawnRaw = { body = CFrame.new(0, -0.25, -0.25) * CFrame.Angles(0, math.pi / 2, 0) },
	} :: { [string]: { [string]: CFrame } },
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
	-- finished dishes in the hands (Ui/HeldView), camera space: one alone, or two and three in a row on the steel tray
	HandDishes = {
		At = CFrame.new(0.95, -1.15, -2.3) * CFrame.Angles(0.45, 0, 0),
		Scale = 0.5,
		TrayAt = CFrame.new(0.3, -1.6, -3) * CFrame.Angles(0.45, 0, 0),
		TrayDish = 0.36,
		TrayStep = 0.95,
		TrayLift = 0.2,
	},
	-- the basket from the storeroom (Ui/HeldView), camera space; what is in it stands in a ring, one for every `Each` pieces
	Basket = {
		At = CFrame.new(0, -2, -2.9) * CFrame.Angles(0.5, 0, 0),
		Each = 2,
		Ring = 0.42,
		Floor = 0.5,
		Scale = 0.85,
	},
	-- what others see a player carry (✅ design/prompts/42-carry-pose.md: the tray as B, the rest as A): each thing in the
	-- root part's space of a body of normal size, and where the hands hold it: R, L, or on both sides of it, Half its
	-- width away (Ui/HeldView works out the width of what varies). Scale: next to the same thing in your own view, so
	-- that all of them are 1.2 to 1.6 times the real thing beside a body (user 2026-12-16)
	Others = {
		Load = { At = CFrame.new(0, -0.5, -1.45), Scale = 0.8, Half = 0.72 },
		Items = { At = CFrame.new(0, -0.05, -1.2), Half = 0.35, Palm = 0, Lift = -0.35 }, -- the hands under the outer ones
		Dish = { At = CFrame.new(0, -0.35, -1.2), Scale = 1.15 },
		Prep = { At = CFrame.new(0, -0.2, -1.2), Scale = 0.88 },
		Fish = { At = CFrame.new(0, -0.1, -1.1), Scale = 0.57, Half = 0.45 },
		Skewer = {
			Scale = 0.61,
			At = CFrame.fromMatrix(
				Vector3.new(-0.11, 0.34, -1.2),
				Vector3.new(0.45, -0.88, 0.15).Unit,
				Vector3.new(0, 0.168, 0.986).Unit
			), -- leaning away from the face
			R = CFrame.new(0.5, -0.25, -1.05) * GRIP,
			L = CFrame.new(-0.15, -0.25, -1.05) * GRIP,
		},
		BasilPan = { -- the handle to the right and back
			Scale = 0.89,
			At = CFrame.new(-0.15, -0.35, -1.4) * CFrame.Angles(0, math.pi / 2 - 0.4, 0),
			R = CFrame.new(0.95, 0, -0.93) * GRIP,
			L = CFrame.new(-1.15, -0.1, -1.2) * GRIP,
		},
		Tray = { -- on one flat hand beside the head
			Scale = 0.8,
			At = CFrame.new(1.8, 1.25, -0.35) * CFrame.Angles(0, math.pi / 2, 0),
			R = CFrame.new(1.8, 1.08, -0.35) * CFrame.Angles(math.pi, 0, 0),
		},
		Bottle = { -- standing on the left hand
			Scale = 0.85,
			At = CFrame.new(-1.3, 0, -1.2) * CFrame.Angles(0, math.pi, 0),
			L = CFrame.new(-1.3, -0.3, -1.1) * GRIP,
		},
		Grip = GRIP,
		Palm = 0.3, -- from the edge of a thing to the middle of the hand
		Lift = 0.1, -- the hands this far above the bottom of it
		Pole = Vector3.new(3, -2, 0.5), -- the elbows bend toward this (right arm)
		ArmSeconds = 0.15, -- for the arms to come up or go down
	} :: any,
	-- Fridge model space (studs, front = -Z): four levels top to bottom (Ui/FridgeShelves ROWS)
	FridgeEye = Vector3.new(0, 6.1, -6.2), -- above the top shelf: flat items on the high rows show their tops
	FridgeLook = Vector3.new(0, 3.5, 0),
	FridgeWide = 2.88, -- of a shelf, shared by the items on it
	FridgeGap = 0.14, -- between two items
	FridgeRows = { { 5.18, 0.95 }, { 4.29, 0.75 }, { 2.70, 1.3 }, { 1.31, 1.3 } }, -- {bottom, room above}
	FridgeFan = { Lemongrass = { -26, -13, 13, 26 } }, -- more of a thin thing, turned this far (degrees)
	FridgeDeep = 1.9, -- depth an item may fill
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
			RackLook = 0.9, -- with the condiment rack beside the stove: the camera this much to its side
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
			-- the sauce bottle: off the rack beside the stove, or fetched (in the hand, camera space, then on the stove's
			-- front corner); its way over the wok (to the right; mirrored from the right), out past the rack's rail
			SauceAt = Vector3.new(-1.3, -0.42, 1.05),
			SauceHand = CFrame.new(-1.3, -1.55, -2.8) * CFrame.Angles(0, math.pi, 0),
			SauceOut = 1.1,
			SaucePour = Vector3.new(-0.9, 1.6, -0.3),
			SauceTip = 2.2,
			PourTime = 1,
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
	-- tom yum goong (models/tomyumbits.py, tomyumpot.py, tomyumdish.py)
	TomYum = {
		-- cooked colours by part code (COOK in models/tomyumkit.py)
		Cook = {
			prawn = { P1 = "ec6038", P2 = "f0764e", PW = "f8e4d2", PT = "d8341f" },
			ruined = { P1 = "d9a898", P2 = "c99484", PW = "e6ccc0", PT = "b06a58" },
			head = { -- the shells, then PrawnRaw's own codes (without their side letter)
				H1 = "e04a24",
				H2 = "ee6c3c",
				B1 = "e04a24",
				B2 = "ee6c3c",
				B3 = "c23c1c",
				BK = "8a2a14",
				SP = "b83418",
				LG = "ee6c3c",
				LJ = "e04a24",
				AN = "ee6c3c",
				AD = "b83418",
			},
		} :: { [string]: { [string]: string } },
		-- on the board, board space: the prawns lie across it in rows, heads to -X; then the lemongrass, a stalk per row
		Board = {
			Rows = { -0.55, 0, 0.55 },
			PrawnX = 0.1,
			HeadX = -0.5,
			HeadHigh = 0.2,
			BodyX = 0.35,
			BodyTurn = 0.4,
			Pull = 0.7, -- a head dragged this far comes off
			Give = 0.25, -- until then the prawn follows this much
			Lift = 0.45,
			HeadPile = Vector2.new(-2.1, 0.5),
			BodyPile = Vector2.new(1.75, 0.45),
			PileStep = 0.6,
			PileHigh = -0.6, -- on the counter beside the board
			StalkScale = 0.6,
			Beat = { Period = 0.75, Window = 0.15 }, -- Core.Beat, seconds
			PoundTime = 0.16,
			PestleHigh = 0.5,
			PestleFloor = 0.05,
			Grab = 0.14, -- screen heights
			TakeHalf = Vector2.new(1.5, 0.9),
			-- ready beside the board (no bone: the whole model; y above the counter)
			Rest = {
				{ model = "TomYumBits", bone = "jar", x = -2.6, z = -0.9 },
				{ model = "TomYumBits", bone = "spoon", x = -2.6, z = -0.9, y = 0.5 },
				{ model = "TomYumBits", bone = "can", x = -1.75, z = -1.1 },
				{ model = "TomYumBits", bone = "half1", x = 2.1, z = -0.75, turn = 0.3, y = 0.03 },
				{ model = "TomYumBits", bone = "half2", x = 2.6, z = -0.6, turn = -0.4, y = 0.03 },
				{ model = "TomYumBits", bone = "slice1", x = 1.7, z = -1.2 },
				{ model = "TomYumBits", bone = "slice2", x = 2.1, z = -1.3 },
				{ model = "TomYumBits", bone = "leaf", x = 2.75, z = -1.2, turn = 0.5, y = 0.03 },
				{ model = "Limes", bone = "half", x = 2.75, z = 0.4, scale = 0.8 },
				{ model = "ChiliPile", x = 2.8, z = 1.15, scale = 0.6 },
			} :: {
				{
					model: string,
					bone: string?,
					x: number,
					z: number,
					y: number?,
					turn: number?,
					scale: number?,
				}
			},
		},
		-- the prep plate: each step's pieces {bone, x, y, z, turn, scale, model when not TomYumBits} on it
		Prep = {
			Scale = 2,
			Model = "TomYumBits",
			HandAt = CFrame.new(0.95, -1.02, -2) * CFrame.Angles(0.55, 0, 0), -- camera space
			Lay = {
				Heads = {
					{ "body", -0.3, 0.3, 0.9, 0.2, 0.8, "PrawnRaw" },
					{ "body", -0.4, 0.3, 0.58, 0.1, 0.8, "PrawnRaw" },
					{ "shell1", 0.15, 0.3, 1.1, 0.5, 0.75 },
				},
				Herbs = {
					{ "piece1", -1.0, 0.3, -0.1, 0.2, 0.8 },
					{ "piece2", -0.75, 0.34, -0.1, 0, 0.8 },
					{ "slice1", -0.95, 0.4, -0.35, 0, 0.8 },
					{ "leaf", -0.7, 0.42, 0, 0.6, 0.8 },
				},
				Paste = {
					{ "jar", -0.35, 0.3, -0.75, 0, 0.8 },
					{ "spoon", -0.35, 0.7, -0.75, 0, 0.8 },
					{ "bit1", 0, 0.32, -0.55, 0, 1, "BasilFood" }, -- bruised fresh chilli
					{ "bit3", 0.08, 0.32, -0.8, 1, 1, "BasilFood" },
				},
				Mushroom = {
					{ "half1", 0.05, 0.3, -0.15, 0.4, 0.8 },
					{ "half2", 0.4, 0.3, 0, -0.4, 0.8 },
				},
				Prawn = {
					{ "body", 0.35, 0.3, 0.75, 0, 0.8 },
					{ "body", 0.85, 0.3, 0.6, 1, 0.8 },
					{ "body", 0.6, 0.45, 0.45, 2.4, 0.8 },
				},
				Milk = { { "can", 0.45, 0.3, -0.8, 0, 0.8 } },
				Lime = { { "half", 1.05, 0.3, -0.1, 0.3, 0.7, "Limes" } },
			} :: { [string]: { { any } } },
		},
		-- on the stove, the pot's frame: its floor on the burner, z toward the cook
		Pot = {
			Floor = -0.54, -- below the top of the stove's box
			ZoomUp = 4.4,
			ZoomBack = 4.2,
			ZoomLook = Vector3.new(0, 0.35, 0.55),
			PlateScale = 0.7, -- small and near: it would sink into the counter
			PlateAt = CFrame.new(-1.72, -0.95, -4) * CFrame.Angles(0.75, 0, 0), -- the prep plate, camera space
			SideAt = CFrame.new(2.45, -1.3, -4.8) * CFrame.Angles(0.75, 0, 0), -- what the ladle fills
			Water = {
				Clear = Color3.fromRGB(143, 196, 212),
				Stock = Color3.fromRGB(224, 154, 82),
				Red = Color3.fromRGB(200, 64, 28),
				Cream = Color3.fromRGB(232, 100, 42),
				Ruin = Color3.fromRGB(168, 116, 60),
			},
			WaterSpeed = 2.5,
			Swirl = 0.25, -- the surface's light streaks, share of white
			SoupHigh = 0.7, -- the surface pieces' pivot, as built
			Top = 0.74,
			-- what floats in it, from the step it goes in at to the step that takes it out; set: its cooked colours
			Floats = {
				{
					bone = "body",
					model = "PrawnRaw",
					x = -0.4,
					z = -0.5,
					turn = 0.3,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{
					bone = "body",
					model = "PrawnRaw",
					x = 0.45,
					z = 0.45,
					turn = 3.5,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{
					bone = "body",
					model = "PrawnRaw",
					x = -0.35,
					z = 0.3,
					turn = 0,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{
					bone = "shell1",
					x = 0.55,
					z = -0.3,
					turn = 0.4,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{
					bone = "shell2",
					x = 0.15,
					z = -0.8,
					turn = 1.2,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{
					bone = "shell1",
					x = 0.1,
					z = 0.85,
					turn = 2,
					from = "Heads",
					to = "Scoop",
					set = "head",
				},
				{ bone = "piece1", x = -0.85, z = 0.1, turn = 0.3, from = "Herbs" },
				{ bone = "slice1", x = 0.1, z = -0.35, turn = 0, from = "Herbs" },
				{ bone = "leaf", x = 0.75, z = -0.75, turn = 0.9, from = "Herbs" },
				{ bone = "piece2", x = -0.05, z = 0.95, turn = 1.7, from = "Herbs" },
				{ bone = "slice2", x = 0.95, z = 0.1, turn = 0, from = "Herbs" },
				{ bone = "torn1", x = -0.6, z = -0.75, turn = 2.2, from = "Herbs" },
				{ bone = "half1", x = -0.2, z = -0.8, turn = 0.3, from = "Mushroom" },
				{ bone = "half2", x = 0.3, z = -0.85, turn = -0.3, from = "Mushroom" },
				{ bone = "half1", x = -0.45, z = -0.3, turn = 1.2, from = "Mushroom" },
				{ bone = "body", x = -0.45, z = 0.45, turn = 0.5, from = "Prawn", set = "prawn" },
				{ bone = "body", x = 0.5, z = 0.5, turn = 2.6, from = "Prawn", set = "prawn" },
				{ bone = "body", x = 0.5, z = -0.25, turn = 4.4, from = "Prawn", set = "prawn" },
			} :: {
				{
					bone: string,
					model: string?, -- TomYumBits when nil
					x: number,
					z: number,
					turn: number,
					from: string,
					to: string?,
					set: string?,
				}
			},
			FoodScale = 0.75,
			RuinScale = 0.65, -- shrunken prawns
			DropHigh = 1.2,
			DropSeconds = 0.35,
			Bob = 0.04,
			BobSpeed = 5,
			Froth = 0.4, -- the heads' froth, share of full foam
			FoamFrom = 0.8,
			FoamRise = 0.3,
			Flame = 3,
			FlameColor = Color3.fromRGB(70, 130, 255),
			FlameTip = Color3.fromRGB(150, 200, 255),
			FlameDown = -0.25,
			SteamHigh = 1.2,
			SteamOpacity = 0.06,
			KnobAt = Vector3.new(0.95, -0.9, 1.62), -- over the stove's own right knob
			KnobOn = math.pi / 2,
			Grab = 0.12, -- screen heights, as the next two
			GrabPot = 0.26,
			SideReach = 0.24,
			CarryHigh = 1.5,
			DropReach = 1.5, -- let go this near the middle: it goes in
			GuessSeconds = 0.8, -- trust our own step this long before the server's word
			BottleAt = Vector3.new(1.35, 0.05, 1.3), -- the fish sauce, right front of the stove
			PourAt = Vector3.new(0.9, 2.1, 0),
			PourTip = 2.2,
			PourTime = 1,
			Ladles = 3, -- ladlefuls to lift the heads out, and to serve
			LadleRest = Vector3.new(0.7, 0.95, 0.1),
			LadleTurn = CFrame.Angles(0, math.pi * 0.85, 0) * CFrame.Angles(0, 0, -0.5),
			LadleScale = 0.7,
			LoadAt = Vector3.new(0, 0.28, 0),
			LoadScale = 0.6,
			BinScale = 1.4,
			BinnedAt = {
				Vector3.new(-0.2, 0.25, -0.3),
				Vector3.new(0.15, 0.3, 0.3),
				Vector3.new(0.1, 0.5, 0),
			},
			BrothHigh = 0.7, -- the served soup's pivot, as built
			BrothLow = 0.1, -- lower by this before it is full
			ShowSeconds = 0.6,
		},
	},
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
	-- washing up (Ui/WashGame), on the sink's counter: round and round with the sponge, foam grows where it went
	-- (design/refs/kitchen/wash-ABC.webp, the owner picked row A)
	Wash = {
		PlateAt = CFrame.new(-0.8, 0.95, 0.25) * CFrame.Angles(0.3, 0, 0),
		Reach = 1, -- studs round the plate's middle that count
		Plate = 0.15, -- the plate's top over its middle
		SpongeScale = 0.8,
		Sponge = 0.42, -- how near the sponge's middle foams
		SpongeAt = Vector3.new(1.25, 0, 0.35), -- waiting beside the plate, on it
		Spots = { 1, 7, 15 }, -- foam: how many on each ring from the middle out
		Rings = { 0, 0.32, 0.64 },
		Foam = { 0.28, 0.44 }, -- studs across, smallest and biggest
		FoamColors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(226, 240, 250) },
		Done = 0.9, -- of the foam out: clean
		GrowSeconds = 0.18,
		RinseSeconds = 0.35, -- the foam goes, the clean plate is under it
		ShowSeconds = 0.55, -- it glints
		Glint = {
			Size = 0.34,
			At = { Vector2.new(-0.55, -0.5), Vector2.new(0.6, -0.3), Vector2.new(0.3, 0.5) },
		},
		Circle = { R = 0.5, Seconds = 1.6 }, -- the guide's arrows go round this
		ZoomUp = 4.2,
		ZoomBack = 3.4,
		ZoomLook = Vector3.new(-0.4, 0.8, 0.2),
	},
	-- plates on the shelf and in the basin (models/washkit.py), from the furniture's foot
	PlatePile = {
		Thick = 0.15,
		Columns = { -- one set each
			Vector3.new(-0.8, 2.32, 0),
			Vector3.new(0.8, 2.32, 0),
			Vector3.new(-0.8, 0.72, 0),
			Vector3.new(0.8, 0.72, 0),
		},
		DirtyScale = 0.75, -- as on the tables
		Basin = {
			CFrame.new(0, 2.3, 0) * CFrame.Angles(0.1, 0.4, 0),
			CFrame.new(-0.15, 2.48, 0.1) * CFrame.Angles(-0.12, 2, 0.16),
			CFrame.new(0.2, 2.68, -0.05) * CFrame.Angles(0.1, 3.6, -0.2),
			CFrame.new(-0.1, 2.9, 0.05) * CFrame.Angles(0.22, 5, 0.1),
			CFrame.new(0.1, 3.1, 0) * CFrame.Angles(-0.14, 0.9, -0.1),
		},
	},
}

return KitchenLook
