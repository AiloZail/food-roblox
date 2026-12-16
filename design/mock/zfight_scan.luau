-- zfight_scan: counts VISIBLE texture z-fighting in the play map: two block parts whose faces lie level (< EPS), face
-- the same way and overlap. Parts are grouped by orientation (any 90 degree turn of the same frame counts as one), so
-- tilted roofs and model boxes are checked too. A shared face is visible unless another box fills the space just outside it.
-- Run with execute_luau (Server, in Play, so the code-built world exists). Dev labs at y~60 are skipped (SKIP).
-- Returns "hits=N" and the worst models. Goal after any model or building change: hits=0 (design/PROFILE.md).
local EPS, MIN, OUT, CELL = 0.005, 0.02, 0.03, 8
local SKIP = { Lab_KitchenA = true, Lab_KitchenB = true, Lab_KitchenC = true, Lab_Skewer = true, Cap_GrillSkewer = true }
local AX = { "X", "Y", "Z" }

local function skipped(p: Instance): boolean
	local a = p.Parent
	while a and a ~= workspace do
		if SKIP[a.Name] then
			return true
		end
		a = a.Parent
	end
	return false
end
local function top(p: Instance): string
	local a = p
	while a.Parent and a.Parent ~= workspace and a.Parent.Parent ~= workspace do
		a = a.Parent
	end
	return a:GetFullName()
end
local function canon(v: Vector3): Vector3
	local r = Vector3.new(math.round(v.X * 1e3) / 1e3, math.round(v.Y * 1e3) / 1e3, math.round(v.Z * 1e3) / 1e3)
	if r.X < 0 or (r.X == 0 and (r.Y < 0 or (r.Y == 0 and r.Z < 0))) then
		r = -r
	end
	return Vector3.new(r.X + 0, r.Y + 0, r.Z + 0)
end

-- orientation groups, each box as lo/hi in its group's frame
local groups = {}
for _, p in workspace:GetDescendants() do
	if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and not skipped(p) then
		local r = p.CFrame
		local f = { canon(r.RightVector), canon(r.UpVector), canon(r.LookVector) }
		table.sort(f, function(a, b)
			if a.X ~= b.X then
				return a.X > b.X
			elseif a.Y ~= b.Y then
				return a.Y > b.Y
			end
			return a.Z > b.Z
		end)
		local key = tostring(f[1]) .. tostring(f[2]) .. tostring(f[3])
		local g = groups[key]
		if not g then
			g = { F = CFrame.fromMatrix(Vector3.zero, f[1], f[2], f[3]), list = {}, grid = {} }
			groups[key] = g
		end
		local ext = Vector3.zero
		for _, e in { { r.RightVector, p.Size.X }, { r.UpVector, p.Size.Y }, { r.LookVector, p.Size.Z } } do
			ext += (g.F:VectorToObjectSpace(e[1]) * e[2]):Abs()
		end
		local c = g.F:PointToObjectSpace(p.Position)
		table.insert(g.list, { p = p, lo = c - ext / 2, hi = c + ext / 2 })
	end
end

local total, byModel, n = 0, {}, 0
for _, g in groups do
	local L, grid = g.list, g.grid
	for i, b in L do
		for x = math.floor(b.lo.X / CELL), math.floor(b.hi.X / CELL) do
			for y = math.floor(b.lo.Y / CELL), math.floor(b.hi.Y / CELL) do
				for z = math.floor(b.lo.Z / CELL), math.floor(b.hi.Z / CELL) do
					local k = `{x},{y},{z}`
					grid[k] = grid[k] or {}
					table.insert(grid[k], i)
				end
			end
		end
	end
	local function covered(pt: Vector3, A, C, cell): boolean
		for _, i in cell do
			local b = L[i]
			if b ~= A and b ~= C and pt.X > b.lo.X and pt.X < b.hi.X and pt.Y > b.lo.Y and pt.Y < b.hi.Y and pt.Z > b.lo.Z and pt.Z < b.hi.Z then
				return true
			end
		end
		return false
	end
	local seen = {}
	for _, cell in grid do
		for a = 1, #cell do
			for c = a + 1, #cell do
				local i, j = math.min(cell[a], cell[c]), math.max(cell[a], cell[c])
				if not seen[i * 1e6 + j] then
					seen[i * 1e6 + j] = true
					local A, C = L[i], L[j]
					for k, ax in AX do
						local o1, o2 = AX[k % 3 + 1], AX[(k + 1) % 3 + 1]
						local l1, h1 = math.max(A.lo[o1], C.lo[o1]), math.min(A.hi[o1], C.hi[o1])
						local l2, h2 = math.max(A.lo[o2], C.lo[o2]), math.min(A.hi[o2], C.hi[o2])
						if h1 - l1 > MIN and h2 - l2 > MIN then
							for _, side in { "hi", "lo" } do
								if math.abs(A[side][ax] - C[side][ax]) < EPS then
									local visible = false
									for _, f in { { 0.5, 0.5 }, { 0.15, 0.15 }, { 0.85, 0.15 }, { 0.15, 0.85 }, { 0.85, 0.85 } } do
										local t = {}
										t[ax] = A[side][ax] + (if side == "hi" then OUT else -OUT)
										t[o1], t[o2] = l1 + (h1 - l1) * f[1], l2 + (h2 - l2) * f[2]
										if not covered(Vector3.new(t.X, t.Y, t.Z), A, C, cell) then
											visible = true
											break
										end
									end
									if visible then
										total += 1
										local m = top(A.p)
										local e = byModel[m] or { n = 0, ex = {} }
										byModel[m] = e
										e.n += 1
										if #e.ex < 2 then
											local w = A.p.Position
											table.insert(e.ex, `{A.p.Name}~{C.p.Name} {math.floor(w.X)},{math.floor(w.Y)},{math.floor(w.Z)}`)
										end
									end
								end
							end
						end
					end
				end
			end
			n += 1
			if n % 500 == 0 then
				task.wait()
			end
		end
	end
end

local list = {}
for m, e in byModel do
	table.insert(list, { m, e })
end
table.sort(list, function(x, y)
	return x[2].n > y[2].n
end)
local out = { `hits={total}` }
for i = 1, math.min(#list, 30) do
	table.insert(out, `{list[i][2].n} {list[i][1]} | {table.concat(list[i][2].ex, "; ")}`)
end
return table.concat(out, "\n")
