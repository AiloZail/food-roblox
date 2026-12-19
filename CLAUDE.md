# ครัวริมเล (KruaRimLe): Roblox game

ตอบผู้ใช้เป็นภาษาไทยเสมอ

## เริ่มทุก session: อ่านแค่นี้ (ประหยัด token ผู้ใช้ 2026-12-17)
1. `HANDOFF.md` อ่านเต็ม: ตอนนี้อยู่ตรงไหน และต้องทำอะไรต่อ
2. `PLAN.md`, `design/GDD.md` (✅ ตกลง ห้ามเปลี่ยนโดยไม่ถาม / 📝 ร่าง / ❓ ยังไม่ตัดสิน), `design/PROFILE.md` (รสนิยม + บันทึกข้อผิดพลาด): **ไฟล์ใหญ่ ห้ามอ่านทั้งไฟล์** ใช้ Grep หาหัวข้อของงานที่จะทำ (`grep -n '^#'` ดูสารบัญก่อน)
3. `design/BRIEF-ALL.md` อ่านเต็ม: กติกาทั้งหมดที่ผู้ใช้สั่ง (รูป โมเดล โค้ด) ใส่ในคำสั่งของทุก session ที่เปิดใหม่ด้วย
4. HANDOFF ต้องสั้น: บรรทัดละงาน ไม่เกิน ~300 ตัวอักษร รายละเอียดเขียนในไฟล์ของเรื่องนั้นใน `design/` แล้วลิงก์

## ประหยัด token (ผู้ใช้ 2026-12-19: token ไหลเร็วมาก)
- **1 งานต่อ 1 session:** งานเสร็จ จดลง HANDOFF แล้ว**เปิด session ใหม่ให้เองเลย** (`start_session` context fresh, ไม่ต้องรอผู้ใช้สั่ง) และบอกผู้ใช้ว่า session ใหม่จะทำงานอะไรต่อ ยิ่ง session ยาว ทุกรอบยิ่งแพง (ผู้ใช้ 2026-12-19)
- **ภาพจาก Studio:** ถ่ายเฉพาะตอนต้องดูหน้าตาจริงๆ ใส่ `scale` 0.5 · เช็กสถานะด้วย `execute_luau` คืนค่าตัวเลข/ข้อความสั้นแทนการถ่ายภาพ · คลิปวิดีโอใช้เมื่อต้องดูการเคลื่อนไหวเท่านั้น
- **อ่านไฟล์:** ใช้ Grep หรืออ่านเฉพาะช่วงบรรทัด ห้ามอ่านไฟล์ใหญ่ทั้งไฟล์ · คำสั่ง shell ตัด output ด้วย `| tail` / `head`
- **แก้โค้ด:** ใช้ Edit ทีละจุด อย่าเขียนสคริปต์ Python ยาวๆ ที่พิมพ์โค้ดทั้งก้อนซ้ำ · รัน gate ครั้งเดียวหลังแก้ครบ ตัด output เหลือบรรทัดสรุป
- **รอเกม:** ใช้ `task.wait` ใน execute_luau ครั้งเดียวแล้วคืนผล แทน `sleep` แล้วถ่ายภาพหลายรอบ
- **session ข้าง:** เปิดเฉพาะเมื่อผู้ใช้สั่ง แต่ละตัวกิน token แยก

## กติกาของผู้ใช้ (ห้ามละเมิด)
- **ห้ามลอก Dave the Diver หรือ PlateUp:** ยืมได้แค่กลไกแนวเกม ชื่อ ตัวละคร ภาพ และฉากต้องเป็นของเราเอง
- **ไม่สร้าง skill ใหม่เอง:** ใช้ skill ที่ติดตั้งไว้ (ชุด `roblox-*`, `create-roblox-game`, `game-design`, `grilling`, `folk-stud-ui`, `lihfolk-stud-voxel`, `slop-cop`) โปรไฟล์ของ `game-design` เก็บที่ `design/PROFILE.md` ไม่ใช่ `.claude/skills/`
- **โมเดลและแอนิเมชัน: ต้องมีรูปที่อนุมัติแล้วก่อนสร้าง** Claude เขียน prompt ภาษาอังกฤษเป็น code block → ผู้ใช้สร้างรูปใน Gemini หรือ ChatGPT → ⏸️ ผู้ใช้อนุมัติ → ค่อยสร้าง เก็บ prompt ที่ `design/prompts/NN-ชื่อ.md` และรูปที่ `design/refs/`
- **ให้ผู้ใช้เลือกเอง:** เรื่องหน้าตาและความรู้สึก ให้ทำตัวเลือก A/B/C แล้วหยุดรอ (กติกาของ `game-design` ชนะกติกา "never offer options" ของ `create-roblox-game` ส่วนการตัดสินใจของผู้ใช้ให้ log เป็น intervention ได้ แต่ห้ามเลี่ยงการถาม) รูปตัวเลือกให้ผู้ใช้สร้างใน Gemini หรือ ChatGPT ไม่ต้องตั้ง Cloudflare หรือ `concept_image.py`
- **ห้ามใช้ emoji ในข้อความในเกม** (HUD, ป้าย, prompt, สรุปผล) และไม่เอา UI กล่องเทาแบบ greybox
- **ไม่มีตัวหนังสือในเกมเลย** (2026-12-11): อธิบายทุกอย่างด้วยรูป ไอคอน สี และท่าทาง ให้คนทุกภาษาเล่นได้แค่ดูรูป รวมถึงป้าย toast ปุ่มกด E กระดาษบนบอร์ด และวิธีจัดร้าน · ตัวเลข (เงิน เวลา จำนวน) ใช้ได้ · หน้าตาไอคอนให้ผู้ใช้เลือก A/B/C (ดู GDD ข้อ 4)
- **UI ใช้ชุด Stud UI ของเจ้าของเกมเอง** ที่ `design/stud-ui/` (KitUI.lua, KitSkins "Stud", ไอคอน 3D, แกลเลอรีที่ผ่านและไม่ผ่านพร้อมเหตุผลในชื่อไฟล์) ไม่ใช่ `folk-stud-ui`

