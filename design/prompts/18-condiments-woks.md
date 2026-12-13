# Prompt 18: เครื่องปรุงไทย และกระทะ/เครื่องผัดแบบไทย (stud)

สถานะ: 📝 รอผู้ใช้เจนใน Gemini แล้วอนุมัติ · บันทึกรูปที่ `design/refs/equipment/` (X-condiments, Y-thai-woks)
ที่มา: ผู้ใช้ (2026-12-12) "model เรายังต้องทำเครื่องปรุง maggi น้ำปลา น้ำตาล อะไรพวกนี้อีก ... เครื่องปรุงทำอาหาร กระทะแบบทำอาหารของไทย ไปหาแนวๆนี้มาอีก"
ไม่ซ้ำกับของที่มีโมเดลแล้ว: ชุด Q (ชุดเครื่องปรุง 4 ถ้วยบนโต๊ะ ถ้วยน้ำจิ้ม) · R (ครก ราวแขวนตะหลิว ที่คีบ) · U (เตาอั้งโล่ กระทะสองหู หม้อดิน กระชอน กระบวยกะลา กาน้ำ) · W · เตาผัดตู้แดง `WokStove`
**ชุด X ใช้แทนแถว 3 ของชุด V** (ชั้นขวดน้ำปลา ซอส ซีอิ๊ว ไหปลาร้า น้ำตาลปึก กุ้งแห้ง) ถ้าเจน V ทีหลังให้ตัดแถว 3 ของ V ออก
บทเรียน: บรรยายรูปร่างกับสีแทนชื่อ · **ไม่มียี่ห้อ ไม่มีตัวหนังสือบนขวด** (ห้ามใช้ชื่อหรือฉลากจริง เช่น Maggi ภูเขาทอง ให้บรรยายเป็นขวดสีน้ำตาลฝาเหลือง หรือขวดฝาเขียวแทน) · กติกาเกม: ไม่มีตัวหนังสือในเกมเลย

วิธีใช้: Gemini (ระดับการคิด "สูง") **แชตใหม่ต่อชุด** แนบ `design/refs/equipment/U-thai-cookware.jpg` กับ `design/refs/equipment/Q-tableware.jpg` ทุกชุด → ⏸️ ผู้ใช้อนุมัติ → สร้างโมเดล

## ชุด X: เครื่องปรุงไทย (มุมเครื่องปรุงข้างเตาผัดร้านตามสั่ง)
ขวดซอสปรุงรสฝาเหลือง · ขวดซีอิ๊วฝาเขียว · ขวดน้ำปลาใส · ขวดซอสหอยนางรม · ขวดซีอิ๊วดำ · ขวดซอสพริก · ขวดน้ำมันพืช + ปี๊บน้ำมัน · โหลน้ำตาลทรายมีช้อน · โถเกลือ · ขวดพริกไทย · ถ้วยพริกป่น · ถ้วยพริกน้ำส้ม · กระปุกกะปิ · น้ำตาลปึก · ก้อนมะขามเปียก · ถาดสแตนเลสหลายช่องใส่เครื่องปรุงพร้อมช้อน

