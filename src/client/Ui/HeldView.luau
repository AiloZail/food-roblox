--!strict
-- Everything one player holds in the kitchen, drawn from the attributes the kitchen service puts on them (_publishHeld):
-- raw ingredients, the skewer or fish, the prep plate, the wok, finished dishes, a bottle. One view per player:
-- your own hangs from the camera; everyone else's is in front of their body (KitchenLook.Others), their arms holding it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Store = require(ReplicatedStorage.Shared.Core.Store)
local FishModel = require(script.Parent.FishModel)
local CarryArms = require(script.Parent.CarryArms)
local HandItems = require(script.Parent.HandItems)
local Pieces = require(script.Parent.Pieces)
local PrepPlate = require(script.Parent.PrepPlate)
local SkewerModel = require(script.Parent.SkewerModel)
local WokFood = require(script.Parent.WokFood)

local HeldView = {}

local O = Look.Others
local PAINT_EVERY = 0.1 -- seconds between recolours
local PLATE_HALF = 0.78 -- half the width of the PlateRound model

-- hand frame in camera space: +X runs from the tip to the handle, the prawns' flat side faces the camera
local HAND_X = -Look.HandTipDir.Unit
local HAND_Y = (Vector3.zAxis - HAND_X * HAND_X.Z).Unit
local FISH_X = Look.Fish.HandHead.Unit
local FISH_Y = (FISH_X * FISH_X.Z - Vector3.zAxis).Unit -- side 1 to the eye

-- by Carry: off the board to the grill and back
local FOODS: { [string]: any } = {
	Skewer = { model = SkewerModel, hand = CFrame.fromMatrix(Look.HandAt, HAND_X, HAND_Y) },
	Fish = { model = FishModel, hand = CFrame.fromMatrix(Look.Fish.HandAt, FISH_X, FISH_Y) },
}
-- the prep plates, by Carry
local PREP: { [string]: any } = { TomYum = Look.TomYum.Prep }
for dish in require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig).Wok.Steps do
	PREP[dish] = Look.Basil.Prep -- the stir-fries' (Carry = the dish)
end

type Placed = { m: Model, at: CFrame } -- in the frame of the whole
export type View = {
	row: HandItems.Row,
	food: { kind: string, model: Model, paintAt: number }?,
	prep: PrepPlate.Plate?,
	prepOf: string?,
	pan: WokFood.View?,
	arms: CarryArms.Arms?, -- others only
	set: { [string]: { list: string, placed: { Placed } } }, -- things that only change when the attribute does
}

function HeldView.new(): View
	return { row = HandItems.row(), set = {} } :: any
end

-- a place on a body of normal size, for a body `k` times that
local function sized(cf: CFrame, k: number): CFrame
	return CFrame.new(cf.Position * k) * cf.Rotation
end

