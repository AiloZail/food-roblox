-- zscan: counts flickering (z-fighting) face pairs in stand models. Paste into execute_luau (Edit) after StandBuild.
-- A pair = two axis-aligned parts of different colours whose same-facing faces are < 0.01 stud apart while they overlap
-- > 0.01 on the other two axes. Tilted parts (limb/lights) are skipped. Target: 0 pairs (PROFILE.md, user rule).
local AX = { "X", "Y", "Z" }
local function scan(model)
	local root = model:FindFirstChild("Root")
	if not root then
		return 0, {}
	end
	local boxes = {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p ~= root and p.Transparency < 1 then
			local rel = root.CFrame:ToObjectSpace(p.CFrame)
			local r = { rel.RightVector, rel.UpVector, rel.LookVector }
			local aligned = true
			for _, v in r do
				if math.max(math.abs(v.X), math.abs(v.Y), math.abs(v.Z)) < 0.999 then
					aligned = false
				end
			end
			if aligned then
				local s = p.Size
				local ext = Vector3.new(
					math.abs(r[1].X) * s.X + math.abs(r[2].X) * s.Y + math.abs(r[3].X) * s.Z,
					math.abs(r[1].Y) * s.X + math.abs(r[2].Y) * s.Y + math.abs(r[3].Y) * s.Z,
					math.abs(r[1].Z) * s.X + math.abs(r[2].Z) * s.Y + math.abs(r[3].Z) * s.Z
				)
				table.insert(boxes, {
					lo = rel.Position - ext / 2,
					hi = rel.Position + ext / 2,
					c = p.Color,
					n = p.Name,
				})
			end
		end
	end
	local n, ex = 0, {}
	for i = 1, #boxes do
		local a = boxes[i]
		for j = i + 1, #boxes do
			local b = boxes[j]
			if a.c ~= b.c then
				for k, ax in AX do
					local ok = true
					for _, o in AX do
						if
							o ~= ax
							and (math.min(a.hi[o], b.hi[o]) - math.max(a.lo[o], b.lo[o]) <= 0.01)
						then
							ok = false
						end
					end
					if
						ok
						and (
							math.abs(a.hi[ax] - b.hi[ax]) < 0.01
							or math.abs(a.lo[ax] - b.lo[ax]) < 0.01
						)
					then
						n += 1
						if #ex < 4 then
							table.insert(ex, `{a.n}/{b.n}@{ax}`)
						end
					end
					local _ = k
				end
			end
		end
	end
	return n, ex
end
return scan
