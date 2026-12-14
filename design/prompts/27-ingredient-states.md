# Prompt 27: สถานะของวัตถุดิบ (หั่น ตำ ดิบ สุก) (stud)

สถานะ: ได้รูปแล้วทั้งสอง (2026-12-14) `design/refs/food/states-1-chili-garlic.jpg` `states-2-prawn-fish.jpg` · ST2 กุ้ง: ใช้**ชุดสี**ดิบ/สุก/ไหม้ แต่ช่อง 2 ผิด ผู้ใช้: "เหมือนกุ้งอะมันย่างผิดฝั่งไหมอะ" → "ด้านที่โดนไฟจะเริ่มสุกไม่ใช่อย่างละครึ่งหัวท้าย" = **สุกทีละด้านตามด้านที่แนบเตา** (กุ้งนอนตะแคง สีข้างที่แนบตะแกรงสุกก่อน) ทำในโค้ด ไม่เจนใหม่ · ST1: กะเพราใช้พริกทั้งเม็ดตำเลย ไม่หั่น ("ไม่ต้องหั่นพริกเลยก็ได้เอาไปตำเลย") → ช่องพริกหั่นแว่นยังไม่ใช้ เก็บไว้เมนูอื่น · บันทึกรูปที่ `design/refs/food/` (`states-1-chili-garlic.jpg`, `states-2-prawn-fish.jpg`)
ที่มา: ผู้ใช้ (2026-12-13) "model ก็ต้องเปลี่ยนนะสีของเนื้อ โดนตัด หัน บด และไรแบบนี้ การทำเป็นมื้อๆก็ด้วย การหั่นพริก กระเทียมก็ต้องเปลี่ยนจดไว้ก่อนนะ" · แผนทั้งหมดและลำดับงาน: `design/ingredient-states.md`
ชุดนี้มี 2 รูป เลือกเจนอันไหนก่อนก็ได้ (แผนแนะนำ ST2 กุ้งก่อน เพราะเปลี่ยนแค่สี): **ST1 พริก + กระเทียม** (ทั้งลูก → หั่น → ตำ) · **ST2 กุ้ง + ปลาบนเตา** (ดิบ → สุกครึ่ง → สุก)
ชุดถัดไป (หมึก กะเพรา ของในกระทะ) เขียนเป็น prompt 28 เมื่อถึงขั้น ไม่เขียนล่วงหน้า (ทำทีละอย่าง)

บทเรียนจาก prompt ก่อนๆ: บรรยายรูปร่างกับสีแทนชื่อ · ไม่มีตัวหนังสือ · **รูปนี้เป็นรูปอาหาร จึงมีอาหารได้ แต่โมเดลอุปกรณ์ (ครก) ยังว่างเหมือนเดิม** ของในครกจะสร้างเป็นโมเดลแยกที่วางลงไป
สิ่งที่ prompt ต้องบังคับเพื่อให้ใช้ในเกมได้:
- **ทุกช่องของแถวเดียวกัน ท่า ขนาด และมุมเดียวกัน** ต่างกันแค่สีกับรายละเอียดเล็ก เพราะสถานะความสุกจะทำด้วยการเปลี่ยนสีโมเดลเดิม (`ModelBuild` ลงสีตามรหัสสีของแต่ละชิ้น)
- **ชิ้นที่หั่นต้องใหญ่และน้อยชิ้น** เพราะผู้เล่นมองจากกล้องบุคคลที่ 1 ห่างหลาย stud ของชิ้นเท่าจริงจะมองไม่เห็น (แบบเดียวกับที่ `ChiliPile` วาดพริกโตกว่าจริง 2 เท่า)

วิธีใช้: Gemini (ระดับการคิด "สูง") **แชตใหม่ต่อรูป** แนบรูปที่บอกไว้ในแต่ละชุด แล้ววาง prompt → เซฟรูปตามชื่อ → ⏸️ ผู้ใช้อนุมัติ → สร้างโมเดลตามลำดับใน `design/ingredient-states.md`

ส่วนสไตล์ร่วม (เหมือน prompt 04, 16, 17, 18):
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

## ชุด ST1: พริกและกระเทียม ทั้งลูก → หั่น → ตำ
แนบ `design/refs/food/H-ingredients.jpeg` (กองพริกที่อนุมัติแล้ว) และ `design/refs/equipment/R-kitchen-props.jpg` (ครกหินที่อนุมัติแล้ว แถว 3 ช่องขวาสุด)
เซฟเป็น `design/refs/food/states-1-chili-garlic.jpg`

