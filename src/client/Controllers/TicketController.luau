--!strict
-- TicketController - kitchen order tickets, top-left of the screen while you stand in the kitchen (prompt 33, user
-- chose A 2026-12-14: paper tickets pegged on a rope). One ticket per table (ReplicatedStorage.OrderTickets, from
-- CustomerService), oldest left: table number, one picture per dish (green ring = cooked, faded = served) and the
-- table's patience bar. Past Icons.Ticket.Shown the rest wait in a pile with +N; a finished ticket falls off.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)

local TicketController = Knit.CreateController({ Name = "TicketController" })

local T = Icons.Ticket
local BASE = Icons.Base

type View = {
	root: CanvasGroup,
	paper: ImageLabel,
	peg: ImageLabel,
	num: TextLabel,
	dishes: { { pic: ImageLabel, ring: Frame } },
	barBack: Frame,
	bar: Frame,
	width: number, -- of ticket height
}

local function new(class: string, parent: Instance?, props: { [string]: any }): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end

local function round(parent: Instance, r: UDim)
	new("UICorner", parent, { CornerRadius = r })
end

local function image(parent: Instance, file: string, z: number): ImageLabel
	return new("ImageLabel", parent, {
		BackgroundTransparency = 1,
		Image = BASE .. file,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = z,
	})
end

local function widthFor(n: number): number
	return math.max(T.MinWidth, n * T.DishWidth + T.DishWidth * 0.55)
end

