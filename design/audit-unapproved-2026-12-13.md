# ตรวจของในเกมที่ยังไม่มีรูปอนุมัติ (2026-12-13)

ที่มา: เจ้าของเกม 2026-12-13 "เราจะต้องผ่านเจนรูปมาให้เห็นก่อน" → ตรวจว่าอะไรที่ผู้เล่นเห็นตอน Play มีรูปอนุมัติรองรับหรือยัง
ตรวจจากไฟล์ในดิสก์อย่างเดียว (ไม่ได้เปิด Studio) · วิธีตรวจ: อ่าน `src/` ว่าอะไรถูกวางจริง, อ่านหัวไฟล์ `models/*.py` ว่าโมเดลอ้างรูปไหน, เทียบกับ `design/refs/`, แล้วหาบรรทัดอนุมัติใน `HANDOFF.md` `design/GDD.md` `design/models-needed.md`

ความหมายของหมวด
- **(a)** มีรูปอนุมัติแล้ว และของในเกมตรงกับรูป
- **(a\*)** มีรูปอนุมัติแล้ว **และมีโมเดลแล้ว** แต่ในเกมตอนนี้ยังเป็นกล่อง greybox (แค่ยังไม่ได้เอาโมเดลมาแทน ไม่ต้องเจนรูปใหม่)
- **(b)** greybox และ **ไม่มี** รูปอนุมัติเลย
- **(c)** โมเดลอยู่ในโค้ดแต่ **ไม่มี** รูปอนุมัติรองรับ (หรือรูปไม่ผ่าน/ยังไม่ได้เจน)

## สรุปตัวเลข

| หมวด | จำนวน | รายการ |
|---|---|---|
| (a) ตรงกับรูปอนุมัติ | 5 โมเดลที่วางอยู่ + ของที่โค้ดสร้างตามรูปที่เลือกแล้ว (ลูกค้า 8 แบบ จานอาหาร 3 จาน จาน/ช้อน/แก้วบนโต๊ะ ForecastBoard) | CounterBell, LongtailBoat, LuckyCat, PierLong, ShopTable |
| (a\*) มีรูปและโมเดล แต่เกมยังเป็นกล่อง | 13 | Fridge_*, Market_*, Shop_*, Plot#, SeaBass, Shrimp, Squid, Trash, Buoy, ShopSign, CharcoalGrill_#, Wok, HostStand (กล่องล่องหน) |
| (b) greybox ไม่มีรูป | 3 | Table#Stool# (เก้าอี้ตัวเดียว), ReadyBell, Land |
| (c) โมเดลในโค้ดไม่มีรูป | 1 ที่วางอยู่ + 3 + 17 ที่ไม่ได้ถูกวาง | วางอยู่: Shop5FullK (ส่วนครัวปิด) · ไม่ได้วาง: Shop5FullA/B/C (3) และเครื่องปรุง X 17 Kind ที่ผู้ใช้ขอทำใหม่ |

โมเดลในโค้ดทั้งหมด: 229 ไฟล์ `*Data.luau` ใน `src/shared/Models` · ตรวจหัวไฟล์ `models/*.py` ทุกตัว: **ทุกตัวอ้างรูปที่มีอยู่จริงใน `design/refs/` ยกเว้น `Shop5FullA/B/C/K`** (ไม่มีบรรทัด ref เลย) · และ **ถูกวางในเกมจริงด้วยโค้ดแค่ไม่กี่ตัว** ตามตารางข้างล่าง ที่เหลืออยู่บนแท่น Stand ใน Studio เท่านั้น

## ตารางตรวจ: โมเดลที่เกมวางจริง (ตามที่เจอตอน Play)

