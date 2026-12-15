--!strict
-- The condiment rack (GDD ✅ "เครื่องปรุงอยู่ข้างเตา"): it slides along its counter to the end nearest the stir-fry stove, and
-- when it stands right beside the stove, facing the same way, the cook reaches it from the wok. Anywhere else the bottle
-- has to be fetched first. Spots are layout entries {x, z, quarter turns}.

export type Cfg = { Slide: number, Reach: number, Deep: number }

local Rack = {}

--- Where the rack stands along its counter (from the middle, the counter's own x), and the cook's side of the stove it is on:
--- 1 right, -1 left, nil = out of reach.
function Rack.place(counter: { number }, stove: { number }?, cfg: Cfg): (number, number?)
	if not stove then
		return 0, nil
	end
	local a = (counter[3] or 0) * math.pi / 2
	local dx, dz = stove[1] - counter[1], stove[2] - counter[2]
	local x = dx * math.cos(a) - dz * math.sin(a)
	local z = dx * math.sin(a) + dz * math.cos(a)
	local at = math.clamp(x, -cfg.Slide, cfg.Slide)
	if
		(counter[3] or 0) % 4 ~= (stove[3] or 0) % 4
		or math.abs(z) > cfg.Deep
		or math.abs(x - at) > cfg.Reach
	then
		return at, nil
	end
	return at, if x > at then 1 else -1 -- the cook looks at the front, so left and right swap
end

return Rack
