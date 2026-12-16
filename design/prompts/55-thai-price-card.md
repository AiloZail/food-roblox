# 55 รถเข็นแผงเช้า + ป้ายราคาแบบไทย
สถานะ: ✅ ผู้ใช้เลือก A กระดาษเหลืองเสียบไม้ 2026-12-16 (`refs/ui/thai-price-ABC.webp`) อยู่ในเกมแล้ว (`refs/ui/price-card-ingame.jpg`) · ตัวแผงต้องขายหลายชิ้น → prompt 56 · ✅ ตัวแผง = B รถเข็นผ้าใบลายทาง (ผู้ใช้ 2026-12-16, `refs/ui/stall-sign-ABC.webp` แถวกลาง) · ผู้ใช้: "ของตกแต่งป้ายราคาอยากให้ออกไทยๆอะ" พร้อมรูปตลาดปลาที่มีป้ายราคากระดาษเหลืองเสียบบนของ (`refs/ui/price-cards-photo.webp` ใช้ดูไอเดียเท่านั้น)

คงไว้: ป้ายโปรกระดาษแดงแขวนมุม + ชอล์กสี (prompt 53) · ไม่มีตัวหนังสือ ตัวเลขราคาใช้ได้

| แบบ | ป้ายราคา |
|---|---|
| A | กระดาษลังสีเหลืองเขียนปากกาเมจิก เสียบไม้ไผ่ปักบนของ แบบตลาดสดไทย |
| B | ป้ายไม้ฉลุขอบลายไทย แขวนเชือกใต้ผ้าใบ รถปูผ้าขาวม้า |
| C | กระดานชอล์กเล็กในกรอบไม้สัก มีพวงมาลัยดอกมะลิกับธงกระดาษสีห้อยตามผ้าใบ |

แนบ `design/refs/ui/stall-sign-ABC.webp` และ `design/refs/shop/shop-ingame-1.jpg` · เซฟ `design/refs/ui/thai-price-ABC.webp`

```
A game asset concept sheet in exactly the same chunky studded toy-brick style as the attached pictures: blocky parts, visible round studs, warm honey and dark brown timber, terracotta red, cream, soft daylight. The market cart is the one in the middle row of the first attached picture: a small wooden two-wheeled cart with a red and cream striped cloth awning, the item for sale (a coconut palm in a pot) sitting on the cart. Keep that cart. Change only the price sign and the little decorations so the whole cart feels like a THAI morning market stall.

Three rows, one design per row, wide gaps, same 3/4 view from the front and slightly above, plain sandy background. Every row shows the same cart three times side by side: left, normal, price 70; middle, on sale, price 49, a red paper tag with a white down arrow hanging from the awning's left corner and a red burst drawn round the price; right, buy one get one free, price 40, a red paper tag with a white present hanging from the awning's left corner and a small green present with a plus beside the price.

Row A. THAI FRESH MARKET CARD: the price is written in thick black marker on a torn piece of bright yellow cardboard, stuck on a thin bamboo skewer pushed into the goods; a woven bamboo tray and a small plastic stool beside the wheel.
Row B. CARVED WOOD: a small teak board with a carved Thai flower border hangs on rope under the awning, the price painted in white; the cart is lined with a red and blue checked Thai loincloth fabric.
Row C. GARLANDS AND FLAGS: a small chalkboard in a teak frame on the cart; a jasmine flower garland with a red and gold tassel hangs from the awning, and a string of small coloured paper flags runs along its edge.

No people, no writing, no letters, no logos. The only numbers are 70, 49 and 40.
```

## ผลโมเดล
- 2026-12-16 โมเดล stud `models/pricecard.py` (ใน `shopfront.py`) ✅ ผู้ใช้ "ผ่าน" · ภาพ `refs/ui/price-card-model.png` และในเกม `refs/ui/price-card-ingame.jpg`