| ของ | หมวด | รูปใน `design/refs/` | prompt | หลักฐาน |
|---|---|---|---|---|
| CounterBell | (a) | `equipment/E-bell.jpeg` | `04-garden-food-bell.md` | HANDOFF บรรทัด 130: "กระดิ่งเคาน์เตอร์ `refs/equipment/E-bell.jpeg` ... ✅ อนุมัติทั้งหมด" · `models/counterbell.py` "approved 2026-12-09" |
| LongtailBoat | (a) | `pier/J-pier-boat.jpeg` + `equipment/D-diving.jpeg` | `06-shop-dock.md` `03-equipment.md` | HANDOFF บรรทัด 143: "ผู้ใช้ 'อนุมัติทั้งหมด'" (รูปท่าเรือ+เรือหางยาว) · `models/longtail.py` "approved 2026-12-10" |
| LuckyCat | (a) | `greet/luckycat-A.jpg` | `24-lucky-cat.md` | GDD ข้อ 4: "สัญญาณแขกมา = กริ่งหน้าร้าน + แมวกวักในครัว (2026-12-13 ผู้ใช้ 'ผ่าน ใส่เกมจริง', รูป `design/refs/greet/luckycat-A.jpg`)" |
| PierLong | (a) | `pier/L-pier-long.jpg` | `11-long-pier.md` | `models-needed.md` 1c: "prompt 11 ✅ อนุมัติ `refs/pier/L-pier-long.jpg` ... ผู้ใช้อนุมัติบนแท่น และเข้าแมพแล้ว 2026-12-12" |
| ShopTable (x2) | (a) | `equipment/C-shopfront.jpeg` (ชิ้นที่ 2) | `03-equipment.md` | HANDOFF บรรทัด 130: "อนุมัติรูป ... อุปกรณ์ A–D ('อนุมัติทั้งหมด')" · ขนาด x1.2 ผู้ใช้เลือกเอง (บรรทัด 215) · บรรทัด 404: ลบของบนผ้าปูที่ไม่อยู่ในรูปออกแล้ว |
| Shop5FullK | **(c) เฉพาะส่วนครัวปิด** (เปลือกศาลาเป็น (a)) | ศาลา: `shop/I-shop5-night.jpeg` `shop/I-shop-levels.jpeg` · **ครัวปิด: ไม่มีรูป** | ศาลา: `06-shop-dock.md` | `models/shop5fullK.py` ไม่มีบรรทัด ref · HANDOFF บรรทัด 214: ผู้ใช้พูดว่า "**มันต้องเป็นครัวปิดสิ**" แล้ว Claude ทำผนังไม้ ช่องส่งอาหาร ประตูหลังเลย ภาพที่มีเป็นภาพจับจากเกม (`models/out/kitchen_closed_front.jpg`) ไม่ใช่รูปที่เจนก่อน |

โมเดลอื่นที่โค้ดสร้างตอนเล่น (ไม่อยู่ในรายการที่ถาม แต่ตรวจให้แล้ว)
- ลูกค้า `CustTourist/Fisher/Student/Granny` ← `customers/B-stud-people.jpeg` · `CustOtter/Monkey/Gull/Turtle` ← `customers/C-animals.jpeg` · หลักฐาน HANDOFF บรรทัด 130 "ผู้ใช้ตอบ 'B C'" → (a)
- `PlateRound` `Cutlery` `WaterGlass` (TableCueController วางบนโต๊ะ) ← `equipment/Q-tableware.jpg` · HANDOFF บรรทัด 313 "ใช้ทั้งหมดไม่ได้หรอ = อนุมัติทุกรูป (Q R S U W ...)" → (a)
- จานบนช่องส่ง `GrilledPrawns` `SaltFish` `BasilSquid` ← `food/G-dishes.jpeg` · บรรทัด 130 "อาหาร `refs/food/G-dishes.jpeg` ... อนุมัติทั้งหมด" → (a)

## ตารางตรวจ: ของที่เป็นกล่อง greybox