**รอบ 1 (2026-12-12):** `refs/kitchen/X-condiments.jpg` ✅ ผู้ใช้อนุมัติ 2026-12-12 ("X ผ่าน") แต่พอเห็นในเกมขอทำใหม่ให้เหมือนของไทยจริง → ใช้รอบ 2 ด้านล่าง · ในขวดมีน้ำสีต่างกัน เป็นของเครื่องปรุงเอง ไม่ใช่อาหาร และเป็นวิธีเดียวที่ผู้เล่นจะแยกน้ำปลา ซีอิ๊ว และซอสออกจากกันได้โดยไม่มีฉลาก · ตอนสร้างโมเดลให้แยกน้ำในขวดเป็นชิ้นของตัวเอง (ลดลงตอนเท) · **สร้างแล้ว** `models/thaicondiments.py` 17 Kind ภาพในเกม `refs/kitchen/ingame-X-*.jpg`
```
A game asset concept sheet of Thai cooking seasonings for a cozy Roblox Thai seaside street-food restaurant, matching the colours and stud style of the attached pictures. Every bottle and jar is plain with no label. Row 1, sauce bottles: a tall slim dark brown bottle with a yellow cap and a small pouring spout; a squat clear bottle of brown soy seasoning with a green cap; a tall clear bottle of golden-amber fish sauce with a red cap; a short dark brown bottle of thick oyster sauce with a black cap; a bottle of very dark sweet soy sauce; and a tall clear plastic squeeze bottle of bright red-orange chilli sauce. Row 2, oil, sugar and salt: a tall clear plastic bottle of yellow cooking oil with a handle; a square silver metal oil tin with a round cap; a clear glass jar of white sugar with a spoon sticking out; a small white pot of coarse salt; a small round shaker of white pepper; and a stack of round brown palm-sugar cakes on a little plate. Row 3, small bowls and pastes: a small bowl of red dried chilli flakes with a tiny spoon; a small glass bowl of sliced green chillies in clear vinegar; a small clay pot of dark purple shrimp paste; a dark brown block of tamarind paste wrapped in a banana leaf; and a long rectangular stainless steel tray with eight small square compartments holding sugar, salt, chilli flakes, chopped garlic, chopped spring onion, sliced chillies, oil and dark sauce, each with a little steel spoon. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no logos, no brand names, no people.
```

## ชุด X รอบ 2: เครื่องปรุงแบบที่ครัวไทยใช้จริง (ใช้รอบนี้แทนรอบ 1)
ผู้ใช้ (2026-12-12) หลังเห็นโมเดลรอบ 1 ในเกม: "เราไม่รู้อะว่าแต่ละอันคืออะไรในเทียบกับของจริงอะบางอันสีไม่เหมือน" → "เราต้องใช้ model ที่คนไหนใช้มาเป็น model สิแก้ prompt ใหม่ให้เทียบกับของไทยอะ"
ปัญหาของรอบ 1: prompt บรรยายเป็นขวดทั่วไป (ขวดฝาเหลือง ขวดฝาเขียว) ไม่ได้อิงขวดที่คนไทยเห็นทุกวัน คนดูจึงเดาไม่ออกว่าขวดไหนคืออะไร
รอบนี้: **อิงรูปทรง สีฝา และสีแถบฉลากของของจริงที่ครัวไทยใช้** แต่ **แถบฉลากเป็นสีเรียบ ไม่มีตัวหนังสือ ไม่มีโลโก้** (กติกาเกม) ชื่อยี่ห้อมีแค่ในตารางนี้ให้คนอ่าน ห้ามใส่ใน prompt
ข้อมูลอ้างอิง (ค้น 2026-12-12): ซอสปรุงรสที่คนไทยหมายถึงส่วนใหญ่คือขวดฝาเขียว · น้ำปลาที่แนะนำกันคือตราปลาหมึกหรือทิพรส · ซีอิ๊วขาวและซีอิ๊วดำนิยมเด็กสมบูรณ์ ซีอิ๊วขาวฉลากเหลือง · ซอสหอยนางรมแม่ครัว · ซอสพริกศรีราชาพานิช · พวงเครื่องปรุงก๋วยเตี๋ยวมีน้ำตาล น้ำปลา พริกป่น และพริกน้ำส้ม (มีโมเดลแล้ว `CondimentSet` ชุด Q ไม่ต้องเจนซ้ำ)
สีฝาและสีแถบฉลากในตารางคือแบบที่เราเลือกให้แยกกันออก ยังไม่ได้เทียบกับขวดจริงทีละขวด ถ้าผู้ใช้เห็นว่าไม่เหมือน ให้แก้ตามที่ผู้ใช้บอก

