--!strict
-- Pure maths for the opening truck ride (Config/Cutscene): where the vehicle is at time t.
-- Points are { x, y, z }; leg i runs from points[i] to points[i + 1] in legs[i] seconds,
-- as a Catmull-Rom curve through every point (the ends repeat), eased in at the start and out at the end.

local Cutscene = {}

function Cutscene.total(legs: { number }): number
	local s = 0
	for _, l in legs do
		s += l
	end
	return s
end

local function cr(p0: number, p1: number, p2: number, p3: number, u: number): number
	local u2, u3 = u * u, u * u * u
	return 0.5
		* (
			2 * p1
			+ (p2 - p0) * u
			+ (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2
			+ (3 * p1 - p0 - 3 * p2 + p3) * u3
		)
end

--- Position at t seconds (clamped to the ride), as { x, y, z }.
function Cutscene.at(points: { { number } }, legs: { number }, t: number): { number }
	local total = Cutscene.total(legs)
	local k = math.clamp(t / total, 0, 1)
	t = total * k * k * (3 - 2 * k) -- smoothstep: pull away slowly, roll to a stop
	local i = 1
	while i < #legs and t > legs[i] do
		t -= legs[i]
		i += 1
	end
	local u = math.clamp(t / legs[i], 0, 1)
	local n = #points
	local p0, p1 = points[math.max(i - 1, 1)], points[i]
	local p2, p3 = points[i + 1], points[math.min(i + 2, n)]
	return {
		cr(p0[1], p1[1], p2[1], p3[1], u),
		cr(p0[2], p1[2], p2[2], p3[2], u),
		cr(p0[3], p1[3], p2[3], p3[3], u),
	}
end

--- Flat heading (unit x, z) at t: toward a point a little ahead, the last leg's direction at the very end.
function Cutscene.heading(points: { { number } }, legs: { number }, t: number): (number, number)
	local total = Cutscene.total(legs)
	local a = Cutscene.at(points, legs, math.min(t, total - 0.05))
	local b = Cutscene.at(points, legs, math.min(t, total - 0.05) + 0.05)
	local dx, dz = b[1] - a[1], b[3] - a[3]
	local m = math.sqrt(dx * dx + dz * dz)
	if m < 1e-6 then
		local p, q = points[#points - 1], points[#points]
		dx, dz = q[1] - p[1], q[3] - p[3]
		m = math.max(math.sqrt(dx * dx + dz * dz), 1e-6)
	end
	return dx / m, dz / m
end

return Cutscene
