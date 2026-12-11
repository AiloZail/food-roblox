# Prompt 06: ตัวร้านริมทะเล (Lv 1–5) + ท่าเรือ + ภาพรวมหาด (stud)

สถานะ: ✅ ผู้ใช้อนุมัติทั้งหมด (2026-12-10 "อนุมัติทั้งหมด") · ผู้ใช้เจนเองใน Gemini ได้ 4 รูป: ร้าน 5 ขั้น (I) · ขั้น 5 กลางคืน (I ตัวเลือก) · ท่าเรือ + เรือหางยาว (J) · ภาพรวมหาด (K) · **ไฟล์ยังไม่อยู่ในเครื่อง** (ส่งมาในแชต) ชื่อที่ตั้งไว้: `refs/shop/I-shop-levels.jpeg` `refs/shop/I-shop5-night.jpeg` `refs/pier/J-pier-boat.jpeg` `refs/shop/K-beach-overview.jpeg`
บันทึกรูปที่ `design/refs/shop/` (I, K) และ `design/refs/pier/` (J)
ที่มา: GDD ข้อ 6 (Lv ร้าน: แผงริมหาด → เพิงไม้ → ร้านห้องแถว → ร้านสองชั้น → ภัตตาคารริมเล) · ข้อ 4 คลังเรือ · `design/map.json` (Thai fishing village beach: restaurant stall, garden, market, pier, three sea zones) · GDD: ร้านและอาคารสร้างด้วย Part ทะเลและหาดใช้ Terrain
บทเรียนจาก prompt 04: บรรยายรูปร่างกับสีแทนชื่อ · ไม่เขียนสิ่งที่ไม่อยากได้ · ปิดท้ายด้วย no text เสมอ (ป้ายร้านให้เว้นว่าง เราใส่ชื่อไทยเองในเกม)

ส่วนสไตล์ร่วม (เหมือน prompt 03, 04):
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

## ชุด I: ร้าน 5 ขั้น (Lv 1 → 5)
```
A game asset concept sheet of one Thai seaside food shop growing through five upgrade stages, for a cozy Roblox cooking game. All five stages stand on the same patch of pale yellow sand, shown left to right in a row, each in the same 3/4 view and the same scale so the growth is easy to compare. Stage 1: a tiny beach food stall, a wooden cart with a striped red and white cloth awning, one small charcoal grill, two folding plastic tables with red plastic stools. Stage 2: a simple open wooden shack on short stilts with a sloped corrugated metal roof painted faded blue, bamboo railings, four wooden tables, a few hanging glass fish-float lamps. Stage 3: a one-storey Thai wooden shophouse with folding wooden front doors opened wide, a long counter at the front, six tables spilling onto a wooden deck, potted plants and a blank wooden signboard over the entrance. Stage 4: a two-storey Thai wooden shophouse with a balcony upstairs holding more tables, teal painted window shutters, a red tiled roof, a string of warm round light bulbs along the eaves, a blank signboard. Stage 5: a large open-air seaside restaurant pavilion with a tall layered Thai-style gabled roof in dark red and gold trim, wide wooden deck reaching toward the water, ten tables, lanterns and string lights, potted palms, a blank long signboard. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Arranged in a clean row with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no people.
```

## ชุด J: ท่าเรือ + เรือหางยาว (จุดลงดำน้ำ และคลังเรือ)
```
A game asset concept sheet of a small Thai fishing village pier for a cozy Roblox seaside cooking and diving game. Main view in 3/4: a long wooden jetty of weathered brown planks on thick round wooden posts standing in clear turquoise water, a short wooden ladder going down into the water at the end, a low wooden diving platform beside it, old car tyres tied to the posts as bumpers, coils of thick rope, two orange round fishing buoys, a stack of blue plastic fish crates, a wooden storage chest with a lid, and a tall lamp post with one warm lamp. Moored at the end of the jetty: a slim Thai long-tail boat with a pointed raised bow decorated with colourful ribbon garlands, painted in bright blue with a white and red stripe along the side, a long engine shaft sticking out the back, and a small canvas sunshade on thin poles. Show the same pier and boat again from directly above (top view), and the boat alone from the side and from the back. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no people.
```

## ชุด K: ภาพรวมหาด (ไว้วางผังแมพ)
```
A bright isometric overview illustration of a small Thai fishing village beach for a cozy Roblox seaside cooking and diving game, seen from high above at a 3/4 angle. In the middle of a curved pale yellow sandy beach: a small wooden seaside food shop with a corrugated metal roof and a few tables with red plastic stools out front. Behind the shop: a small fenced herb garden with neat raised beds of green plants and a little lime tree. To one side: a tiny open-air market with three colourful canopy stalls. In front of the shop a sandy path leads to a long wooden jetty reaching out over the water, with a slim blue Thai long-tail boat moored at its end. Coconut palms and low green bushes along the back of the beach, gentle hills behind. The sea gets darker in three clear bands moving away from the shore: pale turquoise shallow lagoon with sea grass, bright blue coral reef with colourful coral heads, and deep dark blue open water. Late afternoon warm sunlight. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game world. No text, no letters, no labels, no people.
```

ตัวเลือก (ถ้าอยากได้ร้านตอนกลางคืน เพราะร้านเปิดตอนค่ำ): ต่อท้ายชุด I ด้วย
```
Then show stage 5 again at night: deep blue evening sky, all string lights and lanterns glowing warm yellow, light spilling onto the wooden deck and the sand.
```
