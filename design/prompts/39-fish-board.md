# 39 ปลาเผาเกลือบนเขียง: กำสมุนไพรและขั้นที่ยังไม่มีรูป

**คืออะไร:** ของที่ยังขาดสำหรับขั้นเตรียมปลาเผาเกลือบนเขียง ตามที่ตกลงใน `design/kitchen-steps.md` (2026-12-15): พอกบนเขียง · ลากกำสมุนไพรใส่ท้องทีเดียว · ถูวนพอกเกลือทีละด้าน แล้วพลิกพอกอีกด้าน
**มีรูปแล้ว ไม่ต้องเจนซ้ำ:** ปลาดิบ → พอกเกลือ → กำลังเผา → สุก → ไหม้ (`design/refs/food/states-2-prawn-fish.jpg` แถว 2) · จานใบตอง (`LeafPlate`) · ถ้วยน้ำจิ้มซีฟู้ด (จานกุ้ง) · หม้อเกลือ (`SaltJar`, `SaltPot`)
**ยังขาด (รูปนี้):** กำสมุนไพร · ปลายัดท้องแล้ว · ปลาพอกเกลือแค่ด้านเดียว (อีกด้านยังเห็นเกล็ด) · กองเกลือชื้นบนเขียง
**ต้องคงไว้:** ไม่มีตัวหนังสือ ตัวเลข โลโก้ · สไตล์ stud เดียวกับรูปที่แนบ · ปลาเป็นตัวเดียวกับ `Snapper` (กะพงแดง)

## รายการของที่ต้องมี (จดก่อนเจน · ใช้ตรวจรูปหลังเจน)
ทั้งเมนูปลาเผาเกลือ ตั้งแต่ตู้เย็นถึงโต๊ะลูกค้า:
| # | ของ | ต้องเห็นอะไร | ที่มา | สถานะ |
|---|---|---|---|---|
| 1 | ปลาดิบในตู้เย็น/ในมือ | กะพงแดงนอนตะแคง เกล็ดอยู่ ตาใส | `Snapper` + `states-2` ช่อง 1 | ✅ มีแล้ว |
| 2 | เกลือในตู้เย็น/ในมือ | กระปุกหรือหม้อเกลือ | `SaltJar` / `SaltPot` | ✅ มีแล้ว |
| 3 | กำสมุนไพร (รอบนเขียง) | ตะไคร้ทุบ **พับครึ่ง** 3 ต้น + ใบมะกรูด **ใบคู่เงามัน** มัดด้วยใบตะไคร้ | `herb-bundle.png` (รอบ 4) | ✅ |
| 4 | ปลายัดท้องแล้ว | ปลายตะไคร้กับใบมะกรูดโผล่จากท้อง เกล็ดอยู่ ตาใส | รูปนี้ ช่อง 2 | ✅ |
| 5 | ปลาพอกเกลือด้านแรก | ด้านบนขาวหนาเป็นก้อน หัวถึงหาง ด้านล่างยังแดง | รูปนี้ ช่อง 3 | ⚠️ ดูผลตรวจ |
| 6 | ด้านที่สองยังไม่พอก (หลังพลิก) | เกล็ดแดง มีเม็ดเกลือติดนิดหน่อย ขอบล่างเห็นเปลือกเกลือด้านแรก | รูปนี้ ช่อง 4 | ⚠️ ดูผลตรวจ |
| 7 | กองเกลือชื้นบนเขียง | กองขาวหยาบขนาดกำมือ | รูปนี้ ช่อง 5 | ✅ |
| 8 | สีตอนเผา: พอกครบ → กำลังเผา → สุก → ไหม้ (**ทีละด้าน** ด้านที่แนบเตาเปลี่ยนก่อน แบบกุ้ง) | ตามรูปจริง `real-salt-fish-grilled.webp`: เปลือกเกลือคลุมหัวถึงหาง ยังขาวเป็นหลัก **มีด่างไหม้ดำน้ำตาลเป็นดวงๆ ขอบดวงสีทอง** ไม่ได้เหลืองทั้งตัว · ตาขาว · ครีบหางที่เกลือบางเป็นสีเทา · ไหม้ = ดำเกือบทั้งด้าน แตก | ต้องเจนใหม่ (รอบ 3) | ❌ `states-2` แถวปลาใช้ไม่ได้: หัวหางไม่ได้พอก ตอนเผาเหลืองทั้งตัว ไม่ตรงของจริง (ผู้ใช้ "ต้องเปลี่ยนสีตอนสุกด้วยนะ") |
| 9 | ที่คีบพลิกปลาบนเตา | ที่คีบโลหะ | `Tongs` | ✅ มีแล้ว |
| 10 | จานเสร็จ | ปลาบนจานใบตอง + ถ้วยน้ำจิ้มซีฟู้ดสีเขียว | `SaltFish` + `LeafPlate` + ถ้วยจาก `GrilledPrawns` | ✅ มีแล้ว (หัวปลาในจาน `SaltFish` สีเทา ไม่ตรงกะพงแดง: ❓ คำถามค้างใน `ingredient-states.md` ข้อ 5) |

