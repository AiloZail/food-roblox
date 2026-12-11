--!strict
-- ArrangeController - the "จัดร้าน" mode (player attribute Arranging, set by ArrangeService at the host stand).
-- Click an item to pick it up; a ghost footprint follows the mouse on the floor, green where Core.Arrange allows
-- it and red where not; click to put it down, R to turn it (R on an item you are not holding turns it in place),
-- Q to drop it back, E or a click on the host stand to finish; every other prompt is hidden meanwhile. On touch, a tap moves the ghost and a second tap on the same spot places it.
-- The server re-checks every move; this only previews.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Toast = require(ReplicatedStorage.Shared.Core.Toast)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)
local Net = require(ReplicatedStorage.Shared.Net)

local ArrangeController = Knit.CreateController({ Name = "ArrangeController" })

local S = L.Shop
local spec = S :: any
local OK_COLOR = Color3.fromRGB(90, 220, 120)
local BAD_COLOR = Color3.fromRGB(235, 70, 60)
local GHOST_H = 0.3 -- footprint plate thickness, studs
local COPY_ALPHA = 0.45 -- the moving copy of the item

local player = Players.LocalPlayer
local remote: RemoteEvent? = nil
local doneRemote: RemoteEvent? = nil
local held: Arrange.Item? = nil
local ghost: Part? = nil -- flat footprint on the floor
local copy: Model? = nil -- see-through copy of the item itself

local function items(): { Arrange.Item }
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	local raw = gs and gs:GetAttribute("Layout")
	if typeof(raw) ~= "string" then
		return {}
	end
	local ok, map = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok and type(map) == "table" then Arrange.fromLayout(map) else {}
end

local function find(id: string): Arrange.Item?
	for _, it in items() do
		if it.id == id then
			return it
		end
	end
	return nil
end

local function toast(act: string, item: string?)
	player:SetAttribute("Toast", nil) -- the same toast twice still shows
	player:SetAttribute("Toast", Toast.format(act, item))
end

local function drop()
	held = nil
	if ghost then
		ghost:Destroy()
		ghost = nil
	end
	if copy then
		copy:Destroy()
		copy = nil
	end
end

local function floorCF(it: Arrange.Item): CFrame
	return CFrame.new(it.x, S.FloorY, it.z) * CFrame.Angles(0, it.rot * math.pi / 2, 0)
end

-- a see-through copy of everything that belongs to the item (same ArrangeId), so a turn shows the real shape
local function makeCopy(it: Arrange.Item): Model
	local m = Instance.new("Model")
	m.Name = "ArrangeCopy"
	local map = workspace:FindFirstChild("KruaMap")
	for _, c in if map then map:GetChildren() else {} do
		if c:GetAttribute("ArrangeId") ~= it.id then
			continue
		end
		local k = c:Clone()
		local all = k:GetDescendants()
		table.insert(all, k)
		for _, d in all do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
				if d.Transparency < 1 then
					d.Transparency = math.max(d.Transparency, COPY_ALPHA)
				end
			elseif d:IsA("ProximityPrompt") or d:IsA("BillboardGui") or d:IsA("Light") then
				d:Destroy()
			end
		end
		k.Parent = m
	end
	m.WorldPivot = floorCF(it) -- where the item stands now; PivotTo then carries every piece along
	local hl = Instance.new("Highlight")
	hl.FillTransparency, hl.OutlineTransparency = 0.6, 0
	hl.Parent = m
	m.Parent = workspace
	return m
end

-- where a screen ray meets the shop floor plane, snapped to the arrange grid
local function floorAt(ray: Ray): (number?, number?)
	if math.abs(ray.Direction.Y) < 1e-4 then
		return nil, nil
	end
	local t = (S.FloorY - ray.Origin.Y) / ray.Direction.Y
	if t <= 0 then
		return nil, nil
	end
	local p = ray.Origin + ray.Direction * t
	return Arrange.snap(p.X, S.Cell), Arrange.snap(p.Z, S.Cell)
end

local function itemAt(ray: Ray): string?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = CollectionService:GetTagged("Arrangeable")
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, params)
	local id = hit and hit.Instance:GetAttribute("ArrangeId")
	return if typeof(id) == "string" then id else nil
end

local function allowed(it: Arrange.Item): (boolean, string?)
	return Arrange.check(spec, items(), it)
