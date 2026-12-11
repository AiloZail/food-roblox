# Prompt 03: อุปกรณ์ทั้งหมดแบบ stud (แยกชิ้น ขึ้น stand ก่อน ยังไม่ลงน้ำ)

ผู้ใช้ (2026-12-09): "อย่าลืมเรื่องอุปกรณ์ต่างๆ เราทำเป็น stand ดูว่ามีอุปกรณ์อะไรบ้าง ยังไม่ต้องเอาลงน้ำ แค่ดูว่ามีอุปกรณ์อะไรบ้างนะ แยกชิ้น"
สถานะ: ✅ ผู้ใช้อนุมัติรูป A–D (2026-12-09 "อนุมัติทั้งหมด") ยกเว้นกระดิ่งต้องสั่งใหม่ · เดิม: 📝 รายการ + prompt · ⏳ ยังไม่มีรูป → Gemini (ระดับการคิดสูง, แชตละชุด) → ⏸️ ผู้ใช้อนุมัติ → สร้างโมเดล → วางบน stand
บันทึกรูปที่ `design/refs/equipment/`

ที่มา: รายการจาก `design/GDD.md` ข้อ 5–6 · หน้าตาตามคลิปอ้างอิง ("อุปกรณ์คือแบบที่เราชอบเลยสไตล์นั้นอะ": หม้อสแตนเลสเทาทรงก้อน เตาตู้แดงมีช่องไฟ ตู้เย็นฟ้าเทา, `design/refs/style/kmg-clip-breakdown.md`)
บทเรียนจากรอบสัตว์ทะเล: บรรยายรูปร่างกับสีแทนชื่อยี่ห้อหรือของดัง · อย่าเขียนสิ่งที่ไม่อยากได้ลงใน prompt

## รายการแยกชิ้น (stand ละ 1 ชิ้น)

| # | ชิ้น | หมวด | ได้มาจาก | ใช้ทำอะไร |
|---|---|---|---|---|
| 1 | เตาถ่าน 1 ช่อง | ครัว | เริ่มต้น | ย่างกุ้ง ปลาเผาเกลือ (มินิเกมพลิก) |
| 2 | เขียง + มีดอีโต้ | ครัว | เริ่มต้น | หั่น (มินิเกมหั่น) |
| 3 | หม้อหุงข้าว | ครัว | เริ่มต้น | ตักข้าว |
| 4 | ตู้เย็น | ครัว | เริ่มต้น | เก็บวัตถุดิบ (ของจากคลังเรือเข้ามาที่นี่) |
| 5 | เคาน์เตอร์ | ครัว | เริ่มต้น | วางจานรอเสิร์ฟ |
| 6 | เตาผัด + กระทะ | ครัว | ร้านค้า | ปลดกะเพราหมึก (มินิเกมผัด ไฟพุ่ง) |
| 7 | เตาถ่านหลายช่อง | ครัว | ร้านค้า | ย่างพร้อมกันหลายชิ้น |
| 8 | หม้อหุงข้าวใหญ่ | ครัว | ร้านค้า | ตักได้หลายจาน |
| 9 | ตู้เย็นข้างเตา | ครัว | ร้านค้า | หยิบของใกล้เตา |
| 10 | มีดคม | ครัว | ร้านค้า | หั่นเร็วขึ้น |
| 11 | ถาด / ถาดใหญ่ | ครัว | ร้านค้า | ถือหลายจาน |
| 12 | สายพาน | ครัว | ร้านค้า | ส่งจานไปเคาน์เตอร์เอง |
| 13 | กระดิ่งหน้าร้าน | หน้าร้าน | ร้านค้า | เรียกลูกค้า / ทิป |
| 14 | โต๊ะ + เก้าอี้พลาสติก | หน้าร้าน | ตาม Lv ร้าน | ที่นั่งลูกค้า |
| 15 | กระดานพยากรณ์ | หน้าร้าน | มีตั้งแต่ต้น | บอกเมนูคืนนี้ |
| 16 | ป้ายอัปเกรดในโลก | หน้าร้าน | มีตั้งแต่ต้น | ซื้ออัปเกรดข้างอุปกรณ์ |
| 17 | ถังออกซิเจน | ดำน้ำ | ร้านค้า (อัปเกรดได้) | หลอดออกซิเจน |
| 18 | ชุดดำน้ำ + หน้ากาก | ดำน้ำ | อัปเกรดได้ | ดำได้ลึกขึ้น |
| 19 | ตีนกบ | ดำน้ำ | ร้านค้า | ว่ายเร็วขึ้น |
| 20 | กระเป๋าตาข่าย | ดำน้ำ | ร้านค้า (อัปเกรดได้) | ของที่แบกตอนว่าย |
| 21 | เรือ (คลังเรือ) | ดำน้ำ | มีตั้งแต่ต้น (อัปเกรดได้) | ฝากของ ไม่หายตอนหมดอากาศ |
| 22 | ทุ่นส่งของ | ดำน้ำ | มีในแมพ | ฝากของใต้น้ำส่งเข้าคลังเรือ |

