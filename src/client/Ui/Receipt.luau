--!strict
-- Receipt - the day's results as a shop bill on a bill spike (prompt 59, version 3, user 2026-12-17), and the day 15
-- bill with its gold stamp and two picture buttons (keep going / open a new branch). Pictures and numbers only.
-- One shown at a time; show() replaces what is up, close() takes it down.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local K = require(ReplicatedStorage.Shared.Config.ReceiptLook)

local Receipt = {}

export type Facts = {
	day: number,
	served: number,
	walkouts: number,
	maxWalkouts: number,
	earned: number,
	money: number,
	xp: number,
	level: number,
	levelXp: number,
	levelNext: number,
}

local current: ScreenGui? = nil

local function image(parent: Instance, name: string, size: Vector2): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.Image = Icons.Base .. (K.Images :: any)[name] .. ".png"
	i.ScaleType = Enum.ScaleType.Fit
	i.Size = UDim2.fromOffset(size.X, size.Y)
	i.Parent = parent
	return i
end

local function text(parent: Instance, s: string, size: number?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = K.Font
	t.TextSize = size or K.TextSize
	t.TextColor3 = K.Ink
	t.Text = s
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Parent = parent
	return t
end

local function row(parent: Instance, order: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.AutomaticSize = Enum.AutomaticSize.XY
	f.LayoutOrder = order
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 14)
	l.Parent = f
	f.Parent = parent
	return f
end

local function dashes(parent: Instance, order: number)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, 0, 0, 4)
	f.LayoutOrder = order
	f.Parent = parent
	local n = 14
	for k = 0, n - 1 do
		local d = Instance.new("Frame")
		d.BorderSizePixel = 0
		d.BackgroundColor3 = K.Dash
		d.Size = UDim2.new(0.5 / n, 0, 1, 0)
		d.Position = UDim2.fromScale(k / n, 0)
		d.Parent = f
	end
end

local function button(parent: Instance, name: string, pos: UDim2, onClick: () -> ()): ImageButton
	local b = Instance.new("ImageButton")
	b.BackgroundTransparency = 1
	b.Image = Icons.Base .. (K.Images :: any)[name] .. ".png"
	b.ScaleType = Enum.ScaleType.Fit
	b.AnchorPoint = Vector2.one / 2
	b.Size = UDim2.fromOffset(K.Button.X, K.Button.Y)
	b.Position = pos
	b.Parent = parent
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local fired = false
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(K.Anim.Press), { Scale = 1.08 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(K.Anim.Press), { Scale = 1 }):Play()
	end)
	b.Activated:Connect(function()
		if fired then
			return
		end
		fired = true
		TweenService:Create(scale, TweenInfo.new(K.Anim.Press), { Scale = 0.9 }):Play()
		onClick()
	end)
	return b
end

-- the dimmed screen, the stage that scales to it, the spike and the paper (its rows go in the returned list)
local function stage(): (ScreenGui, Frame, Frame)
	Receipt.close()
	local sg = Instance.new("ScreenGui")
	sg.Name = "Receipt" -- CameraController frees the aim dot while it is up
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = -14
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- the rows draw over their paper
	-- Modal frees the mouse from first person while the bill is up
	local dim = Instance.new("TextButton")
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Modal = true
	dim.Size = UDim2.fromScale(1, 1)
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
	dim.BackgroundTransparency = 1
	dim.Parent = sg
	TweenService:Create(dim, TweenInfo.new(K.Anim.Drop), { BackgroundTransparency = K.Dim }):Play()

	local st = Instance.new("Frame")
	st.BackgroundTransparency = 1
	st.AnchorPoint = Vector2.one / 2
	st.Position = UDim2.fromScale(0.5, 0.5)
	st.Size = UDim2.fromOffset(K.Design.X, K.Design.Y)
	st.Parent = sg
	local fit = Instance.new("UIScale")
	local view = workspace.CurrentCamera.ViewportSize
	fit.Scale = math.min(view.X / K.Design.X, view.Y / K.Design.Y)
	fit.Parent = st

	local S = K.Spike
	local paperTop = K.PaperY - K.PaperSize.Y / 2
	local base = Instance.new("Frame")
	base.BorderSizePixel = 0
	base.BackgroundColor3 = S.Color
	base.AnchorPoint = Vector2.new(0.5, 0)
	base.Size = UDim2.fromOffset(S.Base.X, S.Base.Y)
	base.Position = UDim2.fromOffset(K.Design.X / 2, K.PaperY + K.PaperSize.Y / 2 + 6)
	base.Parent = st
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0.5, 0)
	bc.Parent = base
	-- the tip pokes out through the paper's top (in front of it); the foot runs from under the paper to the base
	for _, seg in { { paperTop - S.Above, S.Above + 14, 3 }, { paperTop, K.PaperSize.Y + 10, 1 } } do
		local rod = Instance.new("Frame")
		rod.BorderSizePixel = 0
		rod.BackgroundColor3 = S.Color
		rod.AnchorPoint = Vector2.new(0.5, 0)
		rod.Size = UDim2.fromOffset(S.Width, seg[2])
		rod.Position = UDim2.fromOffset(K.Design.X / 2, seg[1])
		rod.ZIndex = seg[3]
		rod.Parent = st
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0.5, 0)
		rc.Parent = rod
	end

	local paper = Instance.new("Frame")
	paper.BorderSizePixel = 0
	paper.BackgroundColor3 = K.Paper
	paper.AnchorPoint = Vector2.one / 2
	paper.Size = UDim2.fromOffset(K.PaperSize.X, K.PaperSize.Y)
	paper.Position = UDim2.fromOffset(K.Design.X / 2, K.PaperY - K.Design.Y) -- drops onto the spike
	paper.Rotation = -2
	paper.ZIndex = 2
	paper.Parent = st
	local edge = Instance.new("UIStroke")
	edge.Color = K.PaperEdge
	edge.Thickness = 2
	edge.Parent = paper
	local pad = Instance.new("UIPadding")
	for _, side in { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } do
		(pad :: any)[side] = UDim.new(0, K.Pad)
	end
	pad.PaddingTop = UDim.new(0, K.Pad + 16) -- under the spike's hole
	pad.Parent = paper
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, K.RowGap)
	list.Parent = paper
	TweenService:Create(
		paper,
		TweenInfo.new(K.Anim.Drop, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.fromOffset(K.Design.X / 2, K.PaperY) }
	):Play()

	sg.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	current = sg
	return sg, st, paper
