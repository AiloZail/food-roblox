# 10 ป้ายจริงในฉาก แทนป้ายกระดาษลอย

ผู้ใช้ (2026-12-11) หลังลองป้ายกระดาษแบบ B: "รูปไม่ชัดและต้องมาใกล้ๆถึงจะเห็นนะ ขยายหน่อย" → ขยายแล้วก็ยัง "ต้องใกล้แบบจ้องเลยอะ" → "ให้มันเป็นป้ายแทนได้ไหมอะ"
แปลว่า: ข้อมูล (ของ จำนวน ราคา เวลารอ) ให้เป็น **ป้ายที่เป็นของจริงในฉาก** ปักหรือตั้งอยู่ข้างของ ใหญ่พอให้เห็นจากไกล ไม่ใช่กระดาษเล็กลอยอยู่
ยังต้องเป็นไปตามแบบ B (GDD ข้อ 4): บนจอมีแค่จุดเล็ง ไม่มีอะไรบังจอ ไม่มีตัวหนังสือ (ตัวเลขใช้ได้)

วิธีใช้: สร้างใน **Gemini** (ระดับการคิด "สูง") ทีละ prompt (A, B, C) แล้วเซฟเป็น `design/refs/ui/sign-A.png`, `-B.png`, `-C.png`
→ ⏸️ ผู้ใช้เลือกแบบเดียว → Claude ทำในเกมแล้วจับภาพมุมเล่นจริงให้ดูอีกรอบ

## ส่วนที่ใช้ร่วมกันทุกแบบ (วางไว้ต้น prompt ทุกครั้ง)

```
Concept screenshot of a Roblox game, 16:9, seen in first person from the player's eyes, standing about 6 metres away.
Scene: the garden and kitchen of a cheerful Thai seaside restaurant built from chunky LEGO-like stud blocks, warm morning light. In front: a row of six brown soil garden beds (chili, holy basil, lime). Behind them: a red barbecue grill, a blue fridge and a wooden serving hatch.
Each bed, the grill and the fridge has its own sign that shows, with a big clear picture, what it holds and a number: the chili bed shows a red chili, the fridge shows a shrimp and the number 3, the grill shows a grilled fish and a small clock with the number 12.
The signs must be big and clear enough to read from across the room, made of the same chunky stud blocks as the world, and they must not cover each other.
The only interface on the screen is a tiny white aim dot in the exact centre. No panels, no boxes, no floating icons.
Absolutely NO letters, NO words anywhere in the image (numbers are allowed). No logos.
```

## A: ป้ายไม้ปักดิน (แบบป้ายบอกชื่อผัก)

```
Sign style: each thing has a short wooden stake sign pushed into the ground or standing on the floor in front of it, like a garden plant marker, about knee to waist high. The board faces the player and has the picture painted on it in bright colours with a thick dark outline, and the number painted in white.
```

## B: กระดานชอล์กตั้งพื้น

```
Sign style: each thing has a small standing A-frame chalkboard next to it, like a street-food menu board, about waist high. The picture and the number are drawn in bright coloured chalk on the dark green board, with a wooden frame.
```

## C: ป้ายไม้แขวนบนเสา

```
Sign style: each thing has a small wooden sign hanging from a short post or hook above it, like a shop sign, at head height so it is easy to see over the beds and counters. The picture is painted big on the board with a thick dark outline, and the number is painted in white in the corner.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรโผล่ → `Remove every letter and word. Pictures and numbers only.`
- ป้ายเล็กเกินไป → `Make every sign twice as big so it reads from far away.`
- ป้ายซ้อนกัน → `Space the signs so none covers another.`
- ไม่ใช่มุมมองบุคคลที่ 1 → `Show it from the player's own eyes, no hands, no body visible.`
