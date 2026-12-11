--!strict
-- Card - the paper tag every word in the game became (GDD 4, screen look B): cream paper, ink border, a hang
-- hole, one picture (the item, or the action when there is no item), an optional number, an optional bar, and a
-- small X badge when the tag says "no". Shared by PromptController (tags on things) and the HUD toast.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local T = Icons.Tag

export type Card = {
	root: TextButton,
	set: (act: string?, item: string?, num: number?) -> (),
	bar: (frac: number?, color: Color3?) -> (),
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
function Card.new(parent: Instance, style: ("Sign" | "Chalk")?): Card
	local sign = style ~= nil
	local chalk = style == "Chalk"
	local prefix = if chalk then "chalk_" else ""
	local root = Instance.new("TextButton")
	root.Name = "Tag"
	root.Text = ""
	root.AutoButtonColor = false
	root.Size = UDim2.fromScale(1, 1)
	root.BorderSizePixel = 0
	root.BackgroundColor3 = T.Paper
	root.BackgroundTransparency = if sign then 1 else 0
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
	if sign then -- a painted dark edge instead of the paper's ink line; a chalkboard has its wooden frame
		stroke.Thickness = Icons.Sign.Border
		stroke.Enabled = not chalk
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
	hole.Visible = not sign
	hole.Parent = root
	round(hole, UDim.new(0.5, 0))

	local itemSize = if sign then Icons.Sign.ItemSize else T.ItemSize
	local pic =
		image(root, { Size = UDim2.fromScale(itemSize, itemSize), Rotation = wob(J.Picture) })
	local picShift = UDim2.fromScale(wob(J.Shift), wob(J.Shift))
	local badge = image(root, {
		Position = UDim2.fromScale(0.16, 0.78),
		Size = UDim2.fromScale(T.BadgeSize, T.BadgeSize),
		Image = Icons.Base .. "act_No.png",
	})
	local num = Instance.new("TextLabel") -- digits only (numbers are allowed, words are not)
	num.BackgroundTransparency = 1
	num.AnchorPoint = Vector2.new(1, 1)
	num.Position = UDim2.fromScale(0.95, 0.97)
	num.Size = UDim2.fromScale(0.5, T.NumberSize)
	num.TextXAlignment = Enum.TextXAlignment.Right
	num.TextScaled = true
	num.Font = if chalk then Enum.Font.PatrickHand else Enum.Font.FredokaOne
	num.TextColor3 = if sign then Icons.Sign.Number else T.Ink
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
	local numStroke = Instance.new("UIStroke") -- paper edge keeps the digits readable over the picture
	numStroke.Color = if sign then T.Ink else T.Paper
	numStroke.Enabled = not chalk
	numStroke.Thickness = T.InkThickness
	numStroke.Parent = num

	-- patience bar inside the bottom edge (customers): a fill, no words (a billboard clips anything outside it)
	local barBack = Instance.new("Frame")
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = UDim2.new(0.5, 0, 1, -T.InkThickness * 2)
	barBack.Size = UDim2.fromScale(0.86, T.BarHeight)
	barBack.BackgroundColor3 = T.Ink
	barBack.Visible = false
	barBack.Parent = root
	round(barBack, UDim.new(0.5, 0))
	local barFill = Instance.new("Frame")
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack
	round(barFill, UDim.new(0.5, 0))

	local self = {} :: Card
	self.root = root
	function self.set(a: string?, i: string?, n: number?)
		pic.Image = if i
			then Icons.Base .. prefix .. "item_" .. i .. ".png"
			elseif a then Icons.Base .. prefix .. "act_" .. a .. ".png"
			else ""
		badge.Visible = a == "No" and i ~= nil
		-- with a number the picture moves left to make room for it
		pic.Position = (if n then UDim2.fromScale(0.36, 0.5) else UDim2.fromScale(0.5, 0.5))
			+ picShift
		num.Text = if n then tostring(n) else ""
		local text = if n then tostring(math.floor(n)) else ""
		for d, g in digits do
			local ch = string.sub(text, d, d)
			g.Visible = ch ~= ""
			g.Image = if ch ~= "" then Icons.Base .. "chalk_digit_" .. ch .. ".png" else ""
		end
	end
	function self.bar(frac: number?, color: Color3?)
		barBack.Visible = frac ~= nil
		if frac then
			barFill.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
			barFill.BackgroundColor3 = color or Color3.new(1, 1, 1)
		end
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
