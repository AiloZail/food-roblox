# 81 เตาถ่าน: บอกจำนวนช่องและช่องว่าง (A/B/C)

งาน: HANDOFF 3a "เตาแบบ B ... ช่องว่างยังไม่มีอะไรบอก" · เตา `Grill1` ตัวเดียว 2-4 ช่อง แบ่งเป็นแถบเท่ากันตามแนวยาว
แนบ: `refs/kitchen/ingame-grill-empty-4slot.jpg` (เตาในเกมตอนนี้) + `refs/kitchen/ingame-grill-states-v2.jpg` (กุ้งเสียบไม้ในเกม)
โหมด Gemini: Helium สูงสุด (BRIEF-ALL ข้อ 3)

```
Game concept sheet, three panels side by side labelled only by layout (no text, no letters, no numbers anywhere in the image). Plain light grey background. No hands.

Subject: the same charcoal grill from the attached in-game screenshot, in the same chunky stud/LEGO-like voxel style of a cozy Thai seaside street-food stall game: red studded brick body, black iron grate over glowing charcoal. The grate is shared into 4 equal places side by side along its long side (strips that run front to back). In every panel: place 1 holds a grilled prawn skewer exactly like the attached in-game prawn skewer, place 2 holds a salt-crusted grilled sea bass, places 3 and 4 are EMPTY. The player must see at a glance how many places the grill has and which ones are free, without any text. An empty place must still look like clean cooking gear, with no food left on it.

Panel 1 (empty bamboo skewers): each free place has one bare bamboo skewer stick resting on the grate, waiting, with thin metal dividers between the 4 places. Places with food have no spare stick.

Panel 2 (glowing coals): the charcoal under each free place glows bright orange-red and sends up a little heat shimmer and a few sparks; under places with food the coals are dimmer, half covered by the food. Thin raised iron bars split the grate into the 4 places.

Panel 3 (shows only when holding food): same grill, but a raw prawn skewer floats just above it as if the player is carrying it; each free place lights up with a soft glowing warm-white outline frame on the grate and a gentle bounce, the full places stay normal.

Realism matters most: every piece must read instantly as the real food at a Thai market stall: real shapes, irregular natural sizes, real colours and textures, never neat identical cubes.
Same camera in all three panels: three-quarter view from the front and above, grill filling most of each panel.
```

## ผล
- `refs/kitchen/grill-empty-slots-ABC.jpg` (Helium สูง, บัญชี /u/0, ต้องเปิดเครื่องมือ "สร้างรูปภาพ" ไม่งั้นได้แค่ข้อความ) · A ไม้เปล่า · B ถ่านเรือง · C กรอบเรืองตอนถือของ · รอผู้ใช้เลือก
- 2026-12-19: แก้บั๊กระหว่างทาง: ช่องตะแกรงที่ 2-4 (ไม่มีโมเดลของตัวเอง) โผล่เป็นกล่องน้ำตาลทึบทับเตา → `_newSlot` ใส่ attribute `Bare` (gate 136 ผ่าน ยังไม่ได้ลองใน Play รอบใหม่)
- ค้าง: Gemini ในแท็บ Browser ของ session นี้ยังไม่ได้ล็อกอิน (ต้องให้ผู้ใช้ล็อกอินบัญชีนิสิต /u/0 เอง)
- ✅ ผู้ใช้เลือก C (2026-12-19) · ทำแล้ว: `KitchenController` `freeFrame` (SelectionBox บน part ล่องหน, สั่นจางตาม `KitchenLook.FreeSlot`) ขึ้นเมื่อ `Carry` เป็น Skewer/Fish และช่องเปิดอยู่ไม่มีอาหาร · Play: ถือกุ้ง กรอบ 3 ช่องว่าง ช่องมีกุ้งไม่มี / มือว่าง 0 กรอบ · ภาพ `refs/kitchen/ingame-grill-free-C.jpg` · zfight รอบเตา (8 stud) = 0 (สแกนทั้งแมพ 26k part เกิน 5 นาที)
- หมายเหตุ: ตอนเล็งเตา Highlight ของเตาทั้งเตาซ้อนกับกรอบ ยังอ่านออก ปรับความหนา/สีได้ที่ `FreeSlot`
