# 14 ผังใต้ทะเล (พื้นทะเลทั้งแมพ) ออกแบบก่อนทำ

ผู้ใช้ (2026-12-12): "map ในทะเลยังไม่สวยอะ ในทะเลมันยังแปลกๆอยู่ ให้ออกแบบก่อนค่อยทำ"
ตอนนี้ในเกม: พื้นทะเลเป็นทรายแบน 3 ขั้น (ลึก 25 / 65 / 115 stud ทุก 80 stud) ขอบตรง ไม่มีหิน ปะการัง หรือหญ้าทะเล ปลาเป็นกล่องชมพู
(lab รอบ 4 `design/mock/sea_real_mock.luau` เคยลองลานหลายชั้นไว้ แต่ยังไม่ได้เข้าเกม)

สิ่งที่ตกลงแล้วและต้องคงไว้ทุกแบบ:
- ทะเล **สมจริงแบบอันดามัน น้ำใสฟ้าเขียว ลึกแล้วยังฟ้า ไม่ดำ** · โมเดลสัตว์และของเป็น **stud** (PROFILE ทะเลรอบ 2–4)
- **ไม่เอาทางลาดยาวลงไปเรื่อยๆ** ("เหมือนมันจะทางลงไปเรื่อยๆอะมันแปลกๆ") → พื้นเป็นที่ๆ หลายชั้น ขอบคดเคี้ยว
- **ไม่เอาแลนด์มาร์กเรือจม หมู่บ้านประมง เกาะหินปูน** → "เน้นบรรยากาศทะเลชิวๆ เรื่อยๆสนุกๆ"
- 3 โซน (GDD ข้อ 5, `sea-life.md`): **ลากูน** ลึกไม่เกิน 30 (ทรายขาว หญ้าทะเล หินเล็ก กุ้ง ปลาเล็ก) · **แนวหิน/ปะการัง** ลึก 30–70 (ลานหิน กองปะการัง ร่องทราย หมึก ปลากะพง) · **ที่ลึก** ลึก 70+ (ผนังหิน ซอกหิน สัตว์ใหญ่ ของหายาก)
- ฝั่งบก: หาดอ่าวเว้า ท่าเรือยาวกลางอ่าวข้างร้าน เรือหางยาวจอดปลายท่า (GDD ข้อ 11) · มีทุ่นส่งของลอยอยู่กลางทะเล

วิธีใช้: สร้างใน **Gemini** (ระดับการคิด "สูง") แชตใหม่ต่อแบบ วางส่วนร่วมก่อนแล้วต่อด้วยแบบ A, B หรือ C
แนบภาพ `design/refs/map/ingame-beach-pier-sea.jpg` (หาดกับท่าที่ทำแล้ว) ไปด้วย
เซฟเป็น `design/refs/sea/seafloor-A.png`, `-B.png`, `-C.png` → ⏸️ ผู้ใช้เลือก → Claude ทำห้องทดลองในเกมแล้วจับภาพใต้น้ำจริงให้ดูอีกรอบก่อนรวมเข้าเกม

## ส่วนที่ใช้ร่วมกันทุกแบบ

```
Concept sheet for the underwater map of a Roblox diving and cooking game, in three panels in one image:
Panel 1 (top, wide): a bird's-eye map of the whole sea area seen from straight above, like a game level plan. At the left edge the land: a curved sandy bay with a long wooden pier in the middle and a small Thai long-tail boat at its end (see the attached picture). The sea stretches to the right. Show the three depth areas with clearly different colours of water and sea floor: a shallow lagoon near the beach, a reef and rock area in the middle, and a deep area far out. A small orange buoy floats in the middle of the sea.
Panel 2 (bottom left): a side cross-section from the beach out to the deep area, showing how the sea floor steps down in natural layers, not one long smooth slope.
Panel 3 (bottom right): a first-person view of a diver swimming in the most beautiful spot of this map.
Style: realistic, crystal-clear turquoise Andaman sea like the Similan Islands in Thailand, sunlight rays and caustics, the water stays blue even when deep, never black. Sea creatures, corals and props are chunky LEGO-like stud block models; the water, light, sand and rock are realistic. Calm, relaxing and fun to explore, full of life: small fish schools, sea grass, corals, a turtle.
The sea floor is made of several natural levels with winding, irregular edges, sand channels between rocks, and something interesting on every level. No shipwreck, no village, no limestone island.
Absolutely NO letters, NO words, NO labels anywhere in the image (numbers are allowed). No logos.
```

