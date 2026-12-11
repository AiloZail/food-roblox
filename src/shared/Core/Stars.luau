--!strict
-- Stars are the shop's health. Pure rules: config is passed in so Lune can test it.

local Stars = {}

--- Apply a star delta. Days 1..ProtectedDays floor at 0 (a new shop cannot lose);
--- after that the value may go negative, which `isGameOver` turns into a loss.
function Stars.apply(stars: number, delta: number, day: number, cfg: any): number
	local s = math.min(stars + delta, cfg.Max)
	if day <= cfg.ProtectedDays then
		s = math.max(s, cfg.GameOverBelow)
	end
	return s
end

function Stars.isGameOver(stars: number, day: number, cfg: any): boolean
	return day > cfg.ProtectedDays and stars < cfg.GameOverBelow
end

--- Fraction of forecast customers that must be served on `day`.
function Stars.quotaFraction(day: number, table_: { { FromDay: number, Fraction: number } }): number
	local f = 0
	for _, row in table_ do
		if day >= row.FromDay then
			f = row.Fraction
		end
	end
	return f
end

function Stars.quotaRequired(forecastCustomers: number, day: number, table_: any): number
	return math.ceil(forecastCustomers * Stars.quotaFraction(day, table_) - 1e-9)
end

--- The star change at close of day.
function Stars.closeDelta(served: number, required: number, walkouts: number, cfg: any): number
	local d = if served >= required then cfg.QuotaMet else cfg.MissedQuota
	if walkouts == 0 then
		d += cfg.NoWalkoutBonus
	end
	return d
end

return Stars