| # | ของไทย | ของจริงที่อิง (ไว้ให้คนอ่านเท่านั้น) | รูปทรงในรูป |
|---|---|---|---|
| 1 | ซอสปรุงรสฝาเขียว | ขวดซอสปรุงรสฝาเขียวที่มีทุกบ้าน | ขวดแก้วกลมสูง คอยาว น้ำสีน้ำตาลเข้ม ฝาเขียว แถบฉลากเหลืองเรียบ |
| 2 | ซอสปรุงรสฝาเหลือง | ขวดทรงเหลี่ยมฝาเหลืองจุกแดงแบบแม็กกี้ | ขวดแก้วเหลี่ยมไหล่ลาด สีน้ำตาลเข้มเกือบดำ ฝาเหลือง จุกรินสีแดง |
| 3 | น้ำปลา | ขวดพลาสติกใสใหญ่แบบน้ำปลาร้านตามสั่ง | ขวดใสสูงมีเอวคอด น้ำสีส้มอำพันใส ฝาแดง แถบฉลากขาวเรียบ |
| 4 | ซีอิ๊วขาว | ขวดแก้วกลมแบบเด็กสมบูรณ์ | ขวดแก้วกลมสูง น้ำสีน้ำตาลอ่อนแดง ฝาขาว แถบฉลากเหลืองเรียบ |
| 5 | ซีอิ๊วดำ | ขวดแก้วแบบเดียวกัน | ขวดแก้วกลมสูง น้ำดำข้น ฝาดำ แถบฉลากน้ำตาลเรียบ |
| 6 | ซอสหอยนางรม | ขวดแก้วอ้วนแบบแม่ครัว | ขวดแก้วอ้วนไหล่กว้าง น้ำน้ำตาลเข้มข้น ฝาแดง แถบฉลากขาว-แดงเรียบ |
| 7 | ซอสพริกศรีราชา | ขวดแก้วคอยาวแบบซอสพริกศรีราชา | ขวดแก้วคอยาว น้ำสีส้มแดงข้น ฝาเขียว แถบฉลากขาวเรียบ |
| 8 | น้ำมันพืช | ขวดพลาสติก 1 ลิตรมีเอวจับ | ขวดใสมีเอว น้ำมันสีเหลืองทองอ่อน ฝาแดง |
| 9 | ปี๊บน้ำมัน | ปี๊บสังกะสี 13.75 กก. | ปี๊บเหลี่ยมสูงสีเงิน ฝาเกลียวกลมเล็กตรงมุม หูหิ้วลวดบนฝา |
| 10 | ผงชูรส | ขวดพลาสติกเขย่าผงชูรส | ขวดพลาสติกใสเตี้ย ผลึกขาวเป็นเม็ดยาว ฝาแดงมีรู |
| 11 | น้ำตาลทราย | โหลพลาสติกใสร้านก๋วยเตี๋ยว | โหลใสฝาเปิด น้ำตาลขาว ช้อนสแตนเลสปักอยู่ |
| 12 | เกลือป่น | กระปุกพลาสติก | กระปุกพลาสติกขาวขุ่นฝาฟ้า เกลือขาวละเอียด |
| 13 | พริกไทยป่น | ขวดแก้วเล็กฝาโลหะมีรู | ขวดแก้วเล็ก ผงสีเทาครีม ฝาเงินมีรู |
| 14 | น้ำตาลปี๊บ | น้ำตาลปึกเป็นก้อนกลมแบน | ก้อนกลมแบนสีน้ำตาลทองซ้อนในจานพลาสติก |
| 15 | กะปิ | กระปุกพลาสติกกะปิ | กระปุกเตี้ยฝาเปิด กะปิสีม่วงน้ำตาลเนียน |
| 16 | มะขามเปียก | มะขามเปียกห่อถุงพลาสติกใส | ก้อนเหลี่ยมสีน้ำตาลเข้มมีเมล็ดและเส้นใย ห่อพลาสติกใสมัดยาง |
| 17 | ถาดเครื่องปรุงข้างเตา | กล่องสแตนเลสหลายหลุมร้านตามสั่ง | ถาดสแตนเลสยาวมีหลุมกลม 6 หลุม: น้ำตาล ผงชูรส ผงปรุงรส พริกป่น กระเทียมสับ น้ำมัน แต่ละหลุมมีช้อน |

