# 64 ส้มตำปู: ของดิบ ของเตรียม ครกตำ จานเสร็จ

**คืออะไร:** ข้อ 2 ใน `design/menu-ideas.md` · การ์ดมีแล้ว (GDD: ปู + มะละกอ + มะนาว + พริก, ราคาแพง, ปลดล็อก Lv "ปูและมะละกอ → สูตรส้มตำปู") แต่ยังไม่มีมินิเกม
**ผู้ใช้ 2026-12-17:** "สนุกๆปั่นๆ ... cooking mama ไรงี้ สนุกๆ ชิวๆ" · โมเดลเหมือนของจริง สไตล์เดียวกันทั้งเกม
**ต้องคงไว้:** ไม่มีตัวหนังสือ ไม่มีมือ · สไตล์เดียวกับ `design/refs/food/basil-squid-items.webp` (แนบทุกรูป) · จานขาวขอบน้ำเงินแบบ `RicePlate`

## ตรวจของที่มีแล้ว (กันซ้ำ)
- มีแล้ว: ครก `Mortar` (`models/mortar.py`, สร้างใน `kitchenprops.py`) · ปูม้า `BlueCrab` · มะนาว `Limes`/`Lime1-3`/`LimeJuice` · พริก `ChiliPile`/`Chili1-3` · กระเทียม `GarlicPile` · น้ำปลา `FishSauce` · จาน `PlateRound`/`RicePlate`
- ใน `GameConfig.Market` มีแล้ว: Chili, Lime, Garlic · **ยังไม่มี:** ปู (ปูดอง), มะละกอ, มะเขือเทศ, ถั่วฝักยาว (Config ไม่ใช่งานของ session นี้)
- ปูดองในส้มตำคือ**ปูตัวเล็กสีเข้ม** ไม่ใช่ปูม้าสีฟ้า (`BlueCrab` ใช้เป็นปูสดได้ แต่หน้าตาไม่ตรงกับปูดอง) จึงปั้นใหม่

