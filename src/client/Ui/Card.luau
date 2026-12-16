--!strict
-- Card - the tag every word in the game became (GDD 4): a little wooden sign on two ropes (Icons.Tag.Frame, user
-- chose B 2026-12-14; it was cream paper with an ink border and a hang hole), one picture (the item, or the action when there is no item), an optional number, an optional bar, and a
-- small X badge when the tag says "no". Shared by PromptController (tags on things) and the HUD toast.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local T = Icons.Tag

export type Card = {
	root: TextButton,
	set: (act: string?, item: string?, num: number?) -> (),
	bar: (frac: number?, color: Color3?) -> (),
	deal: (kind: string?) -> (),
	punch: () -> (),
}

local function image(parent: Instance, props: { [string]: any }): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.ScaleType = Enum.ScaleType.Fit
	i.AnchorPoint = Vector2.new(0.5, 0.5)
	i.SizeConstraint = Enum.SizeConstraint.RelativeYY
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end

local function round(parent: Instance, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

local Card = {}

--- `style` "Sign" paints straight onto a wooden board: no paper or hole, a dark painted edge, white digits.
--- "Chalk" draws on a chalkboard by hand: chalk pictures and chalk digits (chalk_*.png, chalk_digit_<n>.png from
--- design/mock/chalk_icons.py), each a little tilted and off-line so it never looks printed (user 2026-12-11).
--- "Marker" writes on a yellow cardboard price card (World.priceCard): the plain pictures, black marker digits, no edge.
function Card.new(parent: Instance, style: ("Sign" | "Chalk" | "Marker")?): Card
	local sign = style ~= nil
	local chalk = style == "Chalk"
	local marker = style == "Marker"
	local PC = Icons.Sign.PriceCard
	local prefix = if chalk then "chalk_" else ""
	local root = Instance.new("TextButton")
	root.Name = "Tag"
	root.Text = ""
	root.AutoButtonColor = false
	root.Size = UDim2.fromScale(1, 1)
	root.BorderSizePixel = 0
	root.BackgroundColor3 = T.Paper
	root.BackgroundTransparency = 1
	local F = T.Frame
	local board = Instance.new("ImageLabel") -- behind everything else on the tag
	board.Name = "Board"
	board.BackgroundTransparency = 1
	board.Size = UDim2.fromScale(1, 1)
	board.Image = Icons.Base .. F.Image
	board.ZIndex = 0
	board.Visible = not sign
	board.Parent = root
	-- the middle of the plank board, where the picture sits (signs and chalkboards use their whole face)
	local mid = if sign
		then Vector2.new(0.5, 0.5)
		else Vector2.new((F.Inner[1] + F.Inner[3]) / 2, (F.Inner[2] + F.Inner[4]) / 2)
	round(root, UDim.new(0, T.Corner))
	-- hand-drawn wobble: picked once per card so a sign does not twitch when its number changes
	local rng = Random.new()
	local J = Icons.Sign.ChalkJitter
	local function wob(range: number): number
		return if chalk then rng:NextNumber(-range, range) else 0
	end
	root.Rotation = wob(J.Card)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = T.Ink
	stroke.Thickness = T.InkThickness
	stroke.Enabled = false -- the wooden frame is the edge
	if sign then -- a painted dark edge; a chalkboard has its wooden frame
		stroke.Thickness = Icons.Sign.Border
		stroke.Enabled = not chalk and not marker
	end
	stroke.Parent = root
	local scale = Instance.new("UIScale")
	scale.Parent = root

	local hole = Instance.new("Frame") -- the string hole that makes it read as a hang tag
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.Position = UDim2.fromScale(0.1, 0.16)
	hole.Size = UDim2.fromScale(T.HoleSize, T.HoleSize)
	hole.SizeConstraint = Enum.SizeConstraint.RelativeYY
	hole.BackgroundColor3 = T.Ink
	hole.Visible = false -- the ropes hang it now
	hole.Parent = root
	round(hole, UDim.new(0.5, 0))

	local itemSize = if sign then Icons.Sign.ItemSize else F.ItemSize
	local pic = image(root, {
		Position = UDim2.fromScale(mid.X, mid.Y),
		Size = UDim2.fromScale(itemSize, itemSize),
		Rotation = wob(J.Picture),
	})
	local picShift = UDim2.fromScale(wob(J.Shift), wob(J.Shift))
	local badge = image(root, {
		Position = UDim2.fromScale(0.16, 0.78),
		Size = UDim2.fromScale(T.BadgeSize, T.BadgeSize),
		Image = Icons.Base .. "act_No.png",
	})
	local num = Instance.new("TextLabel") -- digits only (numbers are allowed, words are not)
	num.BackgroundTransparency = 1
	num.AnchorPoint = Vector2.new(1, 1)
	num.Position = if sign
		then UDim2.fromScale(0.95, 0.97)
		else UDim2.fromScale(F.Inner[3] - 0.02, F.Inner[4] - 0.02)
	num.Size = UDim2.fromScale(
		0.5,
		if marker
			then Icons.Sign.PriceCard.NumberSize
			elseif sign then T.NumberSize
			else F.NumberSize
	)
	num.TextXAlignment = Enum.TextXAlignment.Right
	num.TextScaled = true
	num.Font = if chalk then Enum.Font.PatrickHand else Enum.Font.FredokaOne
	num.TextColor3 = if marker
		then Icons.Sign.PriceCard.Marker
		elseif sign then Icons.Sign.Number
		else T.Ink
	num.Visible = not chalk
	num.Parent = root
	-- chalk digits: one picture per digit, each with its own tilt and size, like a hand wrote them
	local chalkNum = Instance.new("Frame")
	chalkNum.BackgroundTransparency = 1
	chalkNum.AnchorPoint = Vector2.new(1, 1)
	chalkNum.Position = UDim2.fromScale(0.97 + wob(J.Shift), 0.97 + wob(J.Shift))
	chalkNum.Size = UDim2.fromScale(0.6, J.NumberSize)
	chalkNum.Rotation = wob(J.Number)
	chalkNum.Visible = chalk
	chalkNum.Parent = root
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Right
	row.VerticalAlignment = Enum.VerticalAlignment.Bottom
	row.Padding = UDim.new(-0.08, 0)
	row.Parent = chalkNum
	local digits: { ImageLabel } = {}
	for d = 1, 3 do
		local g = Instance.new("ImageLabel")
		g.BackgroundTransparency = 1
		g.LayoutOrder = d
		g.SizeConstraint = Enum.SizeConstraint.RelativeYY
		local h = 1 + wob(J.DigitSize)
		g.Size = UDim2.fromScale(h * 0.8, h)
		g.Rotation = wob(J.Digit)
		g.Parent = chalkNum
		digits[d] = g
	end
	-- a deal in coloured chalk (stall easels, user 2026-12-16 A+B): a red burst round the price, a green present + beside
	local burst = image(root, {
		Name = "DealBurst",
		Position = UDim2.fromScale(0.72, 0.97 - J.NumberSize / 2),
		Size = UDim2.fromScale(0.62, J.NumberSize * 1.8),
		SizeConstraint = Enum.SizeConstraint.RelativeXY,
		ScaleType = Enum.ScaleType.Stretch,
		Image = Icons.Base .. "chalk_burst.png",
		Rotation = wob(J.Number),
		ZIndex = 0,
		Visible = false,
	})
	local gift = image(root, {
		Name = "DealGift",
		Position = UDim2.fromScale(0.78, 0.28),
		Size = UDim2.fromScale(0.52, 0.52),
		Image = Icons.Base .. "chalk_gift.png",
		Rotation = wob(J.Picture),
		Visible = false,
	})
	-- a price card says the number is money: a coin sticker just left of the digits, however many there are
	local coin = image(root, {
		Name = "Coin",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromScale(PC.Coin, PC.Coin),
		Image = Icons.Base .. "ev_coin.png",
		Visible = false,
	})
	local function placeCoin()
		local w = root.AbsoluteSize.X
		local left = if w > 0 then num.TextBounds.X / w else 0
		local y = num.Position.Y.Scale - num.Size.Y.Scale / 2
		coin.Position = UDim2.fromScale(num.Position.X.Scale - left - PC.CoinGap, y)
	end
	if marker then
		num:GetPropertyChangedSignal("TextBounds"):Connect(placeCoin)
		root:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeCoin)
	end
	local numStroke = Instance.new("UIStroke") -- paper edge keeps the digits readable over the picture
	numStroke.Color = if sign then T.Ink else T.Paper
	numStroke.Enabled = not chalk and not marker
	numStroke.Thickness = T.InkThickness
	numStroke.Parent = num

	-- patience bar inside the bottom edge (customers): a fill, no words (a billboard clips anything outside it)
	local barBack = Instance.new("Frame")
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = if sign
		then UDim2.new(0.5, 0, 1, -T.InkThickness * 2)
		else UDim2.fromScale(mid.X, F.Inner[4] - 0.03)
	barBack.Size = UDim2.fromScale(if sign then 0.86 else F.BarWidth, T.BarHeight)
	barBack.BackgroundColor3 = T.Ink
	barBack.Visible = false
	barBack.Parent = root
	round(barBack, UDim.new(0.5, 0))
	local barFill = Instance.new("Frame")
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack
	round(barFill, UDim.new(0.5, 0))

	-- where the picture sits: left of a number, and on the wooden board up above the bar when there is one
	local withNum, withBar = false, false
	local function place()
		local y, size = mid.Y, itemSize
		if withBar and not sign then
			local top, barTop = F.Inner[2], F.Inner[4] - 0.03 - T.BarHeight
			y, size = (top + barTop) / 2, math.min(itemSize, barTop - top)
		end
		pic.Position = UDim2.fromScale(if withNum then 0.36 else mid.X, y) + picShift
		if marker and withNum then
			pic.Position = UDim2.fromScale(PC.PicAt[1], PC.PicAt[2]) + picShift
			size = PC.PicSize
		end
		pic.Size = UDim2.fromScale(size, size)
	end

	local self = {} :: Card
	self.root = root
	function self.set(a: string?, i: string?, n: number?)
		pic.Image = if i
			then Icons.Base .. prefix .. "item_" .. i .. ".png"
			elseif a then Icons.Base .. prefix .. "act_" .. a .. ".png"
			else ""
		badge.Visible = a == "No" and i ~= nil
		-- with a number the picture moves left to make room for it
		withNum = n ~= nil
		place()
		num.Text = if n then tostring(n) else ""
		coin.Visible = marker and n ~= nil
		local text = if n then tostring(math.floor(n)) else ""
		for d, g in digits do
			local ch = string.sub(text, d, d)
			g.Visible = ch ~= ""
			g.Image = if ch ~= "" then Icons.Base .. "chalk_digit_" .. ch .. ".png" else ""
		end
	end
	function self.bar(frac: number?, color: Color3?)
		barBack.Visible = frac ~= nil
		if withBar ~= (frac ~= nil) then
			withBar = frac ~= nil
			place()
		end
		if frac then
			barFill.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
			barFill.BackgroundColor3 = color or Color3.new(1, 1, 1)
		end
	end
	function self.deal(kind: string?)
		burst.Visible = kind == "Sale"
		gift.Visible = kind == "Gift"
	end
	local punch =
		TweenInfo.new(T.PunchSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true)
	function self.punch()
		TweenService:Create(scale, punch, { Scale = T.PunchScale }):Play()
	end
	root.Parent = parent
	return self
end

return Card
