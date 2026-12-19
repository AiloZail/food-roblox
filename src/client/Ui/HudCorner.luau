--!strict
-- HudCorner - money, time left and day in the top-left corner, no words (prompt 69, user chose 2 "one corner"
-- 2026-12-18): a wooden sign with a coin and the money hanging off the end of the ticket rope, a round paper clock
-- beside it whose ring runs out (sun in the morning, moon at night), and a paper tag "day/days" under the sign.
-- Display only; HudController feeds it every frame. Look: Icons.Corner.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local C = Icons.Corner
local W = Icons.Tag.Frame
local T = Icons.Ticket
local BASE = Icons.Base

-- shows only one half of a circle stroke; turned to sweep the arc (same trick as Ui/OxygenGauge)
local HALF = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.4999, 0),
	NumberSequenceKeypoint.new(0.5, 1),
	NumberSequenceKeypoint.new(1, 1),
})

export type Facts = {
	phase: string,
	money: number,
	secondsLeft: number?, -- nil: the phase has no clock
	fraction: number, -- of the phase left, 0..1
	day: number,
	days: number,
	ropeEnd: number?, -- px: right end of the ticket rope when it shows, else nil
}

export type Corner = { update: (f: Facts) -> () }

local function new(class: string, parent: Instance?, props: { [string]: any }): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end

local function image(parent: Instance, file: string, z: number): ImageLabel
	return new("ImageLabel", parent, {
		BackgroundTransparency = 1,
		Image = BASE .. file,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z,
	})
end

local function digits(parent: Instance, z: number): TextLabel
	return new("TextLabel", parent, {
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextColor3 = T.Ink,
		TextScaled = true,
		Text = "",
		ZIndex = z,
	})
end

local function round(parent: Instance)
	new("UICorner", parent, { CornerRadius = UDim.new(0.5, 0) })
end

local HudCorner = {}