| ของในเกม | หมวด | รูปที่เกี่ยวข้อง | โมเดลที่มีแล้ว | หลักฐาน / หมายเหตุ |
|---|---|---|---|---|
| `Fridge_*` (กล่องฟ้า 8 ลัง) | (a\*) | `equipment/R-kitchen-props.jpg` (ลังน้ำแข็ง) · `equipment/A-kitchen-starter.jpeg` (ตู้เย็น) | `IceCrate` `Fridge` | `models-needed.md` 1b: "ลังวัตถุดิบในตู้เย็น 8 ลัง → IceCrate" · **ไม่แน่ใจ:** การเรียงลัง 8 ลังเป็นบล็อก 4x2 แทนตู้เย็นไม่ได้อยู่ในรูปไหนโดยตรง |
| `Market_*` | (a\*) | `equipment/S-shop-props.jpg` | `MarketStall` | `models-needed.md` 1b "แผงตลาดตอนเช้า → MarketStall" |
| `Shop_*` | (a\*) | `equipment/S-shop-props.jpg` | `ToolStall` | `models-needed.md` 1b "เคาน์เตอร์ร้านค้าตอนเช้า → ToolStall" |
| `Plot#` | (a\*) | `garden/F-garden.jpeg` | `GardenBed` + Basil/Chili/Lime 1–3 | `models-todo.md`: "🖼️ แปลงสวน (`Plot{i}`): มี `GardenBed` แล้ว ยังไม่ได้ใช้แทนกล่อง" · บรรทัด 130 "สวน `refs/garden/F-garden.jpeg` ... อนุมัติทั้งหมด" |
| `SeaBass` `Shrimp` `Squid` | (a\*) | `sea/models/r2-2-reef.jpeg` (ปลากะพงแดง หมึก) `r2-1-lagoon.jpeg` (กุ้ง) | `Snapper` `Prawn` `Squid` | `models-needed.md` ข้อ 2 · `sea-life.md` บรรทัด 92 GDD: "ปลากะพง → ปลากะพงแดง" ✅ |
| `Trash` | (a\*) | `equipment/R-kitchen-props.jpg` | `TrashBin` | `models-needed.md` 1b "ถังขยะในครัว → TrashBin" |
| `Buoy` | (a\*) | `equipment/D-diving.jpeg` (ชิ้นที่ 6) | `Buoy` | `models/buoy.py` ref ของ D-diving · บรรทัด 130 "อุปกรณ์ A–D อนุมัติ" |
| `ShopSign` (ไม้แบน 20x4x1) | (a\*) | `equipment/S-shop-props.jpg` | `ShopSignPic` | `models-needed.md` 1b "ป้ายชื่อร้าน → ShopSignPic" · HANDOFF บรรทัด 329 "ป้ายรูปปลาย่าง ไม่มีตัวหนังสือ" |
| `CharcoalGrill_#` | (a\*) | `equipment/A-kitchen-starter.jpeg` (แถว 1) | `Grill` | `models/grill.py` · `models-needed.md` "ช่องเตาถ่าน → Grill LongGrill WokStove" |
| `Wok` (กล่องแดง) | (a\*) | `equipment/B-kitchen-upgrade.jpeg` (แถว 1) | `WokStove` | `models/wokstove.py` |
| `HostStand` (กล่องล่องหน) | (a\*) | `equipment/S-shop-props.jpg` | `HostStand` | โค้ด `ArrangeService` ทำกล่องโปร่งใส แล้ว `CounterBell` วางลอยบนกล่องนี้ → **กริ่งอาจดูลอยกลางอากาศ** |
| `ForecastBoard` | (a) | `ui/sign-B.jpg` + ภาพเลือกในเกม `ui/ingame-chalk-forecast.jpg` | `Chalkboard` (ไม่ได้ใช้) | HANDOFF บรรทัด 281: "ผู้ใช้เลือก 2026-12-11: กระดานพยากรณ์ = **กระดานชอล์กใหญ่**" · บรรทัด 285 ผู้ใช้เลือกลายชอล์ก A + แสง D · ไม่ใช่โมเดล แต่ผู้ใช้เลือกหน้าตาแล้ว |
| **`Table#Stool#`** (ลูกบาศก์แดง 1.6x1.2x1.6) | **(b)** | มีแค่เก้าอี้ **ซ้อนกอง** ใน `equipment/C-shopfront.jpeg` (ชิ้นที่ 3) และ `equipment/W-street-restaurant.jpg` | `Stools` `StoolStack` (เป็นกอง ไม่ใช่ตัวเดียว) | `models-todo.md`: "โต๊ะลูกค้าและเก้าอี้: มีโมเดล ShopTable Stools แล้ว แต่ในเกมยังเป็นกล่อง greybox" · **ไม่แน่ใจ:** ถ้าเจ้าของเกมนับกองเก้าอี้ในรูป C/W ว่าเป็นรูปเก้าอี้แล้ว ให้ย้ายเป็น (a\*) |
| **`ReadyBell`** (กล่องทองสูง 2x4x2) | **(b)** | ไม่มี (กริ่งหน้าร้าน E-bell เป็นของคนละหน้าที่ คือกริ่งต้อนรับแขก) | — | `models-todo.md`: "✏️ กระดิ่ง 'พร้อม' ตอนเช้า (`ReadyBell`) · 🖼️ `CounterBell` มีแล้ว ใช้แทนได้ไหม?" = ยังไม่ตัดสิน · `models-needed.md` ลงว่าใช้ CounterBell แต่ GDD ข้อ 6 กริ่งหน้าร้านเป็นของรับแขกแล้ว |
| **`Land`** (กล่องทราย) | **(b)** | `map/layout-1..4.jpg` รอเลือก, `shop/K-beach-overview.jpeg` | — (GDD: ใช้ Terrain) | HANDOFF บรรทัด 347: "ผังแมพ 4 ภาพ `design/refs/map/layout-1..4.jpg` ⏸️ รอเลือก" · บรรทัด 342 เจ้าของเกม "เราออกแบบ map แล้วหรอ" |

