--!strict
-- Beach: the shape of the bay beach and the sand bank up to the pier, as pure height functions of (x, z).
-- `B` is Layout.Beach, `deck` is Layout.Pier.Deck ({ x0, x1, z0, z1, top }). WorldService writes these heights
-- into Terrain voxels; the spec checks them (no step over 1 stud on the walk up, nothing pokes through the planks).

export type Config = {
	ShoreMid: number,
	ShoreEnd: number,
	ZMax: number,
	LandX: number,
	DryTop: number,
	WetTop: number,
	WetBand: number,
	LagoonFloor: number,
	LagoonAt: number,
	SeaFloor: number,
	SeaBlend: number,
	Noise: { Scale: number, Seed: number, Amp: number },
	Ramp: {
		Top: number,
		FromX: number,
		HalfWidth: number,
		Fade: number,
		Flat: number,
		Blend: number,
	},
	[string]: any,
}

local Beach = {}

--- x of the water line at z: closest to the land in the middle of the bay, further out toward the ends.
function Beach.shoreX(B: Config, z: number): number
	local t = (z / B.ZMax) ^ 2
	return B.ShoreMid + (B.ShoreEnd - B.ShoreMid) * t
end

--- smoothstep from a to b, t clamped to 0..1
function Beach.smooth(a: number, b: number, t: number): number
	t = math.clamp(t, 0, 1)
	return a + (b - a) * t * t * (3 - 2 * t)
end

--- sand height: dry beach, wet edge, underwater slope to the lagoon, blend into the shallow sea floor
function Beach.height(B: Config, x: number, z: number): number
	local smooth = Beach.smooth
	local sx = Beach.shoreX(B, z)
	local wet = sx - B.WetBand
	local lagoon = sx + B.LagoonAt
	local N = B.Noise
	local n = math.noise(x / N.Scale, z / N.Scale, N.Seed) * N.Amp
	if x < wet then
		return smooth(B.DryTop, B.WetTop, (x - B.LandX) / (wet - B.LandX))
	elseif x < lagoon then
		return smooth(B.WetTop, B.LagoonFloor, (x - wet) / (lagoon - wet)) + n
	end
	return smooth(B.LagoonFloor, B.SeaFloor, (x - lagoon) / B.SeaBlend) + n
end

--- sand bank from the beach up to the shore end of the pier deck, fading out to the sides (-inf where none)
function Beach.ramp(B: Config, deck: { number }, x: number, z: number): number
	local smooth = Beach.smooth
	local R = B.Ramp
	local wz = 1 - smooth(0, 1, (math.abs(z) - R.HalfWidth) / R.Fade)
	if wz <= 0 then
		return -math.huge
	end
	local x0 = deck[1]
	local h
	if x < x0 then
		h = smooth(B.DryTop, R.Top, (x - R.FromX) / (x0 - R.FromX))
	elseif x < x0 + R.Flat then
		h = R.Top
	else
		h = smooth(R.Top, Beach.height(B, x, z), (x - x0 - R.Flat) / R.Blend)
	end
	return B.DryTop + (h - B.DryTop) * wz
end

--- the sand surface the terrain is written to
function Beach.surface(B: Config, deck: { number }, x: number, z: number): number
	return math.max(Beach.height(B, x, z), Beach.ramp(B, deck, x, z))
end

--- what a player walks on along (x, z): the sand, or the plank top where the deck covers it
function Beach.walk(B: Config, deck: { number }, x: number, z: number): number
	local s = Beach.surface(B, deck, x, z)
	if x >= deck[1] and x <= deck[2] and z >= deck[3] and z <= deck[4] then
		return math.max(s, deck[5])
	end
	return s
end

return Beach
