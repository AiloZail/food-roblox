# 36 ครัวปิดของศาลา: ผนัง ช่องส่งอาหาร ประตูหลัง (ตัวเลือก A/B/C)

**คืออะไร:** ห้องครัวปิดในมุมหลังขวาของศาลาร้าน (`Shop5FullK`, สคริปต์ `models/shop5fullK.py`) มีผนังถึงเพดาน ช่องส่งอาหาร ประตูเข้าจากที่นั่งลูกค้า และประตูหลังไปบันไดสวน
**ทำไมต้องมีรูป:** เจ้าของเกมสั่ง "มันต้องเป็นครัวปิดสิ" (GDD ✅) แต่ผนัง ช่องส่ง ประตู ถูกสร้างไปแล้ว**โดยไม่มีรูป** (มีแค่ภาพจับจากเกม `models/out/kitchen_closed_front.jpg`) ตามกติกา ของในเกมต้องมีรูปที่อนุมัติก่อน · รูปนี้ให้เลือก**ย้อนหลัง** ถ้าไม่ใช่แบบ A (ใกล้ของเดิม: ผนังไม้กระดานตั้ง) จะแก้ `models/shop5full.py` ตาม
**ต้องคงไว้ทุกแบบ:** ศาลาไทยหลังคาแดงขอบทองตามรูป I-shop5-night · ผนังสูงถึงเพดาน · ประตูจากที่นั่งลูกค้ากว้างราว 1.6 ม. · ช่องส่งอาหารกว้างราว 3 ม. ชั้นวางขอบทอง สูงระดับเอวถึงอก ยื่นจานได้สองด้าน · ประตูหลังไปสวน · ลูกค้าเห็นแค่ช่องส่งอาหาร ไม่เห็นคนทำอาหารเต็มตัว · ไม่มีป้ายตัวหนังสือ

แนบ 3 รูปใน Gemini (โหมดคิด "สูง" แชตใหม่):
- `design/refs/shop/I-shop5-night.jpeg` (ศาลาที่อนุมัติ)
- `design/refs/equipment/A-kitchen-starter.jpeg` (ของในครัว)
- `design/refs/equipment/R-kitchen-props.jpg` (ของในครัว ชั้นวาง)

เซฟรูปที่ได้เป็น `design/refs/shop/closedkitchen-ABC.jpg`

```
Make ONE wide image, 3 columns side by side, left to right = option 1, option 2, option 3. Each column shows a different design of the closed kitchen room built into the back right corner of the Thai seaside pavilion restaurant in the first attached picture (red studded roof with gold trim, warm wood posts, lanterns). Same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours.
In every column: on top, large, a 3/4 view from the diners' side of the pavilion floor showing the kitchen's front wall going up to the roof, with (a) a wide serving hatch at waist-to-chest height with a gold-trimmed wooden shelf holding two plates of food, (b) a doorway from the dining floor, and the pavilion roof edge above; below it, smaller, a view from inside the kitchen looking out through the hatch, with a charcoal grill and a fridge against the back wall and a back door to the garden steps. Diners can see the plates in the hatch but not the cook's whole body.
Column 1: walls of warm brown vertical wooden planks floor to roof, a few narrow gaps glowing with lamp light; the hatch has a wooden shutter propped open upward on two sticks like an awning, a small lantern hangs beside it; the doorway has a short red and white striped cloth curtain; a plain wooden back door.
Column 2: walls solid brown wood up to chest height, above that an open lattice of pale bamboo slats that lets light and smoke through; a long open hatch with a small bamboo awning and round paper lanterns along its top; the doorway has a woven bamboo strip curtain; a bamboo back door.
Column 3: walls of faded turquoise painted plaster like an old Thai shophouse, a darker band at the bottom, a few bare brick patches; a square hatch with two small wooden shutters swung open; a wooden door with a round brass handle from the dining floor; a green metal back door; inside, white square tiles to chest height with a thin blue stripe.
Plain flat light background behind each scene, soft even light, wide empty space between columns. Pictures only: no text, no letters, no numbers, no labels, no logos, no signs with writing anywhere.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร ป้ายชื่อร้าน หรือป้าย A B C → `Remove every letter, sign text and label. Pictures only.`
- หลังคาหรือศาลาไม่เหมือนรูปแรก → `Keep the pavilion exactly like the first attached picture; only the kitchen walls differ between columns.`
- ช่องส่งอาหารเล็กหรือสูงเกิน → `Make the serving hatch wide, at waist-to-chest height, with plates on a gold-trimmed shelf.`
- ไม่เป็นสไตล์ stud → `Make it a chunky toy made of bricks with round studs on top, like the attached pictures.`
