# 40 ผัดกะเพราหมึก (กับข้าว): หมึกบนเขียง ใบกะเพรา จานเสร็จไม่มีข้าว ทัพพี และของในกระทะทีละขั้น

**คืออะไร:** ของที่ยังไม่มีรูปสำหรับมินิเกมผัดกะเพราหมึก ตามขั้นตอนแบบ B ที่ผู้ใช้เลือก (2026-12-15) ใน `design/kitchen-steps.md`
**ต้องคงไว้:** ไม่มีตัวหนังสือ ตัวเลข โลโก้ · ไม่มีมือ · สไตล์ stud เดียวกับรูปที่แนบ · หมึกสุกและใบกะเพราต้องตรงกับจานเสร็จที่อนุมัติแล้ว (`design/refs/food/G-dishes.jpeg` จานที่ 3)
สถานะ: ผู้ใช้ส่งรูป W1 และ W2 มาแล้ว และให้ทำต่อด้วยกระทะ A (2026-12-15) ถือว่าใช้รูปทั้งสองกับ `states-1-chili-garlic.jpg` ปั้นได้ · ผู้ใช้ยังไม่ได้พิมพ์คำว่า "ผ่าน" ให้ตัดสินอีกทีตอนดูโมเดล

## รายการของที่ต้องมี (ใช้ตรวจรูปหลังเจน)
| # | ของ | ต้องเห็นอะไร | ที่มา | สถานะ |
|---|---|---|---|---|
| 1 | หมึกดิบทั้งตัวบนเขียง | นอนราบ ลำตัวชมพูซีด มีหนวด | รูป W1 ช่อง 1 | ❌ รอรูป (`Squid` เป็นตัวว่ายน้ำในทะเล ห้ามใช้ตรงๆ ตามบทเรียนกุ้งใน PROFILE) |
| 2 | หมึกหั่นวงดิบ + หนวด | วงหนา ชมพูใส แยกจากวงสุกได้ทันที | รูป W1 ช่อง 2 | ❌ รอรูป |
| 3 | หมึกสุก | ขาวขุ่นขอบงอ หนวดม้วนสีชมพูม่วง | รูป W1 ช่อง 3 | ❌ รอรูป |
| 4 | ใบกะเพราเด็ด | ใบเขียวสดขอบหยัก เส้นกลางม่วง กองเล็ก | รูป W1 ช่อง 4 | ❌ รอรูป (มีแต่ทั้งกำ `BasilBunch`) |
| 5 | ใบกะเพราสลด | เขียวเข้ม แฟบ เงา | รูป W1 ช่อง 5 | ❌ รอรูป |
| 6 | พริกทั้งเม็ด | เม็ดแดงเขียว | `ChiliPile` | ✅ มีแล้ว |
| 7 | กระเทียมทั้งหัว กลีบปอก พริกตำกับกระเทียม | ตามรูป | `states-1-chili-garlic.jpg` | ⏸️ มีรูปแล้ว แต่ไม่พบบันทึกว่าผู้ใช้อนุมัติ ต้องถามยืนยันก่อนปั้น |
| 8 | ครกกับสาก | สากยกขึ้นลงแยกจากครก | `Mortar` กระดูก `pestle` | ✅ มีแล้ว |
| 9 | ตะหลิว | ด้ามดำ ใบเหล็ก | `UtensilRail` กระดูก `tool1` (รูป R ที่อนุมัติแล้ว) | ✅ แยกออกมาใช้ |
| 10 | ของในกระทะ 5 ขั้น + ไหม้ | ดูรูป W2 | รูป W2 | ❌ รอรูป |
| 11 | ขวดซอสข้างเตา | ดูออกจากรูปทรงและสีฝา | `OysterSauce` `FishSauce` · ชั้นวาง `spice-rack-A.webp` | ขวด ✅ มีแล้ว · ชั้นมีรูปแล้ว ยังไม่มีโมเดล |
| 12 | จานเสร็จ ไม่มีข้าว | กะเพราหมึกเต็มจานเปล่า | รูป W1 ช่อง 6 | ❌ รอรูป (`BasilSquid` เดิมราดบนข้าว ผู้ใช้เปลี่ยนเป็นกับข้าว 2026-12-15) |
| 13 | ข้าวสวย 1 จาน | ข้าวโดมบนจาน | `RicePlate` | ✅ มีแล้ว |
| 14 | หม้อหุงข้าว | ฝาเปิดได้ | `RiceCooker` ท่า `Open` | ✅ มีแล้ว |
| 15 | ทัพพีคดข้าว | ใบแบนมีปุ่ม | รูป W1 ช่อง 7 | ❌ รอรูป |

## รูป W1: หมึก ใบกะเพรา จานเสร็จ ทัพพี
Gemini (ระดับการคิด "สูง") แชตใหม่ แนบ:
- `design/refs/kitchen/K1-prep-hands.jpg` (แถวบน: หมึกบนเขียงที่ผู้ใช้ "ชอบนะ")
- `design/refs/food/G-dishes.jpeg` (จานที่ 3: หมึกสุก)
- `design/refs/food/H-ingredients.jpeg` (กำกะเพรา)

