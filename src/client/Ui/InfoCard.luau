--!strict
-- InfoCard - one big card in the middle of the screen for a morning-stall thing (prompt 58, picked 2): its picture,
-- a coin and its price on the band, and under it a paper strip of what one more does (Core.CardFacts.stall, sent by
-- MarketService as the prompt's "Facts" JSON). The tick beside it buys, the cross or the dark around it closes it.
-- Looks in Config/CardLook (Screen, Stall).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.CardLook)

local S, K = Look.Screen, Look.Stall

local InfoCard = {}

local open: ProximityPrompt? = nil
local openedAt, closedAt = -math.huge, -math.huge
local gui: ScreenGui? = nil

local function image(parent: Instance, art: string, size: UDim2, z: number): ImageLabel
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency = 1
	im.Image = `{Icons.Base}{art}.png`
	im.ScaleType = Enum.ScaleType.Fit
	im.Size, im.ZIndex = size, z
	im.Parent = parent
	return im
end

local function number(
	parent: Instance,
	size: number,
	color: Color3,
	text: string,
	z: number
): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = S.Font
	t.TextSize = size
	t.TextColor3 = color
	t.Text = text
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, size)
	t.ZIndex = z
	t.Parent = parent
	return t
end

-- a new press on `button` (not the release of the click that opened the card, which lands on it too)
local function onPress(button: GuiButton, fn: () -> ())
	button.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		-- the press that opened the card reaches the new card as well: only a later one counts
		local fresh = os.clock() - openedAt > K.IgnoreSeconds
		if fresh and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
			fn()
		end
	end)
end

local function row(parent: Instance, y: number, gap: number, z: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.AnchorPoint = Vector2.one / 2
	f.Position = UDim2.fromScale(0.5, y)
	f.AutomaticSize = Enum.AutomaticSize.XY
	f.ZIndex = z
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap)
	list.Parent = f
	f.Parent = parent
	return f
end

function InfoCard.isOpen(prompt: ProximityPrompt?): boolean
	return open ~= nil and (prompt == nil or open == prompt)
end

--- True just after the card closed: the click that closed it must not press the thing behind it too.
function InfoCard.justClosed(): boolean
	return os.clock() - closedAt < K.IgnoreSeconds
end

local function tween(
	o: Instance,
	seconds: number,
	style: Enum.EasingStyle,
	dir: Enum.EasingDirection,
	to: { [string]: any }
)
	local t = TweenService:Create(o, TweenInfo.new(seconds, style, dir), to)
	t:Play()
	return t
end

--- Closes the card: it shrinks away and the dark fades (`bought`: it hops up first, as if handed over).
function InfoCard.close(bought: boolean?)
	open = nil
	local sg = gui
	if not sg then
		return
	end
	gui = nil
	closedAt = os.clock()
	local A = K.Anim
	for _, d in sg:GetDescendants() do
		if d:IsA("UIScale") then
			if bought and d.Parent and d.Parent.Name == "Card" then
				tween(
					d,
					A.Hop,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out,
					{ Scale = A.HopScale }
				)
				task.delay(A.Hop, function()
					tween(d, A.Close, Enum.EasingStyle.Back, Enum.EasingDirection.In, { Scale = 0 })
				end)
			else
				tween(d, A.Close, Enum.EasingStyle.Back, Enum.EasingDirection.In, { Scale = 0 })
			end
		elseif d:IsA("TextButton") and d.Name == "Dim" then
			tween(
				d,
				A.Close,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out,
				{ BackgroundTransparency = 1 }
			)
		end
	end
	task.delay(A.Close + (if bought then A.Hop else 0), function()
		sg:Destroy()
	end)
end

