--!strict
-- PromptController - screen look B (GDD 4): no prompt card on the screen. The thing a ProximityPrompt belongs to
-- glows while the prompt is shown; when the prompt carries an Item / Num (World.setPrompt) a small paper tag sits
-- on the thing. Every part the server tagged "Status" (World.label) gets a tag too. Tags are sized in studs, so
-- they shrink with distance like real objects. E triggers on a keyboard; on touch, a tap on the glowing thing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Card = require(script.Parent.Parent.Ui.Card)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)

local PromptController = Knit.CreateController({ Name = "PromptController" })

local T, G = Icons.Tag, Icons.Glow
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- the thing a prompt or a status belongs to (a prompt may sit in an Attachment)
local function owner(inst: Instance?): Instance?
	if inst and inst:IsA("Attachment") then
		return inst.Parent
	end
	return inst
end

-- the part (or attachment) a tag sits on
local function anchor(inst: Instance?): Instance?
	if inst and inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return inst
end

-- stud size plus a pixel floor: near, the tag is a real-sized object; far, it stays readable
local function tagSize(studs: number): UDim2
	local ratio = T.Studs.X / T.Studs.Y
	return UDim2.new(studs * ratio, T.MinPixels * ratio, studs, T.MinPixels)
end

local function tag(adornee: Instance?, studs: number, offsetY: number): BillboardGui
	local bb = Instance.new("BillboardGui")
	bb.Adornee = anchor(adornee)
	bb.Size = tagSize(studs)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.SizeOffset = Vector2.new(0, 0.5) -- the tag's bottom edge sits at the anchor point, not its middle
	bb.MaxDistance = T.MaxDistance
	bb.AlwaysOnTop = false -- sits in the world; walls hide it like any object
	bb.ResetOnSpawn = false
	bb.Active = false
	return bb
end

local function glow(color: Color3): Highlight
	local h = Instance.new("Highlight")
	h.FillColor = color
	h.OutlineColor = color
	h.FillTransparency = G.Fill
	h.OutlineTransparency = G.Outline
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Enabled = false
	h.Parent = workspace.CurrentCamera
	return h
end

local lookGlow = glow(G.Color)
local groupGlows: { Highlight } = {} -- the rest of a customer group glows with the guest whose prompt is shown

-- customer anchors and table parts are invisible: what glows is the model drawn for them (ObjectValue "Drawn")
local function drawnOf(inst: Instance?): Instance?
	local d = inst and inst:FindFirstChild("Drawn")
	return if d and d:IsA("ObjectValue") then d.Value else nil
end

local function glowOff()
	lookGlow.Enabled = false
	for _, h in groupGlows do
		h.Enabled = false
	end
end

-- glow `thing` (its drawn model if it has one) and, for a customer, every other guest of its group (user 2026-12-13:
-- "ถ้า hightlight ต้องทำทั้งกลุ่มสิ"); the server keeps a group's anchors in one model
local function glowOn(thing: Instance?, on: boolean)
	lookGlow.Adornee = drawnOf(thing) or thing
	lookGlow.Enabled = on
	local n = 0
	if thing and drawnOf(thing) and thing.Parent and thing.Parent.Name == "CustomerGroup" then
		for _, mate in thing.Parent:GetChildren() do
			local m = if mate ~= thing then drawnOf(mate) else nil
			if m then
				n += 1
				groupGlows[n] = groupGlows[n] or glow(G.Color)
				groupGlows[n].Adornee = m
				groupGlows[n].Enabled = on
			end
		end
	end
	for i = n + 1, #groupGlows do
		groupGlows[i].Enabled = false
	end
end
local noGlow = glow(G.No)
local shown: Instance? = nil -- the thing whose prompt is shown now
local shownPrompt: ProximityPrompt? = nil
local pressed: Instance? = nil -- the thing last pressed, and when
local pressedAt = -math.huge

local function attrs(inst: Instance): (string?, string?, number?)
	local a, i, n = inst:GetAttribute("Act"), inst:GetAttribute("Item"), inst:GetAttribute("Num")
	return if typeof(a) == "string" then a else nil,
		if typeof(i) == "string" then i else nil,
		if typeof(n) == "number" then n else nil
end

type Slim = { gui: BillboardGui, fill: Frame }

