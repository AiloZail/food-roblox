-- Arrival-signal lab, option C (design/night-greet.md step 2): a small paper tag at the screen edge. Not game code.
-- The game's own paper tag (client Ui/Card: cream paper, ink border, the Guest picture, a number)
-- sits on the screen edge in the direction of the front door and points there with a little arrow.
--   number = groups waiting in the queue · arrow colour = mood of the group that has waited longest (front)
--   a new group: the tag punches and a burst flashes behind it
--   the queue in plain sight (on screen, nothing in the way): the tag hides, the screen stays clear
-- Run on the CLIENT during Play: _G.ArrivalBadge.start() / .pop() / .stop()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = (ReplicatedStorage :: any).Shared
local L = require(Shared.Config.Layout)
local Look = require(Shared.Config.CustomerLook)
local Icons = require(Shared.Config.Icons)

local player = Players.LocalPlayer
local Card = require((player :: any).PlayerScripts.Client.Ui.Card) :: any

local SIZE = Vector2.new(64, 48) -- pixels: smaller than a toast tag (Icons.Tag.Pixels), it must not cover play
local MARGIN = 18 -- pixels from the screen edge
local ARROW = 14 -- pixels
local DOOR = Vector3.new(L.CustomerDoor[1], 2, L.CustomerDoor[3] + Look.QueueStart)
local BURST = Icons.Base .. "burst.png"

local Badge = {}
local gui: ScreenGui? = nil
local BIND = "Lab_ArrivalBadge"
local card: any = nil
local flashAt = -1

-- waiting groups front first (lead guests carry the replicated Status label: Bar, BarColor)
local function queue(): { { frac: number, color: Color3 } }
	local out = {}
	for _, a in CollectionService:GetTagged("Customer") do
		local s = a:FindFirstChild("Status")
		if
			s
			and a:IsA("BasePart")
			and a.Position.Z > L.CustomerDoor[3]
			and a:GetAttribute("Table") == nil
		then
			table.insert(out, {
				frac = s:GetAttribute("Bar") or 1,
				color = s:GetAttribute("BarColor") or Color3.fromRGB(120, 230, 120),
				z = a.Position.Z,
			})
		end
	end
	table.sort(out, function(x: any, y: any)
		return x.z < y.z
	end)
	return out
end

local function inSight(cam: Camera): boolean
	local p, onScreen = cam:WorldToViewportPoint(DOOR)
	if not onScreen or p.Z < 0 then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: any }
	local from = cam.CFrame.Position
	return workspace:Raycast(from, DOOR - from, params) == nil
end

function Badge.stop()
	RunService:UnbindFromRenderStep(BIND)
	if gui then
		gui:Destroy()
		gui = nil
	end
end

function Badge.pop()
	if card then
		card.punch()
	end
	flashAt = os.clock()
end

function Badge.start()
	Badge.stop()
	local g = Instance.new("ScreenGui")
	g.Name = "Lab_ArrivalBadge"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	local h = Instance.new("Frame")
	h.AnchorPoint = Vector2.new(0.5, 0.5)
	h.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	h.BackgroundTransparency = 1
	h.Parent = g
	local f = Instance.new("ImageLabel")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(2.2, 2.2)
	f.SizeConstraint = Enum.SizeConstraint.RelativeYY
	f.BackgroundTransparency = 1
	f.Image = BURST
	f.ImageColor3 = Color3.fromRGB(255, 214, 90)
	f.ImageTransparency = 1
	f.ZIndex = 0
	f.Parent = h
	-- the arrow: an ink diamond half tucked under the tag, turned toward the door
	local a = Instance.new("Frame")
	a.AnchorPoint = Vector2.new(0.5, 0.5)
	a.Size = UDim2.fromOffset(ARROW * 1.6, ARROW * 1.6)
	a.BackgroundColor3 = Icons.Tag.Ink
	a.BorderSizePixel = 0
	local edge = Instance.new("UIStroke")
	edge.Color = Icons.Tag.Ink
	edge.Thickness = Icons.Tag.InkThickness
	edge.Parent = a
	a.ZIndex = 1
	a.Parent = h
	local face = Instance.new("Frame")
	face.Size = UDim2.fromScale(1, 1)
	face.BackgroundTransparency = 1
	face.ZIndex = 2
	face.Parent = h
	card = Card.new(face)
	local last = #queue()
	-- last in the frame, after whatever moved the camera
	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, function()
		local cam = workspace.CurrentCamera
		local q = queue()
		if #q > last then
			Badge.pop()
		end
		last = #q
		local show = #q > 0 and not inSight(cam)
		h.Visible = show
		if not show then
			return
		end
		card.set(nil, "Guest", #q)
		-- no bar on the tag: it covered the number (first shot). The arrow wears the front group's mood colour
		card.bar(nil)
		a.BackgroundColor3 = q[1].color
		-- direction to the door on screen; behind the camera the projection flips, so flip it back
		local vp = cam.ViewportSize
		local mid = vp / 2
		local p = cam:WorldToViewportPoint(DOOR)
		local d = Vector2.new(p.X, p.Y) - mid
		if p.Z < 0 then
			d = -d
		end
		if d.Magnitude < 1 then
			d = Vector2.new(0, 1)
		end
		local half = mid - SIZE / 2 - Vector2.one * (MARGIN + ARROW)
		local k =
			math.min(half.X / math.max(math.abs(d.X), 1e-3), half.Y / math.max(math.abs(d.Y), 1e-3))
		local at = mid + d * k
		h.Position = UDim2.fromOffset(at.X, at.Y)
		local u = d.Unit
		a.Position =
			UDim2.new(0.5, u.X * (SIZE.X / 2 + ARROW * 0.75), 0.5, u.Y * (SIZE.Y / 2 + ARROW * 0.75))
		a.Rotation = math.deg(math.atan2(u.Y, u.X)) + 45
		local t = os.clock() - flashAt
		f.ImageTransparency = if t < 0.6 then 0.2 + 0.8 * t / 0.6 else 1
		f.Rotation = t * 60
	end)
end

_G.ArrivalBadge = Badge
return Badge
