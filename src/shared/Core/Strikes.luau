--!strict
-- Guests who ran out of patience and left, counted over the whole run. Pure: config is passed in so Lune can test it.

local Strikes = {}

type Cfg = { Walkouts: number, PracticeDays: number }

--- The count after one more group walked out on `day`.
function Strikes.add(strikes: number, day: number, cfg: Cfg): number
	return if day <= cfg.PracticeDays then strikes else strikes + 1
end

function Strikes.lost(strikes: number, cfg: Cfg): boolean
	return strikes >= cfg.Walkouts
end

return Strikes
