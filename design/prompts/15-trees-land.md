# Prompt 15: ต้นไม้และของบนบก (stud)

สถานะ: 📝 รอผู้ใช้เจนใน Gemini แล้วอนุมัติ · บันทึกรูปที่ `design/refs/land/` (M-palms, N-jungle, O-islet-plants, P-beach-decor)
ที่มา: ผู้ใช้ (2026-12-12) "เรายังไม่ได้ทำ model ต้นไม้ด้วย" · รายการรวม `design/models-needed.md` ข้อ 1a
ใช้ที่: แนวหาดอ่าว (GDD ข้อ 11 ผัง A) · หลังแนวหาดและขอบแมพฝั่งบก · ยอดเกาะหินที่โผล่พ้นน้ำในที่ลึก (`refs/sea/seafloor-AC2.jpg`, `refs/sea/photo-rock-islets.jpg`)
ไม่ต้องทำในชุดนี้: ก้อนหินและกองหิน (ใช้ Terrain หินแบบสมจริง) · พื้นดินหญ้า (Terrain)
บทเรียนจาก prompt ก่อนๆ: บรรยายรูปร่างกับสีแทนชื่อต้นไม้ (ชื่อดึงภาพจำผิดๆ) · ไม่เขียนสิ่งที่ไม่อยากได้

วิธีใช้: Gemini (ระดับการคิด "สูง") **แชตใหม่ต่อชุด** · แนบ `design/refs/shop/I-shop5-night.jpeg` ไปทุกชุด ให้สีใบไม้และลาย stud เข้ากับร้าน (ร้านมีมะพร้าวในกระถางอยู่แล้ว)
→ ⏸️ ผู้ใช้อนุมัติ → Claude สร้างโมเดลแบบ stud ใน `models/*.py` (ลำต้นกับใบแยก bone ให้ไหวลมได้) → วางบนแท่นใน stand ให้ดูก่อนลงแมพ

ส่วนสไตล์ร่วม (เหมือน prompt 03, 04, 06, 11):
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

## ชุด M: มะพร้าวริมหาด
```
A game asset concept sheet of coconut palm trees for a cozy Roblox Thai seaside cooking game, matching the colours and stud style of the attached restaurant picture. Four palms standing on small patches of pale yellow sand: a tall straight palm with a slim ringed grey-brown trunk and a full round crown of long drooping feathery green fronds with a cluster of green and brown coconuts under the crown; a palm whose trunk curves and leans far out sideways over the sand toward the sea; a short young palm with a thick stubby trunk and a few big upright fronds; and a group of two palms growing from one spot, one tall and one shorter, leaning apart. Also a few fallen brown coconuts and a dry brown fallen frond lying on the sand. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด N: ต้นไม้และพุ่มไม้หลังหาด
```
A game asset concept sheet of tropical beach-edge plants for a cozy Roblox Thai seaside cooking game, matching the colours and stud style of the attached restaurant picture. Row 1: a big shady beach tree with a short thick grey trunk and wide flat layered branches spreading out like umbrella tiers, covered in large round glossy green leaves with a few bright red and orange leaves among them; and a smaller tree of the same kind. Row 2: a spiky screw-shaped shrub with long narrow sword-like leaves arranged in spirals at the ends of its branches, standing on a few thin brown roots that prop it above the sand like stilts, with a round orange knobbly fruit; and a dense round green bush with small leaves. Row 3: a low creeping vine with round two-lobed leaves and pink trumpet flowers spreading across the sand; a clump of tall thin beach grass; a clump of broad-leaf ferns. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด O: ต้นไม้บนเกาะหินกลางทะเล
```
A game asset concept sheet of plants that grow on top of small bare granite rock islets in a Thai sea, for a cozy Roblox seaside game, matching the colours and stud style of the attached restaurant picture. Show only the plants, each on a small flat grey base so you can see where it attaches to the rock: a small twisted tree with a crooked bent trunk and a flat windswept crown of dark green leaves; a clump of bushy green shrubs; a cascade of long hanging green vines that drape down over an edge; a tuft of grass and small leafy plants growing out of a crack; and a short palm with a few ragged fronds. Together they should be able to cover the rounded top of a rock islet like a little green cap of jungle. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด P: ของตกแต่งบนหาด
```
A game asset concept sheet of small beach decorations for a cozy Roblox Thai seaside cooking game, matching the colours and stud style of the attached restaurant picture: a long pale grey-white weathered driftwood log with a few broken branch stubs; a smaller twisted piece of driftwood; a scatter of seashells in cream, pink and orange, including a spiral shell and a fan-shaped scallop; a half coconut shell and a hairy brown coconut husk; a small washed-up tangle of green fishing net with an orange float; and a little sandcastle with a shell on top. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร → `Remove every letter and word.`
- ไม่เป็น stud → `Build every item from small stepped toy bricks with round studs on top, like the attached restaurant.`
- ของซ้อนกัน → `Space the items apart in a clean grid; nothing overlaps.`
- ต้นไม้ดูเป็นการ์ตูนก้อนกลม → `Make the leaves and fronds detailed, with real shapes and several shades of green.`

---

# ผลรอบ 1 (2026-12-12)
ผู้ใช้เจนครบ 4 ชุด `design/refs/land/` · ไม่ติ M N P (ถือว่าผ่าน) · **ชุด O: "ยังไม่ค่อยถูกใจเท่าไรอะ"**
Claude อ่านว่า: ชุด O เป็นต้นไม้แยกชิ้นบนฐานเลโก้สีเทา ดูเหมือนบอนไซในกระถาง ส่วนเกาะในรูปถ่ายจริง (`refs/sea/photo-rock-islets.jpg`) ไม่เห็นเป็นต้นๆ แต่เป็น **พุ่มไม้เขียวหนาแน่นคลุมยอดหินเหมือนหมวก** ไหลลงตามซอกและหิ้งหิน หินเป็นหินปูนลายส้มเทา
→ รอบ 2 ทำ 3 ทาง ให้ผู้ใช้เลือก (แชตใหม่ต่อแบบ แนบ `refs/sea/photo-rock-islets.jpg` + `refs/land/M-palms.jpg`) เซฟ `design/refs/land/O2-A.jpg` / `O2-B.jpg` / `O2-C.jpg`

