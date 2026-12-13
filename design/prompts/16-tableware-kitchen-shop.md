# Prompt 16: จานชาม ของในครัว และของหน้าร้าน (stud)

สถานะ: 📝 รอผู้ใช้เจนใน Gemini แล้วอนุมัติ · บันทึกรูปที่ `design/refs/equipment/` (Q-tableware, R-kitchen-props, S-shop-props)
ที่มา: ผู้ใช้ (2026-12-12) "อยากให้มีอะไรอีกไหม ถ่านหิน จาน แบบต่างๆ ช้อนซ้อม อะไรอีกไหมอะ" · รายการรวม `design/models-needed.md`
ไม่ต้องทำซ้ำ (มีโมเดลแล้ว): เตาถ่าน เตายาว เตาผัด หม้อหุงข้าว 2 ขนาด ตู้เย็น 2 แบบ เขียง มีดเชฟ เคาน์เตอร์ กระดิ่ง ถาด สายพาน จานข้าว โหลเกลือ กระสอบข้าว โต๊ะ เก้าอี้ กระดานดำ ป้ายเสา และอาหาร 3 จาน
บทเรียนจาก prompt ก่อนๆ: บรรยายรูปร่างกับสีแทนชื่อ · ไม่เขียนสิ่งที่ไม่อยากได้ · ห้ามตัวหนังสือบนของ (ป้ายร้านใช้รูปแทน)

วิธีใช้: Gemini (ระดับการคิด "สูง") **แชตใหม่ต่อชุด** · แนบรูปที่บอกไว้ในแต่ละชุด ให้สีกับลาย stud เข้ากับของเดิม → ⏸️ ผู้ใช้อนุมัติ → สร้างโมเดล

ส่วนสไตล์ร่วม (เหมือน prompt 03, 04, 06, 11, 15):
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

## ชุด Q: จานชามและของบนโต๊ะลูกค้า
แนบ `design/refs/food/G-dishes.jpeg` (จานที่อนุมัติแล้ว)
```
A game asset concept sheet of tableware for a cozy Roblox Thai seaside street-food restaurant, matching the colours and stud style of the attached dishes picture. Row 1, empty plates and bowls: a plain round white plate with a thin blue rim; a long oval white plate with a fresh green banana leaf on it; a deep white soup bowl with a blue pattern band; a small round dipping-sauce bowl; and a neat stack of five round white plates. Row 2, cutlery and drinks: a stainless steel spoon and fork lying crossed; a small round stainless steel holder standing upright full of spoons and forks; a clear glass of water with ice cubes; a clear plastic water jug with a blue lid; and a tall glass of pale green lime drink with a straw. Row 3, table set: a small metal caddy holding four little glass jars of condiments (red chilli flakes, white sugar, brown fish sauce with chilli slices, chilli in vinegar) each with a tiny spoon; a small box of white tissues; and a dirty plate with leftover fish bones, prawn shells and a used spoon and fork. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด R: ของในครัว (เล่นจริงและตกแต่ง)
แนบ `design/refs/equipment/A-kitchen-starter.jpeg` (ครัวเริ่มต้นที่อนุมัติแล้ว)
```
A game asset concept sheet of kitchen props for a cozy Roblox Thai seaside street-food restaurant, matching the colours and stud style of the attached kitchen picture. Row 1, fire: a brown paper sack of black charcoal with the top rolled open; a small pile of glowing charcoal lumps with orange-red hot cracks and a few white ash flakes; a round woven bamboo fan; and a metal tongs. Row 2, storage: a blue plastic crate full of crushed ice with an orange fish half buried in it; a green plastic trash bin with a swing lid; a woven bamboo basket; and a white foam cooler box with the lid half open. Row 3, work: a long wooden shelf with four empty plate spots and a small brass service ding at one end, where cooks put finished plates for the waiter; a stainless steel sink with a tap and a dish rack beside it holding clean plates; a wall rail with a wok spatula, a ladle, a strainer and a small pot hanging on hooks; and a dark stone mortar with a wooden pestle. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด S: ของหน้าร้านและตลาดตอนเช้า
แนบ `design/refs/equipment/C-shopfront.jpeg` และ `design/refs/shop/I-shop5-night.jpeg`
```
A game asset concept sheet of shopfront and morning market props for a cozy Roblox Thai seaside cooking game, matching the colours and stud style of the attached pictures. Row 1: a small wooden market stall with a striped red and white cloth awning and a slanted wooden table on which fresh produce sits in shallow woven baskets; a wooden counter with a blue and white awning where tools and kitchen gear are shown on a back shelf; and a wooden podium desk at a restaurant entrance with a small potted plant and a bowl of mints on top. Row 2: a hanging wooden restaurant sign board with no letters, only a painted picture of a grilled fish on a plate with a little flame under it; a woven doormat with a short rope barrier on two wooden posts where guests queue; and a wooden easel display. Row 3, decoration: a cluster of old glass fishing floats in green and blue rope nets hanging together; a large potted tropical plant in a terracotta pot; a string of round paper lanterns in warm colours; and a small wooden bench. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters on any sign, no labels, no people.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร (โดยเฉพาะบนป้ายร้าน ขวดเครื่องปรุง) → `Remove every letter and word; the sign shows only the fish picture.`
- ไม่เป็น stud → `Build every item from small stepped toy bricks with round studs on top, like the attached picture.`
- ของซ้อนกัน → `Space the items apart in a clean grid; nothing overlaps.`
- ของเล็กเกินจนดูไม่ออก → `Draw each item big enough to fill its grid cell.`
