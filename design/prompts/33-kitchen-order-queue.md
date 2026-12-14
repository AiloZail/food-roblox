# 33 ใบสั่งในครัว มุมซ้ายบน เรียงตามคิว (รับแขกขั้น 7 ช่วงหลัง, ตัวเลือก A/B/C)

ผู้ใช้ 2026-12-14: "หลังจากขอเมนูมันจะมีรูปมาให้และเอาไว้ในครัวมันจะขึ้นเป็นเมนูให้ซ้ายบนเป็นเมนูอะไรเรียงตามคิวไปงี้อะ"
ที่มา: GDD "ใบสั่งในครัวเรียงตามคิว" (📝) · night-greet ตารางขั้น 5 "ออร์เดอร์ไปโผล่ที่ไหนให้คนในครัวเห็น (ห้ามบังจอ)"
เกี่ยวกับ "ใบสั่ง B" ที่เสนอไว้ใน HANDOFF ครัวกุ้งเผา

## Brief
- **มีไว้ทำไม:** คนทำอาหารยืนหน้าเตาหันหน้าเข้าผนัง ไม่เห็นโต๊ะ ต้องรู้ทันทีว่าต้องทำจานอะไร และจานไหนก่อน
- **ไหลยังไง:** รับออร์เดอร์ที่โต๊ะ → รูปเมนูติดตัวผู้เล่น → เข้าครัว รูปขึ้นมุมซ้ายบนของจอ ใบเก่าสุดอยู่ซ้ายสุด (หรือบนสุด) ใบใหม่ต่อท้าย
- **กติกา:** ไม่มีตัวหนังสือ · ตัวเลขใช้ได้ (เลขโต๊ะ จำนวนจาน) · **ห้ามบังมุมมองทำอาหาร** (กล้องติดหัว FOV 95 ก้มมองเตาเห็นกลางจอและครึ่งล่าง)
  ใช้ได้แค่แถบบนซ้าย สูงไม่เกินราว 1/6 ของจอ · ต้องอ่านออกบนมือถือ · หน้าตาเข้ากับ HUD ชุด Stud UI (`design/stud-ui/`, ธีม A Stud เหลืองสด)
- **ผู้เล่นตัดสินใจอะไร:** ทำจานไหนก่อน (ตามคิว หรือแซงไปทำโต๊ะที่ใกล้โกรธ) · ใบที่รอนานต้องบอกด้วยสีหรือหลอด ไม่ใช่ตัวหนังสือ
- **ผ่านเมื่อ:** ยืนหน้าเตาแล้วเหลือบซ้ายบนแวบเดียว รู้ว่าต้องทำอะไร จานไหนก่อน และโต๊ะไหนใกล้โกรธ โดยเตายังเห็นเต็มๆ

## ✅ ผลเลือก (2026-12-14)
- รูป `design/refs/ui/order-queue/33-queue-ABC-gemini.jpg` → ผู้ใช้เลือก **A ใบกระดาษหนีบไม้บนเชือก** ("แบบ 1")
- 📝 จดไว้ (ผู้ใช้: "ให้เป็นเหมือนมีอะไรเป็นคอย menu เป็น prop ไว้อะแบบป้าย จดๆไว้เผื่อเอาไว้ตกแต่ง"): ทำเชือกหนีบใบสั่งเป็น**ของจริงในครัว** (prop ตกแต่ง) ด้วย ทำตอนออกแบบร้านใหม่ ต้องมีรูปอนุมัติก่อน

