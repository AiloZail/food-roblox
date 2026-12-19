--!strict
-- SettingsBill - the player's settings as a bill on the spike (user 2026-12-18, Config/BillLook): one row per setting,
-- an icon and its control (pencil-line slider, tick / cross, three growing bars). Reads and writes
-- SettingsController (Get / Set). Opened by the gear on the lobby bill and on the day's receipt; the tick closes it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local BL = require(ReplicatedStorage.Shared.Config.BillLook)
local K = require(ReplicatedStorage.Shared.Config.ReceiptLook)
local Cfg = require(ReplicatedStorage.Shared.Config.Settings)
local Bill = require(script.Parent.Bill)

local SettingsBill = {}

local current: ScreenGui? = nil
local conns: { RBXScriptConnection } = {}
-- each control's redraw from the current value: run on SettingsController.Changed, so saved settings that
-- arrive while the bill is open show at once (QA 2026-12-18)
local redraws: { () -> () } = {}

local function settings(): any
	return Knit.GetController("SettingsController")
end

local function round(g: GuiObject)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = g
end

local function hit(parent: Instance, size: Vector2): TextButton
	local b = Instance.new("TextButton")
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Size = UDim2.fromOffset(size.X, size.Y)
	b.Parent = parent
	return b
end

-- a pencil line with a round knob; drag or tap anywhere along it
local function slider(parent: Instance, key: string)
	local S = BL.Slider
	local lo, hi = Cfg.Ranges[key][1], Cfg.Ranges[key][2]
	local track = hit(parent, Vector2.new(S.Width, BL.Row))
	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.BackgroundColor3 = BL.Ink
	line.AnchorPoint = Vector2.new(0, 0.5)
	line.Position = UDim2.fromScale(0, 0.5)
	line.Size = UDim2.new(1, 0, 0, S.Line)
	line.Parent = track
	round(line)
	local knob = Instance.new("Frame")
	knob.BackgroundColor3 = K.Paper
	knob.AnchorPoint = Vector2.one / 2
	knob.Size = UDim2.fromOffset(S.Knob, S.Knob)
	knob.Parent = line
	round(knob)
	local ring = Instance.new("UIStroke")
	ring.Color = BL.Ink
	ring.Thickness = S.KnobStroke
	ring.Parent = knob
	local function show(v: number)
		knob.Position = UDim2.fromScale(math.clamp((v - lo) / (hi - lo), 0, 1), 0.5)
	end
	show(settings():Get(key))
	local dragging = false
	table.insert(redraws, function()
		if not dragging then
			show(settings():Get(key))
		end
	end)
	local function at(x: number)
		-- only x is used, so the top-bar inset does not matter
		local a = math.clamp((x - line.AbsolutePosition.X) / line.AbsoluteSize.X, 0, 1)
		show(lo + a * (hi - lo))
		settings():Set(key, lo + a * (hi - lo))
	end
	track.InputBegan:Connect(function(io: InputObject)
		if
			io.UserInputType == Enum.UserInputType.MouseButton1
			or io.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			at(io.Position.X)
		end
	end)
	table.insert(
		conns,
		UserInputService.InputChanged:Connect(function(io: InputObject)
			if
				dragging
				and (
					io.UserInputType == Enum.UserInputType.MouseMovement
					or io.UserInputType == Enum.UserInputType.Touch
				)
			then
				at(io.Position.X)
			end
		end)
	)
	table.insert(
		conns,
		UserInputService.InputEnded:Connect(function(io: InputObject)
			if
				io.UserInputType == Enum.UserInputType.MouseButton1
				or io.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end)
	)
end

-- green tick = on, cross = off
local function toggle(parent: Instance, key: string)
	local b: ImageButton
	local function show()
		b.Image = Bill.url(if settings():Get(key) then BL.Images.Tick else BL.Images.Cross)
	end
	b = Bill.button(parent, BL.Images.Tick, BL.Toggle, nil, function()
		settings():Set(key, not settings():Get(key))
		show()
	end)
	show()
	table.insert(redraws, show)
end

-- three bars growing left to right; the chosen step and the ones under it are filled
local function steps(parent: Instance, key: string)
	local B = BL.Bars
	local choices = Cfg.Choices[key]
	local tall = B.Heights[#B.Heights]
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(#choices * (B.Width + B.Gap), BL.Row)
	holder.Parent = parent
	local bars: { Frame } = {}
	local function show()
		local at = table.find(choices, settings():Get(key)) or #choices
		for k, bar in bars do
			bar.BackgroundTransparency = if k <= at then 0 else 1
		end
	end
	for k = 1, #choices do
		-- the tap area is the full row height; the drawn bar sits on the bottom line
		local tap = hit(holder, Vector2.new(B.Width + B.Gap, BL.Row))
		tap.Position = UDim2.fromOffset((k - 1) * (B.Width + B.Gap), 0)
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = BL.Ink
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.new(0, 0, 0.5, tall / 2)
		bar.Size = UDim2.fromOffset(B.Width, B.Heights[k])
		bar.Parent = tap
		local s = Instance.new("UIStroke")
		s.Color = BL.Ink
		s.Thickness = B.Stroke
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = bar
		bars[k] = bar
		tap.Activated:Connect(function()
			settings():Set(key, choices[k])
			show()
		end)
	end
	show()
	table.insert(redraws, show)
end

function SettingsBill.open()
	SettingsBill.close()
	local sg, st, paper = Bill.stage("SettingsBill", BL.SettingsOrder, BL.SettingsX, BL.SettingsDim)
	local icon = Vector2.new(BL.Row, BL.Row)
	for i, line in
		{
			{ "Mouse", "Sensitivity", slider },
			{ "CameraBob", "CameraBob", toggle },
			{ "Music", "Music", slider },
			{ "Sfx", "Sfx", slider },
			{ "Graphics", "Graphics", steps },
		} :: { { any } }
	do
		local r = Bill.row(paper, i)
		Bill.image(r, BL.Images[line[1]], icon)
		line[3](r, line[2])
	end
	table.insert(
		conns,
		settings().Changed:Connect(function()
			for _, redraw in redraws do
				redraw()
			end
		end) :: any -- a Signal connection: Disconnect like the rest
	)
	Bill.button(
		st,
		BL.Images.Tick,
		K.Button,
		Bill.buttonPos(BL.SettingsX, 0),
		SettingsBill.close,
		true
	)
	current = sg
end

function SettingsBill.close()
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	table.clear(redraws)
	if current then
		current:Destroy()
		current = nil
	end
end

function SettingsBill.isOpen(): boolean
	return current ~= nil
end

return SettingsBill
