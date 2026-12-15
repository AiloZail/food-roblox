--!strict
-- The stir-fry's prep plate (kitchen-steps ผัดกะเพราหมึก): the pounded chilli, the sliced squid and the basil, held in
-- the hand from the board to the wok, where each is dragged off it (Ui/WokGame). What is on it: player attribute Items.

local KitchenLook = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook)
local Pieces = require(script.Parent.Pieces)

local P = KitchenLook.Basil.Prep

type Heap = { model: Model, pieces: { { m: Model, at: CFrame } } } -- each piece in the plate's frame
export type Plate = {
	model: Model,
	heaps: { [string]: Heap }, -- by item (C.Wok.Steps Add)
}

local PrepPlate = {}

--- `scale`: drawn smaller and nearer in the hands (Ui/WokFood).
function PrepPlate.new(scale: number?): Plate
	local size = scale or 1
	local model = Pieces.prop("PlateRound")
	model:ScaleTo(P.Scale * size)
	local heaps = {}
	for item, lay in P.Lay do
		local heap = Instance.new("Model") -- one model, so one highlight covers the heap
		heap.Name = item
		local pieces = {}
		for _, p in lay do
			local m = Pieces.piece("BasilFood", p[1] :: string)
			if size ~= 1 then
				m:ScaleTo(size)
			end
			m.Parent = heap
			table.insert(pieces, {
				m = m,
				at = CFrame.new(Vector3.new(p[2] :: number, p[3] :: number, p[4] :: number) * size)
					* CFrame.Angles(0, (p[5] or 0) :: number, 0),
			})
		end
		heaps[item] = { model = heap, pieces = pieces }
	end
	return { model = model, heaps = heaps }
end

--- The middle of an item's heap, in the plate's frame.
function PrepPlate.middle(item: string): Vector3
	local sum, lay = Vector3.zero, P.Lay[item]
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
			local base = if item == held and at
				then at * CFrame.new(-PrepPlate.middle(item))
				else cf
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
