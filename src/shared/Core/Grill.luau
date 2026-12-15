--!strict
-- Grilled prawn skewer on the charcoal grill (design/kitchen-port.md, from the kitchen lab): each side has its own
-- doneness, the side on the grate cooks fast and the side facing up barely cooks, so it has to be flipped.
-- 1 = cooked, browning from BurnStart, black at Burnt (kitchen-steps: burnt is real, it goes to the trash).

export type Cfg = {
	DownPerSecond: number,
	UpPerSecond: number,
	Cooked: number,
	BurnStart: number,
	Burnt: number,
}
export type StabCfg = { HitFrac: number, GoodFrac: number }

local Grill = {}

--- Doneness after `seconds` on the grate with side `down` (1 or 2) against it. Returns a new pair.
function Grill.advance(sides: { number }, down: number, seconds: number, cfg: Cfg): { number }
	local out = table.clone(sides)
	local t = math.max(seconds, 0)
	for i = 1, 2 do
		local rate = if i == down then cfg.DownPerSecond else cfg.UpPerSecond
		out[i] = math.min(out[i] + rate * t, cfg.Burnt)
	end
	return out
end

--- "raw" until both sides are cooked, "burnt" once either side is black.
function Grill.state(sides: { number }, cfg: Cfg): string
	if sides[1] >= cfg.Burnt or sides[2] >= cfg.Burnt then
		return "burnt"
	end
	if sides[1] >= cfg.Cooked and sides[2] >= cfg.Cooked then
		return "cooked"
	end
	return "raw"
end

--- A stab along the stick line on the board: `dz` is how far the line passes off the prawn's middle, `along` and
--- `across` its half extents along and across the line. "good" (centred and lying across), "ok" (sticks), or nil (missed).
function Grill.stab(dz: number, along: number, across: number, cfg: StabCfg): string?
	dz = math.abs(dz)
	if dz > across * cfg.HitFrac then
		return nil
	end
	return if across > along and dz < across * cfg.GoodFrac then "good" else "ok"
end

--- Salt packing on the board (kitchen-steps ปลาเผาเกลือ ✅ ถูวน): rubbing over one stretch of the fish (`bin`, head to
--- tail) by `amount` (mouse travel, studs) fills it, a stretch is covered at `need`. Returns a new list and whether
--- every stretch is covered.
function Grill.rub(
	cover: { number },
	bin: number,
	amount: number,
	need: number
): ({ number }, boolean)
	local out = table.clone(cover)
	if out[bin] then
		out[bin] = math.min(out[bin] + math.max(amount, 0), need)
	end
	local done = true
	for _, c in out do
		done = done and c >= need
	end
	return out, done
end

--- 0 raw .. 1 cooked .. 2 black, for the colour of one side.
function Grill.look(d: number, cfg: Cfg): number
	if d < cfg.Cooked then
		return d / cfg.Cooked
	end
	return 1 + math.clamp((d - cfg.BurnStart) / (cfg.Burnt - cfg.BurnStart), 0, 1)
end

return Grill
