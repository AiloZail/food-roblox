# 19 ผังแมพบนบกและหาด: วางต้นไม้และของตกแต่งตรงไหน ออกแบบก่อนวาง

ผู้ใช้ (2026-12-12): "วาง model ทุกอันใน map ด้วยนะ" → Claude วางร่างแรก 169 ชิ้นโดยไม่มีแบบ → ผู้ใช้: "เราออกแบบ map แล้วหรอ gemini เจนรูปออกแบบ map ให้เราแล้วหรอ" → "เขียน prompt แมพก่อน"
ร่างแรกในเกม (ไว้ดูประกอบ ไม่ใช่แบบที่อนุมัติ): `design/refs/map/ingame-decor-draft-overview.jpg` `-north.jpg` `-south.jpg` · ปัญหาที่เห็น: ของกระจัดกระจาย ไม่จับกลุ่มเป็นเรื่องเดียวกัน · มะพร้าวเอนเข้าหลังคาร้าน · ลานครัวหลังร้านทับแถวเคาน์เตอร์ตอนเช้าและขวางประตูหลังครัว

สิ่งที่ตกลงแล้วและต้องคงไว้ทุกแบบ (GDD ข้อ 11):
- หาดอ่าวเว้า ร้านศาลาไทยหลังคาแดงอยู่กลางหาด ท่าเรือยาวยื่นจากกลางอ่าวข้างร้าน เรือหางยาวจอดข้างชานล่างปลายท่า
- ร้านเป็นอาคารใหญ่: หาดระหว่างร้านกับน้ำแคบ (ประมาณ 1 ใน 4 ของความยาวร้าน) ท่าเรือยาวราวครึ่งหนึ่งของความยาวร้าน
- ด้านหน้าร้าน (ทางเข้าลูกค้า มีบันได) หันไปทางปลายอ่าวด้านหนึ่ง จุดเกิดผู้เล่นอยู่ฝั่งนั้น · ประตูหลังครัวอยู่ฝั่งตรงข้าม
- หลังร้านไปทางบก: ตลาดเช้า 3 แผง สวนผักมีรั้ว 6 แปลง แถวเคาน์เตอร์ร้านค้าเล็กๆ แล้วเป็นเนินป่า
- ในลากูนมีเกาะทรายเล็กมีกอมะพร้าว 2–3 เกาะใกล้ปลายอ่าว เกาะหินปูนอยู่ไกลถึงขอบฟ้า · ใต้น้ำใช้แบบ `seafloor-AC2.jpg` ที่อนุมัติแล้ว (prompt นี้ไม่ต้องวาดใต้น้ำ)
- ต้องมีทางเดินทรายโล่งเชื่อม จุดเกิด → หน้าร้าน → ตลาดและสวน → ท่าเรือ และหน้าประตูหลังครัวต้องโล่ง
- ห้ามมีตัวหนังสือ (กติกาเกม)

ของที่มีโมเดลแล้วและต้องได้ที่อยู่ในแมพ (prompt ระบุครบทุกแบบ): มะพร้าว 4 แบบ หูกวาง เตยทะเล สนทะเล พุ่มไม้ เฟิร์น หญ้า · ขอนไม้ เปลือกหอย ปราสาททราย กะลามะพร้าว แหกับทุ่น · ราวตากหมึก ลอบไม้ไผ่ แหพับ หัวเรือเกยหาดมีผ้าสามสี เปลญวน เตียงผ้าใบกับร่ม รถเข็นมะพร้าว ชิงช้าใต้ต้นไม้ ศาลพระภูมิ ถังปู · โต๊ะผ้าปูลายตารางแดงขาว เก้าอี้พลาสติกซ้อน โอ่งมังกร ตู้แช่ ครัวเตาถ่านกลางแจ้ง · ป้ายขาตั้งรูปมะพร้าว กระถางต้นไม้

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อแบบ** วางส่วนร่วมก่อน แล้วต่อด้วยแบบ A, B หรือ C
แนบ 2 ภาพ: `design/refs/shop/K-beach-overview.jpeg` (หน้าตาที่อนุมัติแล้ว) และ `design/refs/map/ingame-decor-draft-overview.jpg` (รูปร่างอ่าว ร้าน และท่าในเกมจริงตอนนี้)
**รอบ 1 (2026-12-12):** ผู้ใช้ส่งมา 4 ภาพ เซฟเป็น `design/refs/map/layout-1.jpg` ถึง `layout-4.jpg` (เรียงตามลำดับที่ส่ง ไม่ได้บอกว่าภาพไหนคือแบบไหน) ⏸️ รอผู้ใช้เลือก · ในทุกภาพร้านเล็กกว่าในเกมและหาดหน้าร้านกว้างกว่า ตอนวางจริงให้ยึดตำแหน่งของแต่ละกลุ่มเทียบกับร้าน ไม่ต้องยึดระยะในรูป
เซฟเป็น `design/refs/map/layout-A.jpg`, `-B.jpg`, `-C.jpg` → ⏸️ ผู้ใช้เลือก (หรือผสม) → Claude ย้ายของใน `src/shared/Config/Decor.luau` ตามแบบ แล้วจับภาพในเกมจริงให้ดูอีกรอบ

## ส่วนที่ใช้ร่วมกันทุกแบบ

