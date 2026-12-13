# 20 ของบนบกที่ยังไม่มีโมเดล: รั้ว ทางเดิน ไฟทาง (stud)

สถานะ: 📝 รอผู้ใช้เจนใน Gemini แล้วอนุมัติ · บันทึกรูปที่ `design/refs/land/Z-paths-fences.jpg`
ที่มา: ผู้ใช้ (2026-12-12) "อันไหนที่เรายังไม่มีให้เขียน prompt ไว้เจนรูปแล้วค่อยแทนที่ของเก่าที่เป็น greybox"
ไล่ของในเกมที่ยังเป็นกล่องเทาแล้ว (2026-12-12) **เกือบทุกชิ้นมีโมเดลที่อนุมัติแล้ว** รอแค่เอาไปแทน (ตารางใน `design/models-needed.md` ข้อ 1b) · ที่ยังไม่มีเลยคือของที่ผังหาด K (`refs/shop/K-beach-overview.jpeg`) และผังแมพ prompt 19 ต้องใช้: รั้วสวนผัก ทางเดิน และไฟทางตอนกลางคืน
ไม่ต้องเป็นโมเดล: เนินป่าหลังแมพ พื้นหญ้า หิน (Terrain ตาม `models-needed.md` ข้อ 3)
ถ้าผังที่ผู้ใช้เลือกจาก prompt 19 มีของอื่นที่ยังไม่มี ให้เติมแถวในชุดนี้ก่อนเจน

วิธีใช้: Gemini (ระดับการคิด "สูง") แชตใหม่ แนบ `design/refs/land/T-thai-seaside.jpg` กับ `design/refs/shop/K-beach-overview.jpeg` → ⏸️ ผู้ใช้อนุมัติ → สร้างโมเดล

## ชุด Z: รั้ว ทางเดิน ไฟทาง
```
A game asset concept sheet of fences, footpaths and path lights for a cozy Roblox Thai seaside village with a restaurant, a market and a vegetable garden, matching the colours and stud style of the attached pictures. Row 1, fences: a straight section of low weathered wooden picket fence; a corner post of the same fence; a small wooden garden gate in the fence that swings open; and a section of woven split-bamboo fence tied to wooden posts. Row 2, footpaths: a short straight section of wooden boardwalk planks lying on sand; a curved section of the same boardwalk; three flat round stepping stones of pale stone set in sand; and a sandy path edge lined with small white shells and pebbles. Row 3, path lights and small things: a short wooden post with a small hanging paper lantern; a bamboo torch post with a little flame; a wooden arrow-shaped direction post with a picture of a fish painted on it instead of words; and a small wooden bin for coconut husks. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no logos, no people.
```

## ถ้าผลออกมาไม่ดี
- มีตัวหนังสือบนป้ายบอกทาง → `The direction post shows only a painted fish picture, no letters or words.`
- ทางเดินไม่ต่อกันได้ → `Each boardwalk section has flat square ends so sections join end to end.`
- ไม่เป็น stud → `Build every item from small stepped toy bricks with round studs on top, like the attached pictures.`