-- finished dishes: one in the hand, more on the steel tray in a row
-- `list`: "dish,dish|1,0" (KitchenService Plates and Dips): a 1 sets a cup of seafood dip beside that plate
local function dishes(list: string, size: number): { Placed }
	local D = Look.HandDishes
	local parts = string.split(list, "|")
	local names = string.split(parts[1], ",")
	local dips = if parts[2] then string.split(parts[2], ",") else {}
	local out = {}
	local at, scale = CFrame.identity, D.Scale * size
	if #names > 1 then
		at, scale = CFrame.new(0, D.TrayLift * size, 0), D.TrayDish * size
		local tray = Pieces.piece("Trays", "root")
		tray:ScaleTo(size)
		table.insert(out, { m = tray, at = CFrame.identity })
	end
	for i, dish in names do
		local name = Icons.DishModel[dish]
		if name then
			local m = Pieces.prop(name)
			m:ScaleTo(scale)
			local x = (i - (#names + 1) / 2) * D.TrayStep * size
			table.insert(out, { m = m, at = at * CFrame.new(x, 0, 0) })
			if dips[i] == "1" then
				local cup = Pieces.prop("SeafoodDipCup")
				cup:ScaleTo(scale)
				local c = Look.Dip.Cup.Position * scale
				-- pivots are not at the bottom: the cup's bottom level with the dish's (both upright, under the camera)
				local db, ds = m:GetBoundingBox()
				local cb, cs = cup:GetBoundingBox()
				local dy = (db.Y - ds.Y / 2 - m:GetPivot().Y) - (cb.Y - cs.Y / 2 - cup:GetPivot().Y)
				table.insert(out, { m = cup, at = at * CFrame.new(x + c.X, dy + c.Y, c.Z) })
			end
		end
	end
	return out
end

-- the basket from the storeroom and what is in it
local function basket(list: string, size: number): { Placed }
	local B = Look.Basket
	local m = Pieces.piece("Storeroom", "basket")
	m:ScaleTo(size)
	local out = { { m = m, at = CFrame.identity } }
	local things = {}
	for item, n in Store.unpack(list) do
		for _ = 1, math.ceil(n / B.Each) do
			table.insert(things, item)
		end
	end
	table.sort(things)
	for i, item in things do
		local food, stand = HandItems.copy(item)
		if food then
			food:ScaleTo(food:GetScale() * size * B.Scale)
			food.Parent = workspace.CurrentCamera
			local ring = if #things > 1 then B.Ring * size else 0
			local at = CFrame.Angles(0, math.pi * 2 * i / #things, 0)
				* CFrame.new(0, B.Floor * size, ring)
			local up = stand.Position * size * B.Scale
			table.insert(out, { m = food, at = at * (stand.Rotation + up) })
		end
	end
	return out
end

-- only others': your own is drawn by the stove close-ups
local function bottle(which: string, size: number): { Placed }
	local m = Pieces.piece("SpiceRack", if which == "Fish" then "fish" else "oyster")
	m:ScaleTo(size)
	return { { m = m, at = CFrame.identity } }
end

local function keep(
	v: View,
	key: string,
	list: string?,
	make: (string, number) -> { Placed },
	size: number,
	at: CFrame
)
	local now = v.set[key]
	if now and now.list ~= list then
		for _, p in now.placed do
			p.m:Destroy()
		end
		v.set[key] = nil
		now = nil :: any
	end
	if list and not now then
		now = { list = list, placed = make(list, size) }
		v.set[key] = now
	end
	for _, p in if now then now.placed else {} do
		p.m:PivotTo(at * p.at)
	end
end

--- Every frame. `root`: the body of another player, nil for the local one, whose close-ups draw the bottle themselves
--- and, `inGame`, the plate and the wok too.
function HeldView.step(v: View, who: Player, root: BasePart?, inGame: boolean, dt: number)
	local eye = workspace.CurrentCamera.CFrame
	local k = if root then root.Size.Y / 2 else 1
	local hold: any, half = nil, 0 -- what the hands are on
	-- where a thing goes: `own` in the camera's space, or its place in KitchenLook.Others
	local function at(own: CFrame, kind: string, width: number?): CFrame
		if not root then
			return eye * own
		end
		hold, half = O[kind], width or O[kind].Half or 0
		return root.CFrame * sized(hold.At, k)
	end

	local function size(kind: string): number
		return if root then O[kind].Scale else 1
	end

	local hand = who:GetAttribute("Hand") :: string?
	if root and hand then
		local side = (#string.split(hand, ",") - 1) / 2 * Look.HandItems.Step
		local middle = at(CFrame.identity, "Items", math.max(side, O.Items.Half))
		HandItems.step(v.row, hand, middle * CFrame.new(-side, 0, 0))
	else
		HandItems.step(v.row, hand, HandItems.own())
	end

	local load = who:GetAttribute("Load") :: string?
	local basketAt = if load then at(Look.Basket.At, "Load") else eye
	keep(v, "Load", load, basket, size("Load"), basketAt)

	local plates = who:GetAttribute("Plates") :: string?
	local dips = who:GetAttribute("Dips") :: string?
	if plates and dips then
		plates ..= "|" .. dips
	end
	if plates then
		local D = Look.HandDishes
		local many = string.find(plates, ",") ~= nil
		local dish = v.set.Plates and v.set.Plates.placed[1]
		local width = if dish and not many then dish.m:GetExtentsSize().X / 2 else 0
		local where = if many then at(D.TrayAt, "Tray") else at(D.At, "Dish", width)
		keep(v, "Plates", plates, dishes, size(if many then "Tray" else "Dish"), where)
	else
		keep(v, "Plates", nil, dishes, 1, eye)
	end

	local carry = who:GetAttribute("Carry") :: string
	-- the stir-fry: its prep plate, then the wok itself; the close-up draws them where it wants them
	local lay = if inGame then nil else PREP[carry]
	if v.prep and (v.prepOf ~= carry or not lay) then
		PrepPlate.destroy(v.prep)
		v.prep = nil
	end
	if lay then
		local scale = Look.Basil.HandScale * size("Prep")
		local prep = v.prep or PrepPlate.new(scale, lay, carry)
		v.prep, v.prepOf = prep, carry
		local items = string.split((who:GetAttribute("Items") or "") :: string, ",")
		local width = PLATE_HALF * lay.Scale * scale
		PrepPlate.step(prep, at(lay.HandAt, "Prep", width), items)
	end
	if carry == "BasilPan" and not inGame then
		local pan = v.pan or WokFood.new(Look.Basil.HandScale * size("BasilPan"))
		v.pan = pan
		WokFood.set(pan, WokFood.read(who))
		pan.air = nil
		local burnt = if who:GetAttribute("PanBurnt") then 1 else 0
		WokFood.step(pan, at(Look.Basil.PanHand, "BasilPan"), burnt, dt)
	elseif v.pan then
		WokFood.destroy(v.pan)
		v.pan = nil
	end

	local food = FOODS[carry]
	if v.food and (not food or v.food.kind ~= carry) then
		v.food.model:Destroy()
		v.food = nil
	end
	local side1, side2 = who:GetAttribute("SkewerA"), who:GetAttribute("SkewerB")
	if food and type(side1) == "number" and type(side2) == "number" then
		if not v.food then
			local m = food.model.new()
			m:ScaleTo(size(carry))
			m.Parent = workspace.CurrentCamera
			v.food = { kind = carry, model = m, paintAt = 0 }
		end
		local h = v.food :: any
		h.model:PivotTo(at(food.hand, carry))
		local now = os.clock()
		if now >= h.paintAt then
			h.paintAt = now + PAINT_EVERY
			food.model.paint(h.model, { side1, side2 })
		end
	end

	if not root then
		return
	end
	local b = who:GetAttribute("Bottle")
	keep(
		v,
		"Bottle",
		if b then tostring(b) else nil,
		bottle,
		O.Bottle.Scale,
		root.CFrame * sized(O.Bottle.At, k)
	)
	local char = root.Parent :: Model
	if v.arms and v.arms.char ~= char then -- a new body
		CarryArms.destroy(v.arms)
		v.arms = nil
	end
	local arms = v.arms or CarryArms.new(char)
	v.arms = arms
	if not arms then
		return
	end
	local right, left = nil :: CFrame?, nil :: CFrame?
	if hold then
		right, left = hold.R, hold.L
		if not right then -- one hand on each side
			local out = Vector3.new(half + (hold.Palm or O.Palm), hold.Lift or O.Lift, 0)
			right = CFrame.new(hold.At.Position + out) * O.Grip
			left = CFrame.new(hold.At.Position + out * Vector3.new(-1, 1, 1)) * O.Grip
		end
	end
	if b then
		left = O.Bottle.L
	end
	CarryArms.step(arms, right and sized(right, k), left and sized(left, k), dt)
end

function HeldView.destroy(v: View)
	HandItems.clear(v.row)
	for _, s in v.set do
		for _, p in s.placed do
			p.m:Destroy()
		end
	end
	if v.prep then
		PrepPlate.destroy(v.prep)
	end
	if v.pan then
		WokFood.destroy(v.pan)
	end
	if v.food then
		v.food.model:Destroy()
	end
	if v.arms then
		CarryArms.destroy(v.arms)
	end
end

return HeldView