**ผลตรวจรูป `design/refs/food/fish-board-items.webp` (2026-12-15) เทียบกับรายการ:**
- ช่อง 1 กำสมุนไพร: ตะไคร้ตั้งตรง **ไม่ได้พับครึ่ง** · ใบเป็นใบหยักธรรมดา **ไม่ใช่ใบมะกรูดใบคู่** · มีเชือกมัด ✅
- ช่อง 2 ยัดท้อง: ✅ ปลายตะไคร้กับใบโผล่จากท้อง
- ช่อง 3 พอกด้านแรก: เปลือกเกลือ **ไม่ถึงหัวและหาง** (หัวกับหางยังแดง) ของจริงพอกรวมหัวหาง
- ช่อง 4 ด้านที่สอง: เกล็ดแดง มีเม็ดเกลือ ✅ แต่ **ไม่เห็นเปลือกเกลือด้านแรกที่ขอบล่าง** และ **ไม่เห็นสมุนไพรที่ท้อง** (ควรยังโผล่อยู่)
- ช่อง 5 กองเกลือ: ✅

**ผลตรวจรอบ 2 `design/refs/food/fish-board-items-v2.webp`:**
- ช่อง 1 กำสมุนไพร: ⚠️ ยังตั้งตรงไม่พับ ใบยังกลมหยัก ไม่ใช่ใบมะกรูดใบคู่ (ลองอีกครั้งในรอบ 3)
- ช่อง 2 ✅ · ช่อง 3 ✅ เกลือคลุมหัวถึงหาง เห็นแค่ตา · ช่อง 4 ✅ เห็นเปลือกเกลือด้านแรกที่ขอบล่าง สมุนไพรโผล่ท้อง · ช่อง 5 ✅
- → ใช้ช่อง 2–5 จากรอบ 2 ได้ · รอรอบ 3: สีตอนเผา + กำสมุนไพร

## วิธีใช้
Gemini (ระดับการคิด "สูง") แชตใหม่ แนบ:
- `design/refs/food/states-2-prawn-fish.jpg` (แถวปลา: ปลาดิบและปลาพอกเกลือที่ผ่านแล้ว)
- `design/refs/food/H-ingredients.jpeg` (วัตถุดิบสไตล์ที่ผ่านแล้ว)
- `design/refs/garden/F-garden.jpeg` (ตะไคร้ในสวน)

เซฟรูปที่ `design/refs/food/fish-board-items.jpg` → ⏸️ ผู้ใช้อนุมัติ → ค่อยสร้างโมเดล

```
A game asset concept sheet for a cozy Roblox Thai seaside street-food restaurant, in exactly the same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. Every item is drawn on its own, in a neat row with a wide empty gap around it, all in the same 3/4 view and at the same scale, so each can be built as its own game item. Nothing touches or overlaps.
1. A herb bundle for stuffing a fish: three stalks of bruised lemongrass, pale green-white with a darker green top, each folded in half, with a few glossy dark green double-lobed kaffir lime leaves tucked between them, tied together with a thin strand of lemongrass leaf. About as long as half the fish below.
2. The same red snapper as in the attached picture, raw, lying on its side, its belly closed and stuffed: the folded lemongrass tips and one kaffir lime leaf poke out of the belly slit. Scales still on, clear eye.
3. The same stuffed red snapper half done: the side facing up is fully packed in a thick, damp, bright white coarse-salt crust like plaster from head to tail, lumpy with visible salt grains; a little of the red scaled skin shows only at the very edge of the fins.
4. The same fish flipped over to show the other side still bare: red scales and fins showing, with only a few loose salt grains stuck on it, and the white salt crust of the first side visible along the lower edge.
5. A small heap of damp coarse white salt, lumpy, the size of a fist, as it would sit on a wooden cutting board ready to be packed onto a fish.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no labels, no hands, no people, no plates.
```

## ถ้าผลออกมาไม่ดี
- ปลาไม่ใช่กะพงแดงตัวเดิม: "Use exactly the red snapper from the attached picture, same shape, colours and stud pattern."
- เกลือดูเป็นหิมะหรือครีม: "The salt crust is thick, rough and grainy like wet coarse sea salt, not smooth like snow or cream."
- กำสมุนไพรดูเป็นต้นหอม: "Lemongrass stalks are thick, woody, pale green-white at the bottom and bruised and folded in half, not green onions."