กล่องที่ไม่เห็นด้วยตา (โปร่งใส) ไม่นับ: `Door` `Pass_*` `BoatHold` `SeaWall*` `Guest*` ตัวที่ผู้เล่นเห็นคือโมเดลที่ซ้อนอยู่ (จาน) หรือไม่มีอะไร

## ตารางตรวจ: โมเดลที่อยู่ในโค้ดแต่เกมไม่ได้วาง

grep ใน `src/` แล้ว โมเดลอื่นนอกจากที่ระบุข้างบนไม่ถูกวางเลย (อยู่แค่ในโฟลเดอร์ `src/shared/Models` ให้ Stand ใน Studio ใช้) ยกเว้นกลุ่มที่เป็นปัญหาเรื่องรูป:

| ของ | หมวด | หลักฐาน |
|---|---|---|
| `Shop5FullA` `Shop5FullB` `Shop5FullC` | (c) ไม่ได้วาง | ไม่มี ref ในหัวไฟล์ · เป็นตัวเลือกเรื่องโซนที่ผู้ใช้ปัดทิ้งด้วย "มันต้องเป็นครัวปิดสิ" (HANDOFF บรรทัด 214) แนะนำให้ถือว่าเลิกใช้ |
| `X` เครื่องปรุง 17 Kind (`ChiliFlakes` `ChiliSauce` `CookingOil` `DarkSoy` `FishSauce` `OilTin` `OysterSauce` `PalmSugar` `PepperShaker` `PrikNamSom` `SaltPot` `SauceYellowCap` `SeasoningTray` `ShrimpPaste` `SoyGreenCap` `SugarJar` `Tamarind`) | (c) ไม่ได้วาง | HANDOFF บรรทัด 347: "X ผ่าน → แต่พอเห็นในเกมผู้ใช้ขอทำใหม่ ('เราไม่รู้อะว่าแต่ละอันคืออะไรเทียบกับของจริง') → prompt 18 ชุด X รอบ 2 **รอเจน**" = รูปเดิมถูกถอนแล้ว · ไฟล์ `refs/kitchen/X2-condiments-thai-ไม่ผ่าน.jpg` ชื่อบอกว่าไม่ผ่าน |
| ชุด V วัตถุดิบตกแต่ง, ชุด Z รั้ว/ทางเดิน, ชุด Y กระทะไทย รอบ 2 | ยังไม่มีโมเดล | `models-needed.md`: "ชุด V ยังไม่ได้เจน" · prompt 20 "📝 รอเจน" · บรรทัด 349 รูป Y รอบ 2 ยังไม่ได้เซฟ (ไม่ต้องเขียน prompt ใหม่ มี prompt 17 18 20 อยู่แล้ว) |

หมายเหตุ: ของตกแต่ง 169 ชิ้น (`DecorService` `Decor.luau`) เจ้าของเกมให้ลบออกแล้วเมื่อ 2026-12-13 (HANDOFF บรรทัด 340) เพราะ "ยังไม่มีผังที่อนุมัติ" ตรวจแล้วไม่เหลือในโค้ด

---

# ส่วนที่ 2: prompt สำหรับของที่ยังไม่มีรูป

เฉพาะของที่ผู้เล่นเห็นในร้านหรือรอบร้าน และยังไม่มีรูปอนุมัติ: **เก้าอี้ที่ลูกค้านั่ง · กริ่ง "พร้อม" ตอนเช้า · ครัวปิดของศาลา** (3 ชิ้น × 3 แบบ A/B/C)
`Land` ไม่เขียน prompt ใหม่: รอเลือกผังจากรูปที่เจนไว้แล้ว `design/refs/map/layout-1..4.jpg` (prompt `19-map-layout.md` `20-paths-fences.md`)
ชุดเครื่องปรุง X ไม่เขียนใหม่: prompt `18-condiments-woks.md` ชุด X รอบ 2 รอเจนอยู่แล้ว (เกมยังไม่ได้วางจึงไม่เห็น)

