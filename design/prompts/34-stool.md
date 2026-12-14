# 34 เก้าอี้ลูกค้า 1 ตัว (ตัวเลือก A/B/C)

**คืออะไร:** เก้าอี้ที่ลูกค้านั่งที่โต๊ะ โต๊ะละ 4 ตัว ตอนนี้ในเกมเป็นลูกบาศก์แดงแบบ greybox (`Table#Stool#` ขนาด 1.6x1.2x1.6 stud) ที่โผล่ขึ้นมาตอนเปิดโต๊ะ
**อยู่ตรงไหน:** รอบโต๊ะพับผ้าปูลายตาราง (`ShopTable`) บนพื้นไม้ของศาลา ด้านละ 1 ตัว
**ทำไมต้องมีรูป:** กติกาเจ้าของเกม: ของในเกมต้องมีรูปที่อนุมัติก่อน รูปที่อนุมัติแล้วมีแต่เก้าอี้**ซ้อนเป็นกอง** (C-shopfront ชิ้นที่ 3, W-street-restaurant ชิ้นแรก) ยังไม่มีรูปเก้าอี้ตัวเดียวตอนมีคนนั่ง
**ต้องคงไว้:** ลูกค้า**กระโดดขึ้นนั่ง** (ท่านั่ง A ที่เลือกแล้ว 2026-12-14) ที่นั่งจึงต้อง**แบนและกว้าง** ไม่มีพนักพิงสูง (ลูกค้าสัตว์มีหางหรือกระดอง) · สูงราวเข่าคน stud · ยกขึ้นตอนจัดร้านได้

แนบ 4 รูปใน Gemini (โหมดคิด "สูง" แชตใหม่):
- `design/refs/equipment/C-shopfront.jpeg` (โต๊ะลายตาราง และเก้าอี้ซ้อน)
- `design/refs/equipment/W-street-restaurant.jpg` (เก้าอี้แดงซ้อน ร้านริมทาง)
- `design/refs/customers/B-stud-people.jpeg` (ขนาดเทียบตัวคน)
- `design/refs/greet/sit/sit-A-game-seated.jpg` (ภาพในเกม: ลูกค้านั่งบนกล่องแดงตอนนี้)

เซฟรูปที่ได้เป็น `design/refs/shop/stool-ABC.jpg`

✅ ผู้ใช้เลือก **A เก้าอี้พลาสติกแดงร้านริมทาง** (2026-12-14: "a") ที่นั่งสี่เหลี่ยมมีปุ่ม stud ขาถ่างสี่ขามีช่องหน้าต่าง มุมถลอกหนึ่งมุม

✅ ความสูง: ผู้ใช้ "อยากให้ออกแบบมาให้ตรง" (ไม่ขยายโต๊ะ) → ทรงตามรูป สูงพอๆ กับความกว้างที่ขา → เทียบ 3 ความสูงในเกม `design/refs/shop/stool-height-ABC-game.jpg` → ผู้ใช้เลือก **B 2.3 stud** (2026-12-14)

```
Make ONE wide image, 3 columns side by side, left to right = option 1, option 2, option 3. Each column shows a different design of a single low restaurant stool for a cozy Roblox Thai seaside restaurant game, drawn in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours.
In every column: on top, the single stool large in 3/4 view; below it, smaller, the same stool next to the attached checked folding table with one of the attached stud people sitting on it, the seat about knee height of a standing person.
Every stool: NO backrest, a FLAT, WIDE, studded seat top that is a bit wider than a sitting person's hips, so a character can hop up and land on it; sturdy and low.
Column 1: a red plastic Thai street stool, the same stool as in the attached red stack but standing alone, square seat, four splayed legs with window-shaped cut-outs, one scuffed corner.
Column 2: a round stool woven from golden rattan and bamboo, flat round studded seat, woven waist, three thick bamboo legs joined by a ring near the bottom, honey colours with dark brown binding.
Column 3: a low wooden stool painted turquoise with worn paint showing pale wood, square seat with a thin flat cushion in red and white checked Thai cotton cloth, four short straight legs with a cross bar.
Plain flat light grey background, soft even light, wide empty space between columns. Pictures only: no text, no letters, no numbers, no labels, no logos anywhere.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรหรือป้าย A B C โผล่ → `Remove every letter and label. Pictures only.`
- เก้าอี้มีพนักพิง หรือที่นั่งเล็ก/โค้ง → `No backrest. Make the seat top flat and wider, a character must land on it.`
- ดูเหมือนรูปถ่ายหรือไม่มีปุ่ม stud → `Make it a chunky toy made of bricks with round studs on top, like the attached pictures.`
- ไม่ครบ 3 คอลัมน์ → `One image, exactly three columns, one stool design per column.`
