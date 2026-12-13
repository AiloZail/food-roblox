--!strict
-- Huddle - where each guest of a waiting group stands, as a loose cluster instead of a grid (user 2026-12-13:
-- "คนมันยืนกันเป็นระเบียบไปหน่อย"; approved in-game mock design/refs/greet/queue-loose-B.jpg). Pure: the same seed
-- always gives the same spots, so a group keeps its shape while the queue moves up.
--
-- Frame: `side` across the queue, `fwd` toward the door (+ = nearer the door), studs from the group's centre.
-- `yaw` turns the guest from facing the door toward the side axis: facing = fwd * cos(yaw) + side * sin(yaw).

local Huddle = {}

export type Spot = { side: number, fwd: number, yaw: number }

export type Config = {
	Spacing: number, -- studs per shape unit
	Shapes: { { { number } } }, -- per group size: { {side, fwd}, ... } in shape units; bigger groups reuse the last
	Jitter: { number }, -- {side, fwd} studs of random nudge per guest
	Drift: number, -- studs the whole group sits off the queue line (alternating sides)
	Turn: { number }, -- {min, max} share of the angle toward the rest of the group each guest turns
	YawJitter: number, -- degrees of extra random turn
	Ring: number, -- shape units a second ring of guests stands behind the first
	Radius: { [string]: number }, -- guest kind -> reach from its feet, flat, studs
	ApartPasses: number, -- most push-apart passes
}

-- a small deterministic generator (Park-Miller), so specs and servers agree without Random
local function rng(seed: number): (number, number) -> number
	local s = math.floor(math.abs(seed)) % 2147483646 + 1
	return function(lo: number, hi: number): number
		s = (s * 16807) % 2147483647
		return lo + (hi - lo) * (s - 1) / 2147483646
	end
end

--- `kinds` (one per guest) pushes friends apart until none stands inside another; without it only the shape counts.
function Huddle.spots(size: number, seed: number, cfg: Config, kinds: { string }?): { Spot }
	local r = rng(seed)
	local shape = cfg.Shapes[math.min(size, #cfg.Shapes)]
	local drift = (if seed % 2 == 0 then 1 else -1) * cfg.Drift
	local at = {}
	for k = 1, size do
		local o = shape[(k - 1) % #shape + 1]
		-- guests past the biggest shape (Forecast caps groups at 4) start another huddle behind it
		local ring = (k - 1) // #shape
		at[k] = {
			side = o[1] * cfg.Spacing + r(-cfg.Jitter[1], cfg.Jitter[1]) + drift,
			fwd = (o[2] - cfg.Ring * ring) * cfg.Spacing + r(-cfg.Jitter[2], cfg.Jitter[2]),
		}
	end
	if kinds then
		-- nobody stands inside a friend: push each too-close pair apart along the line between them, half each,
		-- until every two are at least their two reaches apart (no random draws here, so a seed keeps its shape)
		for _ = 1, cfg.ApartPasses do
			local moved = false
			for i = 1, size do
				for j = i + 1, size do
					local a, b = at[i], at[j]
					local ds, df = b.side - a.side, b.fwd - a.fwd
					local d = math.sqrt(ds * ds + df * df)
					local need = (cfg.Radius[kinds[i]] or 0) + (cfg.Radius[kinds[j]] or 0)
					if d < need then
						moved = true
						local us = if d > 1e-3 then ds / d else 1
						local uf = if d > 1e-3 then df / d else 0
						local push = (need - d) / 2
						a.side, a.fwd = a.side - us * push, a.fwd - uf * push
						b.side, b.fwd = b.side + us * push, b.fwd + uf * push
					end
				end
			end
			if not moved then
				break
			end
		end
	end
	local out = {}
	for k, p in at do
		local yaw = 0
		if size > 1 then
			local ms, mf = 0, 0
			for j, q in at do
				if j ~= k then
					ms += q.side
					mf += q.fwd
				end
			end
			ms, mf = ms / (size - 1) - p.side, mf / (size - 1) - p.fwd
			yaw = math.atan2(ms, mf) * r(cfg.Turn[1], cfg.Turn[2])
		end
		yaw += math.rad(r(-cfg.YawJitter, cfg.YawJitter))
		out[k] = { side = p.side, fwd = p.fwd, yaw = yaw }
	end
	return out
end

--- How far a huddle reaches toward the door (front) and away from it (rear) from its centre, reaches included.
function Huddle.depth(spots: { Spot }, kinds: { string }, cfg: Config): (number, number)
	local front, rear = 0, 0
	for k, p in spots do
		local reach = cfg.Radius[kinds[k]] or 0
		front = math.max(front, p.fwd + reach)
		rear = math.max(rear, reach - p.fwd)
	end
	return front, rear
end

return Huddle