end

local function drawGhost()
	local it = held
	if not it then
		return
	end
	if not ghost then
		local g = Instance.new("Part")
		g.Name = "ArrangeGhost"
		g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch = true, false, false, false
		g.Material = Enum.Material.Neon
		g.Transparency = 0.55
		local box = Instance.new("SelectionBox") -- a bold outline: the translucent box alone washes out in daylight
		box.Adornee = g
		box.LineThickness = 0.2
		box.Parent = g
		g.Parent = workspace
		ghost = g
	end
	local g = ghost :: Part
	local x0, z0, x1, z1 = Arrange.rect(spec, it)
	g.Size = Vector3.new(x1 - x0, GHOST_H, z1 - z0)
	g.CFrame = CFrame.new(it.x, S.FloorY + GHOST_H / 2, it.z)
	g.Color = if allowed(it) then OK_COLOR else BAD_COLOR
	local box = g:FindFirstChildOfClass("SelectionBox")
	if box then
		box.Color3 = g.Color
	end
	if not copy then
		copy = makeCopy(it)
	end
	local c = copy :: Model
	c:PivotTo(floorCF(it))
	local hl = c:FindFirstChildOfClass("Highlight")
	if hl then
		hl.FillColor, hl.OutlineColor = g.Color, g.Color
	end
end

local function place()
	local it = held
	if not it then
		return
	end
	local ok = allowed(it)
	if not ok then
		toast("No") -- the red ghost already shows where
		return
	end
	if remote then
		remote:FireServer(it.id, it.x, it.z, it.rot)
	end
	drop()
end

local function moveTo(x: number?, z: number?)
	if held and x and z and (x ~= held.x or z ~= held.z or not ghost) then -- the check floods the grid: only on change
		held.x, held.z = x, z
		drawGhost()
	end
end

local function onPress(ray: Ray, touch: boolean)
	if held then
		local x, z = floorAt(ray)
		if not touch or (x == held.x and z == held.z) then
			moveTo(x, z)
			place()
		else
			moveTo(x, z)
		end
		return
	end
	local id = itemAt(ray)
	if id == "Host" then -- the host stand: finish arranging
		if doneRemote then
			doneRemote:FireServer()
		end
		return
	end
	local it = id and find(id)
	if it then
		held = table.clone(it)
		drawGhost()
	end
end

local function onRotate(ray: Ray)
	if held then
		held.rot = (held.rot + 1) % 4
		drawGhost()
		return
	end
	local id = itemAt(ray) -- not holding: turn the item under the mouse where it stands
	local it = id and find(id)
	if it and remote then
		remote:FireServer(it.id, it.x, it.z, (it.rot + 1) % 4)
	end
end

function ArrangeController:KnitStart()
	task.spawn(function()
		remote = Net.client("Arrange")
		doneRemote = Net.client("ArrangeDone")
	end)
	player:GetAttributeChangedSignal("Arranging"):Connect(function()
		local on = player:GetAttribute("Arranging") == true
		-- the other prompts sit on top of the items and swallow the clicks (and would fire: fridge "หยิบ"); hide them
		ProximityPromptService.Enabled = not on
		if not on then
			drop()
		end
	end)
	-- shortcut: UserInputService, not the Input Action System (needs the place setting turned on); move when it is
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not player:GetAttribute("Arranging") then
			return
		end
		local cam = workspace.CurrentCamera
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			onPress(
				cam:ScreenPointToRay(input.Position.X, input.Position.Y),
				t == Enum.UserInputType.Touch
			)
		elseif input.KeyCode == Enum.KeyCode.Q then
			drop()
		elseif input.KeyCode == Enum.KeyCode.E and doneRemote then
			drop()
			doneRemote:FireServer()
		elseif input.KeyCode == Enum.KeyCode.R then
			local m = UserInputService:GetMouseLocation()
			onRotate(cam:ViewportPointToRay(m.X, m.Y))
		end
	end)
	-- the ghost follows the mouse (touch has no hover: it moves on tap)
	RunService.RenderStepped:Connect(function()
		if held and UserInputService.MouseEnabled and not UserInputService.TouchEnabled then
			local m = UserInputService:GetMouseLocation()
			moveTo(floorAt(workspace.CurrentCamera:ViewportPointToRay(m.X, m.Y)))
		end
	end)
end

return ArrangeController
