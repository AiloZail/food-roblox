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
}

return KitchenLook
