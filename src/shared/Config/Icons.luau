--!strict
-- Pictures that replace every word in the game (GDD 4: no text, numbers only). Screen look B: nothing floats on
-- the screen but the aim dot; the thing you look at glows, and facts sit on small paper tags stuck to things,
-- sized in studs so they shrink with distance like real objects.
-- Images come from design/mock/make_icons.py: act_<Action>.png, item_<Key>.png.
-- shortcut: Base is a local Studio path (owner: preview locally first), upload and swap Base for asset ids before publish.

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local Icons = {
	Base = "rbxasset://textures/KruaIcons/",
	-- the old section-2 text panels on the screen (day/money, forecast, held item, oxygen, day summary): off
	-- (user 2026-12-12: "ลบ text ui ลอยๆไปก่อน ไม่อยากได้อะไรบังจอ"); the picture toast stays
	TextPanels = false,
	-- air left while underwater (user 2026-12-12: "อยากได้แบบ clean ๆ ... สไตล์เหมือน subno ก่อน" = a
	-- stand-in until a look is chosen): one thin ring in the bottom-left corner, air left as a number in the
	-- middle (no catch bag on screen: "เอาแบบยังไม่ต้องมีกระเป๋าสิลบไปเลย"); amber at the first warning, red pulse + red screen edges at the last
	Oxygen = {
		Size = 92, -- ring diameter, px
		Margin = Vector2.new(28, 28), -- from the bottom-left corner of the screen
		Thickness = 5,
		Disc = rgb(8, 28, 40),
		DiscTransparency = 0.5,
		Track = rgb(255, 255, 255),
		TrackTransparency = 0.78,
		Colors = { [0] = rgb(225, 248, 255), [1] = rgb(255, 176, 64), [2] = rgb(255, 64, 56) }, -- by warn level
		Font = Enum.Font.GothamBold,
		NumberSize = 28,
		Symbol = "O₂", -- over the number (user 2026-12-12 chose this over a tank picture: the one exception to GDD 4)
		SymbolSize = 18,
		TextStroke = 0.6, -- text stroke transparency
		Pulse = { Hz = 2.4, Scale = 0.1 }, -- the ring at the last warning
		Edge = { Color = rgb(255, 30, 30), Depth = 0.2, Warn1 = 0.12, Warn2 = 0.45 }, -- screen edges: depth, opacity
	},
	Tag = {
		Studs = Vector2.new(2.6, 1.95), -- a paper tag in the world (user 2026-12-11: 1.8 was too small to read)
		MinPixels = 40, -- added on top of the stud size, so a far tag never shrinks below this many pixels tall
		ShelfOut = 2.6, -- studs toward the eye for the storeroom, where a shelf hangs over the thing
		Pixels = Vector2.new(84, 63), -- a toast with no thing to sit on, top edge of the screen
		MaxDistance = 60,
		-- a waiting queue shows only a slim patience bar, no paper tag (user 2026-12-13, mock queue-loose-B.jpg)
		SlimBar = {
			Studs = Vector2.new(3.4, 0.5),
			MinPixels = 8,
			Back = rgb(34, 30, 36),
			Edge = rgb(0, 0, 0),
			EdgeThickness = 2,
		},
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
		-- the tag is a little wooden sign hanging from two ropes (prompt 31 picture 2, user chose B 2026-12-14);
		-- frame_wood.png comes from design/mock/frame_wood_cut.py, which prints Inner: the plank board inside the
		-- frame as fractions (x0, y0, x1, y1) of the 4:3 image; picture, number and bar stay inside it
		Frame = {
			Image = "frame_wood.png",
			Inner = { 0.061, 0.232, 0.937, 0.903 },
			ItemSize = 0.6, -- of tag height (the board is 0.67 of it)
			NumberSize = 0.3,
			BarWidth = 0.78,
		},
	},
	-- kitchen order tickets, top-left of the screen while you stand in the kitchen (prompt 33, user chose A
	-- 2026-12-14: paper tickets pegged on a rope, design/refs/ui/order-queue/33-queue-ABC-gemini.jpg). One ticket
	-- per table, oldest left; ticket_*.png from design/mock/ticket_art.py. Sizes are fractions of screen height.
	Ticket = {
		Paper = "ticket_paper.png",
		Peg = "ticket_peg.png",
		Rope = "ticket_rope.png",
		Shown = 4, -- tickets on the rope; the rest wait in a pile at its end with +N on top (user: "ใช่ แบบนี้")
		Height = 0.16, -- ticket height; the rope, pegs and tickets stay inside the top 1/6 of the screen
		Top = 0.022, -- rope y
		Left = 0.02, -- first ticket's left edge
		Gap = 0.022, -- between tickets
		MinWidth = 0.72, -- of ticket height
		DishWidth = 0.44, -- each dish picture adds this much width (of ticket height)
		Dish = 0.44, -- dish picture size, of ticket height
		Number = 0.19, -- table number circle, of ticket height
		BarHeight = 0.06,
		RopeHeight = 0.07, -- of ticket height
		PegSize = Vector2.new(0.13, 0.22), -- of ticket height; overlaps the rope and the ticket top
		Ink = rgb(66, 50, 38),
		BarBack = rgb(90, 80, 70),
		Ready = rgb(80, 210, 90), -- ring round a dish that is cooked and not yet served
		ServedFade = 0.7, -- image transparency of a served dish
		PileOffset = 0.04, -- the pile's sheets fan out this much (of ticket height)
		Slide = 0.25, -- seconds, tickets moving along the rope
		Drop = 0.45, -- seconds, a finished ticket falling off
		CheckSeconds = 0.25, -- how often the client checks whether you are in the kitchen
	},
	-- money, time and day in the top-left corner (prompt 69, user chose 2 "one corner" 2026-12-18,
	-- design/refs/ui/clean/69-clean-hud-123.jpg): a wooden sign with a coin and the money hangs from the end of
	-- the ticket rope, a round paper clock (ring running out, seconds left, sun or moon) beside it, and a small
	-- paper tag with day/days under the sign. Sizes are fractions of screen height, like Ticket.
	Corner = {
		Phases = { Morning = true, Dive = true, Service = true }, -- shown in these phases only
		Sign = 0.11, -- sign height (frame_wood.png, 4:3, Tag.Frame.Inner is its board)
		Coin = "rcpt_Coin.png",
		Sun = "ev_sun.png", -- Morning
		Moon = "hud_Moon.png", -- Service; missing: needs a moon picture (Gemini), shows nothing until then
		Clock = 0.075, -- clock diameter
		ClockThickness = 0.07, -- ring, of clock diameter
		Badge = 0.4, -- sun/moon, of clock diameter
		DayTag = Vector2.new(0.075, 0.034), -- paper tag under the sign
		Gap = 0.012, -- between the pieces
		RopeY = 0.022, -- = Ticket.Top: the sign's ropes reach this line
		Ring = rgb(80, 190, 90),
		RingLate = rgb(225, 70, 50), -- the last LateSeconds
		LateSeconds = 30,
		Track = rgb(205, 190, 160),
		Punch = 1.2, -- the sign grows this much when the money changes
		PunchSeconds = 0.15,
	},
	-- dish -> its stud model (src/shared/Models), set on the serving hatch instead of a tag (user 2026-12-11)
	-- fridge items as models, on the shelves of the fridge close-up (same models as their icons in make_icons.py;
	-- raw prawns as in the kitchen)
	ItemModel = {
		Shrimp = "PrawnRaw",
		SeaBass = "Snapper",
		Squid = "Squid",
		HolyBasil = "BasilBunch",
		Chili = "ChiliPile",
		Lime = "Limes",
		Rice = "RiceSack",
		Salt = "SaltJar",
		Garlic = "GarlicPile",
		-- one bone of a model
		Lemongrass = "TomYumBits/stalk",
		Mushroom = "TomYumBits/whole1",
		Paste = "TomYumBits/jar",
		Milk = "TomYumBits/can",
		Pork = "BasilPorkRaw",
		Chicken = "BasilChickenRaw",
		Beef = "BasilBeefRaw",
		CrispyPork = "BasilCrispyRaw",
	} :: { [string]: string },
	-- equipment on the morning cart -> the stud model standing in its slot (prompt 56); a decoration uses its own
	-- <id>Data once built. ShopLevel and unbuilt decorations stand nothing, the price card still shows them
	OfferModel = {
		CharcoalGrillExtra = "Grill",
		DoorBell = "CounterBell",
		RiceCookerBig = "BigRiceCooker",
		SharpKnife = "ChefKnife",
		Tray = "Trays",
		PlateSet = "PlateStack",
		WokBurner = "StoveWok",
	} :: { [string]: string },
	DishModel = {
		GrilledShrimp = "GrilledPrawns",
		SaltCrustedSeaBass = "SaltFishPlate", -- the cooked SaltSnapper on the LeafPlate + seafood dip (models/saltfishplate.py)
		BasilSquid = "BasilDish", -- a side dish, no rice on it (models/basildish.py)
		SteamedRice = "RicePlate",
		TomYumGoong = "TomYumDish",
		BasilPork = "BasilPorkDish",
		BasilChicken = "BasilChickenDish",
		BasilBeef = "BasilBeefDish",
		BasilShrimp = "BasilShrimpDish",
		BasilCrispy = "BasilCrispyDish",
		-- after the meal (Core.Plates.dirty): carried and left on tables like a dish, each with what its dish leaves
		DirtyGrilledShrimp = "LeftPrawn",
		DirtySaltCrustedSeaBass = "LeftFish",
		DirtyBasilSquid = "LeftSquid",
		DirtySteamedRice = "LeftRice",
		DirtyTomYumGoong = "LeftTomYum",
		DirtyBasilPork = "LeftBasilPork",
		DirtyBasilChicken = "LeftBasilChicken",
		DirtyBasilBeef = "LeftBasilBeef",
		DirtyBasilShrimp = "LeftBasilShrimp",
		DirtyBasilCrispy = "LeftBasilCrispy",
		CleanPlate = "PlateClean", -- on the shelf
	} :: { [string]: string },
	Glow = {
		Color = rgb(255, 255, 255),
		Fill = 0.6, -- transparency (was 0.88: user "ไม่เห็นอะไร highlight เลย")
		Outline = 0,
		No = rgb(235, 70, 60), -- a refused press flashes the thing red
		-- an invisible prompt box with no "Drawn" model glows the visible things inside it (user: "ทุกชิ้น")
		Fit = 1.5, -- a thing counts when it is no bigger than the box times this
		Most = 12, -- at most this many glows at once
		Recheck = 0.5, -- seconds before what glows for a thing is looked up again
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
		-- the yellow cardboard price card on a bamboo skewer (World.priceCard, user 2026-12-16 thai-price A)
		PriceCard = {
			Lean = 6, -- degrees back, so it looks pushed in by hand
			Turn = -90, -- degrees: the model's front (LookVector) onto the sign's facing (+X)
			Bamboo = rgb(196, 168, 104),
			Marker = rgb(30, 26, 24),
			NumberSize = 0.46, -- of card height: thick marker, read from the path
			Coin = 0.26, -- the gold coin sticker left of the price, of card height (user picked 2 of stall-info-ABC)
			PicAt = { 0.25, 0.45 }, -- the picture, moved left and smaller to make room for the coin: middle, of card
			PicSize = 0.64, -- of card height
			CoinGap = 0.02, -- between the coin and the first digit, of card width
			Tag = 1.1, -- the red paper deal tag, studs square
			TagAt = { 1.2, 3.35, -0.25 }, -- in the card model's own frame (front -Z, front left = +X), studs
		},
		-- hand-drawn look on chalkboards (user: "too straight, too tidy"): random ranges, degrees or fractions
		ChalkJitter = {
			Card = 6, -- whole drawing tilt
			Picture = 9,
			Number = 9,
			Digit = 10, -- each digit on its own
			DigitSize = 0.12,
			Shift = 0.06, -- picture and number nudge off their line
			RowX = 0.03, -- a row on the forecast board drifts this much of the board width
			RowY = 0.04, -- and this much of its height (small: the doodle border sits round the edge)
			NumberSize = 0.42, -- of card height
		},
		SmudgeTransparency = 0.15, -- eraser smears over a chalkboard face (chalk_smudge.png)
		ChalkBlack = Color3.fromRGB(34, 36, 38), -- the kitchen menu board (user 2026-12-11)
		-- wall lamp over the menu board: above its top edge, out from the wall, shade tipped back toward the board
		MenuLamp = {
			up = 0.3,
			out = 1.8,
			tilt = math.rad(-35),
			Range = 12,
			Brightness = 3,
			Angle = 110,
			Color = Color3.fromRGB(255, 205, 130),
		},
		Boat = { up = 5, yaw = math.pi }, -- hanging wooden sign over the boat, facing the beach (-X)
	},
}

