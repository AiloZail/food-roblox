# 65 หอยแมลงภู่อบหม้อดิน

**คืออะไร:** ข้อ 3 ใน `design/menu-ideas.md` · ท่าใหม่ของเมนูนี้คือ**กดฝาหม้อ** ไม่ซ้ำเตาถ่าน กระทะ หม้อต้มยำ
**ผู้ใช้ 2026-12-17:** "สนุกๆปั่นๆ ... cooking mama ไรงี้ สนุกๆ ชิวๆ" · โมเดลเหมือนของจริง · สไตล์เดียวกันทั้งเกม
**ต้องคงไว้:** ไม่มีตัวหนังสือ ไม่มีมือ · สไตล์เดียวกับ `design/refs/food/basil-squid-items.webp` (แนบทุกรูป)
**ข้อสังเกต:** GDD ข้อ 3 เขียนว่า "หอยแมลงภู่ออก" จากหมวดหอยที่จับในทะเล (หอยแมลงภู่พบมากฝั่งอ่าวไทย) แต่ `ChefUnlocks` ยังมี `"Mussel"` ที่ Lv 10 → ❓ ให้ผู้ใช้ตัดสินว่าหอยแมลงภู่ซื้อจากตลาดอย่างเดียว หรือใช้หอยอื่นแทน

