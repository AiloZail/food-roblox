# 37 หยิบของจากตู้เย็นยังไง (ตัวเลือก A/B/C)

**คืออะไร:** ตอนนี้ "ตู้เย็น" ในเกมจริงเป็นลังกล่อง 8 ลังเรียงกัน กว้าง 14 x 7 แต่ละลังเป็นของ 1 อย่าง (กุ้ง ปลากะพง หมึก กะเพรา พริก มะนาว ข้าว เกลือ) มีป้ายรูปกับตัวเลขจำนวน · โมเดลตู้เย็นจริง (`Fridge` ตู้ 2 ประตู กว้าง 4 ลึก 5 กลวงมีของข้างใน) ใส่ที่หยิบของ 8 อย่างไม่พอ ต้องเลือกว่าจะหยิบของยังไง
**ทำไมต้องถาม:** เป็นเรื่องหน้าตาและความรู้สึก (กติกา `game-design`) และมีผลกับผังครัว (ครัวแบบ A 48 x 20 ผู้เล่นจัดเอง)
**ต้องคงไว้ทุกแบบ:** ไม่มีตัวหนังสือ (ตัวเลขจำนวนใช้ได้) · คลิกซ้ายอย่างเดียว · ของที่หยิบเข้ามือ แล้วเดินไปทำต่อ (แบบห้องทดลองกุ้งเผา) · ของ 8 อย่างเดิม

## 3 แบบ
- **A ตู้เดียว เปิดแล้วซูม:** คลิกตู้เย็นจริง ประตูเปิด กล้องซูมเข้าไปดูชั้นในตู้ (แบบจอซูมเตา) ของ 8 อย่างวางบนชั้นเป็นโมเดลจริง ชี้แล้วเรือง คลิกหยิบเข้ามือ กล้องกลับเอง · ข้อดี: ใช้ตู้เดียว กินที่น้อย เหมือนเตาและเขียงที่ซูมเหมือนกัน · ข้อเสีย: ต้องเดินไปตู้แล้วซูมทุกครั้ง ช้ากว่าเดิมนิดหนึ่ง
- **B แยกที่เก็บตามชนิด:** ของสด (กุ้ง ปลา หมึก) อยู่ในตู้เย็นจริง เปิดประตูค้างไว้ ชี้ของข้างในได้เลยไม่ต้องซูม ของแห้งและผัก (กะเพรา พริก มะนาว ในตะกร้า · ข้าวเป็นกระสอบ · เกลือเป็นโหล) อยู่บนชั้นไม้ข้างๆ แต่ละที่เก็บย้ายได้แยกกัน · ข้อดี: จัดผังมีผลจริง (วางตะกร้าพริกใกล้เตาผัดได้) ดูเป็นครัวจริง · ข้อเสีย: ของในจัดร้านเพิ่ม 3-4 ชิ้น
- **C ตู้แช่กระจกยาว:** ตู้แช่ประตูกระจกยาวแบบร้านข้างทาง (มีโมเดล `DrinkFridge` แนวเดียวกัน) เห็นของทั้ง 8 อย่างผ่านกระจก 2 ชั้น ชั้นละ 4 ชี้ของที่อยากได้แล้วคลิก ไม่ต้องซูม · ข้อดี: เร็วสุด เห็นทุกอย่างทีเดียว ใกล้แบบเดิมที่สุด · ข้อเสีย: กินที่ยาวเกือบเท่าเดิม ต้องทำโมเดลตู้ใหม่ (ยาวกว่า DrinkFridge)

## Prompt
แนบ 3 รูปใน Gemini หรือ ChatGPT (แชตใหม่):
- `design/refs/equipment/A-kitchen-starter.jpeg` (ตู้เย็นที่อนุมัติแล้ว แถว 4)
- `design/refs/equipment/W-street-restaurant.jpg` (ตู้แช่ร้านข้างทาง)
- `design/refs/equipment/ingame-W-baskets-v2.jpg` (ตะกร้าในเกม)

