# 35 กริ่ง "พร้อม" ตอนเช้า (ตัวเลือก A/B/C)

**คืออะไร:** ของที่ผู้เล่นกด E ตอนเช้าเพื่อบอกว่าพร้อมออกทะเล (ทุกคนกดพร้อม → จบช่วงเช้า → ไปที่เรือ) ตอนนี้ในเกมเป็นกล่องทอง greybox (`ReadyBell` 2x4x2 stud)
**อยู่ตรงไหน:** กลางแจ้งระหว่างร้านกับหาด (x -12 z 22) ต้องเห็นได้จากไกลบนหาด จุดกดสูงราวอกผู้เล่น
**ทำไมต้องมีรูป:** กติกาเจ้าของเกม: ของในเกมต้องมีรูปที่อนุมัติก่อน ของชิ้นนี้ยังไม่มีรูปเลย
**ต้องไม่เหมือนกริ่งหน้าร้าน:** `CounterBell` (รูป `E-bell.jpeg`) = กริ่งโดมเทาขั้นบันไดบนฐานดำ ปุ่มกดด้านบน ตั้งบนแท่นต้อนรับ ใช้**รับแขก** · กริ่งพร้อมต้องอ่านออกว่า "ออกไปทะเล" ด้วยรูปทรงอย่างเดียว ไม่มีตัวหนังสือ ไม่ต้องมีตัวเลข (จำนวนคนพร้อมแสดงที่อื่น) · และไม่ควรเหมือนระฆังทองบนแท่นไม้ใน C-shopfront ชิ้นแรก

แนบ 3 รูปใน Gemini (โหมดคิด "สูง" แชตใหม่):
- `design/refs/equipment/E-bell.jpeg` (กริ่งหน้าร้าน: ห้ามคล้าย)
- `design/refs/pier/L-pier-long.jpg` (วัสดุไม้ท่าเรือ)
- `design/refs/shop/K-beach-overview.jpeg` (หาดที่ตั้ง)

เซฟรูปที่ได้เป็น `design/refs/shop/readybell-ABC.jpg`

```
Make ONE wide image, 3 columns side by side, left to right = option 1, option 2, option 3. Each column shows a different design of a "ready to go out to sea" signal object for a cozy Roblox Thai seaside cooking and diving game. Players walk up to it on the beach in the morning and ring or strike it to say "ready, let's sail". Same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours.
In every column: on top, the object large in 3/4 view, standing on a small square platform of old pier planks on sand; below it, smaller, the same object being used, with simple motion or sound lines, and a stud person beside it for scale (the part you touch is at the person's chest). It must be tall and readable from far across the beach, and must look clearly different from the small grey dome desk bell on a black base in the first attached picture.
Column 1: a big ship's bell in green-weathered bronze hanging from the crossbar of a sturdy driftwood frame, a thick knotted rope hanging to chest height, a small blue and white pennant flag on top.
Column 2: a huge pink and cream spiral conch shell horn mounted on a weathered wooden post with rope lashing, its mouth pointing out to sea, a frayed rope loop to grab, small starfish and shells at the foot of the post.
Column 3: a hollow log slit drum, teak-brown, lying on two carved wooden cradle legs at waist height, a rope-wrapped wooden mallet on a hook, a string of white shells tied round one end, carved wave shapes around the rim.
Plain flat light grey background, soft even light, wide empty space between columns. Pictures only: no text, no letters, no numbers, no labels, no logos anywhere, nothing written on the bell, flag or drum.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร ตัวเลข หรือป้าย A B C → `Remove every letter, number and label. Pictures only.`
- แบบไหนออกมาเหมือนกริ่งโดมเทาในรูปแรก → `Column N looks like the desk bell in the first picture. Make it a large outdoor seaside object instead.`
- ของเล็กเกินจนดูจากไกลไม่ออก → `Make each object taller and bolder, as tall as a person, readable from far away.`
- ไม่เป็นสไตล์ stud → `Make it a chunky toy made of bricks with round studs on top, like the attached pictures.`
