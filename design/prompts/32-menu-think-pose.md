# 32 ท่าดูเมนูและคิดก่อนสั่ง (รับแขกขั้น 7 ช่วงแรก, ตัวเลือก A/B/C)

> ❌ ไม่ทำ (ผู้ใช้ 2026-12-14: "ไม่ต้องมีท่าดูเมนูหรอก") แขกนั่งเฉยๆ ช่วงดูเมนู 5 วิ · ไม่ต้องเจนรูปนี้

ผู้ใช้ 2026-12-14: "ต้องมีจัดหวะเพื่อให้เหมือนหาเมนูและคิดรอด้วยนะไม่ใช่ทุกอย่างมันเร็วไปหมด"
ต่อจากขั้น 6 (นั่งลง ท่า A กระโดดขึ้นนั่ง) · ก่อนไอคอนขอสั่งช้อนส้อม (prompt 31) จะขึ้นเหนือโต๊ะ

## Brief
- **จังหวะนี้มีไว้ทำไม:** ให้ร้านดูมีชีวิต แขกนั่งแล้วไม่ได้พร้อมสั่งทันที แต่เปิดเมนู ชี้ คิด ปรึกษากัน แล้วค่อยเรียก
  ผู้เล่นได้พักหายใจหลังพากลุ่มมานั่ง และเห็นแวบเดียวว่า "ยังไม่ต้องมา เขายังเลือกอยู่"
- **นานเท่าไร (ร่าง ให้ grilling ลงตัวเลข แล้วเก็บใน `src/shared/Config`):** ราว 4–8 วินาทีต่อกลุ่ม กลุ่มใหญ่นานกว่านิดหน่อย
  ❓ ระหว่างนี้หลอดความอดทนหยุด ลดช้า หรือลดปกติ (ถามผู้ใช้)
- **ผู้เล่นตัดสินใจอะไร:** ใช้ช่วงนี้ไปทำอย่างอื่นก่อน (รับกลุ่มถัดไปที่หน้าร้าน กลับไปดูเตา) หรือยืนรอที่โต๊ะ
  พอท่าเปลี่ยนเป็น "พร้อมสั่ง" (ไอคอนช้อนส้อมขึ้น) ค่อยกลับมารับ
- **ผ่านเมื่อ:** มองจากอีกฝั่งร้าน (กล้องติดหัว FOV 95) แล้วรู้ทันทีว่ากลุ่มนี้ "ยังเลือกอยู่" ต่างจาก "พร้อมสั่ง" โดยไม่มีตัวหนังสือ
  ท่าไม่ทะลุโต๊ะ ผ้าปู หรือคนข้างๆ (ตรวจกล่องชนทุกเฟรม ตามบทเรียนใน PROFILE)
- **ของใหม่ในรูปนี้:** เมนูเล่มเล็กแบบรูปภาพ ยังไม่มีรูปอนุมัติ ใช้รูปนี้เป็นรูปอนุมัติของมันด้วย (ห้ามเติมของอื่นบนโต๊ะ)

## วิธีใช้
**Gemini** (ระดับการคิด "สูง") แชตใหม่ วาง prompt ด้านล่าง แนบ 3 ภาพ:
`design/refs/customers/B-stud-people.jpeg`, `design/refs/customers/C-animals.jpeg`, `design/refs/food/G-dishes.jpeg`
เซฟเป็น `design/refs/greet/menu-think/32-think-ABC-gemini.jpg`
→ ⏸️ ผู้ใช้เลือก ซ้าย = A, กลาง = B, ขวา = C (หรือผสม) → Claude ทำคลิปใน `models/peoplekit.py` แล้วให้ดูในเกมจริงที่โต๊ะ

```
Pose reference sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: two show the approved customers (chunky stud-block people and stud-block seaside animals), one shows the approved dishes. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold dark outlines, bright saturated colours.

The moment: a group has just sat down at a small outdoor table (grey folding X legs, red-and-white checkered tablecloth, round stud-block stools). They are NOT ready to order yet. They are reading the menu and deciding what to eat. It must read from far away as "still choosing, please wait".

Make ONE wide image split into 3 equal columns, side by side, with the SAME two guests in every column: the sunburnt tourist in a straw hat and yellow flower shirt, and the otter in a flower shirt, sitting next to each other at the table, front three-quarter view, full body visible.

LEFT column: each guest holds a small folded picture menu (a chunky stud-block booklet, warm cream pages, sea-blue cover). The pages show only small pictures of the three dishes from the attached image: grilled prawn skewers, salt-crusted grilled fish, stir-fried basil squid with rice. The tourist points one finger at a dish picture, head tilted, the otter holds the menu close to its face with both paws.

MIDDLE column: the menus lie closed on the table. Both guests look up and to the side, one hand or paw under the chin, thinking. Above each head floats a small round thought cloud made of chunky blocks, with tiny bubbles leading to it, and inside the cloud one dish picture from the attached image (prawn skewers for the tourist, grilled fish for the otter).

RIGHT column: ONE open menu shared between the two guests. They lean in toward each other over the table, heads close, both looking at the same page; the otter points at a dish picture and the tourist rubs his chin. A happy, curious mood.

Each column shows one key pose plus two faint ghost outlines of the moving arm or head before and after, and a small curved motion arrow, so the motion can be animated.
Hats, menus and paws must not pass through the table, the cloth or the other guest. Nothing else on the table except the plates, spoon and fork and water glass already set for each guest.
Plain light background, even soft light, no scenery. Cute, gentle, lively, like a cartoon. Absolutely NO text, NO letters, NO numbers anywhere, not on the menu pages, not under the columns.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรบนเมนูหรือใต้ภาพ → `Remove every letter and number. The menu pages show pictures of food only.`
- ตัวละครไม่เหมือนรูปที่แนบ → `Keep the customers exactly like the attached pictures: blocky stud bodies, square heads, dot eyes.`
- เมนูกลายเป็นกระดาษแบนจริง → `Make the menu a chunky toy booklet built from bricks, matching the stud style.`
- 3 ช่องดูคล้ายกันเกินไป → `Make the three columns clearly different poses: reading and pointing / looking up and thinking / leaning in and sharing one menu.`
- มีของอื่นบนโต๊ะ (ขวดซอส ทิชชู่) → `Remove everything from the table except the plates, spoons, forks and water glasses.`
