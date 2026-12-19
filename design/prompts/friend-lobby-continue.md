# prompt ส่งต่อเพื่อน: ทำล็อบบี้/ตั้งค่า/cutscene/balance ต่อ (2026-12-18)

```
งานต่อจากอีกเครื่อง: ล็อบบี้บนรถสองแถว + หน้าตั้งค่า + cutscene ขับรถเลียบทะเล + balance เกม ในโปรเจกต์ครัวริมเล

ก่อนเริ่ม:
1. git pull แล้วอ่าน CLAUDE.md, design/BRIEF-ALL.md (กติกาทั้งหมด) และ HANDOFF.md ข้อ 2b
2. อ่าน design/lobby-balance.md ทั้งไฟล์ โดยเฉพาะหัวข้อ "สถานะตอนหยุด" ซึ่งบอกว่าทำอะไรไปแล้ว และยังเหลืออะไร
3. path ของเครื่องอยู่ใน ~/.claude/skills/<skill>/LOCAL.md ห้ามเดา path จากเอกสาร

งานตามลำดับ:
1. 🔴 แก้บั๊กก่อน: กด Play แล้วเซิร์ฟเวอร์ค้าง ขึ้นข้อความ "promise:172: Script timeout: exhausted allowed execution time" (Knit runExecutor)
   - แปลว่ามี KnitInit หรือ KnitStart ตัวหนึ่งวนโดยไม่ yield
   - หาตัวการจาก Call Stack ของกล่อง Exception หรือปิด service ใหม่ทีละตัว (LobbyService, CutsceneService) แล้วลอง Play
   - อาจเป็นไฟล์ src/shared/Models/* ของงานอื่นก็ได้
   - ห้าม git stash หรือ reset เพราะมีงานคนอื่นที่ยังไม่ commit ค้างอยู่
2. รันไอคอนก่อน: python design/mock/lobby_icons.py (คัดลอก lobby_*.png เข้า Studio) แล้ว rojo serve default.project.json และกด Connect
3. ลองใน Play แล้วส่งภาพให้ผู้ใช้ผ่านหน้าตา:
   - บิลล็อบบี้ (ทดสอบได้ด้วย DevLobby)
   - บิลตั้งค่า (_G.KruaSettings)
   - รถใน cutscene: วิ่งลื่นไหม คนนั่งได้ไหม มุมกล้อง ปุ่มข้าม
   - balance: ทำอาหารทันลูกค้าไหม
   - ลองหลายคนด้วย Test > Clients 2 คน
4. ตั้ง Max Players = 4 ใน Game Settings
5. โมเดลรถสองแถวแดงพร้อมม้านั่งยาวโครงเหล็ก:
   - เขียน prompt รูป ref แล้วเจนใน Gemini (ไฮโดรเจน สูง) ให้ผู้ใช้ผ่านก่อน จึงค่อยสร้าง
   - ภาพที่ผู้ใช้เลือก: design/refs/ui/lobby/67-lobby-truck-123-r2.jpg ช่อง 1 ส่วนสตอรีบอร์ดอยู่ที่ 67-cutscene-board.jpg
   - สร้างเสร็จแล้วต่อเข้า KruaMap/Vehicle ใน CutsceneService
6. ไล่ข้อ "ยังไม่ตรวจ" ใน lobby-balance.md
7. จด HANDOFF 1 บรรทัด และอัปเดต lobby-balance.md · commit เมื่อผู้ใช้สั่งเท่านั้น

กติกาสำคัญ:
- ไม่มีตัวหนังสือในเกม ไม่ใช้ emoji ไม่ใช้สไตล์ Stud กับ HUD/UI
- เรื่องหน้าตาต้องให้ผู้ใช้เลือก
- ไฟล์กลาง (GameConfig.luau, KitchenService.luau, KruaRimLe.rbxl) ต้องบอกผู้ใช้ก่อนแก้
- ห้ามกด Ctrl+S ใน Studio
- gate: python ~/.claude/skills/roblox-code/scripts/check.py ต้องผ่าน (ตอนนี้ stylua ตกเฉพาะ src/shared/Models/* ของงานอื่น)
- ใช้ LF
- ตอบผู้ใช้เป็นภาษาไทย
```