กติกาที่ใส่ใน prompt ทุกอัน: ไม่มีตัวหนังสือ ตัวอักษร โลโก้ อีโมจิ บนของ (ตัวเลขได้ แต่ของพวกนี้ไม่ต้องมี) · สไตล์ stud เหมือนรูปที่อนุมัติ · แบบเป็นของเราเอง ไม่ลอก Dave the Diver หรือ PlateUp · ผมไม่ได้เลือกแบบให้ ทั้ง 3 แบบเขียนให้เทียบกัน

ส่วนสไตล์ร่วม (เหมือน prompt 03 04 06 11 16):
> chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อแบบ** · แนบภาพตามที่ระบุในแต่ละชุด · เซฟรูปที่ `design/refs/` ตามชื่อที่บอก → ⏸️ เจ้าของเกมเลือก (หรือผสม) → ถึงจะสร้างโมเดล · ถ้าตกลงใช้ ให้เก็บ prompt ที่เลือกเป็น `design/prompts/28-ชื่อ.md` ตามธรรมเนียม

---

## ชุด 1: เก้าอี้ตัวเดียวที่ลูกค้านั่ง (แทนกล่องแดง `Table#Stool#`)

ที่มา: ตอนนี้ลูกค้านั่งบนลูกบาศก์แดง 1.6x1.2x1.6 stud ที่โผล่เมื่อโต๊ะเปิด รูปอนุมัติมีแต่เก้าอี้ซ้อนเป็นกอง ยังไม่มีรูปเก้าอี้ตัวเดียวในมุมที่เห็นตอนมีคนนั่ง
ของที่ตกลงแล้วและต้องคงไว้: โต๊ะพับผ้าปูลายตาราง (`ShopTable` ขนาด x1.2 ของรูป C) · ลูกค้าเป็นคน stud หรือสัตว์ stud ตัวสูงราว 6 stud นั่งได้ทั้งสองแบบ (ตัวนาก ลิง เต่า มีหาง/กระดอง เก้าอี้ต้องไม่มีพนักพิงสูง) · เก้าอี้ 4 ตัวต่อโต๊ะ ยกขึ้นตอนจัดร้านได้ · ที่นั่งเตี้ยพอให้ท่านั่งในเกมไม่ต้องแก้
แนบ 3 ภาพ: `design/refs/equipment/C-shopfront.jpeg` (โต๊ะ เก้าอี้ซ้อน) `design/refs/equipment/W-street-restaurant.jpg` (ร้านริมทาง) `design/refs/customers/B-stud-people.jpeg` (ขนาดเทียบตัวคน)
เซฟเป็น `design/refs/shop/stool-A.jpg` `-B.jpg` `-C.jpg`

### แบบ A: เก้าอี้พลาสติกแดงตัวเดียว (ตัวเดียวกับกองที่อนุมัติแล้ว)
```
A game asset concept sheet of a single street-food restaurant stool for a cozy Roblox Thai seaside restaurant, built to match exactly the attached pictures: the red plastic stool from the stack in the shopfront picture, the same checked folding table, and the same stud people for scale. Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The stool: a low red plastic Thai street stool, a square seat with four splayed legs that have window-shaped cut-outs, no backrest, the seat studded. Slightly worn, one scuffed corner.
Layout: Panel 1 (large): the single stool in 3/4 view. Panel 2: the same stool seen from the side next to one of the attached stud people, to show the seat reaching about the person's knee. Panel 3: a top-down view of four of these stools set around the attached checked folding table, one on each side, pulled out a little as if guests are just about to sit. Plain light grey background, soft even light. No text, no letters, no logos, no writing anywhere.
```

### แบบ B: ม้านั่งกลมสานไม้ไผ่หวาย
```
A game asset concept sheet of a single street-food restaurant stool for a cozy Roblox Thai seaside restaurant, matching the colours and stud style of the attached pictures (the shopfront picture with the checked folding table, the street restaurant picture, and the stud people for scale). Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The stool: a low round stool woven from golden rattan and bamboo, a round studded seat with a flat top, a woven waist, three thick curved bamboo legs joined by a ring near the bottom, no backrest. Warm honey colours with a darker brown binding.
Layout: Panel 1 (large): the single stool in 3/4 view. Panel 2: the same stool from the side next to one of the attached stud people, the seat reaching about the person's knee. Panel 3: a top-down view of four stools around the attached checked folding table, one on each side. Plain light grey background, soft even light. No text, no letters, no logos, no writing anywhere.
```

