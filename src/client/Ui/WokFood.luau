--!strict
-- The wok with what is in it (models/wokpan.py, basilfood.py), drawn from the server's numbers (Core.Wok.Pan): on the
-- stove for everyone, in the cook's hands, and over the plate (Ui/WokGame, Ui/PourGame). A toss throws the food up and
-- over; food that is lost flies out and falls to the floor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Wok = require(ReplicatedStorage.Shared.Core.Wok)
local Pieces = require(script.Parent.Pieces)

local B = KitchenLook.Basil
local COOK = B.Cook

type Bit = {
	m: Model,
	set: string, -- bits | squid | leaf
	add: string, -- shown from this ingredient on (a C.Wok.Steps Add)
	home: Vector3, -- at rest, in the wok's frame
	turn: number,
	axis: Vector3, -- tumbles about this in the air
	late: number, -- leaves the wok this much after the first one (0..1)
	gone: boolean,
}

export type View = {
	pan: Model,
	pool: Model,
	raw: Model, -- the tentacles before they curl
	bits: { Bit },
	state: Wok.Pan?,
	frame: CFrame,
	air: number?, -- seconds since the last toss or drop, nil at rest
	drop: number?, -- the ingredient that is dropping in (its step)
	spin: number, -- the food turns round the wok a little with each toss
	painted: string,
	through: BasePart?, -- the stove's invisible box: lost food falls past it
	poured: { [Model]: boolean }?, -- out of the wok already (Ui/PourGame draws them)
}

local WokFood = {}

local MEATS = B.Meats :: any

-- where `what` goes in this pan's dish (0: not in it)
local function stepOf(pan: Wok.Pan, what: string): number
	return Wok.stepOf(pan.dish, what, C.Wok) or 0
end

-- the order pieces are lost in: mixed, so a spill is never all of one thing
local ORDER = {}
for i = 1, 8 do
	for _, name in { "bit", "leaf", "ring" } do
		if name ~= "ring" or i <= 6 then
			table.insert(ORDER, name .. i)
		end
	end
end
table.insert(ORDER, "armsC")

--- `scale`: drawn smaller and nearer in the hands, so it does not reach into the counters.
function WokFood.new(scale: number?): View
	local v: View = {
		pan = Pieces.prop("WokPan"),
		pool = Pieces.piece("BasilFood", "pool"),
		raw = Pieces.piece("BasilFood", "armsR"),
		bits = {},
		state = nil,
		frame = CFrame.identity,
		air = nil,
		drop = nil,
		spin = 0,
		painted = "",
		through = nil,
		poured = nil,
	}
	local size = scale or 1
	if size ~= 1 then
		for _, m in { v.pan, v.pool, v.raw } do
			m:ScaleTo(size)
		end
	end
	local rng = Random.new(7)
	for _, name in ORDER do
		local m = Pieces.piece("BasilFood", name)
		if size ~= 1 then
			m:ScaleTo(size)
		end
		local set = if string.match(name, "^bit")
			then "bits"
			elseif string.match(name, "^leaf") then "leaf"
			else "squid"
		table.insert(v.bits, {
			m = m,
			set = set,
			add = if set == "bits" then "Paste" elseif set == "leaf" then "Basil" else "Meat",
			home = m:GetPivot().Position * size,
			turn = 0,
			axis = rng:NextUnitVector(),
			late = rng:NextNumber(0, 0.25),
			gone = false,
		})
	end
	return v
end

function WokFood.destroy(v: View)
	v.pan:Destroy()
	v.pool:Destroy()
	v.raw:Destroy()
	for _, b in v.bits do
		b.m:Destroy()
	end
end

--- The pan published on a stove or a player (KitchenService:_publishPan), or nil.
function WokFood.read(on: Instance): Wok.Pan?
	local step = on:GetAttribute("PanStep")
	if type(step) ~= "number" then
		return nil
	end
	local dish = on:GetAttribute("PanDish")
	return {
		dish = if type(dish) == "string" then dish else "BasilSquid",
		step = step,
		tossed = on:GetAttribute("PanTossed") :: number,
		lost = on:GetAttribute("PanLost") :: number,
		burnt = on:GetAttribute("PanBurnt") == true,
	}
end

