-- Chef gloves A (user 2026-12-14 "แบบ A ดีกว่า", design/refs/kitchen/gloves-ABC.jpg): white block glove with four fingers
-- and a thumb, white cotton sleeve over the forearm with a rolled cuff and a red stripe, plain white jacket sleeve on the
-- upper arm. Worn only in the kitchen (prompt 29). Built from boxes sized to the avatar's own R15 arm parts, so it fits
-- any avatar; the arm parts themselves are hidden by the caller (LocalTransparencyModifier).
-- R15 arm part space: Y runs along the arm (+Y toward the shoulder), Z is the hand's width (thumb on -Z), X is palm/back.
-- dress(character) -> { R = { parts }, L = { parts }, model }
local C = {
	W1 = Color3.fromHex("f4f5f7"), -- glove and sleeve white
	W2 = Color3.fromHex("d5dae2"), -- seams, finger gaps, cuff underside
	RD = Color3.fromHex("d8342c"), -- cuff stripe
}

local function box(parent, body, size, offset, color, side, list)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = "Glove_" .. body.Name, size, color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, false, true, false
	p.CFrame = body.CFrame * CFrame.new(offset)
	p:SetAttribute("GloveSide", side)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = body, p, p
	p.Parent = parent
	table.insert(list, p)
	return p
end

local function dressSide(char, side, model, list)
	local S = if side == "R" then "Right" else "Left"
	local inner = if side == "R" then -1 else 1 -- palm faces the body
	local hand, low, up = char:FindFirstChild(S .. "Hand"), char:FindFirstChild(S .. "LowerArm"), char:FindFirstChild(S .. "UpperArm")
	if not (hand and low and up) then return end
	local H, L, U = hand.Size, low.Size, up.Size

	-- glove: palm block, wrist band, four fingers along the width, thumb
	box(model, hand, Vector3.new(H.X * 1.12, H.Y * 0.55, H.Z * 1.1), Vector3.new(0, H.Y * 0.13, 0), C.W1, side, list)
	box(model, hand, Vector3.new(H.X * 1.2, H.Y * 0.14, H.Z * 1.18), Vector3.new(0, H.Y * 0.42, 0), C.W2, side, list)
	for i = 0, 3 do
		local z = (i - 1.5) * H.Z * 0.27
		local len = if i == 0 or i == 3 then 0.34 else 0.4 -- outer fingers a little shorter
		box(model, hand, Vector3.new(H.X * 0.95, H.Y * len, H.Z * 0.24), Vector3.new(0, -H.Y * (0.13 + len / 2), z), C.W1, side, list)
	end
	box(model, hand, Vector3.new(H.X * 0.9, H.Y * 0.04, H.Z * 1.02), Vector3.new(0, -H.Y * 0.14, 0), C.W2, side, list) -- knuckle seam
	box(model, hand, Vector3.new(H.X * 0.5, H.Y * 0.42, H.Z * 0.26), Vector3.new(inner * H.X * 0.22, H.Y * 0.0, -H.Z * 0.66), C.W1, side, list) -- thumb

	-- forearm: sleeve, rolled cuff at the wrist end, red stripe, seam down the back
	box(model, low, Vector3.new(L.X * 1.28, L.Y * 0.95, L.Z * 1.28), Vector3.new(0, L.Y * 0.04, 0), C.W1, side, list)
	box(model, low, Vector3.new(L.X * 1.5, L.Y * 0.3, L.Z * 1.5), Vector3.new(0, -L.Y * 0.32, 0), C.W1, side, list)
	box(model, low, Vector3.new(L.X * 1.52, L.Y * 0.08, L.Z * 1.52), Vector3.new(0, -L.Y * 0.2, 0), C.RD, side, list)
	box(model, low, Vector3.new(L.X * 1.46, L.Y * 0.04, L.Z * 1.46), Vector3.new(0, -L.Y * 0.47, 0), C.W2, side, list)
	box(model, low, Vector3.new(L.X * 0.08, L.Y * 0.6, L.Z * 1.3), Vector3.new(-inner * L.X * 0.62, L.Y * 0.18, 0), C.W2, side, list)

	-- upper arm: plain chef jacket sleeve
	box(model, up, Vector3.new(U.X * 1.22, U.Y * 1.02, U.Z * 1.18), Vector3.new(0, 0, 0), C.W1, side, list)
	box(model, up, Vector3.new(U.X * 1.26, U.Y * 0.06, U.Z * 1.22), Vector3.new(0, -U.Y * 0.44, 0), C.W2, side, list)
end

return function(char)
	local old = char:FindFirstChild("ChefGloves")
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = "ChefGloves"
	local out = { R = {}, L = {}, model = model }
	dressSide(char, "R", model, out.R)
	dressSide(char, "L", model, out.L)
	model.Parent = char
	return out
end