เซฟรูปที่ได้เป็น `design/refs/kitchen/fridge-pick-ABC.jpg`

```
Make ONE wide image, 3 columns side by side, left to right = option 1, option 2, option 3. Each column shows a different way for a cook to take ingredients from cold storage in a small Thai seaside restaurant kitchen. Same style as the attached pictures: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. Plain cream kitchen walls and a pale floor in every column.
The 8 ingredients in every column, each as a small chunky toy model: raw grey-blue prawns, a whole silver sea bass, a pale pink squid, a bunch of green holy basil, small red chillies, green limes, white rice, white salt.
In every column: on top, large, a first-person view from the cook standing at the storage, one ingredient glowing with a soft white outline as if pointed at; below it, smaller, a 3/4 view of the whole storage in the corner of the kitchen.
Column 1: the two-door blue-grey fridge from the first attached picture with both doors swung open, a close-up looking straight into it: three lit white shelves, every one of the 8 ingredients sitting on the shelves in its own small tray, the prawns glowing.
Column 2: the same two-door fridge with its doors open showing only the prawns, the sea bass and the squid on ice trays inside; next to it a low wooden shelf holding woven baskets of basil, chillies and limes, a small sack of rice and a glass jar of salt; the chilli basket glowing.
Column 3: a long low glass-door display chiller like the street restaurant in the second attached picture, about three times as wide as the fridge, two shelves seen through the glass, four ingredients per shelf in metal trays, the squid glowing.
Plain flat light background behind each scene, soft even light, wide empty space between columns. Pictures only: no text, no letters, no numbers, no labels, no logos, no price tags anywhere.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษร ตัวเลข ป้าย A B C → `Remove every letter, number and label. Pictures only.`
- ของปนกันจนดูไม่ออกว่าอะไร → `Make each of the 8 ingredients large and clearly separate, one per tray, easy to tell apart.`
- ไม่เป็นสไตล์ stud → `Make it a chunky toy made of bricks with round studs on top, like the attached pictures.`
- แบบ 3 ตู้สั้นเกิน → `The glass chiller in column 3 is long and low, about three times as wide as the fridge in column 1.`

## ผล (2026-12-15)
- **ผู้ใช้เลือก A ซูมในตู้** (ไม่ได้เจนรูป เลือกจากคำอธิบาย)
- ทำแล้ว: คลิกตู้ → กล้องลอยเหนือชั้นบนมองลงในตู้ ประตูและของประดับในตู้ซ่อน (เฉพาะเครื่องนี้) ตัวผู้เล่นซ่อน · ของที่มีในสต็อกวางบนชั้นเป็นโมเดลจริง 4 แถว x 2 (ของเตี้ยแถวบน ของสูงแถวล่าง) ด้านยาวหันออก · ชี้แล้วเรือง คลิกหยิบเข้ามือ ชั้นอัปเดตตามสต็อก · ออกเมื่อเดิน มือเต็ม 4 ถือของอื่น หรือตู้ว่าง
- โค้ด: `src/client/Ui/FridgeShelves.luau`, `KitchenController` (ซูมแยกตามชนิด Zoom="Fridge"), ค่าใน `KitchenLook` (`FridgeEye/Look/Cols/Rows/Slot/Z/CountOut/Inside`), เซิร์ฟเวอร์ `KitchenService:_fridgeTake`
- ทดสอบใน Play: คลิกเมาส์จริงหยิบ พริก กุ้ง เกลือ ปลา ข้าว ถูกชิ้น มือเต็มแล้วออกเอง ภาพ `fridge_zoom_10`
- ยังไม่ได้ดูด้วยตา: ตัวเลขจำนวนใต้ของ (BillboardGui) ภาพจาก MCP ไม่จับ GUI
- แก้ 2026-12-15: ตู้ว่างก็เปิดได้ (เดิมปุ่มจะขึ้นก็ต่อเมื่อมีของ ต้นวันเลยไม่มีอะไรบอกว่าตู้อยู่ไหน) เดินใกล้ตู้จะเรือง เปิดแล้วเห็นชั้นโล่ง = ต้องไปซื้อของ ภาพ `fridge_empty_zoom2`
- แก้ 2026-12-15 (ผู้ใช้: "ถ้ากดเกินตู้ก็จะออกเหมือนกัน"): ในซูมตู้ คลิกที่ไม่โดนของสักชิ้น (กดและปล่อยนอกของ) = ออกจากซูม · คลิกโดนของยังหยิบเหมือนเดิม · ซูมเตาไม่เปลี่ยน (แตะพลิก ลากหยิบ) · โค้ด `KitchenController` InputBegan/InputEnded · ทดสอบใน Play ด้วยคลิกเมาส์จริง (pack k1215s): คลิกพริก → มือ 1 ซูมยังอยู่ · คลิกที่ว่างขวาล่าง → ออก ชั้นหาย ปุ่มกลับมา ตัวไม่ถูกตรึง ไม่ได้หยิบอะไรเพิ่ม
- บอกว่าชี้อะไรอยู่ (2026-12-15, ผู้ใช้: "มันไม่มีอะไรบอกอะว่าเราชี้อะไรอยู่ เอาปุ่มได้ไหม"): ให้เลือก A ปุ่มมือลอยเหนือของ / B ตัวเลขจำนวนกลายเป็นปุ่ม / C แถวปุ่มล่างจอ → ผู้ใช้เลือก A แล้วเปลี่ยนใจหลายรอบ: "เอาเป็นปุ่มที่เราใช้อยู่ก็ได้ ... อยากให้มัน clean" → "ให้เอาเป็นจุดไง ไม่เอาป้ายเอาแค่ตัวเลข" → "ไม่เห็นมีจุดเลยจุดที่เอาไว้บอกเมาส์อะ" → "เอาไปชี้ค่อยโชว์เลขสิ"
  - **สาเหตุจริง:** เกมซ่อนลูกศรเมาส์ไว้ทั้งเกม (`MouseIconEnabled = false`) และจุดเล็งก็ซ่อนตอนกล้อง Scriptable พอซูมเลยไม่มีอะไรบอกเลยว่าเมาส์อยู่ไหน
  - **ที่ทำ (ใช้แบบสุดท้าย):** จุดเล็งเดิม (`CameraController` AimDot) วิ่งตามเมาส์เมื่อเมาส์ไม่ถูกล็อกกลางจอ (ซูมตู้และซูมเตา) กลับไปกลางจอเมื่อเดินปกติ · ตัวเลขจำนวนซ่อนไว้ โชว์เฉพาะของที่ชี้อยู่ · ของที่ชี้ยังเรืองเหมือนเดิม · ไม่มีป้ายไม้ ไม่มีไอคอนมือ (ไอคอนมือที่วาดลองดูคล้ายชูนิ้วกลาง ลบแล้ว)
  - ผู้ใช้: "การวางไม่ต้องเป็นระเบียบก็ได้นะ" → ของแต่ละชิ้นหมุนไม่เกิน 25 องศา เยื้องไม่เกิน 0.15 stud สุ่มตามช่อง (เปิดกี่ครั้งก็วางแบบเดิม) `KitchenLook.FridgeMess` ภาพ `fridge_mess_1`
  - ทดสอบใน Play ด้วยเมาส์จริง (pack k1215v ของ 8 อย่าง อย่างละ 3): จุดอยู่ตรงเมาส์ · ชี้พริก เลขโชว์แค่ของพริก (3) อีก 7 ซ่อน · ชี้ที่ว่าง ไม่มีเลข · คลิกพริก หยิบได้ (3→2) · คลิกที่ว่าง ออก จุดกลับกลางจอ · ไม่มี error
  - ผู้ใช้ดูเองแล้ว: "ชัดแล้ว" (2026-12-15) จุด 3 px เท่าเดิม
