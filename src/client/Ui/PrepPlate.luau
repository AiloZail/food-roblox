--!strict
-- What the board prepared, on its plate (KitchenLook Basil.Prep, TomYum.Prep). The stir-fry: the pounded chilli, the sliced squid and the basil, held in
-- the hand from the board to the wok, where each is dragged off it (Ui/WokGame, Ui/PotGame). What is on it: player attribute Items.

local KitchenLook = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook)
local Pieces = require(script.Parent.Pieces)

local BASIL = KitchenLook.Basil.Prep :: any

export type Look = { Scale: number, Lay: { [string]: { { any } } }, Model: string? }

type Heap = { model: Model, pieces: { { m: Model, at: CFrame } } } -- each piece in the plate's frame
export type Plate = {
	model: Model,
	heaps: { [string]: Heap }, -- by item (C.Wok.Steps, C.Pot.Steps Add)
	middles: { [string]: Vector3 },
}

local PrepPlate = {}

--- `scale`: drawn smaller and nearer in the hands (Ui/WokFood). `look`: whose plate (nil: the stir-fry's). `dish`: a
--- stir-fry with another meat than the squid (KitchenLook.Basil.Meats) lays its pieces on the squid's spots.
function PrepPlate.new(scale: number?, look: Look?, dish: string?): Plate
	local size = scale or 1
	local P: Look = look or BASIL
	local model = Pieces.prop("PlateRound")
	model:ScaleTo(P.Scale * size)
	local heaps, middles = {}, {}
	for item, lay in P.Lay do
		local heap = Instance.new("Model") -- one model, so one highlight covers the heap
		heap.Name = item
		local pieces = {}
		local meat = item == "Meat" and dish and (KitchenLook.Basil.Meats :: any)[dish] and dish
		for i, p in lay do
			if meat and i > #(KitchenLook.Basil.Meats :: any).Heap then
				break
			end
			local m = if meat
				then Pieces.meat(meat, i)
				else Pieces.piece(p[7] or P.Model or "BasilFood", p[1] :: string)
			local s = size * ((p[6] or 1) :: number) * m:GetScale() -- a stand-in meat piece is already scaled
			if s ~= 1 then
				m:ScaleTo(s)
			end
			m.Parent = heap
			table.insert(pieces, {
				m = m,
				at = CFrame.new(Vector3.new(p[2] :: number, p[3] :: number, p[4] :: number) * size)
					* CFrame.Angles(0, (p[5] or 0) :: number, 0),
			})
		end
		heaps[item] = { model = heap, pieces = pieces }
		middles[item] = PrepPlate.middle(item, P) * size
	end
	return { model = model, heaps = heaps, middles = middles }
end

--- The middle of an item's heap, in the plate's frame.
function PrepPlate.middle(item: string, look: Look?): Vector3
	local sum, lay = Vector3.zero, (look or BASIL).Lay[item]
	for _, p in lay do
		sum += Vector3.new(p[2] :: number, p[3] :: number, p[4] :: number)
	end
	return sum / #lay
end

--- Put the plate at `cf` with `items` on it; `held` (one of them) hangs at `at` instead, upright.
function PrepPlate.step(p: Plate, cf: CFrame, items: { string }, held: string?, at: CFrame?)
	p.model:PivotTo(cf)
	for item, heap in p.heaps do
		local on = table.find(items, item) ~= nil
		heap.model.Parent = if on then workspace.CurrentCamera else nil
		if on then
			local base = if item == held and at then at * CFrame.new(-p.middles[item]) else cf
			for _, piece in heap.pieces do
				piece.m:PivotTo(base * piece.at)
			end
		end
	end
end

function PrepPlate.destroy(p: Plate)
	p.model:Destroy()
	for _, heap in p.heaps do
		heap.model:Destroy()
	end
end

return PrepPlate