end

local function buttonPos(dx: number): UDim2
	return UDim2.fromOffset(
		K.Design.X / 2 + K.PaperSize.X / 2 + K.ButtonGap + K.Button.X / 2 + dx,
		K.PaperY + K.PaperSize.Y / 2 - K.Button.Y / 2
	)
end

--- The day's bill. onDone runs once, when the tick is clicked.
function Receipt.show(f: Facts, onDone: () -> ())
	local _, st, paper = stage()
	local icon = Vector2.new(K.Icon, K.Icon)
	local r = row(paper, 1)
	image(r, "Day", icon)
	text(r, tostring(f.day))
	r = row(paper, 2)
	image(r, "Plate", icon)
	text(r, tostring(f.served))
	r = row(paper, 3)
	for k = 1, f.maxWalkouts do
		image(r, if k <= f.walkouts then "WalkOut" else "WalkIn", Vector2.new(K.Sign, K.Sign))
	end
	r = row(paper, 4)
	image(r, "Coin", icon)
	text(r, `+{f.earned}`)
	dashes(paper, 5)
	r = row(paper, 6)
	-- marker over the money total: the row's own background, so it is not a list item
	r.BackgroundColor3 = K.Highlight
	r.BackgroundTransparency = 0.15
	r.Rotation = -1.5
	local hp = Instance.new("UIPadding")
	hp.PaddingLeft, hp.PaddingRight = UDim.new(0, 8), UDim.new(0, 12)
	hp.Parent = r
	image(r, "Purse", icon)
	text(r, tostring(f.money), K.TextSize + 6)
	r = row(paper, 7)
	image(r, "Chef", icon)
	local col = Instance.new("Frame")
	col.BackgroundTransparency = 1
	col.AutomaticSize = Enum.AutomaticSize.XY
	col.Parent = r
	local cl = Instance.new("UIListLayout")
	cl.SortOrder = Enum.SortOrder.LayoutOrder
	cl.Padding = UDim.new(0, 2)
	cl.Parent = col
	text(col, `+{f.xp}`)
	local barRow = row(col, 2)
	local B = K.Bar
	local back = Instance.new("Frame")
	back.BorderSizePixel = 0
	back.BackgroundColor3 = B.Back
	back.Size = UDim2.fromOffset(B.Size.X, B.Size.Y)
	back.Parent = barRow
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0.5, 0)
	bc.Parent = back
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = B.Fill
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = back
	bc:Clone().Parent = fill
	text(barRow, tostring(f.level), K.TextSize - 10)
	local at = if f.levelNext > 0 then math.clamp(f.levelXp / f.levelNext, 0, 1) else 0
	TweenService
		:Create(fill, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(at, 1) })
		:Play()

	button(st, "Done", buttonPos(0), function()
		Receipt.close()
		onDone()
	end)
end

--- The day 15 bill: a gold stamp of the day and two picture buttons. Each runs once.
function Receipt.showBranch(day: number, onKeep: () -> (), onBranch: () -> ())
	local _, st, paper = stage()
	local St = K.Stamp
	local layout = paper:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout:Destroy() -- one stamp in the middle, not a list
	end
	local rng = Random.new()
	for _ = 1, St.Confetti do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = St.Colors[rng:NextInteger(1, #St.Colors)]
		bit.AnchorPoint = Vector2.one / 2
		bit.Size = UDim2.fromOffset(rng:NextInteger(8, 14), rng:NextInteger(4, 7))
		bit.Position = UDim2.fromScale(rng:NextNumber(0.02, 0.98), rng:NextNumber(0.05, 0.95))
		bit.Rotation = rng:NextNumber(0, 180)
		bit.Parent = paper
	end
	local stamp = text(paper, tostring(day))
	stamp.AutomaticSize = Enum.AutomaticSize.None
	stamp.AnchorPoint = Vector2.one / 2
	stamp.Position = UDim2.fromScale(0.5, 0.45)
	stamp.Size = UDim2.fromScale(0.85, St.Height)
	stamp.TextScaled = true
	stamp.TextColor3 = St.Color
	stamp.Rotation = -8
	stamp.ZIndex = 2
	local s = Instance.new("UIStroke")
	s.Color = St.Stroke
	s.Thickness = 6
	s.Parent = stamp
	TweenService:Create(
		stamp,
		TweenInfo.new(
			K.Anim.Drop,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out,
			0,
			false,
			K.Anim.Drop
		),
		{ Rotation = -4 }
	):Play()
	local done = false
	local function once(fn: () -> ()): () -> ()
		return function()
			if not done then
				done = true
				Receipt.close()
				fn()
			end
		end
	end
	button(st, "Keep", buttonPos(0) - UDim2.fromOffset(0, K.Button.Y + 16), once(onKeep))
	button(st, "Branch", buttonPos(0), once(onBranch))
end

function Receipt.close()
	if current then
		current:Destroy()
		current = nil
	end
end

function Receipt.isOpen(): boolean
	return current ~= nil
end

return Receipt