function HudCorner.new(gui: ScreenGui): Corner
	local root = new("Frame", gui, { Name = "Corner", BackgroundTransparency = 1, Visible = false })

	-- the sign: frame_wood.png already has its two ropes on top
	local sign = new("Frame", root, { BackgroundTransparency = 1 })
	local signScale = new("UIScale", sign, {})
	local wood = image(sign, W.Image, 2)
	wood.Size = UDim2.fromScale(1, 1)
	local x0, y0, x1, y1 = W.Inner[1], W.Inner[2], W.Inner[3], W.Inner[4]
	local board = new("Frame", sign, {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(x0, y0),
		Size = UDim2.fromScale(x1 - x0, y1 - y0),
	})
	local coin = image(board, C.Coin, 3)
	coin.Size = UDim2.fromScale(0.32, 0.8)
	coin.Position = UDim2.fromScale(0.04, 0.1)
	local money = digits(board, 3)
	money.Size = UDim2.fromScale(0.6, 0.7)
	money.Position = UDim2.fromScale(0.37, 0.15)

	-- the day tag under the sign
	local tag = image(root, T.Paper, 2)
	tag.ScaleType = Enum.ScaleType.Stretch
	local day = digits(tag, 3)
	day.Size = UDim2.fromScale(0.8, 0.8)
	day.Position = UDim2.fromScale(0.1, 0.1)

	-- the paper clock
	local clock = new("Frame", root, { BackgroundColor3 = Icons.Tag.Paper, ZIndex = 2 })
	round(clock)
	new("UIStroke", clock, { Color = T.Ink, Thickness = 2 })
	local track = new("Frame", clock, { BackgroundTransparency = 1, ZIndex = 3 })
	round(track)
	local trackStroke = new("UIStroke", track, { Color = C.Track })
	local fills: { UIStroke } = {}
	local grads: { UIGradient } = {}
	local halves: { { clip: Frame, ring: Frame } } = {}
	for i = 1, 2 do
		local clip =
			new("Frame", clock, { BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4 })
		local ring = new("Frame", clip, { BackgroundTransparency = 1, ZIndex = 4 })
		round(ring)
		fills[i] = new("UIStroke", ring, {})
		grads[i] = new("UIGradient", fills[i], { Transparency = HALF })
		halves[i] = { clip = clip, ring = ring }
	end
	local secs = digits(clock, 5)
	secs.Size = UDim2.fromScale(0.5, 0.42)
	secs.Position = UDim2.fromScale(0.25, 0.29)
	local badge = image(root, C.Sun, 6)

	local lastMoney: number? = nil
	local lastH = -1

	local function place(h: number, ropeEnd: number?)
		local signH = C.Sign * h
		local signW = signH * 4 / 3
		local gap = C.Gap * h
		local x = ropeEnd or T.Left * h
		local top = C.RopeY * h
		sign.Position = UDim2.fromOffset(x, top)
		sign.Size = UDim2.fromOffset(signW, signH)
		local tagW, tagH = C.DayTag.X * h, C.DayTag.Y * h
		tag.Size = UDim2.fromOffset(tagW, tagH)
		tag.Position = UDim2.fromOffset(x + (signW - tagW) / 2, top + signH + gap * 0.3)
		if h == lastH then
			return
		end
		lastH = h
		local d = C.Clock * h
		local t = math.max(2, C.ClockThickness * d)
		clock.Size = UDim2.fromOffset(d, d)
		local inner = d - 2 * t - 4 -- the ring sits just inside the paper edge
		track.Size = UDim2.fromOffset(inner, inner)
		track.Position = UDim2.fromOffset((d - inner) / 2, (d - inner) / 2)
		trackStroke.Thickness = t
		for i, side in { 1, 0 } do
			local hv = halves[i]
			hv.clip.Size = UDim2.fromOffset(inner / 2 + t, inner + 2 * t)
			hv.clip.Position = UDim2.fromOffset(
				(d - inner) / 2 + (if side == 1 then inner / 2 else -t),
				(d - inner) / 2 - t
			)
			hv.ring.Size = UDim2.fromOffset(inner, inner)
			hv.ring.Position = UDim2.fromOffset(if side == 1 then -inner / 2 else t, t)
			fills[i].Thickness = t
		end
		local b = C.Badge * d
		badge.Size = UDim2.fromOffset(b, b)
	end

	local function update(f: Facts)
		root.Visible = C.Phases[f.phase] == true
		if not root.Visible then
			lastMoney = nil
			return
		end
		local h = gui.AbsoluteSize.Y
		place(h, f.ropeEnd)

		money.Text = tostring(f.money)
		if lastMoney and lastMoney ~= f.money then
			signScale.Scale = C.Punch
			TweenService:Create(signScale, TweenInfo.new(C.PunchSeconds), { Scale = 1 }):Play()
		end
		lastMoney = f.money
		day.Text = `{f.day}/{f.days}`

		clock.Visible = f.secondsLeft ~= nil
		badge.Visible = clock.Visible
		if f.secondsLeft then
			local d = C.Clock * h
			local signW = C.Sign * h * 4 / 3
			local x = (f.ropeEnd or T.Left * h) + signW + C.Gap * h
			local y = C.RopeY * h + (C.Sign * h - d) / 2
			clock.Position = UDim2.fromOffset(x, y)
			badge.Position =
				UDim2.fromOffset(x + d - badge.Size.X.Offset * 0.6, y - badge.Size.Y.Offset * 0.3)
			badge.Image = BASE .. (if f.phase == "Service" then C.Moon else C.Sun)
			secs.Text = tostring(f.secondsLeft)
			local angle = math.clamp(f.fraction, 0, 1) * 360
			grads[1].Rotation = math.min(angle, 180)
			grads[2].Rotation = 180 + math.clamp(angle - 180, 0, 180)
			local col = if f.secondsLeft <= C.LateSeconds then C.RingLate else C.Ring
			for _, s in fills do
				s.Color = col
			end
		end
	end

	return { update = update }
end

return HudCorner
