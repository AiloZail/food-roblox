# HANDOFF: ส่งต่อให้ session ถัดไป

> อัปเดต: 2026-12-09 · จบ: **ขั้น 0 (ตั้งค่า)** · ถัดไป: **Section 1 ของ create-roblox-game (Research and design)**

## ⏳ Section 1 กำลังทำ (2026-12-09)
- ✅ MCP เห็น place · ✅ ได้สิทธิ์จับหน้าจอ Studio · ✅ preflight ผ่าน (Blender หาไม่เจอ: ต้องตั้ง env `BLENDER` ก่อน section 3)
- ✅ ledger: `--dir D:/Roblox/food/build-runs --run kruarimle` · market-research จบแล้ว · design-spec **ยังเปิดอยู่**
- ✅ ต่อท้ายผลค้นตลาด Roblox ใน `design/research.md`
- ✅ `design/game.json` และ spec ทุกส่วนกรอกครบ `validate.py` ผ่าน (ตัวเลขใน `config` ยังเป็น**ร่างที่ Claude แนะนำ**)
- ✅ grilling รอบ 1 ตอบแล้ว → แก้ GDD, PLAN, `game.json` แล้ว `validate.py` ผ่าน · log intervention 6 ครั้ง
  - สรุป: ไม่มีค่าเช่า · คลังเรือ · กระดานพยากรณ์ตอนเช้า · ร้านค้าตอนเช้า · ลูกค้ามาเป็นกลุ่ม · โควตา = % ของลูกค้าในพยากรณ์ · เช้าจบเมื่อทุกคนกดพร้อม
- ⏸️ ส่ง grilling รอบ 2 แล้ว (ดาวเริ่มต้น · ร้านค้าตอนเช้าและของเริ่มต้น · การ์ด 12 ใบ · ปลดล็อก Lv เชฟ · นักวิจารณ์วัน 15 · หลังวัน 15 · ท่าทำอาหารเป็นมินิเกมไหม) รอคำตอบ → ใส่ `config` + GDD → log → ปิด design-spec → `section.py handoff/close 1`
- ⏸️ รูปสไตล์ A/B/C ยังไม่ได้รับ

## ทำเสร็จแล้ว (ขั้น 0)
- ออกแบบเกมกับผู้ใช้ในแชต → สรุปไว้ที่ `design/GDD.md` และ `design/research.md`
- Link skill ชุด Roblox และ agent จาก `C:\Users\uSeR\.claude\` เข้า `D:\ClaudeConfig\` แล้ว ทุก skill ขึ้นสถานะ configured
- เขียน `LOCAL.md` ให้ create-roblox-game, build-orchestrator, 3d-model, animation, texture-gen และ vfx (ยังไม่มี key ใดๆ)
- ตั้ง `.mcp.json` สำหรับ `Roblox_Studio`
- Scaffold ด้วย `new_game.py "KruaRimLe" --dir D:/Roblox/food`: Rojo + Knit + Wally ติดตั้งแล้ว และ `check.py` ผ่านทั้ง 4 gate
- ส่ง prompt ทดสอบสไตล์ A/B/C ให้ผู้ใช้แล้ว (`design/prompts/01-style-test.md`)
- ผู้ใช้บันทึก place `KruaRimLe.rbxl` แล้ว
- เพิ่ม MCP `Roblox_Studio` ด้วย `claude mcp add` (ค่าตั้ง local ใน `D:\ClaudeConfig\.claude.json`) และ `claude mcp list` ขึ้น ✔ Connected
- **ไม่ใช้ git** (ผู้ใช้ไม่ใช้ และลบ `.git` ออกแล้ว)

## ยังไม่ได้ทำ / ยังไม่ได้ตรวจ
- **ยังไม่ได้เรียกเครื่องมือ MCP จริง** เพราะ session ที่ตั้งค่าโหลด MCP ไม่ทัน ให้ทดสอบด้วย `list_roblox_studios` ตอนเริ่ม session ใหม่
- ยังไม่ได้ `run_log.py init` (ledger) เพราะทำใน Section 1 ครั้งเดียว
- `design/game.json` ยังมี TODO เต็มไปหมด
- ยังไม่ได้ทดสอบ Blender 5.1 กับ skill
- R15 rig `.blend` สำหรับ `roblox-animation` ยังไม่มี

## รอผู้ใช้
1. รูปทดสอบสไตล์ A/B/C จาก Gemini หรือ ChatGPT → เลือกสไตล์
2. เปิด `KruaRimLe.rbxl` ใน Studio ค้างไว้ และให้ Enable Studio as MCP server เปิดอยู่ (ไฟเขียว)

## Session ถัดไปทำอะไร (Section 1)
1. `python ~/.claude/skills/create-roblox-game/scripts/section.py brief 1` แล้วอ่านกติกา (ใช้ร่วมกับ CLAUDE.md: ผู้ใช้เป็นคนเลือกเรื่องรสนิยม)
2. เช็ก MCP: `list_roblox_studios` ต้องเห็น place · ขอสิทธิ์จับหน้าจอ Studio · รัน `preflight.py`
3. `run_log.py init --dir D:/Roblox/food/build-runs --run kruarimle` (ครั้งเดียวตลอดโปรเจกต์)
4. ค้นต่อ: เกม cooking / restaurant / fishing ที่ติดอันดับบน Roblox (อะไรอิ่มตัว ช่องว่างอยู่ตรงไหน) แล้วต่อท้าย `design/research.md`
5. ใช้ `grilling` ปิดตัวเลข 📝 ใน GDD (เวลา ออกซิเจน ราคา โควตา ค่าเช่า การ์ด Lv เชฟ)
6. กรอก `design/game.json` และ `design/*.json` จาก GDD → `validate.py` ต้องผ่าน
7. ถ้าผู้ใช้ส่งรูปสไตล์มาแล้ว → ทำ `design/PROFILE.md` + ชุดคำบรรยายสไตล์ (`design/style-prompt.md`)
8. `section.py handoff 1 --dir D:/Roblox/food` → แทน TODO ทั้งหมด → `section.py close 1 --dir D:/Roblox/food` → หยุดรอผู้ใช้อนุมัติ

## คำสั่งที่ใช้บ่อย
```
python ~/.claude/skills/roblox-code/scripts/check.py                       # 4 gate ของโค้ด
python ~/.claude/skills/create-roblox-game/scripts/validate.py             # ตรวจ game.json
python ~/.claude/skills/create-roblox-game/scripts/section.py resume --dir D:/Roblox/food
python ~/.claude/skills/roblox-skills-setup/scripts/check_setup.py         # ตรวจเครื่องมือ
```
