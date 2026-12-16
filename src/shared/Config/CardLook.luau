--!strict
-- The card screen after closing (CardController; frames and pictures from design/mock/card_art.py) and the walkout tokens on
-- the wall (design/refs/ui/cards-ABC.webp, user picked A 2026-12-16; a screen instead of cards on the hatch: same day).

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local Quad, In, Out = Enum.EasingStyle.Quad, Enum.EasingDirection.In, Enum.EasingDirection.Out

return {
	-- sizes are pixels on a Design-sized screen; the whole thing scales to fit the real one
	-- the big card a stall thing opens to read what it does (InfoCard, user picked 2 of stall-info-ABC 2026-12-16):
	-- Screen's card and sign, one card in the middle. Clicks only (user): click the thing to open, the tick to buy,
	-- the cross or the dark around it to close
	Stall = {
		CardY = 330,
		SignY = 610,
		-- moves, seconds unless named: pop in, buttons and strip a beat after, hover grow, shrink away, the bought hop
		Anim = {
			Open = 0.28,
			ButtonDelay = 0.08,
			SignRise = 40, -- pixels the strip slides up from
			Hover = 0.1,
			HoverScale = 1.12,
			Close = 0.16,
			Hop = 0.12,
			HopScale = 1.12,
		},
		IgnoreSeconds = 0.3, -- presses on the card this soon after it opens are the opening click itself
		-- confirm (tick, right) and cancel (cross, left) beside the card (user: "คลิก 1 ครั้งให้ดูรายละเอียดก่อน ... confirm เพื่อซื้อหรือยกเลิก")
		Buttons = { Out = 250, Size = 104, Yes = "act_Ready", No = "act_No" },
	},
	Screen = {
		Design = Vector2.new(1280, 720),
		Dim = 0.45, -- how see-through the dark behind the cards is
		Ink = rgb(72, 44, 28),
		Paper = rgb(246, 226, 186),
		Font = Enum.Font.FredokaOne,
		CardY = 355, -- middle of the cards
		Step = 350, -- between two cards
		Sizes = { -- as the frames are drawn
			Special = Vector2.new(300, 375),
			Equipment = Vector2.new(300, 375),
			Menu = Vector2.new(300, 375),
			Skip = Vector2.new(150, 150),
		},
		SkipOut = 270, -- the "no thanks" card, left of the first one
		-- inside a card, in fractions of it: picture middle and size (of the width), the band's middle
		Picture = {
			Special = { Y = 0.4, Size = 0.7156 },
			Equipment = { Y = 0.4, Size = 0.6 },
			Menu = { Y = 0.4, Size = 0.64 },
			Skip = { Y = 0.5, Size = 0.36 },
		},
		Band = { Y = 0.793, Size = 46, Event = 36, Gap = 6 }, -- the fee, a dish's ingredients, or what an event does
		Timer = {
			Y = 92,
			Size = Vector2.new(360, 34),
			Hurry = 5,
			Full = rgb(112, 186, 92),
			Low = rgb(214, 66, 52),
		},
		Rounds = { -- three small cards over the timer: which round this is
			Y = 42,
			Size = Vector2.new(26, 32),
			Gap = 12,
			Colors = {
				Special = rgb(150, 92, 196),
				Equipment = rgb(66, 138, 206),
				Menu = rgb(240, 132, 52),
			},
		},
		Money = { X = 300, Y = 92, Size = 40 }, -- right of the timer
		-- the sign under the card you point at: what it does, in pictures and numbers
		Sign = { Y = 630, Height = 92, Icon = 56, Text = 46, Gap = 34, Follow = 0.5 },
		-- cards fall face down, then turn over one by one (CardFlip): a wooden slab, studs of 100 card pixels
		Flip = {
			Wait = 0.5,
			Step = 0.16,
			Thick = 0.26,
			Notch = 0.06875, -- the stepped corner, of the width (card_art.py: 44 of 640)
			Wood = rgb(176, 126, 80),
			Eye = 8, -- how near you are: less = deeper
			Dark = 0.45, -- how bright the card is edge-on
			Shine = 0.45, -- seconds of the light running over it
			-- pulled back, then slammed over (user picked A of card-flip-ABC.mp4, 2026-12-16)
			-- keys: seconds, degrees, studs towards you (Z) and up (Y); Hit = it lands face up
			Hit = 0.66,
			Keys = {
				{ T = 0 },
				{ T = 0.22, Yaw = -32, Pitch = 8, Z = 0.9, Dir = Out },
				{ T = 0.28, Yaw = -34, Pitch = 8, Z = 1 },
				{ T = 0.5, Yaw = 150, Pitch = -10, Roll = -9, Z = 2.3, Y = 0.3, Dir = In },
				{ T = 0.66, Yaw = 180, Pitch = 0, Z = -0.35, Ease = Quad, Dir = In },
				{ T = 0.8, Yaw = 180, Z = 0.22, Roll = 1.5, Dir = Out },
				{ T = 0.92, Yaw = 180, Dir = In },
			},
		},
		Vote = 52, -- a voter's face on the card's top edge
		Glow = rgb(255, 222, 104),
		Hover = 1.1,
		Voted = 1.04,
		Shade = 0.5, -- how see-through the dark on the other cards is
		Win = 1.18,
		Poor = rgb(150, 140, 130), -- a card the shop cannot pay for
		DrawSeconds = 1.1, -- an even vote: the light jumps between the cards this long before it stops
	},
	-- what an event does, on its band: a thing, and an arrow when there is more (1) or less (-1) of it; Good = green, else red
	Effects = {
		TouristSeason = {
			{ Art = "ev_guest3", Way = 1, Good = true },
			{ Art = "ev_coin", Way = 1, Good = true },
			{ Art = "act_Wait", Way = -1 },
		},
		Monsoon = { { Art = "card_TomYumGoong" }, { Art = "ev_coin", Way = 1, Good = true } },
		LongHoliday = {
			{ Art = "ev_guest3", Way = 1, Good = true },
			{ Art = "ev_coin", Way = 1, Good = true },
		},
		MorningMarket = {
			{ Art = "ev_coin", Way = -1, Good = true },
			{ Art = "act_Wait", Way = -1 },
		},
		RegularGuest = { { Art = "ev_guest3" }, { Art = "ev_heart" } },
		MakeUp = { { Art = "ev_cloud", Way = -1, Good = true } },
	} :: { [string]: { { Art: string, Way: number?, Good: boolean? } } },
	Good = rgb(112, 186, 92),
	Bad = rgb(220, 74, 58),
	-- moving bits over the event pictures, in fractions of the picture (card_art.py prints At and Size)
	Events = {
		TouristSeason = {
			{
				Art = "ev_sun",
				Move = "Spin",
				At = Vector2.new(0.772, 0.186),
				Size = Vector2.new(0.282, 0.285),
			},
			{
				Art = "ev_guest3",
				Move = "Hop",
				At = Vector2.new(0.531, 0.683),
				Size = Vector2.new(0.158, 0.294),
			},
			{
				Art = "ev_guest5",
				Move = "Hop",
				At = Vector2.new(0.808, 0.680),
				Size = Vector2.new(0.161, 0.288),
			},
			{
				Art = "ev_guest1",
				Move = "Hop",
				At = Vector2.new(0.203, 0.731),
				Size = Vector2.new(0.158, 0.297),
			},
			{
				Art = "ev_guest4",
				Move = "Hop",
				At = Vector2.new(0.664, 0.759),
				Size = Vector2.new(0.170, 0.297),
			},
			{
				Art = "ev_guest2",
				Move = "Hop",
				At = Vector2.new(0.348, 0.793),
				Size = Vector2.new(0.170, 0.303),
			},
		},
		Monsoon = { { Move = "Rain", At = Vector2.zero, Size = Vector2.one } },
		LongHoliday = {
			{
				Art = "ev_coin",
				Move = "Fall",
				At = Vector2.new(0.42, 0.66),
				Size = Vector2.new(0.1, 0.1),
			},
			{
				Art = "ev_coin",
				Move = "Fall",
				At = Vector2.new(0.58, 0.69),
				Size = Vector2.new(0.1, 0.1),
			},
			{
				Art = "ev_coin",
				Move = "Fall",
				At = Vector2.new(0.68, 0.64),
				Size = Vector2.new(0.1, 0.1),
			},
		},
		MorningMarket = {
			{
				Art = "ev_arrow",
				Move = "Nod",
				At = Vector2.new(0.850, 0.600),
				Size = Vector2.new(0.189, 0.260),
			},
			{
				Art = "ev_coin",
				Move = "Flip",
				At = Vector2.new(0.847, 0.839),
				Size = Vector2.new(0.195, 0.180),
			},
		},
		RegularGuest = {
			{
				Art = "ev_heart",
				Move = "Beat",
				At = Vector2.new(0.502, 0.206),
				Size = Vector2.new(0.248, 0.214),
			},
		},
		MakeUp = {
			{
				Art = "ev_cloud",
				Move = "Drift",
				At = Vector2.new(0.830, 0.180),
				Size = Vector2.new(0.310, 0.235),
			},
		},
	} :: { [string]: { { Art: string?, Move: string, At: Vector2, Size: Vector2 } } },
	Wood = rgb(214, 164, 104),
	-- a board with one face per walkout the shop can take, on both sides of the hatch wall
	Tokens = {
		At = { -- board middle, and which way it looks along z
			{ Vector3.new(-48.25, 9.2, -6.9), -1 },
			{ Vector3.new(-48.25, 9.2, -6.15), 1 },
		},
		Step = 1.3,
		Size = 1.1,
		Out = 0.3, -- from the board
		Drop = -0.12, -- below its middle, hanging from the hooks
		Wood = rgb(226, 182, 122),
		Angry = rgb(206, 62, 50),
	},
}