## แก้รอบ 2 (ส่งต่อในแชตเดิม ตามผลตรวจด้านบน)
```
Keep the same sheet, style and fish, and fix only these:
1. The herb bundle: each lemongrass stalk is bruised and folded in half, so the bundle is short and bent, not straight. The leaves are kaffir lime leaves: glossy dark green, each leaf shaped like two ovals joined end to end (a double leaf), not jagged.
3. The salt crust on the first side covers the whole fish from the tip of the head to the tail fin, thick and white; only the eye shows through.
4. On the flipped fish, a strip of the white salt crust from the first side shows along the lower edge, and the lemongrass tips and a kaffir lime leaf still poke out of the belly.
```

## รอบ 3: สีตอนเผา + กำสมุนไพร (แชตใหม่)
แนบ `design/refs/food/fish-board-items-v2.webp` (ปลาพอกครบช่อง 3 = ตัวตั้งต้น) และ `design/refs/food/real-salt-fish-grilled.webp` (รูปจริง: สีตอนสุก) · เซฟเป็น `design/refs/food/fish-cook-states.webp`
```
A game asset concept sheet for a cozy Roblox Thai seaside street-food restaurant, in exactly the same chunky stud voxel / toy-brick style as the first attached picture: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded colours. Each item drawn on its own with a wide empty gap, all in the same 3/4 view and same scale, nothing overlapping.
Row 1, a salt-crusted red snapper grilling over charcoal, the colour change of the crust, following the second attached photo of a real Thai salt-grilled fish. The fish is the fully salt-packed fish from the first picture: a thick white coarse-salt crust covering it from head to tail, only the eye showing. Show the side that faced the fire:
1. Freshly packed: bright damp white salt crust, raw clear eye.
2. Half cooked: the crust dried to a dull chalky white with a faint grey tint, a few small pale golden-brown patches starting, the eye turning cloudy.
3. Cooked: still mostly white, with several round dark brown to black char spots, each with a golden-brown halo around it, like the real photo; the thin salt on the fins and tail edge shows grey-blue; the eye fully white. This is the perfect, ready state.
4. Burnt: the crust mostly black and dark brown, cracked, with only a little white left, thin smoke rising.
Row 2:
5. The same cooked fish seen from the top side that did not face the fire yet: plain white dry crust with no char spots, to show that each side browns only when it lies on the grill.
6. A herb bundle: three thick stalks of lemongrass, each bent and folded in half into a short U shape, pale green-white with darker green tops, with three kaffir lime leaves tucked in. A kaffir lime leaf is glossy dark green and looks like two smooth oval leaves joined tip to stem, one behind the other, with smooth edges, not jagged. Tied with a thin strand of lemongrass leaf.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no grill, no plates.
```

**ผลตรวจรอบ 3 `design/refs/food/fish-cook-states.webp` (เทียบข้อ 8 และข้อ 3):**
- ช่อง 1 พอกใหม่: ✅ ขาวสด ตาใสยังดิบ
- ช่อง 2 กำลังเผา: ✅ ขาวด้านออกครีม มีจุดทองจางๆ ตาเริ่มขุ่น (ของจริงออกเทากว่านิดหน่อย)
- ช่อง 3 สุก: ✅ ตรงรูปจริง: ขาวเป็นหลัก ด่างไหม้ดำเป็นดวงมีขอบทอง ตาขาว · ครีบหางออกทองแทนสีเทา (เล็กน้อย)
- ช่อง 4 ไหม้: ✅ ดำน้ำตาลเกือบทั้งตัว แตก มีควัน เหลือเกลือขาวนิดหน่อย
- ช่อง 5 ด้านบนยังไม่โดนไฟ: ✅ ขาวเรียบไม่มีด่าง
- ช่อง 6 กำสมุนไพร: ⚠️ ผิดเหมือนเดิมเป็นรอบที่ 3 (ตะไคร้ตรงไม่พับ ใบมะกรูดไม่ใช่ใบคู่) · Gemini วาดท่านี้ไม่ได้

