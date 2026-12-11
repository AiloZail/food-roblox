# 08 ไอคอนการกระทำ (การ์ด A ไม่มีตัวหนังสือ)

ใช้กับการ์ดแบบ A ที่ผู้ใช้เลือก (`design/refs/ui/icons-A.jpg`, GDD ข้อ 4) แทนไอคอนที่ Claude วาดเองด้วยโค้ด
ไอคอน "ของ" (กุ้ง เตา โต๊ะ ลูกค้า) ยังใช้ภาพจากโมเดล stud ที่อนุมัติแล้ว ไม่ต้องสร้างใหม่ เพราะตรงกับของในเกมพอดี

วิธีใช้: สร้างใน **Gemini** (ระดับการคิด "สูง") 1 รูป → เซฟเป็น `design/refs/ui/icons/08-actions-sheet.png`
→ Claude ตัดเป็น 16 ไอคอนด้วย `slice.py` + `key_flood.py` ของชุด Stud UI → ⏸️ ผู้ใช้อนุมัติ → ใส่ในเกม

## Prompt

```
Make ONE square image, 1024x1024: a 4x4 grid of 16 separate game icons for a cheerful Thai seaside restaurant game.

BACKGROUND: perfectly flat solid pure magenta #FF00FF everywhere. No gradient, no floor, no shadows on the background, no grid lines, no frames, no cards behind the icons.

STYLE (every icon the same):
- glossy chunky 3D toy-like icon, soft studio lighting, slight top-left highlight
- thick dark ink outline (almost black) around the whole silhouette
- bright vivid saturated colours, never pastel
- simple bold shapes that read at 40 pixels
- each icon centred in its cell with empty magenta space around it, icons never touch each other
- absolutely NO letters, NO words, NO numbers, NO symbols that are letters, anywhere
- no brick or stud texture on the icons
- do not use magenta or pink-purple close to #FF00FF inside the icons

ORDER (left to right, top to bottom):
Row 1:
1. one big shiny gold coin, plain face with a raised rim (buy)
2. fat green arrow pointing straight up (pick up)
3. fat orange arrow pointing straight down (put down)
4. silver serving tray with a dome cover, steam curls on top (serve)
Row 2:
5. red round badge with a thick white X (not allowed)
6. small wooden restaurant chair seen at an angle (sit here)
7. small order notepad with a red top band, grey scribble lines only, a yellow pencil leaning on it (take an order)
8. green round badge with a thick white check mark (ready)
Row 3:
9. red stopwatch with a white face and one blue hand, no digits (wait)
10. red wicker harvest basket with a handle, a few green leaves peeking out (harvest)
11. green metal watering can pouring three water drops (water)
12. tiny green seedling with two round leaves growing from a brown soil mound (plant)
Row 4:
13. four purple arrows pointing up, down, left and right from a round centre (move furniture)
14. grey metal kitchen trash bin with a lid (throw away)
15. gold trophy cup with a small star on the front (food critic)
16. a small stack of three gold coins (money)
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรหรือตัวเลขโผล่ → สั่งซ้ำพร้อมบรรทัด `Remove every letter and number. Pictures only.`
- พื้นหลังไม่เป็นสีม่วงชมพูเรียบ → `The background must be one flat colour #FF00FF, nothing else.`
- ไอคอนติดกัน → `Leave a wide empty gap between every icon.`
