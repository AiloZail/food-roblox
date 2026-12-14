# 31 ไอคอนขอสั่งอาหาร = ช้อนกับส้อม + กรอบป้ายใหม่ (ตัวเลือก A/B/C)

ผู้ใช้ 2026-12-14: "เอาเปลี่ยน icon โมเดลเป็นช้อนกับซ้อมดีไหมอะ ให้เข้ากับ style เกมเราอะคือมันเหมือนไม่เข้ากันเลยอะเก่า
และก็เหมือนเราต้องเปลี่ยนช่องรูปภาพ รูปภาพต่างๆรู้สึกมันไม่สวยอะ"
แทนข้อ 30 (ฟองคำพูด / เมนูเปิด / มือโบก) · ของเดิมในเกม: สมุดจดกับดินสอแบน 2D (`assets/icons/act_Order.png`) บนป้ายกระดาษสีครีมมุมมน
มีรูเจาะ (`Icons.Tag`, ภาพ `design/refs/greet/table-cards-per-guest.jpg`) ซึ่งดูแบนและไม่เข้ากับโลก stud สีสดของเกม

ทำทีละรูป: **รูป 1 ไอคอนก่อน** → ⏸️ ผู้ใช้เลือก → **รูป 2 กรอบป้าย** (ใส่ไอคอนที่เลือกไว้ในทั้ง 3 กรอบ) → ⏸️ ผู้ใช้เลือก
เซฟเป็น `design/refs/ui/order-icon/31-icon-gemini.png` และ `design/refs/ui/order-icon/31-frame-gemini.png`
ตัดด้วย `slice.py` + `key_flood.py` ของชุด Stud UI (`design/stud-ui/`)

## รูป 1: ไอคอนช้อนกับส้อม (สร้างใน Gemini)

```
Make ONE wide image, 1536x512: a row of 3 separate game icons of a SPOON AND FORK, for a cheerful Thai seaside restaurant game built from toy bricks (LEGO-like studs, chunky voxel shapes, bright saturated colours). The icon floats over a restaurant table and means "we are seated and ready to order".

BACKGROUND: perfectly flat solid pure magenta #FF00FF everywhere. No gradient, no floor, no shadows on the background, no frames, no cards behind the icons.

STYLE (all three):
- chunky 3D toy-brick look that matches a stud/voxel game world: built from small blocks, a few round studs where it makes sense
- soft studio lighting, slight top-left highlight
- thick dark ink outline (almost black) around the whole silhouette
- bright vivid saturated colours, never pastel, never realistic metal photo
- simple bold shapes that read at 40 pixels
- each icon centred in its third with wide empty magenta space around it, icons never touch
- absolutely NO letters, NO words, NO numbers anywhere
- do not use magenta or pink-purple close to #FF00FF inside the icons

LEFT TO RIGHT:
1. a chunky silver-white spoon and fork crossed in an X, handles bright orange with a stud on each handle end
2. a spoon and fork standing upright side by side, leaning slightly toward each other, light blue handles, a tiny white napkin tied around them with a red band
3. a round white plate seen at a slight angle, with a chunky spoon on its right and a fork on its left, plate rim in bright sea blue
```

## รูป 2: กรอบป้าย (ทำหลังผู้ใช้เลือกรูป 1)

ป้ายนี้ใช้ทุกที่ที่ลอยในโลก: เหนือโต๊ะ (ขอสั่ง หลอดความอดทน) เหนือหัวลูกค้า (รูปเมนูที่สั่ง) และของในตลาด (รูปของ + ตัวเลข)
แทน `<ICON>` ด้วยคำบรรยายไอคอนที่ผู้ใช้เลือกจากรูป 1 · ✅ รูป 1 ผู้ใช้เลือก C (2026-12-14) → `<ICON>` = `a round white plate with a bright sea-blue studded rim, seen at a slight angle, a chunky grey spoon on its right and a fork on its left`, แนบ `31-icon-C-cut.png`

```
Make ONE wide image, 1536x512: a row of 3 separate floating sign frames for a cheerful Thai seaside restaurant game built from toy bricks (LEGO-like studs, chunky voxel shapes, bright saturated colours). Every frame holds the same picture inside: <ICON>, plus a small bold number "3" in the bottom right corner (the number is the only character allowed).

BACKGROUND: perfectly flat solid pure magenta #FF00FF everywhere. No gradient, no floor, no shadows on the background.

STYLE (all three):
- seen straight on, landscape shape about 4:3, thick dark ink outline around the whole frame
- chunky 3D toy-brick look, soft studio lighting, slight top-left highlight
- bright vivid colours, never pastel, never grey
- the picture inside must stay big and clear: the frame border is thin compared with the picture
- each frame centred in its third with wide empty magenta space around it, frames never touch
- NO letters or words anywhere, only the one number "3"
- do not use magenta or pink-purple close to #FF00FF anywhere in the frames

LEFT TO RIGHT:
1. a flat toy brick tile: warm yellow plate with a row of round studs along the top edge only, cream inset panel where the picture sits
2. a little wooden sign board, warm light wood with darker wood edge, hanging from two short ropes at the top corners, like a beach shack sign
3. a round-cornered sea-blue bubble with a thick white inner rim and a short pointed tail at the bottom centre, like a toy speech bubble pointing down at the table
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรโผล่ → `Remove every letter. Pictures only (and the one number 3 in image 2).`
- พื้นหลังไม่เป็นสีม่วงชมพูเรียบ → `The background must be one flat colour #FF00FF, nothing else.`
- ดูเหมือนรูปถ่ายโลหะจริง → `Make it a chunky toy made of bricks, not realistic metal.`