## O2-A: หมวกพุ่มไม้เขียวแบบชิ้นต่อ (หินยังเป็น Terrain)
```
A game asset concept sheet of jungle plant pieces that cover the top of a steep rock islet in a Thai sea, like the green caps on the islets in the attached photo, in the same stud style and greens as the attached palm picture. Not separate trees: thick, dense, rounded mats of many small shrubs and leafy plants packed tightly together, in several shades of green from dark to bright lime. Pieces: a large dome-shaped cap that sits on a rounded rock top; a long cap piece that drapes down over a cliff edge with leafy clumps hanging lower at the front; a small tuft that sits on a narrow rock ledge; a curtain of hanging vines and roots dropping down a cliff face; and one small tree with a few big leaves poking out above the dense cap. Add the plants that make Thai sea cliffs special: a plant with pale grey branching stems that cling sideways out of a cliff crack and end in round bursts of long thin sword-shaped dark green leaves, like a firework of leaves; a short palm-like plant with a thick scaly trunk and a crown of stiff feathery leaves; and a fig tree whose pale grey roots spread and wrap tightly over the rock like melted wax. Each piece shown on its own with no base and no rock under it. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## O2-B: เกาะหินทั้งลูกเป็นโมเดล stud (หินไม่ใช้ Terrain)
```
A game asset concept sheet of three small steep limestone rock islets standing in the sea, like the islets in the attached photo, in the same stud style and greens as the attached palm picture. The rock is tall and steep with orange, cream and grey vertical streaks and dark crevices, and a thick cap of dense green jungle shrubs on top that spills down onto the ledges, with Thai sea-cliff plants: pale branching stems sticking sideways out of cracks with round bursts of long thin sword-shaped leaves, and pale fig roots wrapping over the rock like melted wax; the bottom of the rock is darker and wet where it meets a ring of calm turquoise water. Show: a tall thin spire islet; a wide round islet; and a pair of islets joined at the bottom with a gap between them. Also show the tallest one cut away below the water line, where the rock continues down and has corals and sea fans only on its underwater part. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Each islet in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## O2-C: เกาะสดใสมีมะพร้าว (เข้าชุดกับ M N)
```
A game asset concept sheet of plant groups for the top of small rocky islets in a sunny Thai sea, in the same stud style and greens as the attached palm picture. Each group is a ready-to-place cluster that covers a rounded rock top: one or two leaning coconut palms rising from a dense ring of round green bushes and ferns with a few pink flowers; a cluster of big-leaf shrubs with a single tall slim palm; and a low wide carpet of grass, bushes and creeping vines that hangs a little over the edge. Bright, cheerful and lush, like a tiny tropical island. Each cluster shown on its own with no base and no rock under it. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every cluster in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

(2026-12-12 ผู้ใช้: "เพิ่มที่มันเป็นไทยจุดเด่นในไทยติดทะเลอะ" → เติมพืชหน้าผาไทยลง O2-A และ O2-B: จันทน์ผา ปรง ไทรรากรัดหิน บรรยายรูปร่างแทนชื่อ)

## ชุด T: ของริมทะเลแบบไทย
แนบ `design/refs/land/M-palms.jpg` และ `design/refs/pier/J-pier-boat.jpeg` · เซฟ `design/refs/land/T-thai-seaside.jpg`
```
A game asset concept sheet of things you only see on a Thai seaside, for a cozy Roblox Thai beach cooking game, matching the colours and stud style of the attached pictures. Row 1, fishing life: a wooden drying rack in the sun with rows of whole white squid and small split fish hanging from strings; a pair of woven bamboo fish traps, one long tube-shaped with a funnel mouth and one round dome-shaped; a folded round fishing net with small lead weights on the edge; and the curved front post of a wooden boat wrapped in bright pink, yellow and green cloth ribbons with a garland of small yellow and white flowers hanging from it. Row 2, beach life: a woven hammock hanging between two leaning coconut palms; a low folding beach chair with a striped canvas seat under a big round striped beach umbrella; a small wooden cart with a pile of green coconuts, one cut open at the top with a straw in it; and a simple wooden swing hanging by ropes from a thick tree branch. Row 3, seaside plants and shrine: a tall feathery beach pine tree with drooping soft needle-like leaves; a small Thai spirit house, a tiny ornate temple-shaped house with a pointed curved orange and green roof and gold trim on a white post, with flower garlands, small figures and offerings on its porch; and a blue and white plastic bucket with a crab inside. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no people.
```
ถ้าศาลพระภูมิออกมาดูแปลกหรือไม่เหมาะ ตัดทิ้งได้ (เป็นของศักดิ์สิทธิ์ ควรวางในเกมอย่างให้เกียรติ เช่น ไม่ให้ชนหรือหยิบได้)

ผลชุด T (2026-12-12): ผู้ใช้เจนแล้ว `design/refs/land/T-thai-seaside.jpg` ไม่ได้ติ · Claude สังเกต: ต้นสนทะเลออกมาเป็นสนคริสต์มาสทรงสามเหลี่ยม ของจริงกิ่งห้อยฟูโปร่ง ถ้าจะแก้ → `Make the beach pine thin and airy with long soft drooping wispy branches like hair, not a cone-shaped Christmas tree.`
