--!strict
-- Bill - the paper bill on a bill spike shared by the day's receipt (Ui/Receipt), the lobby (LobbyController)
-- and the settings bill (Ui/SettingsBill). Sizes and colours from Config/ReceiptLook; images are file names under
-- Icons.Base without ".png".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local K = require(ReplicatedStorage.Shared.Config.ReceiptLook)

local Bill = {}

function Bill.url(name: string): string
	return Icons.Base .. name .. ".png"
end

function Bill.image(parent: Instance, name: string, size: Vector2): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.Image = Bill.url(name)
	i.ScaleType = Enum.ScaleType.Fit
	i.Size = UDim2.fromOffset(size.X, size.Y)
	i.Parent = parent
	return i
end

function Bill.text(parent: Instance, s: string, size: number?): TextLabel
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

function Bill.row(parent: Instance, order: number): Frame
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

function Bill.dashes(parent: Instance, order: number)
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

--- A picture button that grows on hover and dips on press. once: onClick runs only the first time.
function Bill.button(
	parent: Instance,
	name: string,
	size: Vector2,
	pos: UDim2?,
	onClick: () -> (),
	once: boolean?
): ImageButton
	local b = Instance.new("ImageButton")
	b.BackgroundTransparency = 1
	b.Image = Bill.url(name)
	b.ScaleType = Enum.ScaleType.Fit
	b.Size = UDim2.fromOffset(size.X, size.Y)
	if pos then
		b.AnchorPoint = Vector2.one / 2
		b.Position = pos
	end
	b.Parent = parent
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local fired = false
	local function to(s: number)
		TweenService:Create(scale, TweenInfo.new(K.Anim.Press), { Scale = s }):Play()
	end
	b.MouseEnter:Connect(function()
		to(1.08)
	end)
	b.MouseLeave:Connect(function()
		to(1)
	end)
	b.Activated:Connect(function()
		if fired then
			return
		end
		fired = once == true
		to(0.9)
		if not once then
			task.delay(K.Anim.Press, to, 1)
		end
		onClick()
	end)
	return b
end

--- Where a big button goes: right of the paper (centre x on the stage), dx further right.
function Bill.buttonPos(cx: number, dx: number): UDim2
	return UDim2.fromOffset(
		cx + K.PaperSize.X / 2 + K.ButtonGap + K.Button.X / 2 + dx,
		K.PaperY + K.PaperSize.Y / 2 - K.Button.Y / 2
	)
end

--- The paper's top-right corner on the stage (for the small gear).
function Bill.corner(cx: number, inset: number): UDim2
	return UDim2.fromOffset(cx + K.PaperSize.X / 2 - inset, K.PaperY - K.PaperSize.Y / 2 + inset)
end

--- A ScreenGui with the dim (a Modal button: frees the mouse from first person while up), the stage that scales to
--- the screen, the spike at stage x = cx and the paper dropping onto it. Rows go in the returned paper (a list).
function Bill.stage(
	name: string,
	displayOrder: number,
	cx: number,
	dimTo: number
): (ScreenGui, Frame, Frame)
	local sg = Instance.new("ScreenGui")
	sg.Name = name -- CameraController frees the aim dot while it is up
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = displayOrder
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- the rows draw over their paper
	local dim = Instance.new("TextButton")
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Modal = true
	dim.Size = UDim2.fromScale(1, 1)
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
	dim.BackgroundTransparency = 1
	dim.Parent = sg
	TweenService:Create(dim, TweenInfo.new(K.Anim.Drop), { BackgroundTransparency = dimTo }):Play()

	local st = Instance.new("Frame")
	st.BackgroundTransparency = 1
	st.AnchorPoint = Vector2.one / 2
	st.Position = UDim2.fromScale(0.5, 0.5)
	st.Size = UDim2.fromOffset(K.Design.X, K.Design.Y)
	st.Parent = sg
	local fit = Instance.new("UIScale")
	local cam = workspace.CurrentCamera
	-- refit on every resize: a window still opening (Studio test clients, phone turning) starts at about 1x1
	local function refit()
		fit.Scale = math.min(cam.ViewportSize.X / K.Design.X, cam.ViewportSize.Y / K.Design.Y)
	end
	refit()
	local resized = cam:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
	sg.Destroying:Connect(function()
		resized:Disconnect()
	end)
	fit.Parent = st

	local S = K.Spike
	local paperTop = K.PaperY - K.PaperSize.Y / 2
	local base = Instance.new("Frame")
	base.BorderSizePixel = 0
	base.BackgroundColor3 = S.Color
	base.AnchorPoint = Vector2.new(0.5, 0)
	base.Size = UDim2.fromOffset(S.Base.X, S.Base.Y)
	base.Position = UDim2.fromOffset(cx, K.PaperY + K.PaperSize.Y / 2 + 6)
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
		rod.Position = UDim2.fromOffset(cx, seg[1])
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
	paper.Position = UDim2.fromOffset(cx, K.PaperY - K.Design.Y) -- drops onto the spike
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
		{ Position = UDim2.fromOffset(cx, K.PaperY) }
	):Play()

	sg.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return sg, st, paper
end

return Bill