| แถว | ช่อง 1 | ช่อง 2 | ช่อง 3 | ช่อง 4 |
|---|---|---|---|---|
| 1 พริกขี้หนู | ทั้งเม็ดมีก้าน (แบบ `ChiliPile` เดิม) | หั่นแว่น เห็นรูกลวงและเม็ดเหลือง | ตำหยาบ ขรุขระ มีเศษเปลือกและเม็ด | |
| 2 กระเทียมไทย | ทั้งหัว เปลือกขาวลายม่วงชมพู + กลีบหลุด | กลีบปอกแล้ว + เปลือกที่ลอกออก | สับเป็นลูกเต๋าเล็ก | ตำหยาบสีครีม |
| 3 พริกตำกับกระเทียม | ก้อนตำรวมกัน (วางเปล่า) | ก้อนเดียวกันในครกหิน มีสากพิง | | |

```
A game asset concept sheet showing how Thai bird's eye chillies and Thai garlic change as they are prepared, for a cozy Roblox Thai seaside street-food cooking game, matching the colours and stud style of the attached pictures. Read left to right, each row shows one ingredient getting more prepared. Every piece is drawn big and chunky, a few large pieces rather than many tiny ones, so each stage can be recognised from across a kitchen counter. Row 1, bird's eye chillies: (1) a small pile of whole small pointed red and green chillies with green stems, exactly like the chilli pile in the attached picture; (2) the same chillies with the stems pulled off and cut into thick round slices: a small heap of chunky red and green rings, each ring hollow in the middle with pale yellow seeds showing, plus a few pointed tips; (3) the chillies roughly pounded: a rough lumpy wet red-orange mash with torn bits of red and green skin and pale seeds mixed in, clearly crushed by hand, not a smooth sauce. Row 2, Thai garlic: (1) two small whole garlic heads with papery white skin streaked with purple-pink, and three loose small cloves beside them; (2) peeled cloves: a small pile of smooth cream-white cloves with a few curls of papery skin lying next to them; (3) chopped garlic: a small heap of chunky cream-white cubes; (4) pounded garlic: a rough lumpy cream-coloured mash with small shreds. Row 3, chillies and garlic pounded together: (1) a loose mound of coarse red paste flecked with cream garlic bits and pale seeds; (2) the same coarse paste sitting inside the dark speckled stone mortar from the attached picture, with the wooden pestle leaning in it, seen from three-quarters above so the paste is clearly visible filling the bottom of the bowl. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view at the same size in its row, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no numbers, no arrows, no labels, no people, no hands, no knife.
```

## ชุด ST2: กุ้งและปลาบนเตา ดิบ → สุกครึ่ง → สุก (→ เกรียมเกิน)
**อัปเดต 2026-12-14:** กุ้งแถว 1 เป็น**กุ้งวัตถุดิบ `PrawnRaw` 3 ตัวเสียบไม้** (ตัวงอ C หนวดสั้น วางตะแคง) ตามที่ผ่านในห้องทดลองเสียบไม้ · ช่องไหม้**ต้องมี** เพราะ GDD ✅ "ไหม้จริง ต้องทิ้ง" แล้ว
แนบ `design/refs/kitchen/ingame-prawnraw-v3.jpg` (ภาพขวา: กุ้งดิบในเกม) · `design/refs/kitchen/K1-prep-hands.jpg` (แถว 3: กุ้งเสียบไม้ที่ชอบ) · `design/refs/sea/models/r2-2-reef.jpeg` (ปลากะพงแดง แถว 5 ที่ทำ `Snapper` แล้ว) · `design/refs/food/G-dishes.jpeg` (กุ้งเผาและปลาเผาเกลือที่อนุมัติแล้ว = หน้าตาตอนสุก)
เซฟเป็น `design/refs/food/states-2-prawn-fish.jpg`
~~ช่องสุดท้ายเป็นตัวเลือก~~ (ตัดสินแล้ว: ไหม้จริง ต้องมี) · เดิม: GDD ✅ ว่า "พลาด = แค่ช้าลง ไม่ไหม้" ใส่ไว้ในรูปให้ผู้ใช้เห็นก่อนตัดสิน (คำถามข้อ 1 ใน `design/ingredient-states.md`) ถ้าไม่เอาก็ไม่สร้าง
**ช่อง 2 ของกุ้ง (สุกครึ่งตัว)** คือหน้าตาตอนมินิเกม "พลิก = กดตอนสีพอดี" ด้านที่โดนไฟแดงก่อน

| แถว | ช่อง 1 | ช่อง 2 | ช่อง 3 | ช่อง 4 | ช่อง 5 |
|---|---|---|---|---|---|
| 1 กุ้งกุลาดำ 3 ตัวเสียบไม้ | ดิบ ตัวงอ C สีเทาอมน้ำเงินลายดำเหลือง | ด้านล่างส้มแดง ด้านบนยังดิบ (หน้าตาตอนต้องพลิก) | สุก ส้มแดงทั้งตัว รอยตะแกรง | ไหม้ น้ำตาลดำ ต้องทิ้ง | |
| 2 ปลากะพงแดง | ดิบ นอนตะแคง ตาใส | พอกเกลือขาวหนา เห็นหัวและหาง | กำลังเผา เกลือขอบล่างเหลืองทอง จุดน้ำตาล | สุก เกลือมีจุดไหม้ดำแบบรูปจาน ตาขาว หัวหางสีสุก | ไหม้ ต้องทิ้ง |