## A: ลานขั้นบันไดธรรมชาติ (ลงไปทีละชั้น)

```
Layout: the sea floor goes down from the beach in three wide natural terraces, like giant uneven steps. Terrace 1 next to the beach is a white-sand lagoon with patches of sea grass and small round rocks. Its winding edge drops a few metres to terrace 2, a wide rocky ledge covered in coral heads and sea fans with sand channels running through it. Terrace 2 ends at a steep rock wall with crevices and overhangs that drops into terrace 3, the deep blue area with big boulders, larger animals and rare finds. Divers explore by going down one level at a time.
```

## B: แนวปะการังรูปเกือกม้ารอบอ่าว (สระธรรมชาติ)

```
Layout: a horseshoe-shaped ring of coral reef curves around the bay like a natural swimming pool. Inside the ring is a calm, bright, shallow lagoon of white sand and sea grass, safe and close to the pier. The reef ring itself is the middle area: a colourful wall of coral and rocks that rises almost to the surface in places. Two or three sand channels cut through the ring like gates, leading out to the deep area outside the ring, where the floor falls away into deep blue water with big boulders, sea fans and larger animals. Divers choose a gate to swim out.
```

## C: กองหินแกรนิตใหญ่กลางทะเล (แบบสิมิลัน)

```
Layout: a sandy sea floor that slopes gently from the beach, with giant smooth granite boulders scattered across it, some as big as houses, piled on top of each other the way they are at the Similan Islands. The boulder piles form little islands of life: corals and anemones on their tops in the shallow light, fish schools around them, swim-through tunnels and arches between them. Near the beach the boulders are small and the water is shallow; further out the piles get bigger and taller and their bases sit in the deep blue area, so the same pile has shallow life at the top and rare deep finds at the bottom. Divers explore around and through the boulders.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรหรือป้ายโผล่ → `Remove every letter, word and label. Pictures and numbers only.`
- ภาพแผนที่ไม่ชัด → `Make panel 1 a clear top-down game map with three strongly different colours for the three depth areas.`
- ทั้งแผ่นรก → ทำทีละภาพ: ใช้ส่วนร่วม แต่บอก `Show only panel 1.` / `only panel 3.` แล้วรวมเอง
- พื้นเป็นทางลาดยาว → `The sea floor must step down in separate levels with winding edges, not one long slope.`
- น้ำมืด → `Keep the water bright turquoise and blue even in the deep area, never black.`
- สัตว์เป็นการ์ตูนตาโต → `Make the creatures detailed stud-block models with real colours and patterns, not cartoon blobs with big eyes.`

---

# รอบ 2 (2026-12-12): รวม A ลานขั้นบันได + C กองหินแกรนิต · ปะการังอยู่ใต้น้ำเท่านั้น

ผู้ใช้เจนแบบ A และ C ใน Gemini ส่งมาพร้อมรูปถ่ายจริง → "ให้ทั้ง 2 รวมกันแต่พวก ปะการังมันไม่อยู่บนบกนะ"
- `design/refs/sea/seafloor-A.jpg` ลานขั้นบันได (ลากูน → ลานหินปะการังมีร่องทราย → หน้าผา → ที่ลึก)
- `design/refs/sea/seafloor-C.jpg` กองหินแกรนิตแบบสิมิลัน มีซุ้มให้ว่ายลอด · **ผิด:** ในภาพตัดข้าง ยอดกองหินโผล่พ้นน้ำแล้วมีปะการังขึ้นอยู่บนหินส่วนที่อยู่เหนือน้ำ
- `design/refs/sea/photo-rock-islets.jpg` รูปถ่ายจริง (ทะเลกระบี่): เกาะหินโผล่พ้นน้ำ ส่วนเหนือน้ำเป็นหินกับต้นไม้สีเขียว น้ำใสเห็นพื้นทรายกับแนวหินใต้น้ำ
  · Claude อ่านว่ารูปนี้บอกว่า **หินโผล่พ้นน้ำได้ แต่ส่วนเหนือน้ำต้องเป็นหินกับต้นไม้ ไม่ใช่ปะการัง** (เคยไม่เอาเกาะหินปูนเป็นแลนด์มาร์ก 9/12 · ถ้าผู้ใช้ไม่อยากให้มีหินโผล่เลยให้ตัดประโยค islet ออก)

วิธีใช้: Gemini (ระดับการคิด "สูง") แชตใหม่ แนบ 4 รูป: `seafloor-A.jpg` `seafloor-C.jpg` `photo-rock-islets.jpg` และ `design/refs/map/ingame-beach-pier-sea.jpg` แล้ววาง prompt ด้านล่างทั้งก้อน
เซฟเป็น `design/refs/sea/seafloor-AC.png` → ⏸️ ผู้ใช้อนุมัติ → Claude ทำห้องทดลองในเกม

```
Concept sheet for the underwater map of a Roblox diving and cooking game, in three panels in one image, combining the two attached concept sheets into one map:
- From the terraces sheet: the sea floor steps down from the beach in natural levels with winding edges. Level 1 is a white-sand lagoon with sea grass and small round rocks next to the beach and the pier. Level 2 is a wide rocky ledge with coral heads and sand channels running through it. Level 2 ends at a steep rock wall with crevices that drops into level 3, the deep blue area.
- From the granite boulders sheet: groups of giant smooth granite boulders piled on top of each other, with swim-through arches and tunnels between them. Small boulders sit in the lagoon, bigger piles stand on the reef ledge, and the biggest piles rise from the deep area along the wall.
Very important, like the real photo attached: corals, sea fans, anemones and sea grass grow ONLY underwater. Nothing from the sea is ever above the water line. The tops of the boulder piles stay underwater; only one or two of the biggest piles far out may break the surface as small rock islets, and the parts above the water are bare grey granite with a little green jungle and plants on top, like the islets in the photo, never coral. Corals are richest in the bright shallower water on the ledge and on the upper sides of the boulders.
Panel 1 (top, wide): bird's-eye game map of the whole area from straight above, with the land at the left edge: the curved sandy bay, the long wooden pier in the middle and a Thai long-tail boat at its end. Three clearly different water colours for the lagoon, the reef ledge and the deep area. A small orange buoy floats over the reef ledge.
Panel 2 (bottom left): side cross-section from the beach out to the deep area, with the water line drawn clearly, showing the levels, the wall, the boulder piles with corals only below the water line, and the rock islet with plants above it.
Panel 3 (bottom right): first-person view of a diver on the reef ledge, swimming toward an arch between two coral-covered boulders, with the drop-off into deep blue water behind it. No hands or arms visible.
Style: realistic, crystal-clear turquoise Andaman sea like the Similan Islands and Krabi in Thailand, sunlight rays and caustics, the water stays blue even when deep, never black. Sea creatures, corals and props are chunky LEGO-like stud block models; the water, light, sand and rock are realistic. Calm, relaxing and fun to explore, full of life: small fish schools, a turtle, a ray in the deep.
No shipwreck, no village. Absolutely NO letters, NO words, NO labels anywhere in the image (numbers are allowed). No logos.
```

ถ้าผลออกมาไม่ดี (ใช้ข้อแก้ของรอบ 1 ได้ด้วย)
- ยังมีปะการังเหนือน้ำ → `Remove every coral, sea fan and anemone above the water line. Above the water there is only bare granite and green plants.`
- ไม่อยากให้มีหินโผล่พ้นน้ำเลย → `All boulder piles stay fully underwater; nothing breaks the surface except the pier and the boat.`
- ดูเป็นแค่แบบใดแบบหนึ่ง → `Show both ideas together: the terraces with the rock wall AND the granite boulder piles with arches standing on them.`

---

# รอบ 3 (2026-12-12): ไม่ตีกรอบ ดูกว้าง มีคลื่นพัดเข้าฝั่ง

ผู้ใช้เจนรอบ 2 ได้ `design/refs/sea/seafloor-AC.jpg` (ปะการังอยู่ใต้น้ำแล้ว หินโผล่พ้นน้ำมีแค่ต้นไม้) → **"อย่าทำให้มันเป็นกรอบๆตีกรอบนะเดียวมันไม่สวยอะ ทำให้มันดูกว้างมีน้ำมันพัดเข้าหาฝั่ง"**
Claude อ่านว่า: ในรูป ลากูนกับลานหินมีขอบหินล้อมเป็นเส้นชัดเหมือนสระหรือกรอบ (ขอบลากูนเป็นหินเรียงทั้งแนว หน้าผาเป็นกำแพงยาวขนานกัน) → ต้องเปลี่ยนเป็นพื้นที่เปิดกว้าง ชั้นต่างๆ ไหลต่อกันเองแบบธรรมชาติ ทะเลยาวไปจนสุดขอบฟ้า และมีคลื่นฟองขาวม้วนเข้าหาดเป็นระลอก

วิธีใช้: Gemini แชตใหม่ แนบ `seafloor-AC.jpg` กับ `photo-rock-islets.jpg` แล้ววาง prompt ด้านล่าง → เซฟเป็น `design/refs/sea/seafloor-AC2.png` → ⏸️ ผู้ใช้อนุมัติ

```
Redraw the attached concept sheet of the underwater map of a Roblox diving and cooking game, keeping the same three panels, the same beach, pier, long-tail boat, buoy, granite boulder piles with arches, and the rock islet with plants. Corals and sea life stay ONLY underwater.
Change: nothing may look framed, fenced or boxed in. Remove the continuous rock rims and walls that outline the lagoon and the reef ledge like the edges of a pool. The levels flow into each other naturally and openly, like the real sea in the attached photo: the white sand lagoon fades into the reef area through soft sandy slopes, scattered rocks and coral patches, and the reef area slopes and then drops into the deep blue in an uneven, broken way with gaps, not one long straight cliff. Wide open space everywhere.
The sea must feel huge and wide: it continues past every edge of the map to the horizon, with no visible border.
Living water: gentle waves roll toward the beach in several soft rows and break on the sand with white foam, the water sparkles in the sun, the surface has small ripples and the long-tail boat bobs on it.
Panel 1: the bird's-eye map, open and wide, with the wave rows and foam along the whole curved beach.
Panel 2: the side cross-section with the water line, the waves arriving at the beach, the levels flowing down naturally.
Panel 3: first-person view of a diver on the reef area looking out over open space toward the arch and the deep blue, sunlight rays through the moving surface. No hands or arms visible.
Style: realistic, crystal-clear turquoise Andaman sea like the Similan Islands and Krabi in Thailand, the water stays blue even when deep, never black. Sea creatures, corals and props are chunky LEGO-like stud block models; water, light, sand and rock are realistic. Calm, relaxing and fun to explore.
No shipwreck, no village. Absolutely NO letters, NO words, NO labels anywhere in the image (numbers are allowed). No logos.
```

ถ้าผลออกมาไม่ดี
- ยังมีขอบหินล้อมเป็นกรอบ → `There must be no line of rocks or wall around any area. Let the sand, rocks and corals blend into each other.`
- ไม่เห็นคลื่น → `Show clear rows of white-foam waves rolling onto the beach along the whole bay.`
- ยังดูแคบ → `Zoom out: make the sea much wider, reaching the horizon on all sides.`