## สูตรจริง
- เรียงหอยแมลงภู่สลับใบโหระพาในหม้อ เติมน้ำนิดเดียว ปิดฝา ตั้งไฟราว 8 นาทีจนหอยอ้า เสิร์ฟกับน้ำจิ้มซีฟู้ด ([Wongnai หอยอบโหระพา](https://www.wongnai.com/recipes/ugc/6a0c82e9159d4bd8af19f2fbed97d01a))
- ร้านริมทะเลรองก้นหม้อด้วยตะไคร้ทุบ ข่าหั่นแว่น ให้ไอน้ำพาหอม ([Pholfoodmafia ตะไคร้](https://www.pholfoodmafia.com/?p=47672), [Wongnai ลวกตะไคร้โหระพา](https://www.wongnai.com/recipes/ugc/e982b2ac05fe4038bf5b01f65eea018e))
- หอยที่ไม่อ้าหลังสุกต้องทิ้ง
- น้ำจิ้มซีฟู้ดสำหรับหอยแมลงภู่: พริกขี้หนู กระเทียม มะนาว น้ำปลา น้ำตาลปี๊บ น้ำร้อน ([ไทยรัฐ](https://www.thairath.co.th/lifestyle/food/2543200), [ข่าวสด](https://www.khaosod.co.th/sentangsedtee/?p=96303))

## ของที่ต้องมี (เช็กกับเกมแล้ว)
| ของ | ในเกม | ต้องทำ |
|---|---|---|
| หอยแมลงภู่ปิด (ดิบ) | ไม่มี (`Mussel` มีแค่ชื่อใน `ChefUnlocks`) | ปั้นใหม่ `MusselRaw` |
| หอยอ้า (สุก) เนื้อส้ม | ไม่มี | ปั้นใหม่ `MusselOpen` |
| หม้อดินมีฝา | `ClayPot` (`models/claypot.py` มีกระดูก `lid` และคลิปฝาสั่นแล้ว) | ใช้เดิม |
| ตะไคร้ | `Lemongrass` → `TomYumBits/stalk` | ใช้เดิม |
| ข่า | ชิ้น `root_` / `slice` ใน `TomYumBits` แต่ยังไม่อยู่ใน `Market` | ใช้โมเดลเดิม เพิ่มของในตลาดทีหลัง |
| โหระพา (ก้านม่วง) | ไม่มี มีแต่กะเพรา `BasilBunch` | ❓ ใช้กะเพราแทน หรือปั้นโหระพา |
| น้ำจิ้มซีฟู้ด | `DipCup` (ถ้วยน้ำจิ้มของปลาเผาเกลือ) | ใช้เดิม |
| จานเสร็จ | ไม่มี | ปั้นใหม่ `MusselPot`: หม้อเปิดฝา หอยอ้าเต็ม + ถ้วยน้ำจิ้ม |

## ขั้นทำในเกม: 2 มินิเกม (📝 ร่าง รอผู้ใช้)
กติกาใหม่ (ผู้ใช้ 2026-12-17): รูปต้องตรงกับมินิเกม แผ่นรวม 1 แผ่น + แผ่นละมินิเกม ทุกแผ่นต้องผ่านก่อนปั้น
ใช้ของเดิม: ตะไคร้ทุบ (`TomYumBits`, ท่าทุบบนเขียงของต้มยำ) ข่าฝาน (`TomYumBits`) หม้อ `ClayPot` ถ้วย `DipCup` → ไม่เจนใหม่

**M1 ล้างหอย ดึงเครา (กะละมังน้ำ)** ของจริง: ขัดเปลือกใต้น้ำ ดึงเคราเส้นใยออกทางบานพับ ทิ้งตัวที่เปลือกแตกหรืออ้าค้าง
1. หอยเลอะโคลน มีเคราห้อย มีเพรียงเกาะ อยู่ในกะละมังน้ำ
2. ถูๆ (ลากวน) โคลนหลุด เปลือกเขียวเงา เครายังห้อย
3. ดึงเครา (ลากออก) เส้นใยยืด → หลุด ป๊อก
4. หอยสะอาด เครากองข้างๆ
5. พลาดตลก: ดึงแรงไป หอยงับเคราไว้แน่น ดีดน้ำใส่หน้าจอ / ดึงเร็วไป หอยกระเด็นออกจากกะละมัง

**M2 กดฝาหม้อ (เตา)**
1. หม้อเปิด ตะไคร้ ข่า โหระพารองก้น
2. ใส่หอยสะอาดซ้อนเป็นกอง (ปิดทุกตัว)
3. ปิดฝา ไอเริ่มออกขอบฝา
4. กดฝาค้าง: ฝาสั่นเด้งกึกๆ ไอพุ่งรอบขอบ (แถบไอน้ำขึ้น)
5. พอดี: ยกฝา หอยอ้าทุกตัวเนื้อส้ม ไอหอม → ใส่ถ้วยน้ำจิ้มข้าง เสิร์ฟทั้งหม้อ (ไม่กินกับข้าว 📝)
6. พลาดเร็ว: เปิดฝาแล้วหอยยังปิด ซีด ต้องปิดใหม่
7. พลาดช้า: ฝาดีดลอย หอย 2 ตัวกระโดดออกจากหม้อ ต้องวิ่งเก็บ (ตลก ไม่ลงโทษหนัก)

## รูป (Gemini hydrogen high · แนบ `refs/food/basil-squid-items.webp` + `refs/food/tomyum-items.webp` + `refs/equipment/U-thai-cookware.jpg` ทุกแผ่น)
หัวทุก prompt:
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. The food must look like the real thing, appetising and pretty. Thai green mussels: long teardrop shells, glossy dark green-black with a bright green edge; cooked meat plump bright orange.
```
ท้ายทุก prompt:
```
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people, no rice.
```

### X1 แผ่นรวม → `refs/food/mussels-items.webp`
```
Six separate items in two rows of three, wide gaps, same 3/4 view from above, same scale:
Row 1: (1) three raw mussels as bought: muddy, a few white barnacles stuck on, a tuft of brown hairy beard fibres sticking out of the side of each, (2) the same three mussels cleaned: shiny, no beard, no mud, (3) a bunch of Thai sweet basil: bright green oval leaves on purple stems, small purple flower tips.
Row 2: (4) one cooked mussel opened wide like a book, orange meat in the pearly shell, (5) the finished dish: the brown Thai clay pot from the attached cookware picture (round bellied body, rolled rim) with its lid off and leaning against it, heaped with opened orange mussels, bruised lemongrass pieces, galangal slices and wilted basil leaves, a little steam, (6) the small white dipping cup of the same seafood sauce as in the dish: pale green liquid with chopped green and red chilli and garlic bits.
```

### X2 มินิเกมล้างหอย → `refs/food/mussels-clean-states.webp`
```
The SAME small round blue plastic wash basin with clear water, drawn six times in two rows of three, same size, same 3/4 view from above so the inside is clearly visible. Only what happens inside changes, showing the steps of cleaning one big mussel:
Row 1: (1) one muddy mussel in the water, white barnacles on the shell, brown hairy beard fibres hanging out of its side, the water cloudy brown, (2) the shell scrubbed shiny green-black, bubbles and a few mud flecks floating, the beard still hanging out, (3) the beard being pulled out: a long stretched brown fibre strand pulled up and out of the basin, the mussel tilted up by it.
Row 2: (4) DONE: the clean shiny mussel resting in clear water, the pulled beard lying in a small pile on the basin rim, (5) FUNNY FAIL: the mussel snapped shut on its beard and refuses to let go, a big splash of water spraying up out of the basin, (6) FUNNY FAIL: the mussel shot out of the basin into the air with water drops flying, the basin left empty and rocking.
```

### X3 มินิเกมกดฝา → `refs/food/mussels-pot-states.webp`
```
The SAME brown Thai clay pot from the attached cookware picture (round bellied body, rolled rim, domed lid with a small knob), drawn eight times in two rows of four, same size, same 3/4 view from above. Only the pot's state changes, showing steps of baking mussels:
Row 1: (1) lid off, empty pot with bruised lemongrass pieces, galangal slices and sweet basil leaves lining the bottom, (2) lid off, a heap of closed clean mussels piled on the herbs, (3) lid on, thin wisps of steam leaking out under the lid, (4) lid on but bouncing: lid lifted slightly and tilted, strong puffs of steam shooting out all around the rim, small shake lines.
Row 2: (5) PERFECT: lid off and leaning against the pot, every mussel opened wide showing bright orange meat, nice curling steam, looks the most delicious, (6) TOO EARLY: lid off, the mussels still tightly closed and dull, no steam, (7) TOO LATE, FUNNY: the lid flying high above the pot, two mussels leaping out of the pot in mid-air with their shells open like mouths, (8) the two escaped mussels lying on the ground beside the pot, open, a little dazed with tiny steam puffs.
```

## ผลรูป
- รอบ 1 (แผ่นเดียวแบบเก่า ก่อนกติกาแยกตามมินิเกม) ถูกแทนที่ด้วย X1
- X2 `refs/food/mussels-clean-states.jpg` (2026-12-17 บัญชีนิสิต Hydrogen + Realism, แนบ `mussels-items.webp` แทน tomyum) กะละมังฟ้า 6 ช่อง: หอยโคลน+เพรียง+เครา · ขัดมีฟอง · ดึงเครา · สะอาดเคราบนขอบ · หอยหนีบเคราน้ำกระเด็น · หอยกระโดดหนี · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ขั้น 3 เส้นเคราดูแข็งเหมือนไม้กวาด ⏸️ รอผู้ใช้ผ่าน
- X3 `refs/food/mussels-pot-states.jpg` หม้อดิน 8 ช่อง: สมุนไพรรองก้น · หอยปิดกอง · ปิดฝาไอซึม · ฝาเด้งไอพุ่ง · เปิดหมดส้มสวย · เร็วไปหอยยังปิด · ฝาปลิวหอยกระโดด · หอยตกพื้นมึน · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ช่อง 2 กับ 6 คล้ายกัน (ต่างกันแค่ช่อง 6 มาหลังอบ) ⏸️ รอผู้ใช้ผ่าน
- ไฟล์ 65 ครบทุกแผ่นแล้ว