ชิ้นที่อัปเกรดได้ (17, 18, 20, 21) ทำขั้นแรกก่อน ขั้นถัดไปค่อยเปลี่ยนสีหรือเพิ่มชิ้นส่วน

## ส่วนสไตล์ที่ทุก prompt ใช้ร่วมกัน
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

## ชุด A: ครัวเริ่มต้น (1–5)
```
A game asset concept sheet of five Thai street-food kitchen props for a cozy Roblox seaside cooking game: a charcoal grill built into a red metal cabinet with a black grate on top and glowing orange coals, a thick round wooden chopping board with a heavy cleaver lying on it, a chunky brushed-steel grey rice cooker with a domed lid, a blue-grey two-door fridge, and a short stainless-steel prep counter with a shelf underneath. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Each prop shown twice: a front view and a 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people, no food except the coals.
```

## ชุด B: ครัวขั้นต่อไป (6–12)
```
A game asset concept sheet of seven upgraded Thai street-food kitchen props for a cozy Roblox seaside cooking game: a gas wok stove on a red metal cabinet with a big round steel wok and a blue flame ring, a long charcoal grill on a red cabinet with three grill spots in a row, a large brushed-steel grey rice cooker twice the size of a normal one, a small blue-grey under-counter fridge, a sharp chef knife with a wooden handle, a round steel serving tray and a larger rectangular tray, and a short motorised conveyor belt with a dark rubber belt and steel sides. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Each prop shown twice: a front view and a 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people, no food.
```

## ชุด C: หน้าร้าน (13–16)
```
A game asset concept sheet of Thai seaside street-food shop front props for a cozy Roblox cooking game: a brass hand bell on a small wooden stand, a folding metal table with a red-and-white checked plastic tablecloth, a stack of red and a stack of yellow plastic stools, a standing chalkboard easel with a wooden frame, and a small wooden signpost with a blank sign board. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Each prop shown twice: a front view and a 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people.
```

## ชุด D: อุปกรณ์ดำน้ำและเรือ (17–22)
```
A game asset concept sheet of diving gear for a cozy Roblox seaside game set in Thailand: a yellow scuba air tank with a black valve and shoulder straps, a dark blue short wetsuit laid out flat with a clear diving mask and a snorkel beside it, a pair of bright yellow swim fins, a mesh catch bag with a drawstring and a belt clip, a small wooden Thai long-tail boat painted blue and white with a long engine shaft at the back and a colourful cloth tied to the bow, and a round orange marker buoy with a short rope. Style: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset. Each item shown twice: a side view and a 3/4 view, arranged in a clean grid with even spacing. Plain light grey background, soft even lighting, no text, no labels, no people, no water.
```

## ผลรอบ 1 (2026-12-09, ผู้ใช้: "สั่งเลย", Gemini ระดับสูง แชตละชุด)
ไฟล์ขนาดเต็มที่ `design/refs/equipment/`: A-kitchen-starter, B-kitchen-upgrade, C-shopfront, D-diving
- A ครัวเริ่มต้น: ครบ 5 ชิ้น ตรงแนวคลิป (เตาตู้แดงมีล้อ หม้อหุงข้าวเทาทรงก้อน ตู้เย็นฟ้าเทา)
- B ครัวขั้นต่อไป: ครบ 7 ชิ้น · มีดคมออกมาเป็นมีดอีโต้เหมือนชุด A (ต้องทำให้ต่างกันตอนขึ้นโมเดล หรือสั่งใหม่) · หม้อหุงข้าวใหญ่ดูขนาดเท่าหม้อปกติ (ไม่มีของเทียบขนาด ปรับตอนทำโมเดล)
- C หน้าร้าน: โต๊ะ เก้าอี้ กระดานดำ ป้ายไม้ ใช้ได้ · **กระดิ่งผิด: ออกมาเป็นทรงเจดีย์สีทอง** ต้องสั่งใหม่ (บรรยายเป็นกระดิ่งเคาน์เตอร์ทรงโดมกดด้านบน ไม่ใช้คำว่า bell อย่างเดียว)
- D ดำน้ำ: ครั้งแรก Gemini ขัดข้อง ("image generation service is temporarily unavailable") สั่งซ้ำแล้วได้ · ครบ 6 ชิ้น เรือหางยาวมีผ้าสีผูกหัวเรือ · กระเป๋าตาข่ายออกมาทรงตะกร้าเป้ ใช้ได้

## Animation และเอฟเฟกต์ของแต่ละชิ้น (ผู้ใช้ 2026-12-09: "อยากให้มี animation effect ด้วยนะ")
📝 ร่าง · ทำตอนสร้างโมเดล (`lihfolk-stud-voxel` ทำ clip ของชิ้นที่ขยับ, `roblox-vfx` ทำเอฟเฟกต์) · บน stand ให้เล่นวนให้ดู

