# 58 ป้ายราคาบอกให้ชัด: ราคาเป็นเงิน และของชิ้นนี้ทำอะไร
สถานะ: ✅ ผู้ใช้เลือกแบบ 2 (2026-12-16, `refs/ui/stall-info-ABC.webp`) → `Ui/InfoCard`, ใช้คลิกอย่างเดียว ไม่มีปุ่มคีย์บอร์ด (ผู้ใช้) · ผู้ใช้: "40 นี่ 40 อะไรบอกให้ชัดหน่อย" และอยากกดอ่านคุณสมบัติได้

ข้อมูลที่ต้องโชว์ (ไม่มีตัวหนังสือ มีแค่รูปกับตัวเลข ระบบเดิม `Core/CardFacts` ทำไว้ให้การ์ดแล้ว เอามาใช้ซ้ำได้):
- อุปกรณ์: ได้อะไรเพิ่ม เช่น ถาด +1 จาน, มีดคม ทำเร็วขึ้น +10%
- ของแต่ง: ลูกค้าให้ทิปเพิ่ม +2% ต่อชิ้น (`Decor.TipPerPiece`)

| แบบ | ราคา | คุณสมบัติ |
|---|---|---|
| A | วาดเหรียญด้วยปากกาเมจิกหน้าตัวเลขบนป้าย | มองที่ของ ป้ายกระดาษเล็กลอยขึ้นเหนือป้ายราคา บอกคุณสมบัติ แล้วกด E ซื้อ |
| B | เหรียญทองเล็กๆ ติดหน้าตัวเลข | กด E ค้างไว้ = ซื้อ · กด Q หรือแตะ = เปิดการ์ดใหญ่กลางจอ แบบหน้าเลือกการ์ด พร้อมป้ายคุณสมบัติด้านล่าง |
| C | วาดเหรียญหน้าตัวเลข | ปุ่ม E ที่เด้งขึ้นมาขยายเป็นป้ายกระดาษใหญ่ บอกรูปของ คุณสมบัติ และราคาในป้ายเดียว |

แนบ `design/refs/ui/decor-icons-ingame.jpg`, `design/refs/ui/ingame-B-tag.jpg`, `design/refs/ui/cards-ABC.webp` · เซฟ `design/refs/ui/stall-info-ABC.webp`

```
Three versions (A, B, C as small corner numbers 1, 2, 3 only, no letters) of the same moment in a chunky studded toy-brick Roblox game, matching the first attached in-game picture: a wooden market cart with yellow torn-cardboard price cards on bamboo skewers, each card showing a sticker picture of the thing for sale and its price in thick black marker. The player stands in front of the cart looking at a hanging mobile of woven palm-leaf fish, price 50. Nothing in the picture may contain words or letters; only pictures, arrows, plus signs, percent signs and numbers.

Version 1: on the price card, a small coin is drawn in black marker just left of the number 50. Above the card floats a small cream paper tag with a dark outline, like the paper tag in the second attached picture, showing a gold coin with a small heart and "+2%". Below it, the round keyboard key E.

Version 2: on the price card, a tiny shiny gold coin sticker sits just left of the number 50. The screen behind is dimmed and in the middle stands one big game card, like the cards in the third attached picture, with the fish mobile picture on it, a gold coin and 50 on its bottom band, and under the card a cream paper strip showing a gold coin with a small heart and "+2%".

Version 3: on the price card, a small coin is drawn in black marker just left of the number 50. In front of the card pops up one bigger cream paper sign with a dark outline: the fish mobile picture on the left, a gold coin with a small heart and "+2%" in the middle, and a gold coin with 50 on the right, with the round keyboard key E under the sign.

Same camera, same cart, same daylight in all three. Bright cheerful colours.
```
