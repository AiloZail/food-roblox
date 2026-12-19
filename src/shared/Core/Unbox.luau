--!strict
-- Unbox - the pure rules of unboxing the shop (design/shop-unbox.md): how many clicks a box takes, its size and
-- front sticker, the essentials still not out, where each box sits in the pile, and the per-player click limit.

local Unbox = {}

export type Cfg = {
	Clicks: { [string]: number },
	Scale: { [string]: number },
	Size: { [string]: string },
	Sticker: { [string]: string },
	Essentials: { string },
}

export type PileSpec = { Cols: number, Rows: number, Step: number, Yaw: number, Height: number }

-- "Table3" -> "Table" (the same as Arrange.kindOf)
local function kind(id: string): string
	return (string.gsub(id, "%d+$", ""))
end

function Unbox.size(cfg: Cfg, id: string): string
	return cfg.Size[kind(id)] or "Small"
end

function Unbox.need(cfg: Cfg, id: string): number
	return cfg.Clicks[Unbox.size(cfg, id)]
end

function Unbox.scale(cfg: Cfg, id: string): number
	return cfg.Scale[Unbox.size(cfg, id)]
end

function Unbox.sticker(cfg: Cfg, id: string): string
	return cfg.Sticker[kind(id)] or "Decor"
end

--- How many essentials are not standing in the shop yet (still boxed or in someone's hands).
function Unbox.left(cfg: Cfg, layout: { [string]: any }): number
	local n = 0
	for _, id in cfg.Essentials do
		if not layout[id] then
			n += 1
		end
	end
	return n
end

--- Where each box sits in the pile: {dx, dz, lift, yaw deg} from the pile's centre. Big boxes go in first, so
--- they end up at the bottom of the stacks; the yaw wobbles a little, the same every time.
function Unbox.pile(cfg: Cfg, spec: PileSpec, ids: { string }): { [string]: { number } }
	local order = table.clone(ids)
	table.sort(order, function(a, b)
		local sa, sb = Unbox.scale(cfg, a), Unbox.scale(cfg, b)
		if sa ~= sb then
			return sa > sb
		end
		return a < b
	end)
	local cells = spec.Cols * spec.Rows
	local top: { [number]: number } = {}
	local out = {}
	for i, id in order do
		local cell = (i - 1) % cells
		local col, row = cell % spec.Cols, cell // spec.Cols
		local lift = top[cell] or 0
		top[cell] = lift + spec.Height * Unbox.scale(cfg, id)
		local yaw = (i * 37) % (2 * spec.Yaw + 1) - spec.Yaw
		out[id] = {
			(col - (spec.Cols - 1) / 2) * spec.Step,
			(row - (spec.Rows - 1) / 2) * spec.Step,
			lift,
			yaw,
		}
	end
	return out
end

--- Click rate limit: `times` holds one player's recent click times. True (and the click is kept) while fewer than
--- `max` clicks fell in the last second.
function Unbox.allow(times: { number }, now: number, max: number): boolean
	local i = 1
	while i <= #times do
		if now - times[i] >= 1 then
			table.remove(times, i)
		else
			i += 1
		end
	end
	if #times >= max then
		return false
	end
	table.insert(times, now)
	return true
end

return Unbox