--- Opens the card for `prompt` (it must carry Item, Num and Facts); `buy` presses the prompt.
function InfoCard.open(prompt: ProximityPrompt, buy: () -> ())
	InfoCard.close()
	local item, price, json =
		prompt:GetAttribute("Item"), prompt:GetAttribute("Num"), prompt:GetAttribute("Facts")
	if typeof(item) ~= "string" or typeof(json) ~= "string" then
		return
	end
	open = prompt
	openedAt = os.clock()
	local sg = Instance.new("ScreenGui")
	sg.Name = "InfoCard"
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = -15
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Global
	sg.ResetOnSpawn = false
	gui = sg
	-- Modal frees the mouse from first person while the card is up
	local dim = Instance.new("TextButton")
	dim.Name = "Dim"
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Modal = true
	dim.Size = UDim2.fromScale(1, 1)
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
	dim.BackgroundTransparency = 1
	dim.Parent = sg
	tween(
		dim,
		K.Anim.Open,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out,
		{ BackgroundTransparency = S.Dim }
	)
	onPress(dim, function()
		InfoCard.close()
	end)

	local stage = Instance.new("Frame")
	stage.BackgroundTransparency = 1
	stage.AnchorPoint = Vector2.one / 2
	stage.Position = UDim2.fromScale(0.5, 0.5)
	stage.Size = UDim2.fromOffset(S.Design.X, S.Design.Y)
	stage.ZIndex = 2
	stage.Parent = sg
	local fit = Instance.new("UIScale")
	local cam = workspace.CurrentCamera
	local function refit() -- every resize: a window still opening or a phone turning (same as Ui/Bill)
		fit.Scale = math.min(cam.ViewportSize.X / S.Design.X, cam.ViewportSize.Y / S.Design.Y)
	end
	refit()
	local resized = cam:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
	sg.Destroying:Connect(function()
		resized:Disconnect()
	end)
	fit.Parent = stage

	local size = S.Sizes.Equipment
	local card = Instance.new("ImageButton")
	card.Name = "Card"
	card.BackgroundTransparency = 1
	card.AutoButtonColor = false
	card.Image = `{Icons.Base}card_wood_Equipment.png`
	card.AnchorPoint = Vector2.one / 2
	card.Position = UDim2.new(0.5, 0, 0, K.CardY)
	card.Size = UDim2.fromOffset(size.X, size.Y)
	card.ZIndex = 5
	card.Parent = stage
	-- cancel left, confirm right
	local U = K.Buttons
	for side, art in { [-1] = U.No, [1] = U.Yes } do
		local b = Instance.new("ImageButton")
		b.Name = if side > 0 then "Yes" else "No"
		b.BackgroundTransparency = 1
		b.AutoButtonColor = false
		b.Image = `{Icons.Base}{art}.png`
		b.ScaleType = Enum.ScaleType.Fit
		b.AnchorPoint = Vector2.one / 2
		b.Position = UDim2.new(0.5, side * U.Out, 0, K.CardY)
		b.Size = UDim2.fromOffset(U.Size, U.Size)
		b.ZIndex = 6
		b.Parent = stage
		-- pops in after the card, one then the other; grows a little under the mouse
		local A = K.Anim
		local grow = Instance.new("UIScale")
		grow.Scale = 0
		grow.Parent = b
		task.delay(A.ButtonDelay * (if side > 0 then 2 else 1), function()
			tween(grow, A.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		end)
		b.MouseEnter:Connect(function()
			tween(
				grow,
				A.Hover,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out,
				{ Scale = A.HoverScale }
			)
		end)
		b.MouseLeave:Connect(function()
			tween(grow, A.Hover, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1 })
		end)
		onPress(b, function()
			InfoCard.close(side > 0)
			if side > 0 then
				buy()
			end
		end)
	end
	local pop = Instance.new("UIScale")
	pop.Scale = 0
	pop.Parent = card
	-- the card's own picture when it is a card, else the stall icon
	local P = S.Picture.Equipment
	local art = if table.find(C.Cards.Equipment, item) then `card_{item}` else `item_{item}`
	local pic = image(card, art, UDim2.fromOffset(P.Size * size.X, P.Size * size.X), 6)
	pic.AnchorPoint = Vector2.one / 2
	pic.Position = UDim2.fromScale(0.5, P.Y)
	local B = S.Band
	local band = row(card, B.Y, B.Gap, 7)
	image(band, "ev_coin", UDim2.fromOffset(B.Size, B.Size), 7)
	number(band, B.Size, S.Ink, if typeof(price) == "number" then tostring(price) else "", 7).LayoutOrder =
		1

	-- the paper strip: what one more does
	local G = S.Sign
	local sign = row(stage, 0, G.Gap, 10)
	sign.Position = UDim2.new(0.5, 0, 0, K.SignY)
	sign.Size = UDim2.fromOffset(0, G.Height)
	sign.AutomaticSize = Enum.AutomaticSize.X
	sign.BackgroundTransparency = 0
	sign.BackgroundColor3 = S.Paper
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = sign
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = S.Ink, 6
	edge.Parent = sign
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 26), UDim.new(0, 26)
	pad.Parent = sign
	local ok, facts = pcall(HttpService.JSONDecode, HttpService, json)
	for i, fact in if ok and typeof(facts) == "table" then facts else {} do
		local part = row(sign, 0, 6, 11)
		part.LayoutOrder = i
		for k, a in fact.a do
			image(part, a, UDim2.fromOffset(G.Icon, G.Icon), 12).LayoutOrder = k
		end
		if fact.t ~= "" then
			local color = if fact.g > 0 then Look.Good elseif fact.g < 0 then Look.Bad else S.Ink
			number(part, G.Text, color, fact.t, 12).LayoutOrder = #fact.a + 1
		end
	end

	-- the card pops up, the strip slides up under it a moment later
	local A = K.Anim
	local signScale = Instance.new("UIScale")
	signScale.Parent = sign
	sign.Position = UDim2.new(0.5, 0, 0, K.SignY + A.SignRise)
	signScale.Scale = 0
	sg.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	tween(pop, A.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
	task.delay(A.ButtonDelay, function()
		tween(signScale, A.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		tween(
			sign,
			A.Open,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out,
			{ Position = UDim2.new(0.5, 0, 0, K.SignY) }
		)
	end)
end

return InfoCard