-- a slim patience bar in place of the tag (attribute BarOnly): dark rounded track, coloured fill
local function slimBar(adornee: Instance?, offsetY: number): Slim
	local S = T.SlimBar
	local bb = Instance.new("BillboardGui")
	bb.Name = "StatusBar"
	bb.Adornee = anchor(adornee)
	bb.Size = UDim2.new(S.Studs.X, S.MinPixels * S.Studs.X / S.Studs.Y, S.Studs.Y, S.MinPixels)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.MaxDistance = T.MaxDistance
	bb.LightInfluence = 0
	bb.ResetOnSpawn = false
	bb.Active = false
	bb.Enabled = false
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = S.Back
	back.Parent = bb
	local r1 = Instance.new("UICorner")
	r1.CornerRadius = UDim.new(1, 0)
	r1.Parent = back
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = S.Edge, S.EdgeThickness
	edge.Parent = back
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.Parent = back
	local r2 = Instance.new("UICorner")
	r2.CornerRadius = UDim.new(1, 0)
	r2.Parent = fill
	return { gui = bb, fill = fill }
end

-- binds a tag to an instance's Act/Item/Num (and Bar/BarColor) attributes; `needItem` hides an action-only tag;
-- `slim` (statuses only) takes over when the server sets BarOnly
local function bind(
	inst: Instance,
	card: Card.Card,
	needItem: boolean,
	slim: Slim?
): RBXScriptConnection
	local function refresh()
		if slim then
			local only = inst:GetAttribute("BarOnly") == true
			local f, col = inst:GetAttribute("Bar"), inst:GetAttribute("BarColor")
			slim.gui.Enabled = only
				and typeof(f) == "number"
				and inst:GetAttribute("Hidden") ~= true
				and inst:GetAttribute("Settling") ~= true
			if typeof(f) == "number" then
				slim.fill.Size = UDim2.fromScale(math.clamp(f, 0, 1), 1)
			end
			if typeof(col) == "Color3" then
				slim.fill.BackgroundColor3 = col
			end
			if only then
				card.root.Visible = false
				return
			end
		end
		local a, i, n = attrs(inst)
		card.set(a, i, n)
		local f, col = inst:GetAttribute("Bar"), inst:GetAttribute("BarColor")
		card.bar(
			if typeof(f) == "number" then f else nil,
			if typeof(col) == "Color3" then col else nil
		)
		local has = if needItem then (i ~= nil or n ~= nil) else (a ~= nil or i ~= nil)
		local was = card.root.Visible
		card.root.Visible = has
			and inst:GetAttribute("Hidden") ~= true
			and inst:GetAttribute("Settling") ~= true
		if slim and card.root.Visible and not was and a ~= nil then
			card.punch() -- a status that starts asking for something (seated guests done choosing: the order icon)
		end
	end
	refresh()
	return inst.AttributeChanged:Connect(refresh)
end

local function showPrompt(prompt: ProximityPrompt): () -> ()
	local thing = owner(prompt.Parent)
	shown, shownPrompt = thing, prompt
	glowOn(thing, prompt:GetAttribute("Hidden") ~= true)
	-- the sign already says it, or the thing shows itself (NoTag: plates on the hatch); the glow is enough
	if thing and (thing:FindFirstChild("Sign") or thing:GetAttribute("NoTag")) then
		return function()
			if shownPrompt == prompt then
				shown, shownPrompt = nil, nil
				glowOff()
			end
		end
	end
	local bb = tag(thing, T.Studs.Y, 0)
	bb.Name = "PromptTag"
	bb.ExtentsOffsetWorldSpace = Vector3.new(0, 1, 0) -- on top of the thing, whatever its size
	if thing and thing:GetAttribute("Stock") then
		bb.StudsOffset = Vector3.new(0, 0, T.ShelfOut) -- the storeroom: toward the eye, before the shelf over it
	end
	local card = Card.new(bb)
	local conns = {
		bind(prompt, card, true),
		prompt.Triggered:Connect(function()
			card.punch()
			pressed, pressedAt = thing, os.clock()
		end),
	}
	bb.Parent = gui
	return function()
		for _, c in conns do
			c:Disconnect()
		end
		bb:Destroy()
		if shownPrompt == prompt then
			shown, shownPrompt = nil, nil
			glowOff()
		end
	end
end

