--!strict
-- Pictures that replace every word in the game (GDD 4: no text, numbers only). Screen look B: nothing floats on
-- the screen but the aim dot; the thing you look at glows, and facts sit on small paper tags stuck to things,
-- sized in studs so they shrink with distance like real objects.
-- Images come from design/mock/make_icons.py: act_<Action>.png, item_<Key>.png.
-- shortcut: Base is a local Studio path (owner: preview locally first), upload and swap Base for asset ids before publish.

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

return {
	Base = "rbxasset://textures/KruaIcons/",
	Tag = {
		Studs = Vector2.new(2.6, 1.95), -- a paper tag in the world (user 2026-12-11: 1.8 was too small to read)
		MinPixels = 40, -- added on top of the stud size, so a far tag never shrinks below this many pixels tall
		Pixels = Vector2.new(84, 63), -- a toast with no thing to sit on, top edge of the screen
		FrontStuds = 1, -- a board tag is pulled this far toward the camera so the board does not hide it
		MaxDistance = 60,
		ToastSeconds = 2.5,
		ToastY = 0.07, -- of screen height, tag centre
		PressedSeconds = 1, -- a toast this soon after a press sits on the thing pressed
		Paper = rgb(246, 236, 212),
		Ink = rgb(60, 45, 35),
		InkThickness = 2,
		Corner = 6,
		ItemSize = 0.8, -- of tag height
		BadgeSize = 0.45,
		NumberSize = 0.4,
		HoleSize = 0.12,
		BarHeight = 0.1,
		PunchScale = 1.15,
		PunchSeconds = 0.12,
	},
	Glow = {
		Color = rgb(255, 255, 255),
		Fill = 0.88, -- transparency
		Outline = 0.1,
		No = rgb(235, 70, 60), -- a refused press flashes the thing red
	},
	-- signs on things that stay put, big enough to read across the room (user 2026-12-11). Garden plots: a wooden
	-- sign hanging from a post (design/refs/ui/sign-C.jpg); everything else: a standing A-frame chalkboard
	-- (sign-B.jpg) - user: "only the plants get wood, the rest another kind". Customers keep paper tags.
	Sign = {
		Board = Vector3.new(0.3, 3, 4), -- thickness, height, width (studs); user: tags were too small at 2.6
		Border = 8, -- painted dark edge, pixels, so a board reads against the orange kitchen walls
		Post = 0.45, -- post and arm thickness
		PostBack = 0.9, -- the post stands this far behind the board
		Chain = 0.6, -- board top to arm
		Wood = rgb(222, 178, 120),
		PostWood = rgb(130, 86, 48),
		Iron = rgb(70, 66, 62),
		PixelsPerStud = 80,
		ItemSize = 0.82, -- of board height
		Number = rgb(255, 255, 255),
		-- hanging board centre above the plot centre; side alternates per column so the two columns do not overlap
		Garden = { up = 5, back = -1.5, side = 2 },
		Chalk = rgb(58, 92, 72),
		ChalkFrame = 0.2, -- wooden edge around the board
		ChalkTilt = math.rad(12), -- each panel leans this far from upright
		ChalkDepth = 0.6, -- stand block depth / 2
		Stall = Vector2.new(3.2, 2.6), -- width, height: market and morning shop, on the ground in front of the box
		StallFront = 2.2, -- foot this far in front of the box centre
		Kitchen = Vector2.new(2.6, 1.9), -- on top of grills and fridge crates (3.5 studs apart)
		KitchenBack = 0.8, -- foot this far behind the top centre, away from the cook
		FridgeBackRowStand = 2.4, -- back-row crates lift their board over the front row's
	},
}