function TicketController:KnitStart()
	local folder = ReplicatedStorage:WaitForChild("OrderTickets", 20)
	if not folder then
		warn("[Ticket] no OrderTickets")
		return
	end
	local player = Players.LocalPlayer
	local gui = new("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "KruaTickets",
		ResetOnSpawn = false,
		IgnoreGuiInset = false, -- below Roblox's top bar buttons
		Enabled = false,
	})
	local rope = image(gui, T.Rope, 1)
	rope.ScaleType = Enum.ScaleType.Tile
	local views: { [Configuration]: View } = {}
	local pile = new("Frame", gui, { BackgroundTransparency = 1, Visible = false })
	local pileSheets = { image(pile, T.Paper, 2), image(pile, T.Paper, 2) }
	local pilePeg = image(pile, T.Peg, 4)
	local pileNum = new("TextLabel", pile, {
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextColor3 = T.Ink,
		TextScaled = true,
		ZIndex = 3,
	})

	local function H(): number
		return gui.AbsoluteSize.Y * T.Height
	end

	local function make(cfg: Configuration): View
		local dishes = string.split(cfg:GetAttribute("Dishes") or "", ",")
		local root = new("CanvasGroup", gui, { BackgroundTransparency = 1, ZIndex = 2 })
		local v: View = {
			root = root,
			paper = image(root, T.Paper, 1),
			peg = image(gui, T.Peg, 4), -- outside the group so it sits over the rope
			num = new("TextLabel", root, {
				BackgroundTransparency = 1,
				Font = Enum.Font.FredokaOne,
				TextColor3 = T.Ink,
				TextScaled = true,
				Text = tostring(cfg:GetAttribute("Table") or ""),
				ZIndex = 3,
			}),
			dishes = {},
			barBack = new(
				"Frame",
				root,
				{ BackgroundColor3 = T.BarBack, BorderSizePixel = 0, ZIndex = 3 }
			),
			bar = nil :: any,
			width = widthFor(#dishes),
		}
		v.paper.Size = UDim2.fromScale(1, 1)
		round(v.barBack, UDim.new(0.5, 0))
		new("UIStroke", v.barBack, { Color = T.Ink, Thickness = 1.5 })
		v.bar = new(
			"Frame",
			v.barBack,
			{ BorderSizePixel = 0, ZIndex = 4, Size = UDim2.fromScale(1, 1) }
		)
		round(v.bar, UDim.new(0.5, 0))
		local circle = new("Frame", root, {
			BackgroundTransparency = 1,
			ZIndex = 2,
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
		round(circle, UDim.new(0.5, 0))
		new("UIStroke", circle, { Color = T.Ink, Thickness = 2 })
		v.num.Parent = circle
		v.num.Size = UDim2.fromScale(0.8, 0.8)
		v.num.Position = UDim2.fromScale(0.1, 0.1)
		for _, d in dishes do
			local ring = new("Frame", root, {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 2,
				Visible = false,
			})
			round(ring, UDim.new(0.5, 0))
			new("UIStroke", ring, { Color = T.Ready, Thickness = 3 })
			local pic = image(root, `item_{d}.png`, 3)
			pic.ScaleType = Enum.ScaleType.Fit
			pic.AnchorPoint = Vector2.new(0.5, 0.5)
			table.insert(v.dishes, { pic = pic, ring = ring })
		end
		return v
	end

	-- sizes inside a ticket, in pixels from the ticket height h
	local function inner(v: View, h: number)
		local w = v.width * h
		local circle = v.num.Parent :: Frame
		circle.Size = UDim2.fromOffset(T.Number * h, T.Number * h)
		circle.Position = UDim2.fromOffset(w / 2, h * 0.28)
		local n = #v.dishes
		for k, d in v.dishes do
			local x = w / 2 + (k - (n + 1) / 2) * T.DishWidth * h
			d.pic.Size = UDim2.fromOffset(T.Dish * h, T.Dish * h)
			d.pic.Position = UDim2.fromOffset(x, h * 0.57)
			d.ring.Size = UDim2.fromOffset(T.Dish * h * 1.08, T.Dish * h * 1.08)
			d.ring.Position = d.pic.Position
		end
		v.barBack.Size = UDim2.fromOffset(w * 0.74, T.BarHeight * h)
		v.barBack.Position = UDim2.fromOffset(w * 0.13, h * 0.83)
	end

	local function paint(cfg: Configuration, v: View)
		local state = cfg:GetAttribute("State") or ""
		for k, d in v.dishes do
			local s = string.sub(state, k, k)
			d.ring.Visible = s == "1"
			d.pic.ImageTransparency = if s == "2" then T.ServedFade else 0
		end
		v.bar.Size = UDim2.fromScale(math.clamp(cfg:GetAttribute("Bar") or 1, 0, 1), 1)
		v.bar.BackgroundColor3 = cfg:GetAttribute("BarColor") or T.Ready
	end

	local function layout(animate: boolean)
		local list = {}
		for _, c in folder:GetChildren() do
			if c:IsA("Configuration") and views[c] then
				table.insert(list, c)
			end
		end
		table.sort(list, function(a, b)
			return (a:GetAttribute("Seq") or 0) < (b:GetAttribute("Seq") or 0)
		end)
		local h = H()
		local ropeY = gui.AbsoluteSize.Y * T.Top
		local ticketY = ropeY + h * T.RopeHeight * 0.3
		local x = gui.AbsoluteSize.Y * T.Left
		local info = TweenInfo.new(
			if animate then T.Slide else 0,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)
		local pegW, pegH = T.PegSize.X * h, T.PegSize.Y * h
		for i, c in list do
			local v = views[c]
			local shown = i <= T.Shown
			v.root.Visible = shown
			v.peg.Visible = shown
			if not shown then
				-- waits in the pile, so it slides out from there when its turn comes
				v.root.Position = UDim2.fromOffset(x, ticketY)
				v.peg.Position = UDim2.fromOffset(x, ropeY)
				continue
			end
			local w = v.width * h
			v.root.Size = UDim2.fromOffset(w, h)
			inner(v, h)
			v.peg.Size = UDim2.fromOffset(pegW, pegH)
			TweenService:Create(v.root, info, { Position = UDim2.fromOffset(x, ticketY) }):Play()
			TweenService:Create(
				v.peg,
				info,
				{ Position = UDim2.fromOffset(x + w / 2 - pegW / 2, ropeY - pegH * 0.3) }
			):Play()
			x += w + T.Gap * gui.AbsoluteSize.Y
		end
		local extra = #list - T.Shown
		pile.Visible = extra > 0
		if extra > 0 then
			local w = T.MinWidth * h
			pile.Position = UDim2.fromOffset(x, ticketY)
			pile.Size = UDim2.fromOffset(w, h)
			for k, s in pileSheets do
				s.Size = UDim2.fromScale(1, 1)
				s.Position =
					UDim2.fromOffset((k - 1) * T.PileOffset * h, (k - 1) * T.PileOffset * h)
				s.Rotation = (k - 1) * 4
			end
			pilePeg.Size = UDim2.fromOffset(pegW, pegH)
			pilePeg.Position = UDim2.fromOffset(w / 2 - pegW / 2, ropeY - pegH * 0.3 - ticketY)
			pileNum.Text = `+{extra}`
			pileNum.Size = UDim2.fromScale(0.7, 0.4)
			pileNum.Position = UDim2.fromScale(0.15, 0.3)
			x += w + T.Gap * gui.AbsoluteSize.Y
		end
		local ropeH = math.max(4, h * T.RopeHeight)
		rope.Visible = #list > 0
		rope.Position = UDim2.fromOffset(0, ropeY - ropeH / 2)
		rope.Size = UDim2.fromOffset(x, ropeH)
		rope.TileSize = UDim2.fromOffset(ropeH * 4, ropeH)
	end

	local function add(c: Instance)
		if not c:IsA("Configuration") or views[c] then
			return
		end
		local v = make(c)
		views[c] = v
		paint(c, v)
		c.AttributeChanged:Connect(function()
			paint(c, v)
		end)
		local h = H()
		v.root.Position = UDim2.fromOffset(gui.AbsoluteSize.Y * T.Left, -h) -- drops in from above
		v.peg.Position = UDim2.fromOffset(gui.AbsoluteSize.Y * T.Left, -h)
		layout(true)
	end

	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(c)
		local v = views[c :: Configuration]
		if not v then
			return
		end
		views[c :: Configuration] = nil
		v.peg:Destroy()
		-- all served: the ticket comes off the peg and falls away
		local info = TweenInfo.new(T.Drop, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local fall = TweenService:Create(v.root, info, {
			Position = v.root.Position + UDim2.fromOffset(0, H() * 1.5),
			Rotation = 25,
			GroupTransparency = 1,
		})
		fall.Completed:Connect(function()
			v.root:Destroy()
		end)
		fall:Play()
		layout(true)
	end)
	for _, c in folder:GetChildren() do
		add(c)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		layout(false)
	end)

	-- shown only while you stand in the kitchen (user 2026-12-14: "เฉพาะในครัว")
	task.spawn(function()
		while true do
			local root = player.Character
				and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			gui.Enabled = root ~= nil
				and Arrange.inZone(L.Shop :: any, "Kitchen", root.Position.X, root.Position.Z)
			task.wait(T.CheckSeconds)
		end
	end)
end

return TicketController
