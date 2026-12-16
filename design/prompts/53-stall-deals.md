# 53 ป้ายโปรที่แผงตอนเช้า: ลดราคา / ซื้อแล้วแถม
สถานะ: ✅ ผู้ใช้เลือก "A+B" และเปลี่ยนป้ายเป็นกระดานไม้ตั้งพื้นแบบในรูป 2026-12-16 (`refs/ui/deals-ABC.webp`) · อยู่ในเกมแล้ว: ป้ายกระดาษแดงมุมซ้ายบน + ชอล์กแดงรอบราคา / ของขวัญชอล์กเขียว (`design/mock/deal_icons.py`, `World.chalk`, `World.setDeal`, `Card.deal`) · กติกาทำแล้ว (ผู้ใช้ 2026-12-16 "โปรโมชั่นแบบลดราคาซื้อแล้วแถม ... ติดป้าย sale แต่มันอาจจะแพงหรือราคาเท่าเดิมก็ได้")

กติกา (`GameConfig.Promo`, ร่าง): ทุกเช้าแต่ละช่องสุ่ม ไม่มีโปร 60 · ลดจริง 30% 20 · ซื้อแล้วแถมของแต่ง 1 ชิ้น 10 · ป้ายลดหลอก (ราคาเท่าเดิมหรือแพงขึ้น 20%) 10
ป้ายมีแค่ 2 แบบ: **ลดราคา** (จริงและหลอกใช้ป้ายเดียวกัน ต้องจำราคาเอง) และ **แถม** · ไม่มีตัวหนังสือ ตัวเลขราคาใช้ได้

แนบ `design/refs/ui/ingame-chalk-forecast.jpg` (กระดานชอล์กในเกม) · เซฟ `design/refs/ui/deals-ABC.webp`

```
A game UI concept sheet in the same chunky studded toy-brick style as the attached in-game picture of a small black chalkboard sign with a wooden frame. Three rows, one design per row, wide gaps, plain light background. Every row shows the same small chalkboard price sign of a morning market stall three times, side by side: left, a normal sign with a drawn picture of a coconut palm in a pot and the price 70 in white chalk numbers; middle, the same sign marked as ON SALE with the price 49; right, the same sign marked as BUY ONE GET ONE FREE with the price 40. The sale and the free-gift marks must be understood at a glance from a few metres away by anyone in any country, and must be clearly different from each other.

Row A. PAPER TAGS: a red paper tag tied with string to the top corner of the frame; on the sale sign it shows a thick white arrow pointing down, on the gift sign a small wrapped present with a ribbon.
Row B. CHALK DOODLES: drawn in coloured chalk right on the board; the sale sign has a red spiky burst behind the price with a down arrow, the gift sign has a green present doodle with a plus mark beside the picture.
Row C. WOODEN PLANKS: a short painted plank nailed diagonally across the top of the frame; red with a white down arrow for the sale, green with a white wrapped present for the gift.

No writing, no letters, no percent signs, no currency symbols, no logos. The only numbers are 70, 49 and 40.
```
