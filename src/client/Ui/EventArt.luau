--!strict
-- EventArt - the moving bits on an event card's picture (Config/CardLook Events). Display only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.CardLook)

local TAU = 2 * math.pi
local DROPS = 26

local EventArt = {}

type Step = (t: number) -> ()

local function rain(picture: GuiObject): Step
	local rnd = Random.new(7)
	local drops = {}
	for i = 1, DROPS do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.one / 2
		f.Size = UDim2.fromScale(0.008, rnd:NextNumber(0.07, 0.13))
		f.Rotation = 14
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.fromRGB(214, 232, 246)
		f.BackgroundTransparency = rnd:NextNumber(0.35, 0.65)
		f.ZIndex = picture.ZIndex + 1
		f.Parent = picture
		drops[i] =
			{ f = f, x = rnd:NextNumber(), at = rnd:NextNumber(), v = rnd:NextNumber(1.1, 1.7) }
	end
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BorderSizePixel = 0
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.ZIndex = picture.ZIndex + 2
	flash.Parent = picture
	return function(t)
		for _, d in drops do
			local y = (d.at + t * d.v) % 1
			d.f.Position = UDim2.fromScale((d.x - y * 0.25) % 1, y)
		end
		local s = t % 4.5 -- lightning: two quick blinks
		flash.BackgroundTransparency = if s < 0.07 or (s > 0.14 and s < 0.2) then 0.55 else 1
	end
end

--- Put the bits of event `name` on its picture; returns the step to call every frame with the time.
function EventArt.new(picture: GuiObject, name: string): Step
	local steps: { Step } = {}
	for i, bit in Look.Events[name] or {} do
		if bit.Move == "Rain" then
			table.insert(steps, rain(picture))
			continue
		end
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Image = `{Icons.Base}{bit.Art}.png`
		im.AnchorPoint = Vector2.one / 2
		im.ZIndex = picture.ZIndex + 1
		im.Parent = picture
		local at, size = bit.At, bit.Size
		local function set(x: number, y: number, w: number, h: number)
			im.Position = UDim2.fromScale(at.X + x, at.Y + y)
			im.Size = UDim2.fromScale(size.X * w, size.Y * h)
		end
		set(0, 0, 1, 1)
		local move = bit.Move
		table.insert(steps, function(t: number)
			if move == "Spin" then
				im.Rotation = t * 25
			elseif move == "Hop" then -- only ever taller, from the feet: the painted guest behind stays covered
				local up = math.max(0, math.sin(t * 5 + i * 1.3)) * 0.09
				set(0, -size.Y * up / 2, 1, 1 + up)
			elseif move == "Fall" then
				local s = (t * 0.7 + i * 0.37) % 1
				local y = math.min(1, (s / 0.6) ^ 2)
				set(0, (y - 1) * 0.62, math.max(0.15, math.abs(math.cos(t * 9 + i))), 1)
				im.ImageTransparency = math.clamp((s - 0.75) / 0.25, 0, 1)
			elseif move == "Nod" then
				set(0, math.sin(t * 5) * 0.025, 1, 1)
			elseif move == "Flip" then
				set(0, 0, math.max(0.1, math.abs(math.cos(t * 2.4))), 1)
			elseif move == "Beat" then
				local k = 1 + math.max(0, math.sin(t * TAU * 1.1)) ^ 3 * 0.16
				set(0, 0, k, k)
			elseif move == "Drift" then -- shakes angrily, then blows away
				local s = t % 3.2
				local gone = math.clamp((s - 1.5) / 1.3, 0, 1)
				local shake = if gone == 0 then math.sin(t * 38) * 0.006 else 0
				set(shake + gone * 0.2, -gone * 0.12, 1 - gone * 0.4, 1 - gone * 0.4)
				im.ImageTransparency = gone
			end
		end)
	end
	return function(t)
		for _, step in steps do
			step(t)
		end
	end
end

return EventArt