--- Show `pan` (nil = empty). What changed since the last call is acted out: an ingredient drops in, a toss throws the
--- food up, lost pieces fly out.
function WokFood.set(v: View, pan: Wok.Pan?)
	local old = v.state
	v.state = pan
	local step, lost = if pan then pan.step else 0, if pan then pan.lost else 0
	if not pan or (old and step < old.step) then
		v.air, v.drop = nil, nil
		for _, b in v.bits do
			b.gone = false
		end
	elseif old == nil or step > old.step then
		v.air, v.drop = 0, step
	elseif pan.tossed > old.tossed then
		v.air, v.drop = 0, nil
		v.spin += B.TossSpin
	end
	if not pan or (old and lost <= old.lost) then
		return
	end
	local here, gone = {}, 0
	for _, b in v.bits do
		if stepOf(pan, b.add) <= step then
			table.insert(here, b)
			gone += if b.gone then 1 else 0
		end
	end
	local want = math.ceil(lost * #here - 1e-6)
	for _, b in here do
		if gone >= want then
			break
		end
		if not b.gone then
			b.gone = true
			gone += 1
			if old then
				local m = b.m:Clone()
				m.Parent = workspace.CurrentCamera
				local a = math.random() * math.pi * 2
				local out = Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(40, 80) / 10
				Pieces.fling(m, out + Vector3.yAxis * math.random(90, 140) / 10, v.through)
			end
		end
	end
end

-- which look (KitchenLook.Basil.Cook) each kind of food has now: from, to, how far
local function look(set: string, pan: Wok.Pan, burn: number): (any, any, number)
	local M = MEATS[pan.dish]
	if set == "squid" and M then -- another meat: its raw tint, cooked, burnt (KitchenLook.Basil.Meats)
		if burn > 0 then
			return { ["*"] = M.Cooked }, { ["*"] = MEATS.Burnt }, burn
		end
		local first = stepOf(pan, "Meat")
		local t = if pan.step > first
			then 1
			else math.min(pan.tossed / C.Wok.Steps[pan.dish][first].Toss, 1)
		return { ["*"] = M.Tint }, { ["*"] = M.Cooked }, t
	end
	if burn > 0 then
		return if set == "pool" then "poolsauce" else set, set .. "burnt", burn
	end
	if set == "pool" then
		if pan.step >= stepOf(pan, "Sauce") then
			return "poolfry", "poolsauce", 1
		end
		return nil, "poolfry", if pan.step > 1 or pan.tossed > 0 then 1 else 0
	end
	local first =
		stepOf(pan, if set == "bits" then "Paste" elseif set == "leaf" then "Basil" else "Meat")
	local need = C.Wok.Steps[pan.dish][first].Toss
	return nil, set, if pan.step > first then 1 else math.min(pan.tossed / need, 1)
end

--- Is the squid cooked through (its tentacles curl)?
local function curled(pan: Wok.Pan): boolean
	local at = stepOf(pan, "Meat")
	return pan.step > at or pan.tossed >= C.Wok.Steps[pan.dish][at].Toss
end

local function show(m: Model, on: boolean)
	local parent = if on then workspace.CurrentCamera else nil
	if m.Parent ~= parent then
		m.Parent = parent
	end
end

--- Animate one frame: the wok at `frame` (its floor's middle, handle toward +Z), `burn` 0..1 (Core.Wok.burn).
function WokFood.step(v: View, frame: CFrame, burn: number, dt: number)
	v.frame = frame
	v.pan:PivotTo(frame * CFrame.Angles(0, math.pi, 0)) -- the model's handle is at its front (-Z)
	local pan = v.state
	show(v.pool, pan ~= nil and v.poured == nil)
	local straight = false
	if pan then
		v.pool:PivotTo(frame)
		local air = v.air
		if air then
			air += dt / B.TossTime
			v.air = if air < 1.3 then air else nil
		end
		for _, b in v.bits do
			local at = stepOf(pan, b.add)
			local on = at <= pan.step and not b.gone
			if v.poured and v.poured[b.m] then
				continue
			end
			local m = b.m
			if m.Name == "armsC" and MEATS[pan.dish] then -- only the squid has tentacles
				on = false
			elseif m.Name == "armsC" and not curled(pan) then
				show(m, false)
				m, straight = v.raw, on
			end
			show(m, on)
			if not on then
				continue
			end
			local spin = CFrame.Angles(0, v.spin + b.turn, 0)
			local cf = CFrame.new((CFrame.Angles(0, v.spin, 0) * CFrame.new(b.home)).Position)
				* spin
			local u = if v.air then math.clamp(v.air - b.late, 0, 1) else 1
			if u < 1 then
				if v.drop == nil then -- up over the far lip and back down, turning over once
					local up = 4 * u * (1 - u)
					cf = CFrame.new(0, up * B.TossHigh, -math.sin(u * math.pi) * B.TossOut)
						* cf
						* CFrame.fromAxisAngle(b.axis, u * math.pi * 2)
				elseif v.drop == at then -- falling in from the hand
					cf = CFrame.new(0, (1 - u * u) * B.DropHigh, 0) * cf
				end
			end
			m:PivotTo(frame * cf)
		end
		local key = `{pan.dish},{pan.step},{pan.tossed},{math.floor(burn * 8 + 0.5)}`
		if key ~= v.painted then
			v.painted = key
			local function paint(m: Model, set: string)
				local from, to, t = look(set, pan, math.floor(burn * 8 + 0.5) / 8)
				Pieces.paint(
					m,
					if type(from) == "string" then COOK[from] else from,
					if type(to) == "string" then COOK[to] else to,
					t
				)
			end
			paint(v.pool, "pool")
			paint(v.raw, "squid")
			for _, b in v.bits do
				paint(b.m, b.set)
			end
		end
	else
		v.painted = ""
		for _, b in v.bits do
			show(b.m, false)
		end
	end
	show(v.raw, straight)
end

return WokFood