-- how far along a ray it enters a box (cf, size), or nil: customer models don't take raycasts (CanQuery off),
-- so a tap or click is tested against the bounding box of what glows
local function enterBox(origin: Vector3, dir: Vector3, cf: CFrame, size: Vector3): number?
	local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(dir)
	local near, far = -math.huge, math.huge
	for _, axis in { "X", "Y", "Z" } do
		local oa, da, h = (o :: any)[axis], (d :: any)[axis], (size :: any)[axis] / 2
		if math.abs(da) < 1e-9 then
			if math.abs(oa) > h then
				return nil
			end
		else
			local t1, t2 = (-h - oa) / da, (h - oa) / da
			near, far = math.max(near, math.min(t1, t2)), math.min(far, math.max(t1, t2))
		end
	end
	return if near <= far and far >= 0 then math.max(near, 0) else nil
end

-- touch: tapping the glowing thing presses its prompt; mouse: clicking it does (user 2026-12-13 "เราคลิก")
-- everything that glows counts (a customer's whole group, a table's model); a wall in front blocks it
-- touch positions are screen (gui) points, the mouse location is a viewport point
local function onTap(positions: { Vector2 }, processed: boolean, viewport: boolean?)
	local prompt, thing, cam = shownPrompt, shown, workspace.CurrentCamera
	if processed or not prompt or not thing or not cam or not positions[1] then
		return
	end
	local at = positions[1]
	local ray = if viewport
		then cam:ViewportPointToRay(at.X, at.Y)
		else cam:ScreenPointToRay(at.X, at.Y)
	local dir = ray.Direction * T.MaxDistance
	local best: number? = nil
	local skip: { Instance } = { Players.LocalPlayer.Character :: Instance, thing }
	for _, h in { lookGlow, table.unpack(groupGlows) } do
		local a = h.Adornee
		if h.Enabled and a then
			table.insert(skip, a)
			local cf, size
			if a:IsA("Model") then
				cf, size = a:GetBoundingBox()
			elseif a:IsA("BasePart") then
				cf, size = a.CFrame, a.Size
			end
			local t = cf and enterBox(ray.Origin, dir, cf, size)
			if t and (not best or t < best) then
				best = t
			end
		end
	end
	if not best then
		return
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = skip
	params.FilterType = Enum.RaycastFilterType.Exclude
	local wall = workspace:Raycast(ray.Origin, dir, params)
	if wall and wall.Distance < best * dir.Magnitude then
		return
	end
	prompt:InputHoldBegin()
	prompt:InputHoldEnd()
end

local statuses: { [Instance]: () -> () } = {}

-- seated guests all down on their stools: the bar pops up and refills from where it was while they followed, with a
-- burst behind it (night-greet step 6, option A chosen 2026-12-14). Every frame it writes over the binding, which
-- the server's patience ticks would otherwise reset mid-way.
local function refill(holder: Instance, slim: Slim)
	local from, to = holder:GetAttribute("BarFrom"), holder:GetAttribute("Bar")
	if typeof(from) ~= "number" or typeof(to) ~= "number" or not slim.gui.Enabled then
		return
	end
	local R = Look.Refill
	local bb = slim.gui
	local size = bb.Size
	local function grow(k: number)
		bb.Size =
			UDim2.new(size.X.Scale * k, size.X.Offset * k, size.Y.Scale * k, size.Y.Offset * k)
	end
	local fromColor = holder:GetAttribute("BarFromColor")
	local c0 = if typeof(fromColor) == "Color3" then fromColor else slim.fill.BackgroundColor3
	local t0 = os.clock()
	local burst: BillboardGui? = nil
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if not bb.Parent then
			conn:Disconnect()
			return
		end
		local p = math.clamp(t / R.Pop, 0, 1) -- 0.6 -> 1.15 -> 1
		grow(
			if p < 0.7
				then R.PopFrom + (R.PopOver - R.PopFrom) * p / 0.7
				else R.PopOver - (R.PopOver - 1) * (p - 0.7) / 0.3
		)
		local f = math.clamp((t - R.Pop) / R.Fill, 0, 1)
		local e = 1 - (1 - f) ^ 2
		local now, col = holder:GetAttribute("Bar"), holder:GetAttribute("BarColor")
		local goal = if typeof(now) == "number" then now else to
		slim.fill.Size = UDim2.fromScale(math.clamp(from + (goal - from) * e, 0, 1), 1)
		slim.fill.BackgroundColor3 = c0:Lerp(if typeof(col) == "Color3" then col else c0, e)
		if f >= R.BurstAt and not burst then
			local b = Instance.new("BillboardGui")
			b.Name = "RefillBurst"
			b.Adornee = bb.Adornee
			b.Size = UDim2.new(0, R.BurstPixels, 0, R.BurstPixels)
			b.StudsOffset = bb.StudsOffset
			b.MaxDistance = bb.MaxDistance
			b.LightInfluence = 0
			b.ResetOnSpawn = false
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Image = Icons.Base .. "burst.png"
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Position = UDim2.fromScale(0.5, 0.5)
			img.Size = UDim2.fromScale(0.2, 0.2)
			img.Parent = b
			b.Parent = gui
			TweenService:Create(
				img,
				TweenInfo.new(R.BurstTime * 0.75),
				{ Size = UDim2.fromScale(1, 1), Rotation = 40 }
			):Play()
			TweenService:Create(
				img,
				TweenInfo.new(R.BurstTime, Enum.EasingStyle.Sine),
				{ ImageTransparency = 1 }
			):Play()
			task.delay(R.BurstTime, b.Destroy, b)
			burst = b
		end
		if t >= R.Pop + R.Fill then
			grow(1)
			conn:Disconnect()
		end
	end)
