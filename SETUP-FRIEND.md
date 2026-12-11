# ตั้งเครื่องให้ทำเกม ครัวริมเล ได้ (สำหรับคนที่มาร่วมทำ)

ทำครั้งเดียวต่อเครื่อง เสร็จแล้ว Claude ในเครื่องคุณจะใช้กติกาและ skill ชุดเดียวกับเครื่องเจ้าของเกม

## 1. ติดตั้งโปรแกรม
- Claude desktop app (แท็บ Code) หรือ Claude Code CLI
- Git for Windows: https://git-scm.com
- Python **3.14.7** (ติ๊ก "Add to PATH") แล้วลง package ที่ skill ใช้ ให้เป็นเวอร์ชันเดียวกับเครื่องเจ้าของเกม:
  ```powershell
  python -m pip install numpy==2.5.4 pillow==13.0.0 scipy==1.18.1 requests==2.34.2 gradio_client==2.7.2
  ```
- Rokit: https://github.com/rojo-rbx/rokit
- Blender **5.1.2** (รุ่นเดียวกับเจ้าของเกม ถ้าใช้คนละรุ่น ผลที่ได้จะไม่ตรงกัน)
- Roblox Studio

## 2. ดึงโปรเจกต์
เจ้าของเกมต้องเชิญคุณเป็น collaborator ใน GitHub repo ก่อน (รับคำเชิญทางอีเมล) แล้วรัน:

```powershell
git clone <URL ของ repo> KruaRimLe
```

```powershell
cd KruaRimLe
```

```powershell
rokit install
```

```powershell
wally install
```

## 3. ลง skill และ agent
เจ้าของเกมจะส่งไฟล์ `kruarimle-skills.zip` ให้ (ไม่ได้อยู่ใน repo) ในไฟล์มีโฟลเดอร์ `skills` และ `agents`
- แตกไฟล์ แล้วก๊อปทุกอย่างใน `skills\` ไปไว้ที่ `%USERPROFILE%\.claude\skills\`
- ก๊อปทุกอย่างใน `agents\` ไปไว้ที่ `%USERPROFILE%\.claude\agents\`
- เปิด Claude ในโฟลเดอร์โปรเจกต์ แล้วพิมพ์ `set up roblox skills` skill `roblox-skills-setup` จะถามที่อยู่ Blender และโฟลเดอร์ต่างๆ แล้วสร้าง `LOCAL.md` ของเครื่องคุณ (ไฟล์นี้ต้องเป็นของแต่ละเครื่อง ห้ามก๊อปของคนอื่นมาใช้)

## 3.1 Plugin และ model ของ Claude
ไม่ต้องทำเอง: `.claude/settings.json` ใน repo ตั้งไว้แล้วว่าใช้ model Opus, effort high และ plugin `ponytail` กับ `watch` ครั้งแรกที่เปิด Claude ในโฟลเดอร์นี้ ให้กด trust โฟลเดอร์ แล้วกดยอมรับเมื่อระบบถามว่าจะติดตั้ง plugin ไหม
- ให้ Claude อัปเดตเป็นเวอร์ชันล่าสุดทั้งสองเครื่อง
- ถ้าในแอปเลือก model หรือ effort เป็นค่าอื่นไว้ ค่าที่เลือกในแอปจะใช้แทนค่าใน repo ให้เลือกกลับเป็น Opus / high
- **ทุกครั้งที่เจ้าของเกมอัปเดต skill ต้องส่ง zip ชุดใหม่ให้** เพราะ skill ไม่ได้อยู่ใน repo

## 4. Roblox Studio
- ติดตั้ง plugin ของ Rojo ใน Studio: `rojo plugin install`
- เปิด Studio แล้วเปิด **Enable Studio as MCP server** (Claude จะเชื่อมผ่าน `.mcp.json` ในโปรเจกต์ ซึ่งเรียก `%LOCALAPPDATA%\Roblox\mcp.bat`)
- เปิด `KruaRimLe.rbxl` จากโฟลเดอร์โปรเจกต์ แล้วรัน `rojo serve default.project.json` จากนั้นกด Connect ใน plugin Rojo
- บันทึกด้วย File > Save to File As เท่านั้น **ห้ามกด Ctrl+S** เพราะจะ publish

## 5. ทุกครั้งที่ทำงาน
1. `git pull`
2. เปิด Claude ในโฟลเดอร์โปรเจกต์ Claude จะอ่าน `CLAUDE.md` แล้วอ่าน `HANDOFF.md` เอง
3. ดูใน `HANDOFF.md` ว่า section ไหนเป็นของใคร ทำเฉพาะส่วนของตัวเอง
4. ถ้าจะแก้ `KruaRimLe.rbxl` ให้บอกอีกคนก่อน เพราะไฟล์นี้รวมงานของสองคนไม่ได้
5. ทำเสร็จแล้วสั่ง Claude ว่า "commit แล้ว push" (ถ้า push ไม่ผ่าน ให้ `git pull` ก่อนแล้วค่อยลองใหม่)

## ไฟล์ที่ไม่ได้อยู่ใน repo (ดู `.gitignore`)
- `models/out/` ส่วนที่เป็นภาพเรนเดอร์ (`.png`, `.gif`): รันสคริปต์ใน `models/` ใหม่เพื่อสร้างได้
- `stud-ui.zip` (ใหญ่เกินที่ GitHub รับ): ไฟล์ที่แตกแล้วอยู่ใน `design/stud-ui/`
- `Packages/`: ได้จาก `wally install`
- LihFolk Vault: ใช้สรุปใน `design/vault-notes.md`
