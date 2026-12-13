-- Arrival-signal lab, greet step 2 "the player in the kitchen learns a new group is waiting" (design/night-greet.md).
-- Not game code: a rough in-game mock of options A/B/C so the user judges in the real game (game-design step 3).
-- Uses approved stud models only (CounterBell, HangingLamp) and the real queue (ServerStorage.DevCustomers).
-- No sound yet (user 2026-12-13: sound waits): A and B would get a sound later, see design/sound-plan.md.
-- Run on the SERVER during Play (Phase = "Service"), nothing is saved into the place:
--   _G.ArrivalLab.build("A" | "B" | "C")   -- clears the last option, builds this one in workspace.Lab_Arrival
--   _G.ArrivalLab.pose(t)                  -- freeze the "a group just arrived" moment at t seconds (for stills)
--   _G.ArrivalLab.ring()                   -- play that moment once in real time (for clips)
--   _G.ArrivalLab.clear()
-- C (a small tag at the screen edge) is client UI: design/mock/arrival_badge.luau, run on the CLIENT.
--
-- A bell   : a desk bell on a little shelf on the kitchen back wall beside the grill (where the cook faces). A new
--            group rings it: the bell jumps and wobbles, a burst of light and a few stud bits pop out; the same pop
--            goes off over the new group at the back of the queue. Reads best with a "ding" (sound later).
--            (A twin bell on the host stand was tried: it stands behind the player greeting at the door, never seen.)
-- B lamps  : a row of 4 hanging lamps over the stations, one per queue place, front of the queue on the left. A lit
--            lamp = a group waiting, its colour = that group's mood (green, yellow, red). A new group lights the
--            next lamp with a pop, and the coloured light spills over the kitchen even when the cook looks away.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")

local Shared = (ReplicatedStorage :: any).Shared
local ModelBuild = require(Shared.Models.ModelBuild) :: any
local L = require(Shared.Config.Layout)

local WALL_Z = -26.73 -- kitchen back wall, inner face
local GRILL_SIDE = 3.8 -- the bell's shelf sits this far right of the first grill (Layout attribute Grill1), on the
-- back wall, so it moves with the grill when the player rearranges the kitchen
local SHELF_Y = 6.3 -- shelf bottom: the bell then sits at the cook's eye height (~7.4)
local SHELF_SCALE = 0.8
local BELL_SCALE = 1.4
-- (looking down at the grill the view ends ~1 stud above the eye: anything higher on the wall is never seen)
local LAMP_XS = { -48.5, -44.5, -40.5, -36.5 } -- front of the queue = left, as the cook faces the wall
local LAMP_Y = 12.4 -- lamp top: low enough that the cook looking down at the grill still sees the lamps
local LAMP_Z = WALL_Z + 2.2
-- each lamp's light: at 2.2 / 14 four lamps washed the whole kitchen white-yellow (first mock shot)
local LAMP_LIGHT = 0.7
local LAMP_RANGE = 9
local GOLD = Color3.fromRGB(255, 214, 90)
local OFF = Color3.fromRGB(84, 86, 92)
local POP_HEIGHT = 8 -- studs over the newest group's lead guest
local BURST = "rbxasset://textures/KruaIcons/burst.png"

local Lab = {}
local root: Folder?
local option = ""
local bells: { { model: Model, base: CFrame } } = {}
local fxParts: { BasePart } = {}
local lamps: { { model: Model, base: CFrame, neon: { BasePart }, light: PointLight } } = {}

local function folder(): Folder
	if not root or not root.Parent then
		local f = Instance.new("Folder")
		f.Name = "Lab_Arrival"
		f.Parent = workspace
		root = f
	end
	return root :: Folder
end

function Lab.clear()
	for _, f in workspace:GetChildren() do
		if f.Name == "Lab_Arrival" then
			f:Destroy()
		end
	end
	root = nil
	bells, fxParts, lamps = {}, {}, {}
end

