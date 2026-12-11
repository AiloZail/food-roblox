--!strict
-- PromptController - screen look B (GDD 4): no prompt card on the screen. The thing a ProximityPrompt belongs to
-- glows while the prompt is shown; when the prompt carries an Item / Num (World.setPrompt) a small paper tag sits
-- on the thing. Every part the server tagged "Status" (World.label) gets a tag too. Tags are sized in studs, so
-- they shrink with distance like real objects. E triggers on a keyboard; on touch, a tap on the glowing thing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Card = require(script.Parent.Parent.Ui.Card)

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

-- binds a tag to an instance's Act/Item/Num (and Bar/BarColor) attributes; `needItem` hides an action-only tag
local function bind(inst: Instance, card: Card.Card, needItem: boolean): RBXScriptConnection
	local function refresh()
		local a, i, n = attrs(inst)
		card.set(a, i, n)
		local f, col = inst:GetAttribute("Bar"), inst:GetAttribute("BarColor")
		card.bar(
			if typeof(f) == "number" then f else nil,
			if typeof(col) == "Color3" then col else nil
		)
		local has = if needItem then (i ~= nil or n ~= nil) else (a ~= nil or i ~= nil)
		card.root.Visible = has and inst:GetAttribute("Hidden") ~= true
	end
	refresh()
	return inst.AttributeChanged:Connect(refresh)
end

local function showPrompt(prompt: ProximityPrompt): () -> ()
	local thing = owner(prompt.Parent)
	shown, shownPrompt = thing, prompt
	lookGlow.Adornee = thing
	lookGlow.Enabled = prompt:GetAttribute("Hidden") ~= true
	-- the sign already says it, or the thing shows itself (NoTag: plates on the hatch); the glow is enough
	if thing and (thing:FindFirstChild("Sign") or thing:GetAttribute("NoTag")) then
		return function()
			if shownPrompt == prompt then
				shown, shownPrompt = nil, nil
				lookGlow.Enabled = false
			end
		end
	end
	local bb = tag(thing, T.Studs.Y, 0)
	bb.Name = "PromptTag"
	bb.ExtentsOffsetWorldSpace = Vector3.new(0, 1, 0) -- on top of the thing, whatever its size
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
			lookGlow.Enabled = false
		end
	end
end

-- touch: tapping the glowing thing presses its prompt
local function onTap(positions: { Vector2 }, processed: boolean)
	local prompt, thing, cam = shownPrompt, shown, workspace.CurrentCamera
	if processed or not prompt or not thing or not cam or not positions[1] then
		return
	end
	local ray = cam:ViewportPointToRay(positions[1].X, positions[1].Y)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { Players.LocalPlayer.Character :: Instance }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(ray.Origin, ray.Direction * T.MaxDistance, params)
	if hit and (hit.Instance == thing or hit.Instance:IsDescendantOf(thing)) then
		prompt:InputHoldBegin()
		prompt:InputHoldEnd()
	end
end

local statuses: { [Instance]: () -> () } = {}

local function addStatus(holder: Instance)
	if statuses[holder] then
		return
	end
	local h = holder:GetAttribute("Height")
	local bb = tag(holder.Parent, T.Studs.Y, if typeof(h) == "number" then h else 0)
	bb.Name = "StatusTag"
	local conn = bind(holder, Card.new(bb), false)
	bb.Parent = gui
	statuses[holder] = function()
		conn:Disconnect()
		bb:Destroy()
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
