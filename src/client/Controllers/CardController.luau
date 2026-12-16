--!strict
-- CardController - the card screen after closing (GDD 9): the cards of one round, the time left, who voted for what, and
-- the winner. Draws GameState.CardOffer (JSON from DayCycleService) and sends votes; the server decides.
-- Pictures and numbers only (GDD 4). Looks in Config/CardLook Screen.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.CardLook)
local CardFacts = require(ReplicatedStorage.Shared.Core.CardFacts)
local CardFlip = require(script.Parent.Parent.Ui.CardFlip)
local EventArt = require(script.Parent.Parent.Ui.EventArt)

local S = Look.Screen

local CardController = Knit.CreateController({ Name = "CardController" })

type Offer = {
	round: string,
	names: { string },
	fee: number?,
	facts: { [string]: { CardFacts.Fact } },
	seconds: number,
	endsAt: number,
	votes: { { u: number, n: string } },
	pick: string?,
}
type CardUi = {
	name: string,
	root: ImageButton,
	scale: UIScale,
	glow: ImageLabel,
	shade: ImageLabel,
	faces: Frame,
	base: number,
	step: ((number) -> ())?,
	hover: boolean,
	open: boolean, -- turned face up
}

local function image(parent: Instance, art: string, size: UDim2, pos: UDim2, z: number): ImageLabel
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency = 1
	im.Image = `{Icons.Base}{art}.png`
	im.AnchorPoint = Vector2.one / 2
	im.ScaleType = Enum.ScaleType.Fit
	im.Size, im.Position, im.ZIndex = size, pos, z
	im.Parent = parent
	return im
end

local function frame(parent: Instance, color: Color3, size: UDim2, pos: UDim2, z: number): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.AnchorPoint = Vector2.one / 2
	f.Size, f.Position, f.ZIndex = size, pos, z
	f.Parent = parent
	return f
end

local function round(f: GuiObject, radius: UDim)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = f
end

local function stroke(f: GuiObject, color: Color3, thick: number): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color, s.Thickness = color, thick
	s.Parent = f
	return s
end

local function number(parent: Instance, size: number, color: Color3, z: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = S.Font
	t.TextSize = size
	t.TextColor3 = color
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, size)
	t.ZIndex = z
	t.Parent = parent
	return t
end

-- things side by side around a point
local function row(parent: Instance, pos: UDim2, gap: number, z: number): Frame
	local f = frame(parent, Color3.new(), UDim2.fromOffset(0, 0), pos, z)
	f.BackgroundTransparency = 1
	f.AutomaticSize = Enum.AutomaticSize.XY
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap)
	list.Parent = f
	return f
end

local function tween(o: Instance, seconds: number, style: Enum.EasingStyle, to: { [string]: any })
	TweenService:Create(o, TweenInfo.new(seconds, style, Enum.EasingDirection.Out), to):Play()
end