### แบบ C: ม้านั่งไม้ตัวเตี้ยทาสี มีเบาะผ้าขาวม้า
```
A game asset concept sheet of a single street-food restaurant stool for a cozy Roblox Thai seaside restaurant, matching the colours and stud style of the attached pictures (the shopfront picture with the checked folding table, the street restaurant picture, and the stud people for scale). Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The stool: a sturdy low wooden stool painted turquoise with worn paint showing the pale wood underneath, a square seat with a thin flat cushion covered in a red and white checked Thai cotton cloth tied at the corners, four short straight legs with a cross bar, no backrest.
Layout: Panel 1 (large): the single stool in 3/4 view. Panel 2: the same stool from the side next to one of the attached stud people, the seat reaching about the person's knee. Panel 3: a top-down view of four stools around the attached checked folding table, one on each side. Plain light grey background, soft even light. No text, no letters, no logos, no writing anywhere.
```

---

## ชุด 2: กริ่ง "พร้อม" ตอนเช้า (แทนกล่องทอง `ReadyBell`)

ที่มา: ผู้เล่นกด E ที่นี่เพื่อบอกว่าพร้อมออกดำน้ำ (ทุกคนกดพร้อม → จบช่วงเช้า → วาร์ปไปเรือ) ตอนนี้เป็นกล่องทอง 2x4x2 stud ที่ตำแหน่ง x -12 z 22 (ระหว่างร้านกับหาด)
ต้องไม่ซ้ำกับ `CounterBell` กริ่งทองเหลืองบนแท่นต้อนรับ (หน้าที่คือแขกมาถึง และห้ามให้ผู้เล่นสับสนสองกริ่ง) · ต้องอ่านออกว่า "ออกเดินทางไปทะเล" โดยไม่มีตัวหนังสือ · มีตัวเลขไม่ต้อง (จำนวนคนพร้อมแสดงที่อื่น) · ตั้งกลางแจ้ง สูงราวระดับอกผู้เล่น เห็นได้จากไกลบนหาด
แนบ 3 ภาพ: `design/refs/equipment/E-bell.jpeg` (กริ่งหน้าร้านที่อนุมัติ: ห้ามหน้าตาคล้าย) `design/refs/pier/L-pier-long.jpg` (วัสดุท่าเรือ) `design/refs/shop/K-beach-overview.jpeg` (ตำแหน่งบนหาด)
เซฟเป็น `design/refs/shop/readybell-A.jpg` `-B.jpg` `-C.jpg`

### แบบ A: ระฆังเรือบนโครงไม้ มีเชือกดึง
```
A prop design sheet for a cozy Roblox Thai seaside cooking and diving game, matching the colours and stud style of the attached pictures. Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The prop: a signal bell that the player rings in the morning to say "ready, let's go out to sea". A large ship's bell in dull green-weathered bronze hanging from the beam of a sturdy wooden frame made of two posts and a crossbar, driftwood and old pier planks, with a thick rope with a knot hanging down to chest height to pull. A small blue and white pennant flag on top of one post. It must look clearly different from the small shiny brass desk bell in the first attached picture. Stands on a little square platform of planks on the sand.
Layout: three panels. Panel 1 (large): 3/4 view, bell still. Panel 2: the same bell mid swing with motion lines, the rope pulled. Panel 3: a view from the eyes of a standing player in front of it, the bell at chest height. Plain light background, soft even light. No text, no letters, no numbers, no logos, no writing on the bell or flag.
```

### แบบ B: แตรสังข์ยักษ์บนเสาไม้
```
A prop design sheet for a cozy Roblox Thai seaside cooking and diving game, matching the colours and stud style of the attached pictures. Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The prop: a signal horn that the player sounds in the morning to say "ready, let's go out to sea". A huge pink-and-cream spiral conch shell as tall as a child, mounted on a weathered wooden post with a rope lashing, its open mouth pointing out over the sea, a short frayed rope loop hanging from the shell for the player to grab. A few small starfish and shells stuck to the base of the post, a coil of rope at its foot. It must look clearly different from the small shiny brass desk bell in the first attached picture.
Layout: three panels. Panel 1 (large): 3/4 view, still. Panel 2: the same horn being sounded, with three curved sound-wave arcs and small bubbles of air coming from the mouth. Panel 3: a view from the eyes of a standing player in front of it. Plain light background, soft even light. No text, no letters, no numbers, no logos.
```