เซฟเป็น `design/refs/food/basil-squid-items.webp`
```
A game asset concept sheet for a cozy Roblox Thai seaside street-food restaurant, in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. Seven items, each drawn on its own with a wide empty gap around it, all in the same 3/4 view and at the same scale, nothing touching or overlapping, so each can be built as its own game item.
Top row, the same squid in three states:
1. One whole raw squid lying flat and relaxed on its side, cleaned and ready to slice, like the one on the cutting board in the first attached picture: a smooth tube-shaped pale pink body with two small triangular fins at the tip, a small head with one dark eye, short soft tentacles lying loosely on the ground.
2. The same squid sliced raw: a small heap of eight thick separate rings with round open holes, and one clump of tentacles beside them. The raw flesh is glossy, slightly see-through pale pink.
3. The same rings and tentacles after cooking: the rings have turned solid creamy white, a little smaller and curled at the edges, with light brown sauce stains; the tentacles have curled up tight and turned pinkish purple, exactly like the squid on the rice plate in the second attached picture. Raw and cooked must be easy to tell apart at a glance.
Bottom row, Thai holy basil picked off the stem, the same leaves as the basil bunch in the third attached picture:
4. A small loose heap of fresh leaves: bright green, oval with softly jagged edges, a thin purple line down the middle of each leaf, no stems, no flowers.
5. The same heap after a few seconds in a hot wok: much flatter and smaller, dark green, limp, shiny, edges drooping.
Last two items:
6. The finished dish served on its own, with NO rice anywhere: the same round white plate as the empty part of the rice plate in the second attached picture, filled with a generous heap of the cooked squid rings and tentacles from item 3, the wilted leaves from item 5 and small pieces of red chilli, in a little glossy brown sauce.
7. A rice paddle for scooping rice: a short handle and a wide flat rounded blade with small bumps, plain white plastic, clean and empty.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no rice.
```

**ผลตรวจ W1 `design/refs/food/basil-squid-items.webp` (2026-12-15):**
- ช่อง 1 หมึกดิบ: ✅ ลำตัวยาว ครีบคู่ หนวด ตาเดียว · นอนคว่ำ ไม่ได้ตะแคง (หั่นเป็นวงตามยาวตัวได้)
- ช่อง 2 วงดิบ: ✅ แยกจากวงสุกได้ทันที · ได้ 6 วง ไม่ใช่ 8 · ชมพูทึบ ไม่ใส
- ช่อง 3 สุก: ✅ ขาวครีม มีคราบซอส หนวดม้วนสีม่วงชมพู
- ช่อง 4 ใบสด: ✅ เส้นกลางม่วง ขอบหยัก · ช่อง 5 ใบสลด: ✅ เขียวเข้ม แฟบ
- ช่อง 6 จานเสร็จ: ✅ ไม่มีข้าว · จานขาวล้วน แต่จานในเกม (`RicePlate`, `GrilledPrawns`) ขอบน้ำเงิน ปั้นด้วยจานขอบน้ำเงินให้เข้าชุด
- ช่อง 7 ทัพพี: ✅

## รูป W2: ของในกระทะทีละขั้น
ทำหลัง W1 ผ่าน จะได้หมึกกับใบหน้าตาเดียวกัน · แชตใหม่ แนบ:
- `design/refs/food/basil-squid-items.webp` (W1 ที่ผ่านแล้ว)
- `design/refs/food/states-1-chili-garlic.jpg` (พริกตำกับกระเทียม)
- `design/refs/equipment/B-kitchen-upgrade.jpeg` (กระทะของเตาผัดเรา)

เซฟเป็น `design/refs/food/basil-squid-wok-states.webp`
```
A game asset concept sheet for a cozy Roblox Thai seaside street-food restaurant, in exactly the same chunky stud voxel / toy-brick style as the attached pictures: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded colours. It shows one dish, Thai squid and holy basil stir-fry, cooking step by step. The same round steel wok with two small loop handles, exactly like the wok on the red stove in the third attached picture, is drawn six times in a 3 by 2 grid with wide gaps, always the same size, seen from above at a steep angle so the food inside is fully visible. Only the food changes:
1. A small shallow pool of hot golden oil with the coarse red and cream pounded chilli and garlic from the second attached picture just dropped in the middle, raw and bright.
2. The chilli and garlic spread out and fried: the garlic bits golden, the oil stained orange-red, a few tiny bubbles.
3. The raw pale pink see-through squid rings and tentacles from the first attached picture just added on top of the chilli and garlic.
4. The squid cooked: rings solid creamy white and slightly curled, tentacles curled and pinkish purple, everything coated in a thin glossy brown sauce.
5. Finished: the same cooked squid with dark green wilted holy basil leaves and bits of red chilli mixed through, glossy, a little steam. This is the perfect, ready state and looks the most delicious.
6. Burnt: the rings shrunken and dark brown, the leaves black, the sauce dried to a black crust on the wok, dark smoke.
Every step must be easy to tell apart at a glance by colour alone.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no spatula, no stove, no flames.
```

**ผลตรวจ W2 `design/refs/food/basil-squid-wok-states.webp` (2026-12-15):** อาหารทั้ง 6 ขั้นใช้ได้ แยกด้วยสีได้ทันที · กระทะในรูปไม่ใช้ ผู้ใช้เลือก **A ดำ ด้ามไม้ยาว** (`design/refs/equipment/thai-wok-ABC.jpg`) แทน · ตะหลิวไม่ต้องใช้แล้ว (สะบัดกระทะแทนหมุนตะหลิว)

## ถ้าผลออกมาไม่ดี
- หมึกดูเป็นปลาหมึกยักษ์: "This is a squid with a long tube-shaped body and two small fins, not an octopus."
- วงดิบกับวงสุกดูเหมือนกัน: "Raw rings are glossy, see-through pale pink. Cooked rings are solid opaque creamy white with brown sauce stains."
- ใบดูเป็นโหระพาหรือสะระแหน่: "Thai holy basil: small, matte green leaves with softly jagged edges and a purple middle line, not large smooth shiny leaves."
- จานเสร็จยังมีข้าว: "Item 6 is a side dish only. Remove all the white rice; the squid sits directly on the plate."
- กระทะเปลี่ยนหน้าตาในแต่ละช่อง: "Draw exactly the same wok in all six pictures, same size, same angle. Change only the food."