function CardController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	local choose = Net.client("ChooseCard")
	if not gs or not choose then
		return -- fail inert: the server picks when its time is up
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "KruaCards"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -15
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- Modal frees the mouse from first person while the screen is up; it also keeps clicks off the shop behind
	local dim = Instance.new("TextButton")
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Modal = true
	dim.Size = UDim2.fromScale(1, 1)
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
	dim.BackgroundTransparency = S.Dim
	dim.ZIndex = 1
	dim.Parent = gui
	local stage = frame(
		gui,
		Color3.new(),
		UDim2.fromOffset(S.Design.X, S.Design.Y),
		UDim2.fromScale(0.5, 0.5),
		1
	)
	stage.BackgroundTransparency = 1
	local fit = Instance.new("UIScale")
	fit.Parent = stage

	-- the three rounds and the time left
	local pips: { [string]: Frame } = {}
	local R = S.Rounds
	for i, name in C.Cards.Rounds do
		local x = (i - (#C.Cards.Rounds + 1) / 2) * (R.Size.X + R.Gap)
		local pip = frame(
			stage,
			(R.Colors :: any)[name],
			UDim2.fromOffset(R.Size.X, R.Size.Y),
			UDim2.new(0.5, x, 0, R.Y),
			3
		)
		round(pip, UDim.new(0, 6))
		stroke(pip, S.Ink, 3)
		pips[name] = pip
	end
	local T = S.Timer
	local track =
		frame(stage, S.Ink, UDim2.fromOffset(T.Size.X, T.Size.Y), UDim2.new(0.5, 0, 0, T.Y), 3)
	round(track, UDim.new(0.5, 0))
	stroke(track, S.Ink, 5)
	local fill = frame(track, T.Full, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0.5), 4)
	fill.AnchorPoint = Vector2.new(0, 0.5)
	round(fill, UDim.new(0.5, 0))
	local clock = number(track, T.Size.Y - 4, Color3.new(1, 1, 1), 5)
	clock.AnchorPoint = Vector2.one / 2
	clock.Position = UDim2.fromScale(0.5, 0.5)
	clock.TextStrokeColor3 = S.Ink
	clock.TextStrokeTransparency = 0

	-- what the shop has, while a card costs money
	local purse = row(stage, UDim2.new(0.5, S.Money.X, 0, S.Money.Y), 8, 3)
	image(purse, "ev_coin", UDim2.fromOffset(S.Money.Size, S.Money.Size), UDim2.new(), 3)
	local money = number(purse, S.Money.Size, Color3.new(1, 1, 1), 3)
	money.TextStrokeColor3 = S.Ink
	money.TextStrokeTransparency = 0

	-- the sign: what the card you point at does
	local G = S.Sign
	local sign = row(stage, UDim2.new(0.5, 0, 0, G.Y), G.Gap, 10)
	sign.AutomaticSize = Enum.AutomaticSize.X
	sign.Size = UDim2.fromOffset(0, G.Height)
	sign.BackgroundTransparency = 0
	sign.BackgroundColor3 = S.Paper
	sign.Visible = false
	round(sign, UDim.new(0, 18))
	stroke(sign, S.Ink, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 26), UDim.new(0, 26)
	pad.Parent = sign
	local signScale = Instance.new("UIScale")
	signScale.Parent = sign
	local signFor: CardUi? = nil

	local shown: Offer? = nil
	local tapped: CardUi? = nil -- touch: the first tap reads the card, the second votes for it
	local ui: { CardUi } = {}
	local revealed = false

	local function afford(card: CardUi): boolean
		local offer = shown :: Offer
		local have = (gs:GetAttribute("Money") or 0) :: number
		return not offer.fee or card.name == "Skip" or have >= offer.fee
	end

	local function read(card: CardUi?)
		if card == signFor then
			return
		end
		signFor = card
		for _, c in sign:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local facts = card and shown and shown.facts[card.name]
		sign.Visible = facts ~= nil
		if not card or not facts then
			return
		end
		for i, fact in facts do
			local part = row(sign, UDim2.new(), 6, 11)
			part.LayoutOrder = i
			for k, art in fact.a do
				local icon = image(part, art, UDim2.fromOffset(G.Icon, G.Icon), UDim2.new(), 12)
				icon.LayoutOrder = k
			end
			if fact.t ~= "" then
				local color = if fact.g > 0 then Look.Good elseif fact.g < 0 then Look.Bad else S.Ink
				local text = number(part, G.Text, color, 12)
				text.LayoutOrder = #fact.a + 1
				text.Text = fact.t
			end
		end
		sign.Position = UDim2.new(0.5, card.base * G.Follow, 0, G.Y)
		signScale.Scale = 0.7
		tween(signScale, 0.25, Enum.EasingStyle.Back, { Scale = 1 })
	end

	local function build(offer: Offer, name: string, kind: string, x: number, i: number)
		local size = (S.Sizes :: any)[kind] :: Vector2
		local root = Instance.new("ImageButton")
		root.Name = name
		root.BackgroundTransparency = 1
		root.AutoButtonColor = false
		local flips = kind ~= "Skip"
		root.Image = `{Icons.Base}{if flips then "card_boat" else "card_wood"}_{kind}.png`
		root.AnchorPoint = Vector2.one / 2
		root.Size = UDim2.fromOffset(size.X, size.Y)
		root.Position = UDim2.new(0.5, x, 0, -size.Y) -- falls in from above
		root.ZIndex = 5
		root.Parent = stage
		local scale = Instance.new("UIScale")
		scale.Parent = root
		-- the light around the card you point at, or voted for
		local glow = image(root, "card_glow", UDim2.new(1, 24, 1, 24), UDim2.fromScale(0.5, 0.5), 4)
		glow.ScaleType = Enum.ScaleType.Stretch
		glow.ImageColor3 = S.Glow
		glow.ImageTransparency = 1
		-- the same shape in black over it, while you point at another card
		local shade = glow:Clone()
		shade.Size = UDim2.fromScale(1, 1)
		shade.ImageColor3 = Color3.new()
		shade.ZIndex = 8
		shade.Parent = root

		local P = (S.Picture :: any)[kind]
		local wide = P.Size * size.X
		local art = if kind == "Skip" then "act_No" else `card_{name}`
		local pos = UDim2.fromScale(0.5, P.Y)
		local share = UDim2.fromScale(P.Size, wide / size.Y) -- of the card, so it narrows with it as it turns
		local picture = image(root, art, share, pos, 6)
		picture.ScaleType = Enum.ScaleType.Stretch
		local step
		if kind == "Special" then
			picture.ClipsDescendants = true
			step = EventArt.new(picture, name)
		end

		local B = S.Band
		local square = UDim2.fromOffset(B.Size, B.Size)
		local band = row(root, UDim2.fromScale(0.5, B.Y), B.Gap, 6)
		if kind == "Equipment" and offer.fee then
			image(band, "ev_coin", square, UDim2.new(), 7)
			number(band, B.Size, S.Ink, 7).Text = tostring(offer.fee)
		elseif kind == "Special" then
			local small = UDim2.fromOffset(B.Event * 0.6, B.Event * 0.6)
			for _, e in Look.Effects[name] or {} do
				image(band, e.Art, UDim2.fromOffset(B.Event, B.Event), UDim2.new(), 7)
				if e.Way then
					local way = if e.Way > 0 then "card_up" else "card_down"
					local arrow = image(band, way, small, UDim2.new(), 7)
					arrow.ImageColor3 = if e.Good then Look.Good else Look.Bad
				end
			end
		elseif kind == "Menu" then
			for _, item in (C.Recipes :: any)[name].Ingredients do
				image(band, `item_{item}`, square, UDim2.new(), 7)
			end
		end
		local faces = row(root, UDim2.fromScale(0.5, 0), 4, 9)

		local card: CardUi = {
			name = name,
			root = root,
			scale = scale,
			glow = glow,
			shade = shade,
			faces = faces,
			base = x,
			step = step,
			hover = false,
			open = not flips,
		}
		picture.Visible, band.Visible = not flips, not flips
		root.MouseEnter:Connect(function()
			card.hover = true
		end)
		root.MouseLeave:Connect(function()
			card.hover = false
		end)
		root.Activated:Connect(function(input: InputObject)
			if revealed or not card.open then
				return
			elseif input.UserInputType == Enum.UserInputType.Touch and tapped ~= card then
				tapped = card
			elseif afford(card) then
				choose:FireServer(name)
				scale.Scale = 0.92
			else -- cannot pay: the card shakes its head
				task.spawn(function()
					for k = 1, 6 do
						root.Rotation = if k % 2 == 0 then 4 else -4
						task.wait(0.04)
					end
					root.Rotation = 0
				end)
			end
		end)
		task.delay(i * 0.09, function()
			tween(root, 0.55, Enum.EasingStyle.Back, { Position = UDim2.new(0.5, x, 0, S.CardY) })
			if not flips then
				return
			end
			local F = S.Flip
			task.wait(F.Wait + i * F.Step)
			if not root.Parent then
				return -- the round was cut short
			end
			local turn = CardFlip.new(root, kind, art)
			root.ImageTransparency = 1 -- the slab covers it
			turn(function()
				root.Image = `{Icons.Base}card_wood_{kind}.png`
				root.ImageTransparency = 0
				picture.Visible, band.Visible = true, true
				local grow = Instance.new("UIScale")
				grow.Scale = 0
				grow.Parent = band
				tween(grow, 0.35, Enum.EasingStyle.Back, { Scale = 1 })
			end)
			card.open = true
		end)
		table.insert(ui, card)
	end

	local function clear()
		for _, card in ui do
			card.root:Destroy()
		end
		ui = {}
		tapped = nil
		read(nil)
	end

	local function open(offer: Offer)
		clear()
		revealed = false
		for name, pip in pips do
			pip.BackgroundTransparency = if name == offer.round then 0 else 0.6
			local k = if name == offer.round then 1.25 else 1
			pip.Size = UDim2.fromOffset(R.Size.X * k, R.Size.Y * k)
		end
		purse.Visible = offer.fee ~= nil
		local left = -(#offer.names - 1) / 2 * S.Step
		for i, name in offer.names do
			build(offer, name, offer.round, left + (i - 1) * S.Step, i)
		end
		if offer.fee then
			build(offer, "Skip", "Skip", left - S.SkipOut, 0)
		end
		gui.Enabled = true
	end

	local function votes(offer: Offer)
		for _, card in ui do
			for _, f in card.faces:GetChildren() do
				if f:IsA("GuiObject") then
					f:Destroy()
				end
			end
		end
		for i, vote in offer.votes do
			for _, card in ui do
				if card.name == vote.n then
					local face =
						image(card.faces, "", UDim2.fromOffset(S.Vote, S.Vote), UDim2.new(), 9)
					face.Image = `rbxthumb://type=AvatarHeadShot&id={vote.u}&w=150&h=150`
					face.BackgroundTransparency = 0
					face.BackgroundColor3 = S.Paper
					face.LayoutOrder = i
					round(face, UDim.new(0.5, 0))
					stroke(face, S.Ink, 4)
				end
			end
		end
	end

	-- the winner grows in the middle, the others drop away; an even vote first runs a light over the tied cards
	local function reveal(offer: Offer)
		revealed = true
		tapped = nil
		local count: { [string]: number } = {}
		local most = 0
		for _, vote in offer.votes do
			count[vote.n] = (count[vote.n] or 0) + 1
			most = math.max(most, count[vote.n])
		end
		local tied = {}
		for _, card in ui do
			if count[card.name] == most then
				table.insert(tied, card)
			end
		end
		if #tied > 1 then
			local stop, k = os.clock() + S.DrawSeconds, 0
			while os.clock() < stop do
				k += 1
				for i, card in tied do
					card.glow.ImageTransparency = if k % #tied + 1 == i then 0 else 1
				end
				task.wait(0.09 + 0.1 * (1 - (stop - os.clock()) / S.DrawSeconds))
			end
		end
		for _, card in ui do
			if card.name == offer.pick then
				card.glow.ImageTransparency = 0
				tween(card.scale, 0.45, Enum.EasingStyle.Back, { Scale = S.Win })
				local to = { Position = UDim2.new(0.5, 0, 0, S.CardY) }
				tween(card.root, 0.45, Enum.EasingStyle.Back, to)
			else
				card.glow.ImageTransparency = 1
				local to = { Position = UDim2.new(0.5, card.base, 0, S.Design.Y * 1.5) }
				tween(card.root, 0.5, Enum.EasingStyle.Quad, to)
			end
		end
	end

	local function refresh()
		local text = gs:GetAttribute("CardOffer")
		if type(text) ~= "string" then
			if shown then
				shown = nil
				clear()
				gui.Enabled = false
				ProximityPromptService.Enabled = true
			end
			return
		end
		local offer = HttpService:JSONDecode(text) :: Offer
		local new = not shown or shown.round ~= offer.round
		shown = offer
		if new then
			open(offer)
		end
		votes(offer)
		if offer.pick and not revealed then
			task.spawn(reveal, offer)
		end
	end
	gs:GetAttributeChangedSignal("CardOffer"):Connect(refresh)
	refresh()

	local me = Players.LocalPlayer.UserId
	RunService.RenderStepped:Connect(function(dt)
		local offer = shown
		if not offer then
			return
		end
		ProximityPromptService.Enabled = false -- the cooking close-ups turn it back on when they end
		local view = workspace.CurrentCamera.ViewportSize
		fit.Scale = math.min(view.X / S.Design.X, view.Y / S.Design.Y)
		money.Text = tostring(gs:GetAttribute("Money") or 0)

		local left = math.max(0, offer.endsAt - workspace:GetServerTimeNow())
		local hurry = left <= T.Hurry
		track.Visible = not revealed
		clock.Text = tostring(math.ceil(left))
		fill.Size = UDim2.fromScale(math.clamp(left / offer.seconds, 0.09, 1), 1)
		fill.BackgroundColor3 = if hurry then T.Low else T.Full
		track.Rotation = if hurry then math.sin(os.clock() * 30) * 1.2 else 0

		local t = os.clock()
		local mine
		for _, vote in offer.votes do
			if vote.u == me then
				mine = vote.n
			end
		end
		local at: CardUi? = tapped
		for _, card in ui do
			if card.hover then
				at = card
			end
		end
		if revealed or (at and not at.open) then
			at = nil
		end
		read(at)
		for _, card in ui do
			if card.step then
				card.step(t)
			end
			card.root.ImageColor3 = if afford(card) then Color3.new(1, 1, 1) else S.Poor
			if revealed then
				card.shade.ImageTransparency = 1
				continue
			end
			local voted = card.name == mine
			local k = math.min(1, dt * 14)
			local to = if card == at then S.Hover elseif voted then S.Voted else 1
			card.scale.Scale += (to - card.scale.Scale) * k
			-- pointed at: bright and breathing; voted for: lit and still; the rest goes dark while you point
			local faint = if card == at
				then 0.12 + 0.12 * math.sin(t * 7)
				elseif voted then 0.25
				else 1
			card.glow.ImageTransparency += (faint - card.glow.ImageTransparency) * k
			local dark = if at and card ~= at then S.Shade else 1
			card.shade.ImageTransparency += (dark - card.shade.ImageTransparency) * k
		end
	end)
end

return CardController
