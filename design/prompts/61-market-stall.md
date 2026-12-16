# 61 ตลาดวัตถุดิบตอนเช้า (`Market_*`)
สถานะ: สร้างจากรูปรอบ 2 เลย (ผู้ใช้ "ทำเลย") ภาพในเกม `refs/ui/fresh-market-ingame-*.jpg` · รอบ 3 ไม่ได้ใช้ · ✅ รอบ 2 ได้รูปแล้ว (`refs/ui/market-stall-123.webp`) ผู้ใช้ 2026-12-17: "เอาแบบ A+B ผสมๆกัน" ·  รอบ 2 (2026-12-17) ผู้ใช้ส่งรูปตลาดสดไทยจริงมาเป็นแนว: ผักกองพูนบนโต๊ะ, ทะเลในถาดพลาสติกสีฟ้าบนน้ำแข็ง (`refs/ui/market-real-veg.webp`, `market-real-sea.webp`) → เปลี่ยนตัวเลือกทั้ง 3 ให้อยู่ในแนวนี้

ตอนนี้ (`refs/ui/market-stall-now.jpg`): 13 ช่องเรียงแถวที่ x=-125 (z -6 ถึง 42 ห่างกัน 4) เป็นกล่องล่องหน เห็นแค่ป้ายราคาเหลืองลอยกลางทราย มองไม่ออกว่าขายอะไร (`MarketService:_buildMarket`)
ของที่ขาย 13 อย่าง: ข้าวสาร พริก กระเทียม กะเพรา ตะไคร้ มะนาว นม เห็ดฟาง พริกเผา เกลือ ปลากะพง กุ้ง หมึก

แนบ 3 รูป: `design/refs/ui/long-cart.webp` (สไตล์ stud ที่อนุมัติแล้ว), `market-real-veg.webp`, `market-real-sea.webp` (แนวตลาด) · เซฟรูปเป็น `design/refs/ui/market-stall-123.webp`

```
A game asset concept sheet in the same chunky studded toy-brick style as the FIRST attached picture (the wooden cart): blocky parts, visible round studs, warm honey and dark brown timber, soft daylight. Use the other two attached photos only as the mood: a busy Thai fresh market in the morning, greens heaped high and spilling over the table edges, rows of bright blue plastic trays of seafood on crushed ice, plastic crates, hanging bags, everything packed and abundant. Do not copy any shop sign or writing from the photos.

Thirteen ingredients must each be clearly visible and easy to tell apart at a glance: raw rice in an open sack, red chilies, garlic bulbs, holy basil bunches, lemongrass stalks, green limes, cans of milk, straw mushrooms, a jar of dark red chili paste, coarse white salt, whole sea bass on ice, pink shrimp on ice, squid on ice. In front of each ingredient a torn piece of bright yellow cardboard on a thin bamboo skewer shows its price in thick black marker (single numbers like 3, 5, 7, 15).

Draw THREE different versions side by side:
1. LEFT: ONE long market table under a corrugated tin roof on thin steel posts: the greens and dry goods heaped on a blue plastic sheet along most of the table, the seafood at one end in blue plastic trays of ice; a hanging scale and a few bare bulbs under the roof.
2. MIDDLE: TWO stalls side by side under one tin roof: a vegetable stall with stepped wooden shelves of heaped greens and plastic bags of chilies hanging from a bar above, and a low seafood stall of blue plastic trays on ice with a steel bucket of ice beside it.
3. RIGHT: an open-air morning market with no roof: low tables covered in a blue and white checked plastic sheet, each ingredient heaped on a banana leaf, seafood in white foam boxes of ice, two faded red and blue beach umbrellas over the tables.

Each version in a 3/4 view from the front and slightly above. Plain sandy background. No people, no writing, no letters, no logos, no emoji. The only numbers are the prices on the yellow cards.
```

## ตรวจรูป (เติมหลังได้รูป)
| ต้องมี | 1 | 2 | 3 |
|---|---|---|---|
| ของ 13 อย่างดูออกทันที | | | |
| ป้ายเหลืองเสียบไม้หน้าของแต่ละอย่าง | | | |
| ดูเป็นตลาดสดไทย ของพูน | | | |
| สไตล์ stud | | | |

## รอบ 3: ผสมแบบ 1 + 2 (ผู้ใช้ 2026-12-17)
เอาจากแบบ 1: โต๊ะยาวตัวเดียวต่อกันยาว ไฟหลอดห้อย ตาชั่งแขวน ลังพลาสติกสีใต้โต๊ะ · เอาจากแบบ 2: โครงเสาไม้ ชั้นลังไม้ขั้นบันไดสำหรับผัก ราวแขวนถุงพริก ถาดทะเลบนโต๊ะเหล็ก ถังน้ำแข็ง · ร่วมกัน: หลังคาสังกะสี ถาดฟ้า
ในเกมแผงยาว ~52 studs (13 ช่อง ช่องละ 4) จึงสั่งให้ยาวและเว้นระยะเท่ากัน
แนบ `refs/ui/market-stall-123.webp` · เซฟรูปเป็น `design/refs/ui/market-stall-mix.webp`

```
Redraw this market stall as ONE design that mixes version 1 (left) and version 2 (middle) of the attached picture, in exactly the same chunky studded toy-brick style, colours and light.

Keep from version 2: the wooden posts and beams holding a corrugated tin roof, the vegetables and dry goods on low stepped wooden crate shelves, a bar under the roof with clear plastic bags of chilies and limes hanging from it, the seafood in blue plastic trays of ice on a steel table, a steel bucket of ice beside it.
Keep from version 1: one long continuous counter, a blue plastic sheet draped over the front of the wooden shelves, a string of bare bulbs hanging under the roof, a hanging scale above the seafood, red, blue and green plastic crates stacked under the counter.

Make the stall long: thirteen ingredients in one row, evenly spaced, each with its own yellow cardboard price card on a bamboo skewer in front of it, in this order: rice sack, red chilies, garlic, holy basil, lemongrass, limes, cans of milk, straw mushrooms, jar of chili paste, coarse salt, then the seafood end: sea bass, shrimp, squid.

Show it twice: big in a 3/4 view from the front and slightly above, and small straight from the front. Plain sandy background. No people, no writing, no letters, no logos, no emoji. The only numbers are the prices on the yellow cards.
```