## Skill ไหนใช้ตอนไหน
| งาน | Skill |
|---|---|
| ขั้นตอนหลัก แบ่ง section, HANDOFF, gate | `create-roblox-game` (`section.py ... --dir <โฟลเดอร์โปรเจกต์นี้>` ใส่ `--dir` เสมอ) |
| หน้าตา ความรู้สึก วงจรเลือกรูป | `game-design` |
| ลงตัวเลขหรือการตัดสินใจที่ยังเปิดอยู่ | `grilling` |
| โค้ด Luau | `roblox-code` (gate: `python ~/.claude/skills/roblox-code/scripts/check.py` ต้องผ่านทั้ง 4) |
| ผังแมพ ทะเล หาด | `roblox-map` (ผัง + พิสูจน์ว่าไปถึงได้) → `roblox-map-builder` (ตกแต่งใน Blender) |
| โมเดล | `roblox-3d-model` หรือ `lihfolk-stud-voxel` (ถ้าเลือกสไตล์ stud) |
| UI | ชุด Stud UI ใน `design/stud-ui/` (ดูกติกาด้านบน) ใช้ `roblox-ui` เป็นเครื่องมือเสริม |
| แอนิเมชัน / เสียง / เอฟเฟกต์ | `roblox-animation` / `roblox-sfx` / `roblox-vfx` |
| งานภาพหลายชิ้นพร้อมกัน | `roblox-build-orchestrator` |
| ตรวจคุณภาพ UI และโค้ด | `slop-cop` |

## เครื่องมือ (ทำด้วยกัน 2 เครื่อง path ไม่เหมือนกัน)
- **path ของแต่ละเครื่องอยู่ใน `LOCAL.md` ของ skill** (`~/.claude/skills/<skill>/LOCAL.md`) อ่านจากที่นั่น อย่าเดา path จากเอกสารเก่า ส่วน path `D:\Roblox\food`, `D:\Blender\...`, `E:\lihfolk\...` ใน HANDOFF หรือ PLAN เป็นของเครื่องเจ้าของเกม
- Blender 5.1.2 (ใช้รุ่นเดียวกันทั้งคู่ skill เขียนไว้กับ 4.x ถ้าพังให้ลองเช็กเรื่องเวอร์ชันก่อน)
- Rojo / Wally / Lune / Selene / StyLua: ติดตั้งผ่าน Rokit ตามเวอร์ชันใน `aftman.toml` (`rokit install` แล้ว `wally install`)
- Roblox Studio MCP: `Roblox_Studio` (built-in) ตั้งไว้ใน `.mcp.json` ผู้ใช้ต้องเปิด Studio และเปิด Enable Studio as MCP server
- LihFolk Vault อยู่ในเครื่องเจ้าของเกมเท่านั้น ให้ใช้สรุปใน `design/vault-notes.md`
- คู่มือตั้งเครื่องใหม่: `SETUP-FRIEND.md`

## ทำงานร่วมกัน (git + GitHub private)
- เริ่มทุก session ให้รัน `git pull` ก่อนอ่าน HANDOFF
- commit และ push **เมื่อผู้ใช้สั่ง** เท่านั้น ห้าม commit ไฟล์ลับ (API key, `.env`) และไฟล์ใหญ่ที่สร้างใหม่ได้ (ดู `.gitignore`)
- แบ่งงานตาม section หรือตามหมวด ใน `HANDOFF.md` ต้องเขียนไว้ว่า **ใครถือ section ไหน** ห้ามทำ section ที่อีกคนถืออยู่
- **ไฟล์ place `KruaRimLe.rbxl` เป็นไฟล์ binary ที่ merge ไม่ได้:** แก้ได้ทีละคน ก่อนแก้ให้บอกอีกคน แล้ว commit ทันทีที่เซฟ
- **บันทึก place:** File > Save to File As (`KruaRimLe.rbxl` ในโฟลเดอร์โปรเจกต์) **ห้ามกด Ctrl+S** เพราะจะ publish

## โครงโปรเจกต์
- `src/` โค้ด (Knit: `server/Services`, `client/Controllers`, `shared/Config`, `shared/Core` = กติกาที่คำนวณได้ พร้อม spec ใน `tests/`)
- `design/game.json` สัญญาของ `create-roblox-game` (ต้องไม่มี TODO) · `design/*.json` spec ของแต่ละส่วน
- ตัวเลขเกมทุกตัวอยู่ใน `src/shared/Config` ห้ามฝังตัวเลขในโค้ด