## ❓ ต้องถามผู้ใช้ก่อนลงมือ (grilling)
1. ✅ แสดงเฉพาะตอนอยู่ในครัว (ผู้ใช้ 2026-12-14: "เฉพาะในครัว")
2. ✅ ใบละโต๊ะ (ผู้ใช้ 2026-12-14: "ใบละโต๊ะ") 1 ใบมีรูปจานของทุกคนในโต๊ะ + หลอดเดียวตามหลอดกลุ่ม
3. ✅ หายเอง (ผู้ใช้ 2026-12-14: "ใช่ แบบนี้"): จานทำเสร็จแต่ยังไม่เสิร์ฟ = วงเขียวล้อมรูป · เสิร์ฟแล้ว = รูปจางลง · เสิร์ฟครบโต๊ะ = ใบหลุดจากหนีบหายไป ใบถัดไปเลื่อนมาแทน
4. ✅ แสดง 4 ใบแรก (เก่าสุดก่อน) ที่เหลือซ้อนเป็นกองท้ายเชือกมีเลข +N ใบหน้าหายแล้วใบในกองเลื่อนขึ้นมาแทน · จำนวนใบอยู่ใน Config (ผู้ใช้ 2026-12-14: "ใช่ แบบนี้")

## วิธีใช้
**Gemini** (ระดับการคิด "สูง") แชตใหม่ วาง prompt ด้านล่าง แนบ 2 ภาพ:
`design/refs/food/G-dishes.jpeg` และ `design/refs/ui/hud-A-stud.jpg` (ถ้ามีภาพจอในครัวหน้าเตาล่าสุด แนบเพิ่มเป็นภาพที่ 3)
เซฟเป็น `design/refs/ui/order-queue/33-queue-ABC-gemini.jpg`
→ ⏸️ ผู้ใช้เลือก ซ้าย = A, กลาง = B, ขวา = C → ตอบคำถาม ❓ → Claude ทำ mock ในเกมจริงด้วย KitUI แล้วจับภาพหน้าเตา

```
UI mockup sheet for a cozy Roblox Thai seaside restaurant game built from toy bricks (LEGO-like studs, chunky voxel shapes, bright saturated colours, thick dark ink outlines). Use the attached pictures: one shows the approved dishes, one shows the approved HUD style (bright yellow studded panels with bold dark outlines).

Make ONE wide image split into 3 equal columns. Each column is the same first-person game screen (16:9) of the cook standing at a charcoal grill in a small wooden Thai beach kitchen at night, looking down at the grill. The grill and the cooking area fill the centre and bottom of the screen and must stay completely clear.

In the TOP-LEFT corner of every screen, inside a thin strip no taller than one sixth of the screen, show the queue of 3 table orders, oldest on the left, newest on the right. Each order is ONE ticket per table, showing a small picture for every dish that table ordered:
order 1 (oldest, waiting long): table 2, grilled prawn skewers and salt-crusted grilled fish
order 2: table 4, salt-crusted grilled fish
order 3 (newest, just arrived): table 1, stir-fried basil squid with rice and grilled prawn skewers
The dish pictures must match the attached dish picture and be big enough to recognise on a phone. The oldest order shows it has waited long using colour only (a short patience bar turning orange-red under it, or a red glow), the newest looks fresh and green.

LEFT column (A): small cream paper tickets with torn bottom edges, clipped with tiny wooden clothes pegs onto a thin rope that runs along the top-left edge of the screen, each ticket shows the dish picture and a big bold table number in a small circle.
MIDDLE column (B): chunky studded toy-brick cards in bright yellow like the HUD, stacked in a short row, each card has the dish picture on a cream inset and a bold table number on a small round stud badge in the corner.
RIGHT column (C): small round white plates with a sea-blue rim seen from above, in a row, the dish picture sits on each plate like real food, and a small bold table number on a blue stud tag under each plate.

Absolutely NO letters or words anywhere; the only characters allowed are the table numbers 1, 2 and 4. No other HUD elements, no buttons, no hands in front of the grill.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร → `Remove every letter and word. Only the table numbers 1, 2 and 4 are allowed.`
- ใบสั่งใหญ่จนบังเตา → `Make the orders smaller, only inside a thin strip in the top-left corner. The grill must be fully visible.`
- ลำดับผิด → `The oldest order (prawn skewers, table 2) is on the far left and shows the warning colour.`
- หน้าตาเป็นแอปมือถือแบนๆ กล่องเทา → `Make every ticket a chunky toy made of bricks with thick dark outlines, no flat grey boxes.`
