# ส่งโค้ดจากไฟล์ในเครื่องเข้า Roblox Studio

ไฟล์ในเครื่องคือต้นฉบับ แก้ที่ไฟล์ก่อน แล้วทำให้ Studio ตรงกัน (แผนที่ไฟล์ → ตำแหน่งใน Studio จดไว้ในโปรไฟล์เกม)

## ทาง ก: แพตช์ Source ด้วย execute_luau (Edit mode) — เร็ว เหมาะกับแก้ไม่กี่จุด
string.find แบบ plain แทนข้อความเดิมด้วยข้อความใหม่ ต้องตรงเป๊ะรวม tab · เขียน tab เป็น `@` แล้วแปลง:
```lua
local function T(s) return (s:gsub("@", "\t")) end
local function rep(s, old, new)
	local a, b = string.find(s, old, 1, true); if not a then return s, false end
	return s:sub(1, a - 1) .. new .. s:sub(b + 1), true
end
local out = {}
local function patch(inst, list)
	local s = inst.Source:gsub("\r\n", "\n"); local bad = {}
	for _, r in list do local ok; s, ok = rep(s, T(r[1]), T(r[2])); if not ok then table.insert(bad, r[1]:sub(1, 30)) end end
	inst.Source = s; table.insert(out, inst.Name .. (#bad == 0 and " ok" or " MISS " .. table.concat(bad, "|")))
end
-- patch(game.ServerScriptService.SomeScript, { { "old@text", "new@text" } })
return table.concat(out, "\n")
```
- ทุกแพตช์รายงาน ok/MISS · MISS = Studio กับไฟล์ไม่ตรงกันแล้ว อ่าน Source ใน Studio ก่อน อย่าเดา
- สคริปต์ใหม่ทั้งไฟล์: สร้าง Instance แล้วตั้ง `Source = [==[ ... ]==]`
- แก้ได้เฉพาะ Edit (`start_stop_play false` แล้วเช็ก `get_studio_state`)

## ทาง ข: rojo build → asset → insert (ย้ายหลายไฟล์)
`rojo build <project>.json -o X.rbxm` (ไฟล์อยู่ในโฟลเดอร์อัปที่อนุญาต) → PATCH asset เดิมผ่าน Open Cloud → `insert_asset` →
ย้ายสคริปต์ไปที่ถูก ลบของที่ insert → ตรวจความยาว/checksum ของ Source เทียบไฟล์

## ทาง ค: Rojo serve + plugin (ถ้าผู้ใช้ตั้งไว้) — sync อัตโนมัติ ดีที่สุดถ้ามี

## ที่ใช้ไม่ได้
- ดึงไฟล์จาก localhost ด้วย HttpService ใน execute_luau → ถูก allowlist ของ Assistant ปฏิเสธ อย่าหาทางเลี่ยง

## อื่นๆ
- Studio ปิด/เปิดใหม่ → `studio_id` เปลี่ยน ต้อง `list_roblox_studios` ใหม่ และเช็กว่าของที่แก้ยังอยู่
- Team Create: งานไม่หายเมื่อ Studio ปิด แต่คนอื่นอาจแก้ทับ เช็กก่อนแพตช์

## Team Create (collaborative editing): แก้สคริปต์ที่มีอยู่แล้วด้วย ScriptEditorService
- ตั้ง `inst.Source = ...` ตรงๆ บนสคริปต์ที่**มีอยู่แล้ว** = ดูเหมือนได้ แต่เปิด Studio ใหม่แล้ว**ย้อนกลับเป็นเวอร์ชันเก่า** (เจอกับ SparkBolt 2 รอบ)
  → ใช้ `game:GetService("ScriptEditorService"):UpdateSourceAsync(inst, function(old) return new end)` · อ่านด้วย `GetEditorSource(inst)` ·
  ค่าอัปเดตหลังคืนค่าไม่กี่วิ (เช็กในการเรียกครั้งถัดไป) · สคริปต์ใหม่ (Instance.new + Source) บันทึกได้ปกติ
- Luau long string `[=[` ตัด newline แรกให้เองแล้ว อย่า `sub(2)` ซ้ำ (เคยกินตัว `-` ตัวแรก)
