# 74 กล่องพัสดุตอนเปิดร้าน: หน้ากล่อง + ท่าแกะ (3 แบบ)
ผู้ใช้ 2026-12-18: "ตอนหลังจาก cutsceneจะให้เห็นว่าร้านมันโล่งๆแบบไม่มีอะไรเลยเห็น packet ที่ยังไม่แกะเต็มไปหมด..." · ข้อตกลงเต็ม: `design/shop-unbox.md`
ข้อที่ตกลงแล้วและรูปต้องตาม: รถเทกองหน้าร้าน · คลิกรัว กล่องสั่น พอง แล้วระเบิด ของเด้งออก · ขนาดกล่องตามขนาดของ + ไอคอนของแปะข้างกล่อง · ตัวร้านอยู่ครบ แต่ข้างในว่าง

## สถานะ: ✅ ผู้ใช้เลือกแบบ 1 กล่องกระดาษ (2026-12-19 "แบบ 1 กล่องกระดาษ")
- 2026-12-19 รอบ 1 (Gemini Helium สูง, แนบ 3 รูปตามลำดับ, prompt ด้านล่างไม่แก้): `refs/shop/74-unbox-123.jpg` 1344x756 · ตรวจตาแล้ว: 3 แถว 4 ช่อง ไม่มีตัวหนังสือ ไม่มีมือ · กองหน้าร้านเล็กกว่าที่สั่ง (5 กล่อง) · รถเป็นกระบะแดงหลังคา ไม่ใช่สองแถวเต็มคัน · ปุ่ม stud ไม่ค่อยชัด
เซฟรูปที่ `design/refs/shop/74-unbox-123.jpg`

## Prompt
แนบตามลำดับ: 1 `refs/shop/shop-ceiling-day-ingame.jpg` (ร้านในเกม) · 2 `refs/kitchen/ingame-grill-states-v2.jpg` (สไตล์โมเดล stud) · 3 `refs/ui/lobby/67-lobby-truck-123-r2.jpg` (รถสองแถว)

```
Create an image. Three versions stacked as three horizontal rows (small corner numbers 1, 2, 3 only, no letters), each row showing the same moment of a chunky blocky Roblox restaurant game in exactly the toy look of the first two attached in-game screenshots: everything built from rectangular blocks with small round studs on the top faces, like the grilled prawns and grill of the second picture. No smooth rounded shapes, no soft organic blobs: every box, flap, plank and scrap must be buildable from blocks.

Story: the red Thai songthaew pickup from the third picture has just dropped the players at their new wooden Thai seaside restaurant from the first picture. The building is complete (walls, roof, counters, doors) but the inside is EMPTY, and a big messy pile of unopened delivery packages has been dumped at the front steps, stacked crooked and leaning, some fallen over. The package size matches what is inside: a tall box for a fridge, a long flat box for a dining table, a medium square box for a charcoal grill, a small box for a rice cooker, a tall thin one for a shelf. Each package has one simple picture sticker on its side showing the item inside (fridge, table, grill, sink, rice cooker), a plain icon, no writing.

Each row is four panels from left to right:
(a) the pile at the front of the empty shop in sunny morning light, wide shot;
(b) close-up of one grill package, closed, with its picture sticker;
(c) the same package being clicked fast: it shakes, bulges and swells up, little motion lines and stress cracks, comic and bouncy;
(d) it bursts: the package flies apart and the grill pops out bouncing in the air, happy slapstick timing, scraps flying.

Row 1, "cardboard": brown corrugated cardboard boxes with tan packing tape and a few fragile-glass and arrow-up stamp pictures (no words); the tape snaps, the four flaps blow open, the grill springs up out of the box on a comic coil spring like a jack-in-the-box, cardboard squares and white block-shaped packing peanuts rain down.
Row 2, "wooden crate": light wooden slatted shipping crates held by rope, with straw poking out of the gaps; the rope snaps, the planks pop off in all four directions like a cartoon explosion, a puff of golden straw bursts out, the grill lands with a bounce.
Row 3, "woven market sack": items wrapped in bubble wrap and stuffed into the striped red-white-blue woven plastic bags used at Thai markets, tied at the top with pink plastic string, some bags round and lumpy but still blocky; the string pops, the bag rips open, bubble wrap bursts with little pop puffs, the grill tumbles out spinning and lands upright.

Calm sunny colours, warm and funny, readable at a glance. There is NO text at all: no words, no letters, no brand names, no labels, only pictures and icons. No hands and no arms. No UI panels, no grey boxes, no emoji. Plain light grey background outside the scenes.
```

## สรุปแต่ละแบบ (ไทย)
- **แบบ 1 กล่องกระดาษ:** กล่องลังน้ำตาล เทปกาว ตราแก้ว/ลูกศร เทปขาด ฝาเปิดผัวะ ของเด้งขึ้นบนสปริงแบบกล่องตลก เม็ดโฟมกระจาย
- **แบบ 2 ลังไม้:** ลังไม้ระแนงมัดเชือก มีฟางโผล่ เชือกขาด ไม้กระเด็นสี่ทิศ ฟางฟุ้ง
- **แบบ 3 กระสอบตลาด:** ห่อบับเบิล ใส่กระสอบลายแดงขาวน้ำเงิน มัดเชือกฟางชมพู เชือกขาด กระสอบฉีก บับเบิลแตกเป๊าะ ของกลิ้งออกมา
- ทุกแบบมีกล่องใหญ่เล็กตามของ และสติกเกอร์รูปของแปะข้างกล่อง
- หลังผู้ใช้เลือก: ปั้นกล่อง 5 ขนาด + ชิ้นแตกใน Blender ด้วย `lihfolk-stud-voxel` (ห้ามต่อในโค้ด) ตามรูปที่เลือกเป๊ะ