**ผลรอบ 2 (2026-12-12): ไม่ผ่าน** `refs/kitchen/X2-condiments-thai-ไม่ผ่าน.jpg` · ผู้ใช้: "ยังไม่ผ่านอะ" (ยังไม่ได้บอกว่าผิดตรงไหน) · ย้ายงานนี้ไป session ใหม่

วิธีใช้: Gemini (ระดับการคิด "สูง") แชตใหม่ **แนบ `design/refs/kitchen/X-condiments.jpg` (รอบ 1 สไตล์ที่ผ่านแล้ว)** แล้ววาง prompt ด้านล่าง · เซฟเป็น `design/refs/kitchen/X2-condiments-thai.jpg` → ⏸️ ผู้ใช้อนุมัติ → Claude แก้ `models/thaicondiments.py` ตามรูปใหม่ แล้วทำภาพเทียบรูปกับโมเดลในเกมพร้อมชื่อไทยทุกชิ้น
```
A game asset concept sheet of the everyday seasonings found in every Thai street-food kitchen, in the same chunky stud toy-brick style as the attached picture, but each item must look like the real bottle or jar that Thai people use at home, so a Thai person recognises it at a glance. Every label is a plain solid colour band only: no text, no letters, no numbers, no logos, no pictures on any label. Row 1, sauce bottles: (1) a tall round glass bottle with a long neck, dark brown seasoning sauce, a green plastic cap and a plain yellow label band; (2) a square-shouldered dark brown glass bottle of seasoning sauce with a yellow cap and a small red pouring tip; (3) a tall clear plastic bottle with a pinched waist, full of clear orange-amber fish sauce, a red cap and a plain white label band; (4) a tall round glass bottle of light reddish-brown thin soy sauce with a white cap and a plain yellow label band; (5) the same tall round bottle full of thick black soy sauce with a black cap and a plain brown label band; (6) a chubby wide-shouldered glass bottle of thick dark brown oyster sauce with a red cap and a plain white and red label band. Row 2: (7) a long-necked glass bottle of thick orange-red sriracha chilli sauce with a green cap and a plain white label band; (8) a one-litre clear plastic bottle with a grip waist, full of pale golden cooking oil, red cap; (9) a tall square silver tin of cooking oil with a small round screw cap in one corner and a thin wire handle on top; (10) a short clear plastic shaker of long white seasoning crystals with a red cap with holes; (11) a clear plastic jar of white sugar with a steel spoon standing in it; (12) a small cloudy white plastic tub of fine salt with a light blue lid; (13) a small glass shaker of grey-cream ground pepper with a silver cap with holes. Row 3: (14) round flat golden-brown palm sugar cakes stacked on a small plastic plate; (15) a short open plastic tub of smooth purple-brown shrimp paste; (16) a dark brown block of wet tamarind pulp with seeds and fibres, wrapped in clear plastic and tied with a rubber band; (17) a long stainless steel tray with six round cups holding white sugar, white seasoning crystals, light brown seasoning powder, red chilli flakes, chopped garlic and oil, each cup with a small steel spoon. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded colours, Roblox game asset; liquids show through clear glass or plastic. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no people.
```

## ชุด Y: กระทะและเครื่องผัด/ทอด/ต้มแบบไทย (อุปกรณ์เปล่า)
กระทะเหล็กด้ามยาวกับตะหลิว · กระทะทอดน้ำมันท่วมพร้อมตะแกรงพักน้ำมัน · กระทะทองเหลือง (กวนขนม) · กระทะขนมครกหลุม · หม้อไฟปล่อง (ต้มยำ) · กระทะหมูกระทะบนเตาถ่าน · เตาแก๊สหัวฟู่กับถังแก๊สแดง · หม้อก๋วยเตี๋ยวแบ่งช่องกับตะกร้อลวกเส้น · กระทะแบนทำโรตี

