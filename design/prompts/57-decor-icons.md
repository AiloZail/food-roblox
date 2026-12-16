# 57 ไอคอนของแต่งบนป้ายราคา
สถานะ: ✅ ผู้ใช้เลือก A (2026-12-16, `refs/ui/decor-icon-ABC.webp`) → `design/mock/decor_icons.py` ตัด 18 ชิ้นจาก `refs/shop/decor-ABC.webp` เป็นสติกเกอร์ขอบครีม เส้นดำ → `assets/icons/item_Decor*.png` · เปลี่ยนเป็นภาพจากโมเดลเมื่อมีโมเดล stud · ใช้บนป้ายกระดาษเหลืองของรถเข็น (prompt 55, 56) และที่อื่นที่แสดง `item_Decor*`

ปัญหา: ไอคอนอุปกรณ์ (`assets/icons/item_*.png`) เป็นภาพ render จากโมเดล stud ขอบดำหนา แต่ของแต่ง 18 ชิ้น (prompt 52) ยังไม่มีโมเดล

| แบบ | คืออะไร | ได้เมื่อไหร่ |
|---|---|---|
| A | ตัดจากรูปที่อนุมัติแล้ว `refs/shop/decor-ABC.webp` ภาพวาดสีเหมือนเดิม เพิ่มขอบดำหนา | ทำได้ทันที |
| B | ภาพ stud 3D ขอบดำ แบบเดียวกับไอคอนอุปกรณ์ | ต้องรอเพื่อนสร้างโมเดลก่อน (ระหว่างรอใช้ A แทน) |
| C | ลายเส้นปากกาเมจิกดำบนกระดาษเหลือง ให้เหมือนคนขายวาดเองแบบตัวเลขราคา | ต้องสร้างรูป 18 ชิ้นใน Gemini |

แนบ `design/refs/ui/price-card-ingame.jpg`, `design/refs/shop/decor-ABC.webp`, `assets/icons/item_PlateSet.png` · เซฟ `design/refs/ui/decor-icon-ABC.webp`

```
Three versions, side by side and labelled only by position (left, middle, right), of the same small game sign: a torn piece of bright yellow cardboard on a thin bamboo skewer, exactly like the yellow price card in the first attached picture, with the number 60 written in thick black marker in its lower right corner. On each card draw the same thing, the coconut palm in a cut-down wooden barrel from the second attached picture, filling the upper left of the card.

Left card: the palm cut straight from the second attached picture, same painted colours and shading, with a thick dark outline around its shape, like a sticker.
Middle card: the palm as a chunky studded toy-brick 3D model with a thick dark outline, in exactly the same style as the third attached picture (a stack of plates).
Right card: the palm drawn by hand with the same thick black marker as the number, simple quick lines, no colour, as if the street seller drew it.

Below the three cards, show a second row with the same three styles for the glazed brown water jar with a wooden lid from the second attached picture, price 70.

Plain sandy background, soft daylight. No people, no writing, no letters, no logos. The only numbers are 60 and 70.
```