## รอบ 4: กำสมุนไพรอย่างเดียว (แชตใหม่ · ผู้ใช้ให้เจนอีก)
3 รอบที่ผ่านมาสั่งทั้งกำในประโยคเดียว Gemini เลยวาดกำตะไคร้แบบที่คุ้นเคย รอบนี้แยกเป็นทีละชิ้น ให้เห็นทีละขั้นว่ามาเป็นกำได้อย่างไร
แนบ `design/refs/food/fish-cook-states.webp` (สไตล์ + สีตะไคร้ช่อง 6) และถ้าหาได้ **รูปจริงใบมะกรูด** กับ **รูปจริงตะไคร้ทุบพับครึ่งยัดท้องปลา** (ค้นใน Google: "ใบมะกรูด" และ "ตะไคร้ทุบ ยัดท้องปลา") · เซฟเป็น `design/refs/food/herb-bundle.webp`
```
A game asset concept sheet in exactly the same chunky stud voxel / toy-brick style as the attached picture: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded colours. Four items in one row from left to right, each on its own with a wide gap, same 3/4 view and same scale, showing step by step how a Thai herb bundle for stuffing a fish is made:
1. ONE kaffir lime leaf, drawn large: glossy dark green, smooth edges with no teeth or notches. Its shape is unusual: it is TWO leaves in one, a small oval leaf at the stem end joined to a bigger oval leaf at the tip end, with a pinched waist between them, like a figure 8 or an hourglass seen from above.
2. ONE lemongrass stalk, straight and whole: a thick pale green-white bulb end, turning light green and then darker green at the cut top.
3. The SAME lemongrass stalk after it has been bruised and bent: it is folded exactly in half into a tight U shape, both halves lying side by side, with a crushed split visible at the bend. It is now only half as long as item 2.
4. The finished bundle: three folded U-shaped stalks like item 3 held together side by side, bends all at the same end, with three kaffir lime leaves like item 1 tucked between them, tied around the middle with one thin strand of lemongrass leaf. It is short and stubby, about as long as it is wide times two, NOT a long straight bunch.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people.
```

**ผลตรวจรอบ 4 `design/refs/food/herb-bundle.png`:**
- ช่อง 1 ใบมะกรูด: ✅ ใบคู่คอดกลางแบบเลข 8 (ขอบหยักนิดๆ ทำให้เรียบตอนปั้น)
- ช่อง 2 ตะไคร้ตรง: ✅ · ช่อง 3 ตะไคร้พับตัว U: ✅ มีรอยแตกที่รอยพับ
- ช่อง 4 กำ: ✅ ตะไคร้พับ ปลายพับอยู่ด้านเดียวกัน มีใบมะกรูดแทรก มัดกลาง (ใบในกำยังดูเป็นใบเดี่ยวหยัก ใช้ใบจากช่อง 1 แทนตอนปั้น)
- → ข้อ 3 ในรายการผ่าน · **ครบทุกข้อในรายการแล้ว** · ✅ **ผู้ใช้อนุมัติทั้งชุด 2026-12-15 ("Approve, start")** → สร้างโมเดลได้

## โมเดลรอบ 2 (2026-12-15)
ผู้ใช้: รอบแรก "ไม่ตรงกับรูป" → "ปั้นใหม่เลย" → ✅ ตัวปลา "ผ่าน ทำจานต่อ" · จานกับกำสมุนไพร ผู้ใช้ "ทำต่อกัน"
- `models/saltsnapper.py` ปั้นจากรูปโดยตรง ไม่ใช้ `snapper.py` เป็นแกนแล้ว · สีแต่ละขั้นอยู่ใน `COOK` (half / cooked / burnt) อยู่ใน `KitchenLook.Fish.Cook` ด้วย (แก้ต้องแก้สองที่) · กระดูก `crustP`/`crustN` = เกลือแต่ละด้าน ตัดเป็น 6 ช่วงสำหรับถู · `grainP`/`grainN` = เม็ดเกลือบนด้านที่ยังไม่พอก (ซ่อนเมื่อพอกแล้ว) · `herb` = สมุนไพรที่ท้อง
- `models/saltfishplate.py` ผังตาม `G-dishes.jpeg` ช่อง 2 (จานเหลี่ยม ใบตองกว้างกว่าปลา) + ถ้วยน้ำจิ้มแบบจานกุ้ง · ปลาใช้ตัวเดียวกับบนเตา ย่อ 0.85
- `models/herbbundle.py` ตะไคร้พับไขว้กันใต้มัด โคนบาน ใบมะกรูดใบคู่
- ดูใน Studio แล้ว (ฉากเปล่า ไม่ใช่ `KruaRimLe.rbxl`): z-fighting 0 คู่ทั้ง 6 สภาพ · ก๊อป Data/Clips ไป `src/shared/Models/` แล้ว · ภาพ `models/out/saltsnapper_v2_vs_ref.png`, `models/out/saltfish_studio.png`
- ⚠️ ตัวปลา ~750 ชิ้น `ModelBuild` ใช้ ~0.28 วิ/ตัว → ในเกมต้องสร้างครั้งเดียวแล้ว Clone (แบบ `CustomerController`) ห้ามสร้างใหม่ตอนหยิบ
- บทเรียน: กล่องต่างสีที่ผิวห่างกันไม่ถึง 0.02 stud ถูก `ModelBuild` ดันแยก (ตาแตก ปลายตะไคร้หลุด) Blender ไม่เห็น ต้องดูใน Studio ทุกครั้ง
