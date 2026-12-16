--!strict
-- ReceiptLook - the day's receipt on a bill spike (prompt 59, version 3, user 2026-12-17) and the day 15 receipt.
-- Pixels are on a 1280x720 stage that scales to the screen.

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

return {
	Design = Vector2.new(1280, 720),
	Dim = 0.45,
	Paper = rgb(248, 241, 222),
	PaperEdge = rgb(214, 200, 170),
	PaperSize = Vector2.new(320, 500),
	PaperY = 330, -- centre
	Ink = rgb(52, 40, 30),
	Font = Enum.Font.FredokaOne,
	TextSize = 34,
	Icon = 48,
	Sign = 52, -- the walkout signs
	RowGap = 14,
	Pad = 30,
	Dash = rgb(170, 158, 135),
	Highlight = rgb(255, 228, 80), -- marker over the money total
	Bar = { Size = Vector2.new(130, 14), Back = rgb(110, 82, 58), Fill = rgb(98, 190, 72) },
	Spike = { Color = rgb(150, 156, 164), Width = 8, Above = 34, Base = Vector2.new(120, 22) },
	Button = Vector2.new(150, 84),
	ButtonGap = 40, -- right of the paper
	Stamp = {
		Height = 0.32, -- of the paper
		Color = rgb(255, 200, 50),
		Stroke = rgb(150, 92, 20),
		Confetti = 26,
		Colors = {
			rgb(240, 90, 90),
			rgb(90, 170, 240),
			rgb(250, 200, 60),
			rgb(150, 110, 230),
			rgb(90, 200, 120),
		},
	},
	Anim = { Drop = 0.45, Row = 0.08, Press = 0.12 },
	Images = {
		Day = "rcpt_Day",
		Plate = "rcpt_Plate",
		WalkOut = "rcpt_WalkOut",
		WalkIn = "rcpt_WalkIn",
		Coin = "rcpt_Coin",
		Purse = "rcpt_Purse",
		Chef = "rcpt_Chef",
		Done = "rcpt_BtnDone",
		Keep = "rcpt_BtnKeep",
		Branch = "rcpt_BtnBranch",
	},
}
