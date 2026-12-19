# 66 ปลาหมึกทอดกระเทียม + หม้อทอด (`Fryer`)

**คืออะไร:** ข้อ 4 ใน `design/menu-ideas.md` · ผู้ใช้ 2026-12-17 "สนุกๆปั่นๆ ... cooking mama ไรงี้ สนุกๆ ชิวๆ" · หม้อทอดใบนี้ใช้ต่อกับปลาทูทอด (การ์ดมีแล้ว)
**ต้องคงไว้:** ไม่มีตัวหนังสือ ไม่มีมือ · สไตล์เดียวกับ `design/refs/food/basil-squid-items.webp` (แนบทุกรูป) · จานขาวขอบน้ำเงินแบบ `RicePlate` · ชื่อโมเดลขึ้นต้น `FriedSquid` หม้อทอดชื่อ `Fryer`

## สูตรจริง
หมึกกล้วยหั่นวง → หมักกระเทียมโขลกหยาบ พริกไทย น้ำปลา/ซีอิ๊วขาว น้ำมันหอย ~30 นาที → ซับให้แห้ง (บางสูตรคลุกแป้งทอดกรอบบางๆ) → ทอดน้ำมันร้อนจนเหลืองกรอบ ตักขึ้นสะเด็ดน้ำมัน → เจียวกระเทียมสับในน้ำมันจนเหลืองทอง → โรยบนหมึก ([Pholfoodmafia](https://www.pholfoodmafia.com/?p=21725), [wongnai](https://www.wongnai.com/recipes/fried-squid-with-crispy-garlic), [Shopee](https://shopee.co.th/blog/squid-menu-recipes))
ร้านริมทางใช้**กระทะเหล็กก้นลึกใส่น้ำมันครึ่งกระทะ บนเตาแก๊สหัวฟู่** ตักด้วย**กระชอนลวด**

## ของที่ต้องมี
| ของ | มีแล้ว | ต้องปั้นใหม่ |
|---|---|---|
| หมึกทั้งตัว / หั่นวงดิบ | `Squid` (Market 12), วงดิบใน `basil-squid-items.webp` | - |
| กระเทียม | `Garlic` (Market 1), `GarlicPile` | - |
| พริกไทย น้ำมัน | `PepperShaker`, `CookingOil`, `OilTin` | - |
| กระชอน | `Strainer` (กระชอนในครัว) | `FriedSquidSpider` กระชอนลวดตักของทอด ถ้าของเดิมไม่ใช่แบบลวด |
| หมึกหมัก | - | `FriedSquidMarinated` วงหมึกเคลือบกระเทียมพริกไทย ชุ่มๆ |
| หมึกทอด | - | `FriedSquidCooked` วงเหลืองทองกรอบ |
| กระเทียมเจียว | - | `FriedSquidGarlic` กองกระเทียมเจียวเหลืองทอง |
| จานเสร็จ | จาน `RicePlate` | `FriedSquidPlate` หมึกทอดกอง + กระเทียมเจียวโรย + ถ้วยน้ำจิ้มซีฟู้ด |
| หม้อทอด | - | `Fryer` กระทะก้นลึกน้ำมันเหลืองบนเตาแก๊สหัวฟู่ ที่ใช้ร่วมกับปลาทู |

## มินิเกม (📝 ร่าง รอผู้ใช้) · แต่ละเกมมีแผ่นรูปของตัวเอง (กติกาผู้ใช้ 2026-12-17: รูปต้องตรงกับแต่ละมินิเกม)
| # | มินิเกม | ที่ไหน | ท่า (ตลก ปั่น ชิล) | พลาด | รูป |
|---|---|---|---|---|---|
| 1 | หั่นหมึกเป็นวง | เขียง | ใช้ของเดิม `Ui/SquidGame` (หั่นอย่างเดียว ไม่ตำพริก) | เดิม | ไม่ต้องเจน ใช้ `basil-squid-items.webp` ช่อง 1-2 |
| 2 | คลุกหมัก | ชามบนเขียง | กดใส่กระเทียม พริกไทย ซอส แล้ว**เขย่าชามรัวๆ** จนหมึกเคลือบทั่ว | เขย่าแรงเกิน หมึกกระเด็นออกนอกชาม | M `fried-squid-marinate-states.webp` |
| 3 | ทอด | `Fryer` | หย่อนหมึก → **น้ำมันปะทุ หยดน้ำมันเด้งออกมา ต้องเดินหลบ** → ดูสีขาว เหลือง **ทอง** → ช้อนขึ้นด้วยกระชอนแล้วเขย่าสะเด็ดน้ำมัน | ตักช้า = ไหม้ดำ ควันขึ้น · โดนน้ำมัน = ตัวละครกระโดดตลก | F `fried-squid-fry-states.webp` |
| 4 | เจียวกระเทียม | `Fryer` เดิม | โรยกระเทียมลงน้ำมัน ฟองฟู่เต็มหม้อ เป็นสีทองเร็วมาก (~2 วิ) ต้องตักทัน | ช้า = ดำ | G `fried-squid-garlic-states.webp` |
| 5 | จัดจาน | จาน | วางหมึก → **เขย่ากระชอนโรยกระเทียมเจียว** → วางถ้วยน้ำจิ้ม | เขย่ามั่ว กระเทียมเลอะนอกจาน | P `fried-squid-plate-states.webp` |
- ปลาทูทอดใช้เกม 3 ร่วมกัน (ปลาตัวใหญ่ ปะทุแรงกว่า ต้องพลิก)
- ราคา 📝 50 (ใส่ Config ตอนทำโค้ด)

## แผ่นรวม (ของที่ใช้ + หม้อทอด + จานเสร็จ)
Gemini (hydrogen high) แท็บใหม่ของตัวเอง แนบ `design/refs/food/basil-squid-items.webp` · เซฟเป็น `design/refs/food/fried-squid-items.webp` ห้ามกดปุ่มดาวน์โหลดของ Gemini
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached picture: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. The food must look like the real thing, true to Thai street-food stalls, appetising and pretty. Dish: Thai garlic fried squid (pla muek tod kratiem).
Two rows, all items in the same 3/4 view and scale, each with a wide empty gap around it, nothing touching:
Top row, left to right:
(a) marinated squid: the same raw squid rings and tentacles as in the attached picture, but glistening wet and coated with small cream-coloured chopped garlic bits and black pepper specks, in a small shallow bowl;
(b) fried squid: the same rings and tentacles deep fried golden brown and crisp, a few darker crunchy edges;
(c) crispy fried garlic: a small heap of tiny golden-amber garlic crumbs;
(d) the finished dish: a round white plate with a thin blue rim, a generous heap of the golden fried squid rings and tentacles from (b), sprinkled with the crispy garlic from (c), a few fresh green coriander leaves, and a small white dipping cup of green Thai seafood chilli sauce. NO rice.
Bottom row, left to right:
(e) a Thai street-stall deep fryer: a deep black carbon-steel wok half filled with shiny golden frying oil, a few fried squid rings floating in it with small oil bubbles, sitting on a short round cast-iron gas burner stand with a ring of blue flame showing under the wok;
(f) a Thai wire spider skimmer: a wide shallow woven brass-wire basket on a long bamboo handle.
Raw, marinated and fried must be easy to tell apart at a glance.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no rice.
```

## ผลรูป
- `refs/food/fried-squid-items.webp` (รอบ 1, ไฟล์จริงเป็น JPEG 1344x756) ครบ 6 ชิ้น สไตล์ stud เดียวกับกะเพราหมึก · หมักในชามขาว มีกระเทียมเกาะ (พริกไทยจางมาก) · ทอดเหลืองทองทั้งวงและหนวด · กระเทียมเจียวกองเม็ด · จานขาวขอบน้ำเงิน ผักชี น้ำจิ้มเขียว · หม้อทอด = กระทะดำหูจับ น้ำมันเหลืองมีฟอง บนเตาเหล็กเปลวฟ้า · กระชอนลวดทองเหลืองด้ามไม้ไผ่ · ไม่มีตัวหนังสือ ไม่มีมือ ไม่มีข้าว · ⏸️ รอผู้ใช้ผ่าน

## แผ่นมินิเกม (แนบ `basil-squid-items.webp`, `fried-squid-items.webp`, `basil-squid-wok-states.webp` ทุกแผ่น)
ส่วนหัวที่ใช้ร่วมกันทุกแผ่น (HEAD):
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same chunky stud voxel / toy-brick style as the attached pictures: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded bright saturated colours. The food looks like the real thing, appetising and pretty. It shows the steps of ONE kitchen mini-game, laid out like the attached grid of six woks: six pictures in two rows of three, wide gaps, always the same container at the same size and the same 3/4 view from above so the inside is fully visible. Only the contents change. Every step must be easy to tell apart at a glance by colour and shape alone.
```
ท้ายทุกแผ่น (TAIL): `Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people.`

**M คลุกหมัก** → `fried-squid-marinate-states.webp`
```
HEAD + The container is one plain round white ceramic mixing bowl, the same as the marinated squid bowl in the attached fried squid sheet. Mini-game: marinating squid for Thai garlic fried squid.
1. The raw pale pink squid rings and tentacles from the attached basil squid sheet sitting plain in the empty bowl.
2. A small heap of cream chopped garlic, black pepper specks and a splash of dark brown sauce just dropped on top, not mixed yet.
3. Half mixed: some rings coated and glistening, some still plain pink, garlic in clumps.
4. Perfect: every ring and tentacle evenly coated, wet and glistening, speckled with garlic and pepper. Looks the most delicious.
5. Rested: the same coated squid patted dry, matte, ready to fry, a little cornflour dusting.
6. Funny fail: the bowl shaken too hard, tipped on its side, squid rings and garlic flung out across the ground around it, a few rings still flying in the air.
TAIL
```

**F ทอด** → `fried-squid-fry-states.webp`
```
HEAD + The container is the Thai street-stall deep fryer from the attached fried squid sheet: the same deep black carbon-steel wok with two loop handles on the short cast-iron gas burner stand with blue flame. Mini-game: deep frying the marinated squid.
1. Ready: the wok half full of clean golden oil, calm, faint shimmer.
2. Splash: the wet marinated squid rings just dropped in, the oil erupting, big bubbles and many bright golden oil droplets bursting up and out above and around the wok like popcorn, comic and wild.
3. Frying: the rings floating, still pale cream, surrounded by lots of small white bubbles.
4. Perfect: the rings and tentacles crisp deep golden brown, fewer bubbles. Looks the most delicious.
5. Burnt: the rings shrunken and dark brown-black, the oil dark, grey smoke rising.
6. Scooped: the brass-wire spider skimmer with the long bamboo handle from the attached sheet lifted above the wok, full of the golden fried squid, golden oil drops dripping back down.
TAIL
```

**G เจียวกระเทียม** → `fried-squid-garlic-states.webp`
```
HEAD + The container is the same deep black wok on the gas burner from the attached fried squid sheet, with a shallow layer of golden oil. Mini-game: frying chopped garlic until crispy.
1. A heap of raw cream-white chopped garlic just dropped into the oil.
2. Foaming: the garlic spread out under a thick layer of white foam and fizzing bubbles, rising high.
3. Turning: the foam settling, the garlic bits pale yellow.
4. Perfect: the garlic bits crisp bright golden amber, the oil calm. Looks the most delicious.
5. Burnt: the garlic bits black-brown, a puff of grey smoke.
6. Scooped: the brass-wire spider skimmer from the attached sheet lifted above the wok, full of the golden crispy garlic, a few oil drops falling.
TAIL
```

**P จัดจาน** → `fried-squid-plate-states.webp`
```
HEAD + The container is the round white plate with a thin blue rim from the finished dish in the attached fried squid sheet. Mini-game: plating Thai garlic fried squid.
1. The empty clean plate.
2. A heap of the golden fried squid rings and tentacles placed in the middle.
3. Crispy golden garlic crumbs being sprinkled on top, some still falling in the air.
4. A small white dipping cup of green Thai seafood chilli sauce added at the side.
5. Perfect and finished: a few fresh green coriander leaves on top, glossy and pretty, exactly the finished dish in the attached sheet. Looks the most delicious.
6. Funny fail: the garlic shaken everywhere, a big messy heap of garlic crumbs spilled over the rim and across the ground around the plate, the squid buried.
TAIL
```
- M `refs/food/fried-squid-marinate-states.jpg` (2026-12-17 บัญชีนิสิต Hydrogen + Realism) ชามขาว 6 ช่อง: หมึกดิบ · ใส่กระเทียมซอส · คลุกครึ่ง · เคลือบทั่ว · พักแห้งโรยแป้ง · ชามคว่ำหมึกกระเด็น · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: พริกไทยจาง ⏸️ รอผู้ใช้ผ่าน
- **ขั้นต่อไป (20:2x):** F ทอด (ลองแล้ว 2026-12-17 Gemini ตอบเป็นข้อความ/error, ระบบเจนรูปล่มชั่วคราว) → G เจียวกระเทียม → P จัดจาน
