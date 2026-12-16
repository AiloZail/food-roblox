# 56 รถเข็นคันยาวของแผงตอนเช้า
สถานะ: ✅ รูปได้แล้ว 2026-12-16 ("ต้อง stud ด้วยนะ") → โมเดล stud `models/longcart.py` อยู่ในเกมแล้ว · ✅ ผู้ใช้ 2026-12-16: "มันขายได้แค่ชิ้นเดียวเองอะ คือมันต้องทำหลายๆอย่างอะ" → เลือก A รถเข็นคันยาวคันเดียว ขายได้หลายชิ้น · ✅ ป้ายราคา = A กระดาษลังเหลืองเขียนเมจิกเสียบไม้ไผ่ (`refs/ui/thai-price-ABC.webp` แถวบน) · ตัวรถมาจาก `refs/ui/stall-sign-ABC.webp` แถวกลาง

ขนาด: วางของได้ 4 ช่องเรียงกัน (อุปกรณ์ 2 + ของแต่ง 2, `GameConfig.Shop.StallSlots` + `Decor.StallSlots`) และต่อให้ยาวขึ้นได้ถ้าเพิ่มช่อง · ช่องละกว้าง ~4 studs

แนบ `design/refs/ui/thai-price-ABC.webp` และ `design/refs/shop/shop-ingame-1.jpg` · เซฟ `design/refs/ui/long-cart.webp`

```
A game asset concept sheet in exactly the same chunky studded toy-brick style as the attached pictures: blocky parts, visible round studs, warm honey and dark brown timber, terracotta red, cream, soft daylight. Draw ONE long wooden Thai morning market cart, based on the cart in the top row of the first attached picture but about four times as long: four wooden wheels, a long flat wooden top, one long red and cream striped cloth awning on several poles, handles at one end. A small red plastic stool and a woven bamboo tray beside it.

On the cart stand four different things for sale in a row, each in its own space with a little gap between: a stack of white plates, a small charcoal grill, a coconut palm in a pot, a glazed brown water jar. In front of each one, a torn piece of bright yellow cardboard on a thin bamboo skewer shows its price in thick black marker: 40, 60, 70, 49. The 49 has a red burst drawn round it and a red paper tag with a white down arrow hangs from the awning above it. The 40 has a small green present with a plus drawn beside it and a red paper tag with a white present hangs above it.

Show the cart twice: big in a 3/4 view from the front and slightly above, and small straight from the front. Plain sandy background. No people, no writing, no letters, no logos. The only numbers are 40, 60, 70 and 49.
```

## ตรวจรูป (2026-12-16, `refs/ui/long-cart.webp`)
| ต้องมี | ในรูป |
|---|---|
| รถเข็นคันเดียว ยาว ~4 เท่า ล้อ 4 | ✅ |
| ผ้าใบลายแดงครีมผืนยาว เสาหลายต้น มือจับปลายข้างเดียว | ✅ |
| ของ 4 อย่างเรียง มีช่องว่าง | ✅ จานซ้อน เตาถ่าน มะพร้าว โอ่ง |
| ป้ายเหลืองเสียบไม้ 40 60 70 49 | ✅ |
| ป้ายแดงลดราคาแขวนเหนือ 49 / ป้ายแดงแถมเหนือ 40 | ✅ แต่ป้ายแถมไปอยู่ที่เสาหัวรถ ไม่ได้อยู่เหนือ 40 ตรงๆ |
| เก้าอี้แดง กระด้ง | ✅ |
| สไตล์ stud | ❌ เป็นภาพวาด (ใช้รูปทรงและสี แล้วสร้างเป็น stud แบบของเพื่อน) |

## ผลโมเดล (2026-12-16)
- `models/longcart.py` ใน `shopfront.py` (กรอบ ผ้าใบ และล้อเหมือนแผงของเพื่อน) · ภาพ `refs/ui/long-cart-model.png` · ในเกม `refs/ui/long-cart-ingame.jpg`, `long-cart-wheel.jpg`
- ของบนรถไม่ได้อยู่ในโมเดล: ป้ายราคาของแต่ละช่องปักบนพื้นรถ (`Layout.ShopRow.CardFoot`) · ยังไม่มีโมเดลของที่ขายวางบนรถ (ในรูปมีจาน เตา ต้นไม้ โอ่ง) ป้ายแสดงเป็นรูปไอคอนแทน
- texture ซ้อน: สคริปต์เช็กหน้าที่อยู่ระนาบเดียวกันเหลือ 0 (ล้อใช้ `cart_wheel` ขอบหนาสลับกัน เก้าอี้ใช้ `cart_stool` แผ่นนั่งคนละระดับ) · fps 60 ทั้งมีและไม่มีรถ เฟรมแย่สุด 21 ms เทียบกับ 20 ms
- รอบ 2 (2026-12-16) ผู้ใช้: "หลังคาอะมันดูแปลกๆ ความสวยไม่ค่อยมีไม่ค่อยเหมือน" → `cart_awning` ใหม่ (ไม่ใช้ `awning()` ของแผงเพื่อน): ผ้าเกือบแบนวางบนโครงไม้ คานไม้น้ำผึ้งด้านบน ระบายโค้ง 3 ขั้นติดขอบหน้าไม่มีช่องว่าง ผ้าพับลงปิดหัวท้าย เสาแค่ 4 มุม ล้อใหญ่ขึ้น (r 0.38) · เช็ก texture ซ้อนอีกรอบ เจอผ้าหัวท้ายทับขอบหลังคา แก้แล้ว · ภาพ `refs/ui/long-cart-eye.jpg`
- ✅ ผู้ใช้ "ผ่าน" (2026-12-16) รถเข็นคันยาวพร้อมหลังคารอบ 2