| ชิ้น | animation (ชิ้นส่วนขยับ) | เอฟเฟกต์ |
|---|---|---|
| เตาถ่าน / เตาหลายช่อง | ฝาประตูเปิดปิด | ถ่านเรืองแสงกะพริบ ควันลอย ประกายไฟตอนพลิก |
| เขียง + มีด | มีดสับขึ้นลง | เศษกระเด็นตอนหั่น |
| หม้อหุงข้าว (เล็ก/ใหญ่) | ฝาเด้งเปิด | ไอน้ำพุ่งตอนเปิด ไฟสถานะเปลี่ยนสี |
| ตู้เย็น / ตู้ข้างเตา | ประตูเปิดปิด | ไอเย็นไหลออกตอนเปิด |
| เตาผัด + กระทะ | กระทะโยกขึ้นลง | เปลวไฟพุ่ง (ท่าเด่นของมินิเกมผัด) ไฟฟ้าใต้กระทะ |
| สายพาน | แถบยางเลื่อนวน | - |
| ถาด / มีดคม | - | ประกายตอนซื้อหรืออัปเกรด |
| กระดิ่ง | ปุ่มกดยุบ | วงเสียงกระจาย |
| กระดานพยากรณ์ / ป้ายอัปเกรด | ป้ายแกว่งเบาๆ | ประกายเมื่อมีของใหม่ |
| ถังออกซิเจน | - | ฟองอากาศ (ตอนใช้ใต้น้ำ) |
| ตีนกบ | กระพือ (ตอนว่าย) | - |
| กระเป๋าตาข่าย | พองตามของที่ใส่ | - |
| เรือหางยาว | ลอยโคลงบนน้ำ ใบพัดหมุน | น้ำแตกฟองท้ายเรือ ผ้าที่หัวเรือพลิ้ว |
| ทุ่นส่งของ | ลอยขึ้นลง | ประกายตอนฝากของ |

ทุกชิ้นตอนซื้อหรืออัปเกรดใช้เอฟเฟกต์ร่วมกัน: เด้งขยายแล้วหด + ประกาย
สัตว์ทะเลใช้ตาราง animation ใน `design/sea-life.md`

## เสียง (ผู้ใช้ 2026-12-09: "เสียงด้วยนะ")
📝 ร่าง · หาและพิสูจน์ด้วย `roblox-sfx` (Creator Store ไม่ต้องอัปโหลด) · ผูกกับ animation/เอฟเฟกต์ของชิ้นนั้น บน stand กดแท่นแล้วเล่นเสียง

| ชิ้น | เสียง |
|---|---|
| เตาถ่าน | ถ่านปะทุเบาๆ วนตลอด · ฉ่าตอนวางของ/พลิก |
| เตาผัด + กระทะ | ไฟฟ่อติดเตา · ผัดกระทะเหล็กกระทบ · ฟู่ตอนไฟพุ่ง |
| เขียง + มีด | สับลงเขียงไม้ (ต่อครั้ง) |
| หม้อหุงข้าว | ฝาเด้ง "แป๊ก" · ไอน้ำฟู่ · ติ๊งตอนข้าวสุก |
| ตู้เย็น | ประตูเปิดดูด/ปิดตุ้บ · เครื่องหึ่งเบาๆ |
| สายพาน | มอเตอร์หมุนวน |
| กระดิ่ง | ติ๊ง |
| ถาด | วางจานกระทบถาด |
| ป้ายอัปเกรด / ซื้อของ | เสียงซื้อสำเร็จ + เด้ง |
| ถังออกซิเจน | หายใจผ่านเครื่อง + ฟองอากาศ (ใต้น้ำ) · เตือนตอน 30% และ 10% |
| ตีนกบ | ตีน้ำตอนว่าย |
| เรือหางยาว | เครื่องยนต์หางยาว · คลื่นกระทบลำเรือ |
| ทุ่นส่งของ | ฝากของสำเร็จ |

สัตว์ทะเลและโลก: ใต้น้ำอื้ออึง (ambience) · ฟองอากาศ · ปลาตกใจว่ายหนี · จับสำเร็จ/พลาด (มินิเกม) · บนหาด: คลื่น นกนางนวล ลม

## Stand (ตอนสร้างใน Studio)
- ลานโชว์บนบก ห่างจากทะเล ยังไม่ลงน้ำ
- แต่ละชิ้นอยู่บนแท่นของตัวเอง แยกเป็นแถวตามหมวด: ครัวเริ่มต้น / ครัวขั้นต่อไป / หน้าร้าน / ดำน้ำ / สัตว์ทะเลที่จับได้ / ปลาตกแต่ง / ปะการัง / สัตว์ใหญ่
- มีป้ายชื่อไทยบนแท่น