**รอบ 1 ไม่ผ่าน (2026-12-12):** `refs/kitchen/Y-woks-v1-ไม่ผ่าน-มีอาหารในอุปกรณ์.jpg` · ผู้ใช้: "เราเอาแค่อุปกรณ์ไม่ใช่หรอทำไมมีอาหารอยู่ในแต่ละอย่างอะ อย่าลืมนะเราต้องมีมินิเกมในการทำอาหารอีกนะ" · ความผิดอยู่ที่ prompt รอบ 1 ของ Claude เองที่ใส่ของทอด ต้มยำ หมู แป้ง และโรตีลงในอุปกรณ์
**กติกาจากรอบนี้:** อุปกรณ์ทำอาหารต้องว่างเสมอ เพราะมินิเกมทำอาหาร (GDD ข้อ 6: หั่น พลิก ผัด กล้องซูมเข้าที่อุปกรณ์) จะใส่วัตถุดิบ (`refs/food/H-ingredients.jpeg`) ลงไปแล้วเปลี่ยนเป็นอาหาร (`refs/food/G-dishes.jpeg`) เป็นโมเดลแยกกัน · ตอนสร้างโมเดลให้ทำกระดูกที่มินิเกมต้องขยับ เช่น กระทะเขย่า ตะหลิวผัด ตะแกรงยก ฝาหม้อเปิด ตะกร้อจุ่มขึ้นลง ไฟเตาแก๊สพุ่ง

```
A game asset concept sheet of traditional Thai frying, cooking and street-food pans for a cozy Roblox Thai seaside street-food restaurant, matching the colours and stud style of the attached pictures. IMPORTANT: every pan, pot and stove is EMPTY and clean, ready to cook: no food, no oil, no soup, no batter, no meat, no bread inside or on top of anything. Row 1, woks: an empty black carbon-steel wok with one long wooden handle, with a flat steel wok spatula resting inside it; an empty deep black frying wok with a half-moon wire draining rack hooked on its rim; an empty wide shiny golden brass wok with two small handles and a wooden paddle; and an empty round black cast-iron pan with many small round half-sphere cups. Row 2, pots and grills: an empty round aluminium hot pot with a chimney in the middle and its lid beside it; an empty domed black grill pan with slots and a gutter around the rim, sitting on a small clay charcoal stove with glowing coals; a low round black gas burner with a strong blue flame ring, connected by a red hose to a short red gas tank; and a tall square stainless steel noodle boiler with three round holes, with empty long-handled wire noodle baskets sticking out of them. Row 3: an empty wide flat round black griddle pan on a small stand. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Every item in 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no letters, no labels, no logos, no brand names, no people.
```

## ถ้าผลออกมาไม่ดี
- ยังมีอาหารในอุปกรณ์ → `Remove all food, oil, soup and batter: every pan and pot is empty and clean.`
- มีตัวอักษร ฉลาก หรือยี่ห้อบนขวด → `Remove every letter, word, label and logo; every bottle is plain glass or plastic with a coloured cap.`
- ขวดหน้าตาเหมือนกันหมด → `Make each bottle a different shape and height, as described.`
- มีตัวหนังสือบนฉลาก → `Make every label a plain solid colour band with nothing written or drawn on it.`
- ไม่เป็น stud → `Build every item from small stepped toy bricks with round studs on top, like the attached pictures.`
- ของเล็กเกินหรือซ้อนกัน → `Space the items apart in a clean grid; draw each item big enough to fill its cell.`
- กระทะขนมครกหรือหม้อไฟไม่เป็นแบบไทย → บรรยายเพิ่ม เช่น `the hot pot is a ring-shaped pot around a central chimney where charcoal burns`
