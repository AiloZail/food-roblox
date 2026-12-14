# 30 ไอคอนขอสั่งอาหาร (ตัวเลือก A/B/C)

ผู้ใช้ 2026-12-13: "การขอเมนูเราต้องเปลี่ยน icon" และ 2026-12-14: "รูปของการจดเมนูเราจะเปลี่ยนหน่อยอะมันไม่สวย" / "ให้ gemini เจนสิ"
รูปนี้ลอยเหนือโต๊ะตอนลูกค้านั่งแล้วรอให้เราไปรับออเดอร์ (`Icons` act `Order`, การ์ดแบบ A) ตอนนี้เป็นสมุดจดกับดินสอ
ร่างที่วาดด้วยโค้ดเก็บไว้ที่ `design/refs/ui/order-icon/order-compare.jpg` (ใช้ดูแนวทางเฉยๆ ไม่ได้เอาเข้าเกม)

วิธีใช้: สร้างใน **Gemini** 1 รูป → เซฟเป็น `design/refs/ui/order-icon/30-gemini.png` → ⏸️ ผู้ใช้เลือก A/B/C →
ตัดไอคอนด้วย `slice.py` + `key_flood.py` ของชุด Stud UI → ใส่เป็น `act_Order.png`

## Prompt

```
Make ONE wide image, 1536x512: a row of 3 separate game icons for a cheerful Thai seaside restaurant game. Each icon means "this table is ready to order, come take our order".

BACKGROUND: perfectly flat solid pure magenta #FF00FF everywhere. No gradient, no floor, no shadows on the background, no frames, no cards behind the icons.

STYLE (all three the same):
- glossy chunky 3D toy-like icon, soft studio lighting, slight top-left highlight
- thick dark ink outline (almost black) around the whole silhouette
- bright vivid saturated colours, never pastel
- simple bold shapes that read at 40 pixels
- each icon centred in its third with wide empty magenta space around it, icons never touch
- absolutely NO letters, NO words, NO numbers, NO question marks, anywhere
- no brick or stud texture
- do not use magenta or pink-purple close to #FF00FF inside the icons

LEFT TO RIGHT:
1. a white rounded speech bubble with a small tail at the bottom left, inside it a plate of grilled prawns on skewers
2. a small restaurant menu folder held open, cream pages with a red spine, small pictures of three seafood dishes on the pages (grilled prawns, a whole salt-crusted fish, stir-fried squid with rice), pictures only
3. a raised open hand waving to call a waiter, warm skin tone, two short blue motion lines beside it
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรหรือตัวเลขโผล่ → `Remove every letter and number. Pictures only.`
- พื้นหลังไม่เป็นสีม่วงชมพูเรียบ → `The background must be one flat colour #FF00FF, nothing else.`
