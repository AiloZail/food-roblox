--!strict
-- Receipt - the day's results as a shop bill on a bill spike (prompt 59, version 3, user 2026-12-17), and the day 15
-- bill with its gold stamp and two picture buttons (keep going / open a new branch). Pictures and numbers only.
-- One shown at a time; show() replaces what is up, close() takes it down.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local BL = require(ReplicatedStorage.Shared.Config.BillLook)
local K = require(ReplicatedStorage.Shared.Config.ReceiptLook)
local Bill = require(script.Parent.Bill)
local SettingsBill = require(script.Parent.SettingsBill)

local Receipt = {}

export type Facts = {
	day: number,
	served: number,
	walkouts: number,
	maxWalkouts: number,
	earned: number,
	money: number,
}

local current: ScreenGui? = nil

local function image(parent: Instance, name: string, size: Vector2): ImageLabel
	return Bill.image(parent, (K.Images :: any)[name], size)
end

local text = Bill.text
local row = Bill.row
local dashes = Bill.dashes

local function button(parent: Instance, name: string, pos: UDim2, onClick: () -> ()): ImageButton
	return Bill.button(parent, (K.Images :: any)[name], K.Button, pos, onClick, true)
end

-- the dimmed screen, the stage that scales to it, the spike and the paper (its rows go in the returned list);
-- a small gear on the paper's corner opens the settings bill over it
local function stage(): (ScreenGui, Frame, Frame)
	Receipt.close()
	local sg, st, paper = Bill.stage("Receipt", -14, K.Design.X / 2, K.Dim)
	local g = Bill.button(
		st,
		BL.Images.Gear,
		BL.Gear,
		Bill.corner(K.Design.X / 2, BL.GearInset),
		SettingsBill.open
	)
	g.ZIndex = 4
	g.Visible = false
	task.delay(K.Anim.Drop, function()
		g.Visible = true -- after the paper has landed under it
	end)
	current = sg
	return sg, st, paper
end

local function buttonPos(dx: number): UDim2
	return Bill.buttonPos(K.Design.X / 2, dx)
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
