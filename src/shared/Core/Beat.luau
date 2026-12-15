--!strict
-- Tapping on a beat (slicing the squid, pounding the chilli): a ring closes once per beat and a tap counts near the
-- moment it is shut. A tap between beats loses the next beat too, so hammering the button never gets anywhere.

export type Cfg = { Period: number, Window: number } -- seconds; a tap this near the beat counts
export type Beat = { t: number, used: number } -- used: the last beat spent, by a hit or a miss

local Beat = {}

function Beat.new(): Beat
	return { t = 0, used = 0 }
end

-- the nearest beat (1, 2, ..) and how far off it `b` is
local function nearest(b: Beat, cfg: Cfg): (number, number)
	local i = math.round(b.t / cfg.Period)
	return i, math.abs(b.t - i * cfg.Period)
end

--- Would a tap count now?
function Beat.open(b: Beat, cfg: Cfg): boolean
	local i, off = nearest(b, cfg)
	return i > b.used and off <= cfg.Window
end

--- A tap: "hit", "miss", or nil when this beat is already spent (nothing happens).
function Beat.tap(b: Beat, cfg: Cfg): string?
	local i, off = nearest(b, cfg)
	if off <= cfg.Window then
		if i <= b.used then
			return nil
		end
		b.used = i
		return "hit"
	end
	b.used = math.floor(b.t / cfg.Period) + 1 -- the coming beat is lost
	return "miss"
end

--- How far the ring still has to close, 1 just after a beat .. 0 on it.
function Beat.ring(b: Beat, cfg: Cfg): number
	return 1 - (b.t / cfg.Period) % 1
end

--- Is the coming beat lost (the ring shows red)?
function Beat.lost(b: Beat, cfg: Cfg): boolean
	return b.used > b.t / cfg.Period + cfg.Window / cfg.Period
end

return Beat