-- stand-ins until the basil meats' own models are built by the model sessions (design/prompts/62-basil-meats.md,
-- names in the side-session note basil-model-names.md): a name whose <name>Data is not in Models yet draws this instead
-- shortcut: the stand-ins are squid; drop a line once its own model is in Models
local STANDIN: { [string]: string } = {
	BasilPorkRaw = "Squid",
	BasilChickenRaw = "Squid",
	BasilBeefRaw = "Squid",
	BasilCrispyRaw = "Squid",
	BasilPorkDish = "BasilDish",
	LeftBasilPork = "LeftSquid",
	BasilPorkFood = "BasilFood",
	BasilChickenDish = "BasilDish",
	LeftBasilChicken = "LeftSquid",
	BasilBeefDish = "BasilDish",
	LeftBasilBeef = "LeftSquid",
	BasilBeefFood = "BasilFood",
	BasilShrimpDish = "BasilDish",
	LeftBasilShrimp = "LeftSquid",
	BasilShrimpFood = "BasilFood",
	BasilCrispyDish = "BasilDish",
	LeftBasilCrispy = "LeftSquid",
}

--- The model to build for `name` ("Kind" or "Kind/bone"): its stand-in while its own is not built yet.
function Icons.built(name: string): string
	local kind, bone = string.match(name, "^([^/]+)(.*)$")
	local instead = STANDIN[kind :: string]
	if
		instead
		and not game:GetService("ReplicatedStorage").Shared.Models:FindFirstChild(kind .. "Data")
	then
		return instead .. bone
	end
	return name
end

return Icons