```
A game asset concept sheet showing how a prawn and a whole fish change colour as they cook on a charcoal grill, for a cozy Roblox Thai seaside street-food cooking game, matching the colours and stud style of the attached pictures. Read left to right, each row shows one food from raw to cooked. IMPORTANT: within each row keep exactly the same size, pose, viewing angle and brick shape in every step; only the colours and small surface details change, and the skewer stays in the same place. Row 1, three black tiger prawns pushed onto one bamboo skewer, the same raw prawns as in the attached in-game picture: each prawn lies on its side curled into a C shape with short stubby feelers, and the skewer passes straight through the middle of all three bodies; the skewer's bare handle sticks out on the right. (1) raw: dark grey-blue shells with black and yellow bands, slightly see-through; (2) cooked on one side: the lower half of every shell, the side that faced the fire, has turned bright orange-red while the upper half is still raw grey-blue, with a clear line between the two colours, and a few black grill stripes on the cooked side; (3) cooked: every shell bright orange-red with darker red bands and black grill stripes, white-pink flesh peeking at the joints, the bamboo slightly browned; (4) burnt, must be thrown away: shells dark brown and black with large charred patches, thin grey smoke wisps, the bamboo blackened at the tip. Row 2, a whole red snapper lying on its side, the same fish as the red fish in the attached reef picture: (1) raw: bright red-orange skin, shiny clear eye; (2) packed for grilling: the body covered in a thick crust of white coarse salt, the red head and the tail sticking out at each end; (3) grilling: the salt crust turning light golden along its lower edge with a few small brown spots, the head and tail starting to turn pinkish-brown; (4) cooked: white salt crust with black charred spots, the head and tail a cooked brownish-pink, the eye turned solid white, like the fish on the attached dish; (5) over-cooked: the salt crust grey-brown with large black patches, the head and tail dark brown. No plate, no grill, no banana leaf: every food sits on its own on the background. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in the same side 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no numbers, no arrows, no labels, no people.
```

## หลังได้รูป (สำหรับ Claude ตอนสร้าง)
- ST2: ไม่ปั้นใหม่ ใช้ `models/prawn.py` และ `models/snapper.py` เดิม ดูดสีแต่ละช่องจากรูปเป็นชุดสีต่อรหัสสี · แยกรหัสสีครึ่งบน/ครึ่งล่างใน `.py` ให้สุกทีละด้าน · เปลือกเกลือและรอยไหม้เป็นชิ้นบนกระดูกของตัวเอง ห่างผิวเดิม ≥ 0.02 stud · ท่างอของกุ้งใช้กระดูก `abd1-3` `fan`
- ST1: โมเดลใหม่ ขนาดของชิ้นเล็ก x2 (`STUDS 6.0` แบบ `chilipile.py`) · ไฟล์สร้างไฟล์เดียวต่อวัตถุดิบ + ไฟล์ห่อต่อสถานะ (แบบ `chili.py` + `chili1-3.py`) · ก้อนตำในครกเป็นโมเดลแยก ครก `Mortar` ไม่แก้
- ทุกชิ้น: สแกนหน้าซ้อน 0 คู่ → จับภาพในเกมจากกล้องบุคคลที่ 1 ระยะหน้าเตา **ใต้ไฟกลางคืน** เทียบกับรูป → ผู้ใช้ตัดสิน

## ถ้าผลออกมาไม่ดี
- ท่าหรือขนาดในแถวเดียวกันไม่เท่ากัน → `Keep the same pose, size and angle in every step of a row; only the colours change.`
- ชิ้นที่หั่นเล็กและเยอะเกินจนดูเป็นผง → `Make the slices fewer and much bigger: about eight chunky pieces per pile.`
- ของตำดูเป็นซอสเรียบ → `The pounded mash is rough and lumpy with torn skin and seeds showing, not smooth.`
- กระเทียมดูเป็นหัวหอม → `Thai garlic: small heads made of many small cloves, papery white skin with purple-pink streaks, no green shoots.`
- กุ้งสุกครึ่งตัวแยกสีไม่ชัด → `Split the half-cooked prawn's colour sharply: orange-red bottom half, grey-blue top half.`
- มีจาน เตา ใบตอง มือ หรือมีด → `Remove the plate, grill, leaf, hands and knife; each food sits alone on the background.`
- มีลูกศรหรือตัวเลขบอกขั้น → `Remove all arrows, numbers and letters.`
- ไม่เป็น stud → `Build every item from small stepped toy bricks with round studs on top, like the attached pictures.`