### แบบ C: ฆ้องไม้ไผ่ / เกราะไม้ ตีด้วยไม้
```
A prop design sheet for a cozy Roblox Thai seaside cooking and diving game, matching the colours and stud style of the attached pictures. Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The prop: a village signal drum that the player strikes in the morning to say "ready, let's go out to sea". A hollow log slit drum, a thick teak-brown log with a long open slit along the top, lying on two carved wooden cradle legs, with a wooden mallet with a rope-wrapped head hanging from a small hook on the side, and a rope of white shells tied round one end. Three carved wave patterns around the rim, cut as shapes, not letters. It must look clearly different from the small shiny brass desk bell in the first attached picture.
Layout: three panels. Panel 1 (large): 3/4 view, still. Panel 2: the same drum being struck, the mallet blurred, three short vibration lines and a few small wood chips. Panel 3: a view from the eyes of a standing player in front of it at waist height. Plain light background, soft even light. No text, no letters, no numbers, no logos.
```

---

## ชุด 3: ครัวปิดของศาลา `Shop5FullK` (ผนัง ช่องส่งอาหาร ประตู)

ที่มา: เจ้าของเกมสั่ง "มันต้องเป็นครัวปิดสิ" (GDD ✅) และ Claude ทำผนังไม้ถึงเพดานไปแล้วโดยไม่มีรูป · ชุดนี้คือรูปให้เจ้าของเกมเลือกหน้าตาผนังครัว **ย้อนหลัง** ถ้าไม่ชอบจะแก้ `models/shop5full.py` ตาม
ของที่ตกลงแล้วและต้องคงไว้ทุกแบบ (มาจากการทำ K ไปแล้ว): ศาลาไทยหลังคาแดงริมหาดตามรูป `shop/I-shop5-night.jpeg` · ครัวอยู่หลังขวา ผนังสูงถึงเพดาน · ประตูเข้าครัวจากที่นั่งลูกค้า (กว้างราว 1.6 เมตร) · ช่องส่งอาหารเป็นชั้นวางขอบทองกว้างราว 3 เมตร สูงระดับเอวถึงอก ให้ยื่นจานได้ทั้งสองด้าน · ประตูหลังไปบันไดสวน · ครัวลึกราว 13 stud (อุปกรณ์เรียงชิดผนังหลัง) · ลูกค้ามองเข้ามาเห็นแค่ช่องส่งอาหาร ไม่เห็นผู้เล่นทำอาหารเต็มตัว · ไม่มีป้ายตัวหนังสือ
แนบ 3 ภาพ: `design/refs/shop/I-shop5-night.jpeg` `design/refs/equipment/A-kitchen-starter.jpeg` `design/refs/equipment/R-kitchen-props.jpg` (ชั้นวางจานส่ง)
เซฟเป็น `design/refs/shop/closedkitchen-A.jpg` `-B.jpg` `-C.jpg`

### แบบ A: ผนังไม้กระดาน อุ่นๆ ช่องส่งอาหารบานเปิดขึ้น
```
A game asset concept sheet of the closed kitchen block of a Thai seaside pavilion restaurant, for a cozy Roblox cooking game, built to fit the pavilion in the first attached picture (red roof, warm wood, string lights). Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The kitchen: a walled room in the back right corner of the pavilion, walls of warm brown vertical wooden planks from floor to roof, with a few narrow gaps showing yellow lamp light from inside. In the front wall, facing the diners: a wide serving hatch at waist height with a wooden shutter propped open upward on two sticks like a shop awning, a gold-trimmed wooden shelf under it where plates wait, and a small hanging lantern. A doorway to the kitchen from the dining floor with a short hanging cloth curtain in red and white stripes. A plain wooden back door leading to the vegetable garden steps.
Layout: Panel 1 (large): exterior 3/4 view from the dining area showing the hatch, the curtained door and the roofline. Panel 2: interior view looking at the hatch from the cook's side with a charcoal grill and fridge against the back wall. Panel 3: a top-down plan of the kitchen room showing the three openings. Plain light background for the panels, soft even light. No text, no letters, no numbers, no logos, no signs with writing.
```