end

local function addStatus(holder: Instance)
	if statuses[holder] then
		return
	end
	local h = holder:GetAttribute("Height")
	local lift = if typeof(h) == "number" then h else 0
	local bb = tag(holder.Parent, T.Studs.Y, lift)
	bb.Name = "StatusTag"
	local slim = slimBar(holder.Parent, lift)
	local conn = bind(holder, Card.new(bb), false, slim)
	local settled = holder:GetAttributeChangedSignal("Settling"):Connect(function()
		if holder:GetAttribute("Settling") == false then
			task.defer(refill, holder, slim) -- after the binding has shown the bar again
		end
	end)
	-- a customer's anchor jumps straight to its next spot while the drawn guest walks there: ride on the drawn
	-- model (ObjectValue "Drawn", same feet height) so the card and bar stay over the person (user 2026-12-13
	-- "หลอดอารมณ์มันไม่ขึ้นตรงกับคน")
	local host = holder.Parent
	local function follow()
		if not (host and host.Parent and host.Parent.Name == "CustomerGroup") then
			return
		end
		local m = drawnOf(host)
		local at = if m then anchor(m) else nil
		if at then
			bb.Adornee, slim.gui.Adornee = at, at
		end
	end
	local watch = host
		and host.ChildAdded:Connect(function(c)
			if c.Name == "Drawn" and c:IsA("ObjectValue") then
				follow()
				c.Changed:Connect(follow)
			end
		end)
	follow()
	bb.Parent = gui
	slim.gui.Parent = gui
	statuses[holder] = function()
		conn:Disconnect()
		settled:Disconnect()
		if watch then
			watch:Disconnect()
		end
		bb:Destroy()
		slim.gui:Destroy()
	end
end

local function removeStatus(holder: Instance)
	local stop = statuses[holder]
	if stop then
		statuses[holder] = nil
		stop()
	end
end

-- a hanging sign (look C): the picture and number painted on both faces of its board
local signs: { [Instance]: () -> () } = {}

