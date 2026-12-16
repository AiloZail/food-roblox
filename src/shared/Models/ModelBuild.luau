-- ModelBuild: builds a boss from its <Name>Data module (exported from Blender). Run once in Edit (or at runtime on the server).
-- One Part per box (studs on all 6 faces, Neon for glow colors), welded with a Weld to an invisible "bone part".
-- Bone parts are chained with Motor6D (folder Joints); ModelAnimator writes Motor6D.Transform (+ optional scale).
-- Usage: local build = require(ModelBuild); local model = build(require(SharkData), CFrame.new(0, 0, 0), "Shark"); model.Parent = workspace
local STUD_FACES =
	{ "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local DEFAULT_GLOW = { EY = true, IC = true, GL = true, GO = true, GP = true }
local DEFAULT_NOSTUD = { EY = true, IR = true, WH = true, SH = true, PU = true } -- eyes are never studded

return function(data, place: CFrame, name: string?, glow: { [string]: boolean }?)
	glow = glow or data.Glow or DEFAULT_GLOW -- studlib exports data.Glow
	local model = Instance.new("Model")
	model.Name = name or "Boss"

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
	root.CFrame = place
	root.Parent = model
	model.PrimaryPart = root

	-- play-size buildings: the visual boxes never collide, a few invisible boxes (data.Collide, studs) do the walking
	for _, c in data.Collide or {} do
		local p = Instance.new("Part")
		p.Name = "Collide"
		p.Size, p.CFrame = c[2], place * CFrame.new(c[1])
		p.Anchored, p.Transparency, p.CanTouch = true, 1, false
		p.Parent = model
	end

	local joints = Instance.new("Folder")
	joints.Name = "Joints"
	joints.Parent = model

	local bones, heads = {}, {}
	for _, b in data.Bones do -- parents always come before their children
		local boneName, parentName, pos = b[1], b[2], b[3]
		heads[boneName] = pos
		local p = Instance.new("Part")
		p.Name = "B_" .. boneName
		p.Size = Vector3.one * 0.4
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p.CFrame = place * CFrame.new(pos)
		p.Parent = model
		bones[boneName] = p

		local m = Instance.new("Motor6D")
		m.Name = boneName
		m.Part0 = parentName and bones[parentName] or root
		m.Part1 = p
		m.C0 = CFrame.new(pos - (parentName and heads[parentName] or Vector3.zero))
		m:SetAttribute("Parent", parentName or "")
		m:SetAttribute("BaseC0", m.C0.Position)
		m.Parent = joints
	end

	-- Anti z-fighting (KruaRimLe, user: "texture มันซ้อนกันเองจะกระพริบ"): Blender only grows later boxes at render time,
	-- Roblox does not. When a later box has a face facing the same way as an earlier box's face, overlapping it, and level with
	-- nearer than FACE_PUSH, move it FACE_PUSH away (see below).
	local FACE_PUSH = 0.02 -- studs: exported boxes keep Blender's ~0.001-stud render growth, which still flickers
	-- Each plain box gets a canonical frame (its 3 axes, sign- and order-normalised) so tilted boxes that share an
	-- orientation (prawn segments, fins) are compared in that frame; axis-aligned boxes all share the identity frame.
	local function canon(v)
		local r = Vector3.new(
			math.round(v.X * 1e4) / 1e4,
			math.round(v.Y * 1e4) / 1e4,
			math.round(v.Z * 1e4) / 1e4
		)
		if r.X < 0 or (r.X == 0 and (r.Y < 0 or (r.Y == 0 and r.Z < 0))) then
			r = -r
		end
		-- + 0 turns -0 into 0: tostring(-0) is "-0", which split identical frames into different keys, so their
		-- coplanar faces were never compared (the leftover flicker on the snapper fin, knife, rice cooker lid)
		return Vector3.new(r.X + 0, r.Y + 0, r.Z + 0)
	end
	local function lt(a, b)
		if a.X ~= b.X then
			return a.X > b.X
		elseif a.Y ~= b.Y then
			return a.Y > b.Y
		end
		return a.Z > b.Z
	end
	local boxes = {}
	for i, bx in data.Boxes do
		local _, _, size, pos, xv, yv, zv = table.unpack(bx)
		local f = { canon(xv), canon(yv), canon(zv) }
		table.sort(f, lt)
		local F = { f[1], f[2], f[3] } -- rows: local = (F1.p, F2.p, F3.p)
		local function loc(v)
			return Vector3.new(F[1]:Dot(v), F[2]:Dot(v), F[3]:Dot(v))
		end
		local ax, ay, az = loc(xv):Abs(), loc(yv):Abs(), loc(zv):Abs()
		local ext = ax * size.X + ay * size.Y + az * size.Z
		local lp = loc(pos)
		boxes[i] = {
			F = F,
			key = tostring(f[1]) .. tostring(f[2]) .. tostring(f[3]),
			lo = lp - ext / 2,
			hi = lp + ext / 2,
			abs = { ax, ay, az },
			plain = bx[8] == nil,
			k = bx[2], -- colour key
		}
	end
	local AX = { "X", "Y", "Z" }
	local function overlap(a, b, axis)
		for _, o in AX do
			if o ~= axis and (a.hi[o] <= b.lo[o] + 1e-3 or b.hi[o] <= a.lo[o] + 1e-3) then
				return false
			end
		end
		return true
	end
	-- Earlier boxes are final when box j is fixed, so only j moves. Each face of j is solved against ALL earlier boxes
	-- whose same-facing face overlaps it: it goes to the nearest spot at least FACE_PUSH from every one
	-- of them (proud or sunk, whichever moves it least; level faces go proud = detail on top). Pushing pair by pair
	-- instead ping-ponged between two neighbours and left 150+ flickering faces. Same colour too: each part lays its
	-- own stud grid, so level same-colour faces show patches of the other's studs (stools, tablecloth, 2026-12-16).
	for j = 2, #boxes do
		local bj = boxes[j]
		if bj.plain then
			local lo, hi =
				{ X = bj.lo.X, Y = bj.lo.Y, Z = bj.lo.Z }, { X = bj.hi.X, Y = bj.hi.Y, Z = bj.hi.Z }
			for _ = 1, 6 do -- moving a face can widen j into new neighbours: re-solve until nothing moves
				local moved = false
				for _, a in AX do
					-- same-facing faces of earlier, other-colour boxes that overlap j across this axis
					local cur = { lo = lo, hi = hi }
					local fh, fl = {}, {}
					for i = 1, j - 1 do
						local bi = boxes[i]
						if bi.plain and bi.key == bj.key and overlap(bi, cur, a) then
							table.insert(fh, bi.hi[a])
							table.insert(fl, bi.lo[a])
						end
					end
					local function clear(v, faces)
						for _, f in faces do
							if math.abs(v - f) < FACE_PUSH - 1e-3 then
								return false
							end
						end
						return true
					end
					-- nearest move of a face (v) that clears faces; ok(move) adds the box's own limits
					local function solve(v, faces, out, ok) -- out = outward sign, tried first so a level face goes proud
						local best
						for _, f in faces do
							for _, c in { f + out * FACE_PUSH, f - out * FACE_PUSH } do
								local m = c - v
								if
									ok(m) and (best == nil or math.abs(m) < math.abs(best) - 1e-6)
								then
									best = m
								end
							end
						end
						return best
					end
					local th = hi[a] - lo[a]
					if not (clear(hi[a], fh) and clear(lo[a], fl)) then
						moved = true
						if th < 4 * FACE_PUSH then
							-- thin layers (decals, rings, scale rows) slide whole, both faces at once, instead of
							-- growing: growing the bell's 0.018-stud ring rows by 0.02 cascaded into a solid block
							local both = function(m)
								return clear(hi[a] + m, fh) and clear(lo[a] + m, fl)
							end
							local m = solve(hi[a], fh, 1, both)
							local m2 = solve(lo[a], fl, -1, both)
							if m == nil or (m2 ~= nil and math.abs(m2) < math.abs(m)) then
								m = m2
							end
							m = m or 0
							lo[a] += m
							hi[a] += m
						else
							-- thick boxes move only the clashing face, never thinner than FACE_PUSH
							if not clear(hi[a], fh) then
								hi[a] += solve(hi[a], fh, 1, function(m)
									return clear(hi[a] + m, fh) and th + m > FACE_PUSH
								end) or 0
							end
							th = hi[a] - lo[a]
							if not clear(lo[a], fl) then
								lo[a] += solve(lo[a], fl, -1, function(m)
									return clear(lo[a] + m, fl) and th - m > FACE_PUSH
								end) or 0
							end
						end
					end
				end
				if not moved then
					break
				end
			end
			bj.lo, bj.hi = Vector3.new(lo.X, lo.Y, lo.Z), Vector3.new(hi.X, hi.Y, hi.Z)
		end
	end

	for i, bx in data.Boxes do
		local bone, k, size, pos, xv, yv, zv = table.unpack(bx)
		if boxes[i].plain then
			local b = boxes[i]
			local e, a, F, c = b.hi - b.lo, b.abs, b.F, (b.hi + b.lo) / 2
			size, pos =
				Vector3.new(a[1]:Dot(e), a[2]:Dot(e), a[3]:Dot(e)),
				F[1] * c.X + F[2] * c.Y + F[3] * c.Z
		end
		local cf = CFrame.fromMatrix(pos, xv, yv, zv)
		local shape = bx[8] -- nil = box, "Wedge" = WedgePart, "Cyl" = cylinder (axis = local X)
		local p = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
		if shape == "Cyl" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Name = k
		p.Size = size
		p.CFrame = place * cf
		p.Color = Color3.fromHex(data.Colors[k])
		if glow[k] then
			p.Material = Enum.Material.Neon
		elseif data.Glass and data.Glass[k] then -- see-through panes (jars, cases): models/clipscale.py writes data.Glass
			p.Material = Enum.Material.Glass
			p.Transparency = 0.55
		elseif (data.NoStud or DEFAULT_NOSTUD)[k] then
			p.Material = Enum.Material.SmoothPlastic
		else
			p.Material = Enum.Material.Plastic
			for _, f in STUD_FACES do
				p[f] = Enum.SurfaceType.Studs
			end
		end
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p:SetAttribute("BaseSize", size)
		local w = Instance.new("Weld")
		w.Part0 = bones[bone]
		w.Part1 = p
		w.C0 = CFrame.new(heads[bone]):Inverse() * cf -- bone parts are world-aligned at rest
		w:SetAttribute("BaseOffset", w.C0.Position)
		w.Parent = p
		p.Parent = model
	end
	return model
end