### แบบ B: ผนังครึ่งไม้ครึ่งระแนงไม้ไผ่ ช่องส่งอาหารโล่ง
```
A game asset concept sheet of the closed kitchen block of a Thai seaside pavilion restaurant, for a cozy Roblox cooking game, built to fit the pavilion in the first attached picture (red roof, warm wood, string lights). Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The kitchen: a room in the back right corner of the pavilion with walls that are solid brown wood only up to chest height, and above that an open lattice of pale bamboo slats that lets light, smoke and breezes through but hides the cook from the diners. Along the front a long open serving hatch with a gold-edged wooden counter shelf and a little bamboo awning over it, small round paper lanterns along the top edge. The doorway from the dining floor has no door, just a woven bamboo curtain strip. A plain back door of bamboo leads to the garden steps.
Layout: Panel 1 (large): exterior 3/4 view from the dining area. Panel 2: interior view from the cook's side looking out through the lattice and hatch. Panel 3: a top-down plan showing the three openings. Plain light background, soft even light. No text, no letters, no numbers, no logos, no signs with writing.
```

### แบบ C: ผนังปูนทาสีฟ้าอมเขียวสไตล์ห้องแถวไทย กระเบื้องขาวด้านใน
```
A game asset concept sheet of the closed kitchen block of a Thai seaside pavilion restaurant, for a cozy Roblox cooking game, built to fit the pavilion in the first attached picture (red roof, warm wood, string lights) but with the kitchen done like an old Thai shophouse. Chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours, Roblox game asset.
The kitchen: a room in the back right corner of the pavilion, outer walls of painted plaster in faded turquoise with a darker band at the bottom and a few visible brick patches, a small tiled lean-to roof edge in red. In the front wall: a square serving hatch with a gold-trimmed wooden shelf and a glass-less window frame with two small wooden shutters swung open on either side. A wooden door with a round brass handle from the dining floor, a green metal door out to the garden. Inside the walls are white square tiles up to chest height with a thin blue stripe, and a single hanging bulb.
Layout: Panel 1 (large): exterior 3/4 view from the dining area. Panel 2: interior view from the cook's side looking toward the hatch. Panel 3: a top-down plan showing the three openings. Plain light background, soft even light. No text, no letters, no numbers, no logos, no signs with writing.
```

---

# สิ่งที่ไม่แน่ใจ (ให้เจ้าของเกมตัดสิน)

1. **เก้าอี้ตัวเดียว** นับเป็น (b) หรือ (a\*) ขึ้นกับว่ารูปกองเก้าอี้ใน C-shopfront ที่อนุมัติแล้วถือเป็นรูปของเก้าอี้ที่ลูกค้านั่งหรือไม่ (ถ้าถือว่าใช่ ชุด 1 ไม่ต้องเจน)
2. **ReadyBell** เดิมใน `models-needed.md` ตั้งใจใช้ `CounterBell` แทน แต่ตอนนี้ CounterBell เป็นกริ่งรับแขกหน้าร้านแล้ว (GDD ข้อ 4) จึงจัดเป็น (b) · ทางเลือกที่ไม่ต้องเจนรูป: ใช้ CounterBell ขนาดใหญ่ขึ้น (เจ้าของเกมต้องตัดสินเอง)
3. **ลัง 8 ลังในตู้เย็น** เรียงเป็นบล็อก 4x2 ไม่อยู่ในรูปไหนโดยตรง (รูปมีตู้เย็น 2 ประตู กับลังน้ำแข็งแยกกัน)
4. **ลูกค้า 8 แบบ** ผมนับเป็น (a) จากคำตอบ "B C" และชื่อสัตว์/คนใน prompt 05 ไม่ได้เปิดดูรูปจริงทีละตัว
5. **ForecastBoard** ผมนับเป็น (a) เพราะเจ้าของเกมเลือกกระดานชอล์กและลายชอล์กเองหลายรอบ แต่ภาพที่ใช้เลือกบางส่วนเป็นภาพจับจากเกม ไม่ใช่รูปที่เจนก่อน
6. ไม่ได้เปิด Studio จึงไม่รู้ว่าใน place มีของที่ไม่ได้มาจาก `src/` (วางมือ) หรือไม่ ตามที่ CLAUDE.md ว่า place ไม่ควรมีอะไรวางมือ