local function addSign(holder: Instance)
	local board = holder.Parent
	if signs[holder] or not (board and board:IsA("BasePart")) then
		return
	end
	local stops = {}
	local thinZ = board.Size.Z < board.Size.X -- a hanging or A-frame board is thin on X; the forecast board on Z
	local front = if thinZ then Enum.NormalId.Back else Enum.NormalId.Right
	local back = if thinZ then Enum.NormalId.Front else Enum.NormalId.Left
	local faces = if holder:GetAttribute("OneSide") then { front } else { front, back }
	local slot, slots = holder:GetAttribute("Slot"), holder:GetAttribute("Slots")
	for _, face in faces do
		local sg = Instance.new("SurfaceGui")
		sg.Name = "SignPaint"
		sg.Adornee = board
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = Icons.Sign.PixelsPerStud
		sg.LightInfluence = if holder:GetAttribute("Chalk") then 0 else 0.3 -- chalk stays bright in the shade
		sg.ResetOnSpawn = false
		if holder:GetAttribute("Chalk") and (slot == nil or slot == 1) then -- one set of eraser smears per board
			local smear = Instance.new("ImageLabel")
			smear.Name = "Smudge"
			smear.BackgroundTransparency = 1
			smear.Size = UDim2.fromScale(1, 1)
			smear.Image = Icons.Base .. "chalk_smudge.png"
			smear.ImageTransparency = Icons.Sign.SmudgeTransparency
			smear.ScaleType = Enum.ScaleType.Stretch
			smear.Parent = sg
		end
		local host: Instance = sg
		if typeof(slot) == "number" and typeof(slots) == "number" then
			local cell = Instance.new("Frame") -- this row's slice of a shared board, a little inset
			cell.BackgroundTransparency = 1
			cell.AnchorPoint = Vector2.new(0.5, 0.5)
			local J = Icons.Sign.ChalkJitter -- rows written by hand: not on one straight line
			-- the end rows only drift inward, so nothing runs off the board edge
			local lo = if slot == 1 then 0 else -J.RowX
			local hi = if slot == slots then 0 else J.RowX
			cell.Position = UDim2.fromScale(
				(slot - 0.5) / slots + Random.new():NextNumber(lo, hi),
				0.47 + Random.new():NextNumber(-J.RowY, J.RowY)
			)
			cell.Size = UDim2.fromScale(0.9 / slots, 0.62) -- inside the doodle border
			local fit = Instance.new("UIAspectRatioConstraint") -- square, so the picture fills its slice and no more
			fit.AspectRatio = 1
			fit.Parent = cell
			local line = Instance.new("ImageLabel") -- a chalk underline under each dish
			line.Name = "Underline"
			line.BackgroundTransparency = 1
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.Position = UDim2.fromScale(0.5, 0.97)
			line.Size = UDim2.fromScale(0.85, 0.17)
			line.Image = Icons.Base .. "chalk_swoosh.png"
			line.Rotation = Random.new():NextNumber(-J.Card, J.Card)
			line.Parent = cell
			cell.Parent = sg
			host = cell
		end
		local conn = bind(
			holder,
			Card.new(host, if holder:GetAttribute("Chalk") then "Chalk" else "Sign"),
			false
		)
		sg.Parent = gui
		table.insert(stops, function()
			conn:Disconnect()
			sg:Destroy()
		end)
	end
	signs[holder] = function()
		for _, stop in stops do
			stop()
		end
	end
end

local function removeSign(holder: Instance)
	local stop = signs[holder]
	if stop then
		signs[holder] = nil
		stop()
	end
end

--- A toast right after a press sits on the thing pressed (a refusal also flashes it red). Returns false when
--- nothing was pressed just now, so the HUD shows it instead.
function PromptController:Flash(act: string?, item: string?, num: number?): boolean
	local thing = pressed
	if not thing or not thing.Parent or os.clock() - pressedAt > T.PressedSeconds then
		return false
	end
	local bb = tag(thing, T.Studs.Y, 0)
	bb.Name = "ToastTag"
	bb.ExtentsOffsetWorldSpace = Vector3.new(0, 1, 0)
	bb.StudsOffset = Vector3.new(0, T.Studs.Y * 1.1, 0) -- above the prompt tag, not over it
	local card = Card.new(bb)
	card.set(act, item, num)
	card.punch()
	bb.Parent = gui
	if act == "No" then
		noGlow.Adornee = thing
		noGlow.Enabled = true
	end
	task.delay(T.ToastSeconds, function()
		bb:Destroy()
		if noGlow.Adornee == thing then
			noGlow.Enabled = false
		end
	end)
	return true
end

function PromptController:KnitStart()
	ProximityPromptService.PromptShown:Connect(function(prompt)
		if prompt.Style == Enum.ProximityPromptStyle.Custom then
			prompt.PromptHidden:Once(showPrompt(prompt))
		end
	end)
	UserInputService.TouchTap:Connect(onTap)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			onTap({ UserInputService:GetMouseLocation() }, processed, true)
		end
	end)
	CollectionService:GetInstanceAddedSignal("Status"):Connect(addStatus)
	CollectionService:GetInstanceRemovedSignal("Status"):Connect(removeStatus)
	for _, h in CollectionService:GetTagged("Status") do
		addStatus(h)
	end
	CollectionService:GetInstanceAddedSignal("Sign"):Connect(addSign)
	CollectionService:GetInstanceRemovedSignal("Sign"):Connect(removeSign)
	for _, h in CollectionService:GetTagged("Sign") do
		addSign(h)
	end
end

return PromptController