## สูตรจริง
ลำดับ: ตำกระเทียมพริกในครกดิน → ใส่ถั่วฝักยาวตำให้ช้ำ → ใส่ปูดอง มะเขือเทศ ปรุงน้ำปลา มะนาว น้ำตาลปี๊บ (ปลาร้าถ้าเป็นตำลาว) → ใส่มะละกอเส้น ตำเบาๆ ใช้ช้อนพลิกคลุก → ตักใส่จาน
([SBS Food](https://www.sbs.com.au/food/recipe/green-papaya-and-salted-crab-salad-som-tum-pu-pla-raa/o2tn3l4un), [From Wok to Web](https://fromwoktoweb.blogspot.com/2008/08/papaya-salad-som-tam.html), [Wongnai](https://www.wongnai.com/recipes/ugc/3651c1592ab54d65b430a03b3d6d5933))

## ของที่ต้องมีในรูป (ทั้งหมดอยู่ในรูปเดียว)
| แถว | ชิ้น | หน้าตา | ในเกม |
|---|---|---|---|
| ดิบ | มะละกอดิบ | ลูกยาวเปลือกเขียว | ใหม่ |
| ดิบ | ปูดอง | ปูตัวเล็กกระดองน้ำตาลเข้มเกือบดำ 2 ตัว | ใหม่ |
| ดิบ | มะเขือเทศสีดา | ลูกเล็กแดง 3 ลูก | ใหม่ |
| ดิบ | ถั่วฝักยาว | กำเส้นยาวเขียว มัดกลาง | ใหม่ |
| เตรียม | มะละกอเส้น | กองเส้นเขียวอ่อนใส ฟู | ใหม่ |
| เตรียม | ปูดองผ่าครึ่ง | ปูผ่าซีก ขาตั้ง | ใหม่ |
| เตรียม | มะเขือเทศผ่าซีก + ถั่วหั่นท่อน | กองเล็กคู่กัน | ใหม่ |
| ระหว่างทำ | ครกดิน + สากไม้ | ในครกเห็นเส้นมะละกอ มะเขือเทศ ปู น้ำส้มตำสีน้ำตาลส้ม | ใช้ `Mortar` เดิมเทียบสี |
| เสร็จ | ส้มตำปู | จานขาวขอบน้ำเงิน กองมะละกอเปียกน้ำปรุง ปูผ่าซีกวางบน มะเขือเทศ ถั่ว พริกแดง ซีกมะนาว | ใหม่ (`SomTamDish`) |

## มินิเกม (📝 ร่าง รอผู้ใช้) แบบ cooking mama ชิลๆ ปั่นๆ ไม่มีตัวหนังสือ
กติกาใหม่ 2026-12-17: แต่ละมินิเกมมีแผ่นรูปของตัวเอง (ก่อนเริ่ม ระหว่างทำ เสร็จ พลาดแบบตลก) · ของที่มีแล้วใช้ของเดิม

| # | มินิเกม | สถานี | ทำอะไร | พลาดแบบตลก | รูป |
|---|---|---|---|---|---|
| M1 | **ขูดมะละกอ** (ใหม่) | เขียง/โต๊ะเตรียม | ปอกเปลือก 1 ปัด แล้ว**ปัดขึ้นลงรัวๆ** ด้วยที่ขูดฟันซิกแซก เส้นกองโตขึ้น ลูกเล็กลงจนเหลือแกน | ปัดเร็วเกินจังหวะ = เส้นมะละกอพุ่งกระจาย ติดหัวเชฟเหมือนวิก | แผ่น S1 |
| M2a | ตำพริกกระเทียม | ครก | **ใช้ขั้นตำพริกของกะเพราเดิม** (หยิบใส่ครก แตะสาก) | เหมือนเดิม | `states-1-chili-garlic.jpg` ✅ มีแล้ว |
| M2b | **ตำตามจังหวะ** (ใหม่) | ครก | ใส่ถั่ว มะเขือเทศ ปู ปรุงน้ำปลา มะนาว → วงกลมหดเข้าหาครก แตะตอนวงตรงขอบ "ป๊อก ป๊อก" · ตรงจังหวะ = ของช้ำทีละขั้น | พลาด = **น้ำส้มตำกระเด็นใส่หน้าเชฟ** (จุดส้มบนหน้า ตากระพริบ หยดเปื้อนมุมจอ 1 วิ) มะเขือเทศกระเด็นออกนอกครก · ตำรัวเกิน = เละเป็นโจ๊ก | แผ่น S2 |
| M2c | **คลุก** (ใหม่) | ครก | ใส่มะละกอเส้น ลากวนช้อนรอบครก 2 รอบ เส้นเปลี่ยนจากเขียวซีดเป็นเงาส้ม | (อยู่ในแผ่น S2) | แผ่น S2 |
| M3 | ตักใส่จาน | ครก → จาน | เทลงจาน ปูผ่าซีกเด้งไปวางบนสุด | ไม่มี | จานเสร็จในแผ่นรวม |
- ครกใช้ `Mortar` หินเดิม (แนบ `R-kitchen-props.jpg`) · ❓ ส้มตำจริงใช้**ครกดินสูงกับสากไม้** ถ้าผู้ใช้อยากได้แบบจริงต้องปั้นครกใหม่
- ตัวเลข (จำนวนครั้งตำ ความกว้างจังหวะ) ใส่ใน Config ภายหลัง
- ❓ ให้ผู้ใช้เลือก: ระดับเผ็ดตามลูกค้า (พริก 1-3 เม็ด) ใส่หรือไม่ · ตำลาว (ปลาร้า) เป็นอีกการ์ดหรือไม่

## แผ่น S1: ขูดมะละกอ (M1)
แชตใหม่ แนบ `basil-squid-items.webp` + `som-tam-items.webp` · เซฟ `design/refs/food/som-tam-shred-states.webp`
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food cooking game, in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. Real-life accurate and pretty. It shows one cooking mini-game step by step: shredding an unripe green papaya for Thai papaya salad, the same green papaya as in the second attached picture. Six panels in a 3 by 2 grid with wide gaps, all in the same 3/4 view and scale: 1. Before: the whole unripe papaya with smooth dark green skin lying down, and next to it a Thai papaya shredder: a short flat steel blade with a row of small zigzag teeth and a short wooden handle. 2. Peeled: the same papaya with the green skin peeled off, smooth pale green flesh, a few curls of dark green peel lying beside it. 3. Halfway: the peeled papaya with deep scored grooves along one side, about one third smaller, and a small heap of thin pale green strands beside it. 4. Almost done: only a narrow pale core left, a big fluffy heap of thin pale green strands beside it. 5. Done, perfect: a tall neat fluffy heap of thin crisp pale green slightly translucent strands, fresh and juicy, a few sparkles. 6. Funny fail: strands flung everywhere in a messy splash, a wild tangle of pale green strands flying through the air, the papaya core rolled away on its side, the shredder lying askew. Every panel easy to tell apart at a glance. Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board.
```

## แผ่น S2: ตำและคลุกในครก (M2b, M2c)
แชตใหม่ แนบ `basil-squid-items.webp` + `som-tam-items.webp` + `design/refs/equipment/R-kitchen-props.jpg` (ครกหินแถวล่างขวา) · เซฟ `design/refs/food/som-tam-mortar-states.webp`
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food cooking game, in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. Real-life accurate and pretty. It shows one cooking mini-game step by step: pounding Thai green papaya salad with salted crab. The same dark speckled grey stone mortar with a wooden pestle as in the bottom right of the third attached picture is drawn six times in a 3 by 2 grid with wide gaps, always the same size, seen from above at a steep angle so the food inside is fully visible. The ingredients are the ones in the second attached picture. Only the food changes: 1. A coarse red and cream pounded chilli and garlic paste at the bottom, with whole bean pieces, tomato wedges and two salted crab halves just dropped on top, fresh and neat. 2. Pounded: the beans bruised and split, the tomatoes crushed and juicy, a pool of glossy orange-brown dressing at the bottom with a squeezed lime half lying in it. 3. A fluffy heap of dry pale green papaya strands just dropped on top, still clean and pale. 4. Done, perfect: everything tossed together, the papaya strands glossy and stained orange-brown, red tomato, green beans, crab halves and red chilli mixed through, juicy, a few sparkles; this looks the most delicious. 5. Funny fail: a big splash of orange-brown dressing exploding up out of the mortar in a crown of drops, tomato pieces and papaya strands flying out, orange splatter puddles around the base. 6. Over-pounded fail: everything mashed into a dull brown-green soggy mush, no shapes left. Every step must be easy to tell apart at a glance by colour alone. Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no plate.
```

## แผ่นรวม: ของดิบ ของเตรียม จานเสร็จ (Gemini hydrogen high แท็บใหม่ แนบ `design/refs/food/basil-squid-items.webp`)
เซฟเป็น `design/refs/food/som-tam-items.webp` ห้ามกดปุ่มดาวน์โหลดของ Gemini (ดึงลิงก์ `/gg/` แล้วใช้ `=s0`)
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached picture: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. The food must look like the real thing, true to Thai street-food stalls, appetising and pretty.
The dish is Thai green papaya salad with salted crab (som tam poo). Nine items in three rows, all in the same 3/4 view and scale, each with a wide empty gap around it, nothing touching:
Row 1, raw ingredients as bought: (a) one whole unripe green papaya, long, smooth dark green skin; (b) two small whole salted field crabs, dark brown almost black shells, small claws; (c) three small round red cherry tomatoes with green stems; (d) a bundle of long green yard-long beans tied in the middle.
Row 2, prepared: (e) a fluffy heap of finely shredded pale green papaya strands, slightly translucent; (f) one salted crab cut in half, showing the inside, legs still on; (g) a small pile of tomato wedges next to a small pile of bean pieces cut to finger length.
Row 3: (h) a deep unglazed terracotta clay mortar with a wooden pestle resting in it, filled with the half-pounded salad: papaya strands, crushed tomato, bean pieces, crab halves, red chilli, in a glossy orange-brown dressing; (i) the finished som tam poo: a round white plate with a thin blue rim, a generous heap of dressed shredded papaya glistening with orange-brown dressing, the crab halves on top, tomato wedges, bean pieces, small red chilli pieces, and a lime wedge on the side.
Raw, prepared and finished must be easy to tell apart at a glance.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no rice, no cabbage.
```

## ผลรูป
- `refs/food/som-tam-items.webp` (รอบ 1, ไฟล์จริงเป็น JPEG 1344x756) ครบ 9 ชิ้น stud เหมือนกะเพราหมึก · ไม่มีตัวหนังสือ ไม่มีมือ ไม่มีข้าว · ข้อสังเกต: มะละกอเส้นออกขาวมากกว่าเขียวอ่อน · ปูบนจานเป็นปูทั้งตัว ไม่ใช่ซีก · ครกเป็นทรงถ้วยหกเหลี่ยม ไม่เหมือน `Mortar` เดิมเป๊ะ ⏸️ รอผู้ใช้ผ่าน
- S1 `refs/food/som-tam-shred-states.webp` (รอบ 1, JPEG 1344x756) ครบ 6 ช่อง: ทั้งลูก + ที่ขูดฟันซิกแซก · ปอกแล้วมีเปลือกม้วน · ครึ่งทาง · เหลือแกน · กองเส้นเสร็จมีประกาย · พลาดเส้นกระจาย · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ช่อง 3 เนื้อออกเหลือง (มะละกอดิบควรเขียวอ่อน) ⏸️ รอผู้ใช้ผ่าน
- S2 ครก: `refs/food/som-tam-mortar-states.jpg` (2026-12-17 บัญชีนิสิต Hydrogen + บรรทัด Realism) ครกหินเทาสาก ไม้ 6 ช่อง: พริกกระเทียม+ถั่ว+มะเขือเทศ+ปู · ตำแล้วน้ำส้ม+มะนาวบีบ · ใส่เส้นมะละกอซีด · คลุกเสร็จมีประกาย · น้ำกระเด็นตลก · ตำเละเขียวน้ำตาล · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ปูเป็นตัวเต็มไม่ใช่ครึ่งซีก ⏸️ รอผู้ใช้ผ่าน
- ไฟล์ 64 ครบทุกแผ่นแล้ว