```
Concept sheet for the land and beach map of a cozy Roblox Thai seaside cooking and diving game, in two panels in one image. Use the attached pictures: the first shows the approved look, the second shows the real shape of the bay, the shop and the pier in the game right now; keep that shape and those proportions.
Panel 1 (top, wide): a bird's-eye map seen from straight above, like a game level plan. A curved sandy bay; the sea is at the right side. In the middle of the bay, at the back of the beach, stands one big Thai pavilion restaurant with a red and gold roof, its long side facing the sea; the strip of sand between the restaurant and the water is narrow, about a quarter of the restaurant's length. The restaurant's front steps face along the beach toward the top of the map, where the players arrive; its kitchen back door faces toward the bottom of the map. A long straight wooden pier starts on the sand in front of the middle of the restaurant and runs out into the sea, about half as long as the restaurant; a blue, white and red Thai long-tail boat is moored beside a lower landing at the far end. Behind the restaurant, on the land side: a morning market with three small stalls with coloured awnings, a vegetable garden with six raised beds inside a wooden fence, and a row of small shop counters; behind them green jungle hills. In the turquoise lagoon near the two ends of the bay: two or three tiny sand islets with coconut palms. Far out on the horizon: tall limestone islands. Clear sandy footpaths connect the arrival point, the restaurant front, the market and garden, and the pier; the space in front of the kitchen back door stays open.
Panel 2 (bottom): the same map in a 3/4 view from above the sea, looking toward the land.
Place all of these decorations where they make sense together, grouped into small scenes, never scattered evenly: four kinds of coconut palms, sea almond trees, screw pines, casuarina trees, bushes, ferns and beach grass; driftwood logs, shells, a sandcastle, coconut halves, a fishing net with floats; a squid drying rack, bamboo fish traps, a folded fishing net, a beached boat bow with three-colour cloth tied on it, a hammock between two palms, a beach lounge chair with a striped umbrella, a coconut drink cart, a rope swing under a tree, a small Thai spirit house on a post, a blue bucket with a crab; outdoor tables with red and white checkered cloths and blue chairs, stacks of red plastic stools, glazed brown dragon water jars, a glass-door drinks fridge, an outdoor charcoal stove cooking corner; a standing chalkboard sign with a coconut picture and potted plants by the restaurant entrance.
Style: chunky LEGO-like stud block models with visible round studs and bold outlines for every tree, building and prop; the sand, water and light are soft and realistic. Bright, sunny, relaxed, full of small life details. Plain colours only: no text, no letters, no numbers, no labels, no logos, no map legend.
```

## แบบ A: อ่าวสองฝั่ง (ฝั่งนักท่องเที่ยว / ฝั่งชาวประมง)
```
Layout idea A, "two sides of the bay": the top half of the beach, where the players arrive at the restaurant front, is the relaxed visitors' side: the hammock between palms, the lounge chair and umbrella, two checkered tables on the sand near the restaurant front, the coconut cart by the arrival path, the sandcastle and shells near the water, the rope swing under a big tree. The bottom half of the beach, past the kitchen back door, is the fishermen's working side close to the boat: the beached boat bow, squid drying racks, fish traps, nets with floats, the crab bucket, driftwood. Right outside the kitchen back door, a small open-air cooking yard with the charcoal stove, water jars, stool stacks and the drinks fridge, leaving a clear path from the door to the beach. Coconut palms stand in a loose, uneven line along the top of the beach, denser toward the ends of the bay; the jungle trees stay on the hills behind the market and garden.
```

## แบบ B: ทางเดินหมู่บ้าน
```
Layout idea B, "village footpath": one winding sandy footpath is the spine of the map, like a lane in a small Thai seaside village. It starts at the arrival point, passes the restaurant front, loops behind the restaurant past the market and the fenced garden, and comes back down to the pier. Small scenes sit along the path one after another, each a little story: the coconut cart and a checkered table at a bend, the spirit house at the corner of the restaurant, the swing tree in a small clearing, the squid rack and fish traps where the path meets the pier, the drinks fridge and water jars beside the kitchen yard. Palms and sea almond trees shade the path in clusters, with open bright sand in between. The open beach in front of the restaurant stays mostly clear, with only the lounge chair, umbrella, sandcastle and driftwood near the water.
```

## แบบ C: ป่ามะพร้าวร่มรื่น
```
Layout idea C, "shady coconut grove": a dense coconut grove with sea almond trees covers the back of the beach and the land, with dappled shade on the sand; the restaurant, the market and the garden sit in sunny clearings cut into the grove, linked by shaded sandy paths. The hammock, the swing and the tables are in the shade of the grove at its edge. The open beach in front between the grove and the water stays wide, bright and almost empty: only the lounge chair and umbrella, a sandcastle, shells and driftwood, plus the fishermen's corner (boat bow, nets, squid rack, traps) beside the pier. Thick jungle with casuarina and screw pines rises behind on the hills.
```

## ถ้าผลออกมาไม่ดี
- มีตัวหนังสือ ป้ายชื่อ หรือสัญลักษณ์แผนที่ → `Remove every letter, number, label and map legend.`
- ร้านเล็กหรือหาดกว้างเกินจริง → `The restaurant is big: the sand between it and the water is only a quarter of its length.`
- ท่าเรือผิดที่ → `The pier starts on the sand directly in front of the middle of the restaurant's sea-facing side.`
- ของวางเรียงเป็นแถวเท่ากัน → `Group the props into small natural scenes; never in even rows or a grid.`
- ไม่เป็น stud → `Build every tree, building and prop from small stepped toy bricks with round studs on top, like the attached pictures.`