local function model(kind: string, at: CFrame, scale: number?): Model
	local m = ModelBuild(require(Shared.Models[kind .. "Data"]), at, kind) :: Model
	if scale then
		m:ScaleTo(scale)
	end
	m.Parent = folder()
	return m
end

-- sit model `m` with its lowest visible point on `y`, centred on x/z of `at` (the rig's invisible bone boxes
-- reach below the model, so the bounding box alone floats it)
local function standOn(m: Model, at: Vector3)
	local cf = m:GetBoundingBox()
	local low = math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			low = math.min(low, p.Position.Y - p.Size.Y / 2)
		end
	end
	m:PivotTo(m:GetPivot() + Vector3.new(at.X - cf.X, at.Y - low, at.Z - cf.Z))
end

local function bit(name: string, size: Vector3, cf: CFrame, color: Color3, neon: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.Plastic
	p.Parent = folder()
	return p
end

-- the waiting groups, front first, with their patience bar fraction and colour, read off the real queue: each
-- group's lead guest carries the Status label (Bar, BarColor); queued = still outside past the door, not at a table
-- (execute_luau runs in its own VM, so Knit.GetService is not reachable from here)
local DOOR_Z = 40
local function queue(): { { frac: number, color: Color3, z: number, at: Vector3 } }
	local out = {}
	for _, a in CollectionService:GetTagged("Customer") do
		local s = a:FindFirstChild("Status")
		if s and a:IsA("BasePart") and a.Position.Z > DOOR_Z and a:GetAttribute("Table") == nil then
			table.insert(out, {
				frac = s:GetAttribute("Bar") or 1,
				color = s:GetAttribute("BarColor") or Color3.fromRGB(120, 230, 120),
				z = a.Position.Z,
				at = a.Position,
			})
		end
	end
	table.sort(out, function(x, y)
		return x.z < y.z
	end)
	return out
end

-- visible extent of model `m`: lowest y, highest y, nearest z (wall side); with x0/x1 only parts over that x span
local function extent(m: Model, x0: number?, x1: number?): (number, number, number)
	local low, high, back = math.huge, -math.huge, math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			if not x0 or (p.Position.X >= (x0 :: number) and p.Position.X <= (x1 :: number)) then
				low = math.min(low, p.Position.Y - p.Size.Y / 2)
				high = math.max(high, p.Position.Y + p.Size.Y / 2)
				back = math.min(back, p.Position.Z - p.Size.Z / 2)
			end
		end
	end
	return low, high, back
end

-- x of the first grill from the live kitchen layout (GameState attribute Layout = JSON {Grill1 = {x, z, turn}})
local function grillX(): number
	local state = ReplicatedStorage:FindFirstChild("GameState", true)
	local ok, lay =
		pcall(HttpService.JSONDecode, HttpService, state and state:GetAttribute("Layout") or "")
	local g = ok and lay and lay.Grill1
	return if g then g[1] else -41
end

local function buildA()
	-- the game's own plank shelf (PassShelf, empty but for its tiny bell at one end) on the back wall beside the
	-- grill; the desk bell sits on the plank, facing the cook. (WallShelf was tried first: jars and herb pots fill it)
	local x = grillX() + GRILL_SIDE
	local shelf = model("PassShelf", CFrame.new(x, SHELF_Y, WALL_Z), SHELF_SCALE)
	local low, _, back = extent(shelf)
	shelf:PivotTo(shelf:GetPivot() + Vector3.new(0, SHELF_Y - low, WALL_Z + 0.02 - back))
	local _, plank = extent(shelf, x - 1, x + 1)
	local kitchen = model("CounterBell", CFrame.new(x, plank, WALL_Z), BELL_SCALE)
	local _, _, bellBack = extent(kitchen)
	local mid = kitchen:GetBoundingBox().Position
	standOn(kitchen, Vector3.new(x, plank, mid.Z + (WALL_Z + 0.1 - bellBack)))
	bells = { { model = kitchen, base = kitchen:GetPivot() } }
	-- two pops, each a burst of light and six stud bits flying out: round the kitchen bell, and over the newest
	-- group in the queue (moved there in pose)
	local bcf, bsize = kitchen:GetBoundingBox()
	for which = 1, 2 do
		local cf, size = bcf, if which == 1 then bsize else Vector3.one * 2.6
		-- the game's own burst picture (KruaIcons/burst.png) behind the bell, tinted gold, facing the camera
		local ring = bit("Ring", Vector3.one * 0.2, cf, GOLD)
		ring.Transparency = 1
		local gui = Instance.new("BillboardGui")
		gui.LightInfluence = 0
		gui.Parent = ring
		local img = Instance.new("ImageLabel")
		img.Name = "Burst"
		img.BackgroundTransparency = 1
		img.Size = UDim2.fromScale(1, 1)
		img.Image = BURST
		img.ImageColor3 = Color3.fromRGB(255, 246, 200) -- paler than GOLD: gold vanishes on the orange wall
		img.Parent = gui
		ring:SetAttribute("Centre", cf.Position)
		ring:SetAttribute("Queue", which == 2)
		ring:SetAttribute("Base", size.X * 1.6)
		table.insert(fxParts, ring)
		for k = 1, 6 do
			local s = bit("Bit", Vector3.one * 0.35, cf, GOLD, true)
			s:SetAttribute("Centre", cf.Position)
			s:SetAttribute("Queue", which == 2)
			s:SetAttribute(
				"Dir",
				CFrame.Angles(0, 0, (k - 0.5) * math.pi / 6 - math.pi / 2)
					:VectorToWorldSpace(Vector3.yAxis)
			)
			table.insert(fxParts, s)
		end
	end
end

local function buildB()
	for i, x in LAMP_XS do
		local m = model("HangingLamp", CFrame.new(x, LAMP_Y, LAMP_Z), 0.8)
		local cf, size = m:GetBoundingBox()
		m:PivotTo(m:GetPivot() + Vector3.new(0, LAMP_Y - (cf.Y + size.Y / 2), 0))
		local neon = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
				table.insert(neon, d)
			end
		end
		local light = Instance.new("PointLight")
		light.Range = LAMP_RANGE
		light.Brightness = LAMP_LIGHT
		light.Shadows = false
		light.Parent = neon[1]
		lamps[i] = { model = m, base = m:GetPivot(), neon = neon, light = light }
	end
end

local function setLamp(i: number, color: Color3?, glow: number)
	local l = lamps[i]
	if not l then
		return
	end
	for _, p in l.neon do
		p.Material = if color then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = color or OFF
	end
	l.light.Enabled = color ~= nil
	l.light.Color = color or OFF
	l.light.Brightness = LAMP_LIGHT * glow
end

--- the moment a new group joins the queue, at t seconds after it arrives (t < 0 = before)
function Lab.pose(t: number)
	if option == "A" then
		local hit = t >= 0 and t < 1.2
		for _, b in bells do
			-- the bell jumps, then wobbles out over a second
			local k = if hit then math.exp(-4 * t) else 0
			local lift = k * 0.5 * math.abs(math.sin(t * 22))
			local tilt = k * math.rad(14) * math.sin(t * 26)
			b.model:PivotTo(b.base * CFrame.new(0, lift, 0) * CFrame.Angles(tilt, 0, tilt * 0.6))
		end
		local q = queue()
		local newest = q[#q]
		for _, p in fxParts do
			local c = p:GetAttribute("Centre") :: Vector3
			if p:GetAttribute("Queue") then
				c = if newest
					then newest.at + Vector3.new(0, POP_HEIGHT, 0)
					else Vector3.new(0, -100, 0)
			end
			local u = math.clamp(t / 0.6, 0, 1)
			local fade = if hit and t < 0.6 then u ^ 1.5 else 1
			if p.Name == "Ring" then
				local d = (p:GetAttribute("Base") :: number) * (1.2 + 1.6 * u)
				p.CFrame = CFrame.new(c)
				local gui = p:FindFirstChildOfClass("BillboardGui") :: BillboardGui
				gui.Size = UDim2.new(d, 0, d, 0)
				local img = gui:FindFirstChild("Burst") :: ImageLabel
				img.ImageTransparency = fade
				img.Rotation = u * 40
			else
				p.Transparency = fade
				local dir = p:GetAttribute("Dir") :: Vector3
				p.CFrame = CFrame.new(c + dir * (0.6 + 3.2 * u) + Vector3.new(0, -2.5 * u * u, 0))
					* CFrame.Angles(u * 6, u * 4, 0)
			end
		end
	elseif option == "B" then
		local q = queue()
		for i in lamps do
			local g = q[i]
			local newest = i == #q
			if not g or (newest and t < 0) then
				setLamp(i, nil, 0)
			else
				-- the newest lamp flicks on bright and settles; the others glow steadily
				local flash = if newest then 1 + 1.5 * math.exp(-5 * math.max(t, 0)) else 1
				setLamp(i, g.color, flash)
			end
			local l = lamps[i]
			local k = if newest and t >= 0 then math.exp(-5 * t) else 0
			l.model:PivotTo(l.base * CFrame.Angles(0, 0, k * math.rad(18) * math.sin(t * 14)))
		end
	end
end

function Lab.ring()
	local t0 = os.clock()
	local c: RBXScriptConnection
	c = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		Lab.pose(t)
		if t > 1.6 then
			c:Disconnect()
			Lab.pose(5)
		end
	end)
end

-- ring for real: every time a new group joins the queue (a lead guest with a Status label appears outside the door)
local watching: RBXScriptConnection? = nil
function Lab.watch(on: boolean)
	if watching then
		watching:Disconnect()
		watching = nil
	end
	if not on then
		return
	end
	watching = CollectionService:GetInstanceAddedSignal("Customer"):Connect(function(a)
		task.wait(0.2) -- the server labels and places the group right after tagging its guests
		if a:FindFirstChild("Status") and a:IsA("BasePart") and a.Position.Z > DOOR_Z then
			Lab.ring()
		end
	end)
end

-- a stand-in evening for the shots only (user 2026-12-13: "อย่าลืมเรื่องไฟมันสว่างไปนะ"): the game has no night
-- lighting yet, and a light signal cannot be judged under the afternoon sun. The real night look is its own A/B/C.
local NIGHT_LAMPS = 0.35 -- shop lantern brightness during the stand-in evening
local saved: { [string]: any }? = nil
function Lab.night(on: boolean)
	local Lighting = game:GetService("Lighting")
	local keys = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation" }
	if on and not saved then
		saved = {}
		for _, k in keys do
			(saved :: any)[k] = (Lighting :: any)[k]
		end
		Lighting.ClockTime = 19.6
		Lighting.Brightness = 0.6
		Lighting.Ambient = Color3.fromRGB(40, 38, 52)
		Lighting.OutdoorAmbient = Color3.fromRGB(60, 62, 92)
		Lighting.ExposureCompensation = -0.3
		-- the shop's own lantern lights (Layout.Shop.Lamp) are what make the inside bright: dim them too
		local shop = workspace:FindFirstChild(L.Shop.Model, true)
		for _, d in if shop then shop:GetDescendants() else {} do
			if d:IsA("PointLight") then
				d:SetAttribute("LabBrightness", d.Brightness)
				d.Brightness *= NIGHT_LAMPS
			end
		end
	elseif not on and saved then
		for k, v in saved do
			(Lighting :: any)[k] = v
		end
		saved = nil
		for _, d in workspace:GetDescendants() do
			if d:IsA("PointLight") and d:GetAttribute("LabBrightness") then
				d.Brightness = d:GetAttribute("LabBrightness")
				d:SetAttribute("LabBrightness", nil)
			end
		end
	end
end

function Lab.build(opt: string)
	Lab.clear()
	option = opt
	if opt == "A" then
		buildA()
	elseif opt == "B" then
		buildB()
	end
	Lab.pose(5)
	return `{opt}: {#folder():GetChildren()} in Lab_Arrival`
end

_G.ArrivalLab = Lab
return Lab
