# 62 กะเพราหลายเนื้อ: หมูสับ ไก่ เนื้อวัว กุ้ง หมูกรอบ


## ⛔ เริ่มใหม่หมด (ผู้ใช้ 2026-12-18) อ่านก่อนทำอะไรในไฟล์นี้
ผู้ใช้: "มันไม่สวยอะ ไม่เหมือนรูปที่เป็น ref เลยอะ" → "งั้นเอาใหม่หมด เคลียร์งานทุกอย่างและจดไว้ด้วย"
- **โมเดลทุกชิ้นในไฟล์นี้ไม่ผ่าน** ทั้งหมูสับ ไก่ เนื้อวัว และหมูกรอบ แม้ด้านล่างจะเขียนว่า ✅ หรือ export แล้วก็ตาม ไฟล์ `models/basil{pork,chicken,beef,crispy,shrimp}*.py`, `models/basilset.py` และ `src/shared/Models/Basil{Pork,Chicken,Beef,Crispy,Shrimp}*` ยังอยู่ ใช้เป็นตัวแทนชั่วคราวเท่านั้น ห้ามใช้เป็นแบบ
- **รูป ref ทุกแผ่นของ 5 เนื้อก็ใช้เป็นแบบปั้นไม่ได้แล้ว** (`basil-*-items-r2`, `-board*`, `-wok*`) เพราะวาดเป็นภาพวาดทรงกลมนุ่ม (เช่น หมูสับเป็นก้อนดอกไม้ ใบกะเพราใบมนโค้ง) โมเดลต่อจากกล่องทำทรงแบบนั้นไม่ได้ ผลคือเป็นลูกเต๋าเหลี่ยม ใบเป็นแท่ง ไม่เหมือนรูป
- **ต้นเหตุ:** โมเดลกุ้งของเพื่อนสวยเพราะรูป ref ของกุ้ง (`refs/kitchen/K1-prep-hands.jpg`) วาดเป็นทรงบล็อกมาตั้งแต่แรก · รูปกุ้ง `basil-shrimp-items-r3.jpg` (แนบภาพ PrawnRaw ในเกม) ก็ออกมาเป็นบล็อกที่ปั้นตามได้ → **ตัวอย่างของรูปแบบที่ใช้ได้** (ยังไม่ได้ให้ผู้ใช้ผ่าน)
- **session ให้คะแนนงานตัวเองดีเกินจริง** บอกว่า "ใกล้รูปแล้ว" ทั้งที่ยังไม่ใกล้ และ export ไปเรื่อยๆ

**ลำดับใหม่ (ยังไม่ได้เริ่ม รอผู้ใช้สั่ง):**
1. เจนรูป ref ใหม่ทีละเนื้อ ทรงบล็อกแบบ `basil-shrimp-items-r3.jpg` แนบภาพในเกมของกุ้งเพื่อน (`refs/kitchen/ingame-grill-states-v2.jpg`) เป็นแบบสไตล์ · ไฮโดรเจน สูง · เนื้อสับเป็นก้อนบล็อกเล็ก ใบกะเพราเป็นใบแบนทรงบล็อก ทุกอย่างต้องต่อจากกล่องได้จริง
   - prompt พร้อมแล้ว 4 เนื้อ (หมูสับ ไก่ เนื้อวัว หมูกรอบ): [`70-basil-block-refs.md`](70-basil-block-refs.md) ⏸️ รอสั่งเจน
2. ผู้ใช้ผ่านรูปก่อน แล้วค่อยปั้น ปั้นให้เหมือนรูปเป๊ะ ทีละชิ้น ภาพเทียบ 3 ช่อง
3. **ผู้ตรวจต้องไม่ใช่คนปั้น:** session หลักหรือ agent อีกตัวเทียบภาพกับรูปทีละจุดก่อนส่งให้ผู้ใช้ ห้ามคนปั้นตัดสินเอง
4. ไก่ต้องมีหลายส่วน (อกไก่ + น่อง/สะโพก ผู้ใช้ 2026-12-18) · กุ้งใช้โมเดลเก่า `PrawnRaw`
5. ระวังแลค: จานล่าสุด 2,000–2,700 กล่อง และไฟล์ Data ใหญ่ 400–620k ตัวอักษร ต้องลองใน Play ก่อน
**ผลขั้นที่ 1 (session รูปบล็อก 2026-12-18):** ส่งกุ้ง `basil-shrimp-items-r3.jpg` ให้ผู้ใช้ตรวจแล้ว ยังไม่ได้คำตอบ · ยังไม่ได้เจนเนื้อไหน · ผู้ใช้สั่งพักงานโมเดล "เปลี่ยนไปทำอย่างอื่นที่ไม่ต้องทำเกี่ยวกับโมเดล" → ต่อไป: เริ่มที่หมูสับ ตั้งชื่อ `basil-<เนื้อ>-block-items.jpg`
6. ยังเหลือ: gate stylua ไม่ผ่านในไฟล์ Data กะเพราตัวหนึ่ง · ชื่อในโค้ด `BasilChickenFood`/`BasilCrispyFood` ไม่ตรงกับโมเดล `*Cooked` (`KitchenLook`)
**คืออะไร:** ผู้ใช้ 2026-12-17 "ไม่เอาให้มันซ้ำๆกัน ไปต่อ หมู เนื้อ กุ้ง อื่นๆอะไรก็ได้" · ใช้กระทะ เตาผัด และขั้นผัดเดียวกับกะเพราหมึก (`40-basil-squid-wok.md`) ต่างกันที่เนื้อกับมินิเกมบนเขียง
**ผู้ใช้ 2026-12-17:** สไตล์ต้องเหมือนกันทุกเนื้อ · โมเดลเหมือนของจริง · อารมณ์เกมตลก สนุก ปั่น สวย · แยกงานทีละ session เหมือนเดิม
**ต้องคงไว้:** ไม่มีตัวหนังสือ ไม่มีมือ · สไตล์เดียวกับ `design/refs/food/basil-squid-items.webp` ที่ผ่านแล้ว (แนบทุกรูป) · จานขาวขอบน้ำเงินแบบ `RicePlate`

## ตรวจของที่มีแล้ว (กันซ้ำ)
- จานที่มีแล้ว: กุ้งเผา, ปลาเผาเกลือ, กะเพราหมึก, ต้มยำกุ้ง, ข้าวสวย · การ์ดที่ยังไม่ทำ: ส้มตำปู, ข้าวผัดกุ้ง, ปลาทูทอด
- เนื้อในเกม (`GameConfig.Market`): Shrimp, SeaBass, Squid เท่านั้น → หมู ไก่ เนื้อวัว หมูกรอบ ต้องปั้นใหม่ · กุ้งใช้ `Shrimp` เดิม (`PrawnRaw`, รูป `states-2-prawn-fish.jpg`) ต้องมีกุ้งแกะเปลือกเพิ่ม
- กะเพรา พริก กระเทียม ซอส กระทะ จานเปล่า ข้าว: มีครบจากกะเพราหมึก

## สูตรจริงและสิ่งที่ทำให้แต่ละเนื้อไม่ซ้ำกัน (📝 ร่าง รอผู้ใช้)
ลำดับจริงทุกเนื้อ: พริกกระเทียม → เนื้อไฟแรง → ปรุง → กะเพราท้ายสุด ([Michelin](https://guide.michelin.com/th/th/article/dining-in/the-not-so-secret-phad-kaprao-recipe-from-chef-thitid-ton-tassanakajohn), [wongnai](https://www.wongnai.com/recipes/stir-fried-basil-with-minced-pork-and-fried-egg))

| เนื้อ | บนเขียง (มินิเกม ตลกๆ ปั่นๆ) | ในกระทะ | ราคา 📝 | session |
|---|---|---|---|---|
| หมูสับ | สับรัวๆ สองมีด เศษหมูกระเด็น | ผัดให้ร่วน 2 ครั้ง | 40 | P |
| ไก่ | สับรัวๆ แต่ต้องเลาะกระดูกก่อน กระดูกดีดหนี | สุกทั่ว 3 ครั้ง (ดิบ = ลูกค้าหน้าเขียว) | 40 | C |
| เนื้อวัว | หั่นบางตามแนว ชิ้นหนาเกิน = เหนียว ลูกค้าเคี้ยวไม่ขาด | ไฟแรงเร็ว 1 ครั้ง | 60 | B |
| กุ้ง | แกะเปลือก กุ้งดีดดิ้นหนีบนเขียง | 1 ครั้ง (งอแดงก็พอ) | 55 | S |
| หมูกรอบ | หั่นชิ้น หนังกรอบแตกกระจาย | ใส่**หลัง**ซอส 1 ครั้ง ช้า = หนังนิ่ม | 60 | K |

## แม่แบบ prompt (ทุก session ใช้อันนี้ เปลี่ยนแค่บรรทัด MEAT)
Gemini (hydrogen high) แท็บและแชตใหม่ของตัวเอง แนบ `design/refs/food/basil-squid-items.webp` · เซฟเป็น `design/refs/food/basil-<เนื้อ>-items.webp` ห้ามกดปุ่มดาวน์โหลดของ Gemini (ดูวิธีเซฟใน memory image-gen-setting)
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached picture: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. The food must look like the real thing, true to Thai street-food stalls, appetising and pretty.
Four items in one row, left to right, all in the same 3/4 view and scale, each with a wide empty gap around it, nothing touching:
(a) the raw meat as bought, (b) the same meat prepared on the board, still raw, (c) the same pieces cooked in a wok with glossy brown sauce, (d) the finished Thai holy basil stir-fry (pad kra pao): a round white plate with a thin blue rim, a generous heap of the cooked meat from (c) with wilted dark green holy basil leaves and small red chilli pieces, exactly like the finished dish in the attached picture but with this meat, NO rice.
MEAT: <one line from the list below>
Raw, prepared and cooked must be easy to tell apart at a glance.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no rice.
```
- P หมู: `pork. (a) a pink pork block with a white fat edge, (b) a heap of coarse minced pork, pink, (c) crumbly browned mince.`
- C ไก่: `chicken. (a) a pale pink-beige bone-in chicken thigh, (b) a heap of coarse minced chicken, paler than pork, with the bone set aside next to it, (c) crumbly pale golden mince.`
- B เนื้อวัว: `beef. (a) a deep red beef steak with a thin fat line, (b) a fan of thin red slices, (c) dark brown curled thin slices.`
- S กุ้ง: `shrimp. (a) three whole raw grey-blue shrimp with shells and heads, (b) the same shrimp peeled, tails on, translucent grey, with the empty shells in a small pile beside them, (c) curled bright orange-pink cooked shrimp.`
- K หมูกรอบ: `crispy pork belly. (a) a slab with blistered golden crackling on top, white fat and pink meat layers, (b) bite-size cubes each showing the three layers, a few crackling crumbs scattered, (c) the cubes glazed in sauce, crackling still crisp and golden.`

## ผลรูป (แต่ละ session เติมบรรทัดของตัวเอง)
- P หมู: `basil-pork-items.webp` (1344x756) ครบ 4 ชิ้น สไตล์ stud เดียวกับหมึก ไม่มีตัวหนังสือ ไม่มีข้าว · ข้อสังเกต: หมูสับเป็นก้อนเต๋า stud ไม่ร่วนเหมือนจริงนัก, (c) ไม่มีกระทะ (กองเฉยๆ), เส้นขอบบางกว่ารูปหมึก · รอผู้ใช้ผ่าน
- C ไก่: ⏸️
- B เนื้อวัว: `refs/food/basil-beef-items.webp` (รอบ 1) ครบ 4 ชิ้น stud เหมือนกะเพราหมึก สเต๊กมีขอบมัน · หั่นบางเป็นพัด · ผัดน้ำตาลเข้ม · จานขอบน้ำเงิน ไม่มีตัวหนังสือ ไม่มีข้าว · ไฟล์จริงเป็น JPEG · ⏸️ รอผู้ใช้ผ่าน
- S กุ้ง: `basil-shrimp-items.webp` (รอบ 1) ครบ 4 ชิ้น · กุ้งดิบเทาลายเหมือน `PrawnRaw` · แกะเปลือกเหลือหาง + กองเปลือก · สุกส้มงอในซอส · จานขาวขอบน้ำเงิน · ไม่มีตัวหนังสือ ไม่มีข้าว · ข้อสังเกต: ชิ้นค่อนข้างเล็กในภาพ ⏸️ รอผู้ใช้ผ่าน
- K หมูกรอบ: `basil-crispypork-items.webp` (รอบ 1) ครบ 4 ชิ้น stud · หนังทองมีปุ่ม stud ชั้นมันขาวเนื้อชมพู · เต๋าเห็น 3 ชั้น + เศษหนัง · คลุกซอสเงาหนังยังทอง · จานขาวขอบน้ำเงิน ไม่มีตัวหนังสือ ไม่มีข้าว · ข้อสังเกต: หนังไม่ค่อยพอง ดูเรียบ ชิ้นเต๋าเท่ากันเป๊ะ · ไฟล์จริงเป็น JPEG · เจนในโหมดรูป (high ติดลิมิตเครื่องมือ 3 รอบ) ⏸️ รอผู้ใช้ผ่าน

### ผู้ใช้ 2026-12-17 รอบตรวจ: ไม่ผ่านสักแผ่น "เอาแบบที่มันสมจริงๆอะ" → เจนใหม่ (เนื้อวัวผ่านแล้ว ไม่ต้องทำ)
ตรวจเทียบของจริงก่อนเจน (สิ่งที่ไม่สมจริงในรอบ 1):
- หมู: หมูสับดิบและสุกเป็นลูกเต๋าเท่ากัน ของจริงร่วนเป็นเม็ดเล็กไม่เท่ากัน สุกแล้วเกาะเป็นก้อนเล็กๆ มีน้ำมันเยิ้ม · ก้อนหมูไม่มีลายเนื้อ
- ไก่: สะโพกเป็นแผ่นชมพูเรียบ ไม่มีหนัง · กระดูกเป็นกระดูกการ์ตูน (หัวกลมสองข้าง) ของจริงเป็นกระดูกสะโพกท่อนสั้น
- กุ้ง: ชิ้นเล็กไป · ใกล้ของจริงแล้ว แต่สีเปลือกเหมือนกล่องเทาเรียบ
- หมูกรอบ: หนังเรียบ ไม่พอง ของจริงหนังพองเป็นตุ่มฟองกรอบ สีทองเข้มไม่เท่ากัน · เต๋าเท่ากันเป๊ะ ของจริงหั่นไม่เท่ากันและมีหนังแตก
- เขียงหมูสับ/หมูกรอบ: เจนก่อนรูปของผ่าน และใช้รูปเนื้อที่ไม่สมจริง → เจนใหม่หลังรูปของผ่านแล้ว แนบรูปที่ผ่าน
รอบ 2 (2026-12-17, Gemini บัญชีที่ 2 โหมด Auto เพราะบัญชีแรกโควตาหมดและบัญชีฟรีเลือก Hydrogen ไม่ได้) ไฟล์ `refs/food/basil-<เนื้อ>-items-r2.jpg` ✅ ผู้ใช้ "ผ่านทั้ง 4" (2026-12-17) = รูปหลักของเนื้อนั้น แทนรูปรอบ 1:
- หมู: ก้อนมีลายมัน · หมูสับร่วนเม็ดไม่เท่ากัน · สุกเป็นก้อนเล็กมีกระเทียมพริก = ดีขึ้นชัด
- ไก่: สะโพกมีหนังและกระดูกโผล่ · สุกร่วนดี · ยังเหลือ: สับดิบยังเป็นก้อนเหลี่ยม กระดูกยังทรงการ์ตูน
- กุ้ง: ตัวใหญ่ขึ้น หนวดยาว เปลือกมีลาย · แกะแล้วมีเส้นหลัง กองเปลือก · ผู้ใช้: ถ้ามีโมเดลเดิมใช้ได้ให้ใช้เดิม → กุ้งดิบใช้ `PrawnRaw` เดิม ใช้รูปนี้แค่กุ้งแกะกับกุ้งสุก
- หมูกรอบ: หนังมีจุดไหม้และตุ่มมากขึ้นนิดหน่อย ชิ้นยังเป็นเต๋าเกือบเท่ากัน = ดีขึ้นไม่มาก
บรรทัดเพิ่มใน prompt ทุกเนื้อ: `Realism matters most: every piece must read instantly as the real food at a Thai market stall: real shapes, irregular natural sizes, real colours and textures, never neat identical cubes.`

## B เนื้อวัว: รูปแยกตามมินิเกม (ผู้ใช้ 2026-12-17 "ทำแยกได้ก็แยกตามมินิเกม")
`basil-beef-items.webp` (ผ่านแล้ว) = แผ่นรวมของกับจาน · แชตใหม่ต่อแผ่น แนบรูปที่ผ่านแล้วทุกครั้ง
**เขียง** แนบ `basil-beef-items.webp` → `basil-beef-board.webp`
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same chunky stud voxel / toy-brick style as the attached picture: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded bright colours. It shows the beef slicing minigame step by step. The same round thick wooden Thai chopping block (a cross-section of a tree trunk, light wood with growth rings, chunky stepped edge) is drawn six times in a 3 by 2 grid with wide gaps, always the same size, the same 3/4 view from above. Only what lies on the board changes, and the beef is exactly the steak and slices from the attached picture:
1. Before: the whole raw deep red steak with its thin cream fat line, lying on the board.
2. Cutting: the first third of the steak cut into three thin slices leaning away from the rest, the rest of the steak still whole.
3. Almost done: most of the steak cut into thin slices, only a small end left.
4. Done, perfect: all of it cut into thin even slices fanned out neatly in a row, exactly like item (b) in the attached picture. This looks the best.
5. Funny mistake, too thick: three fat clumsy chunks instead of slices, one bent and stretched like a rubber eraser with a springy wobble, clearly tough and chewy.
6. Funny mistake, messy: ragged torn slices of all different sizes, small red scraps flung around the board.
Every step must be easy to tell apart at a glance.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no knife.
```
**กระทะ** แนบ `basil-beef-items.webp` + `basil-squid-wok-states.webp` (ขั้น 1-2 เหมือนหมึกทุกอย่าง) → `basil-beef-wok.webp`
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same chunky stud voxel / toy-brick style as the attached pictures: small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded bright colours. It shows one dish, Thai beef and holy basil stir-fry, cooking step by step. The same wok as in the second attached picture is drawn six times in a 3 by 2 grid with wide gaps, always the same size, seen from above at a steep angle so the food inside is fully visible. Only the food changes, and the beef is exactly the slices from the first attached picture:
1. Exactly like step 1 of the second attached picture: a small pool of hot golden oil with the coarse red and cream pounded chilli and garlic just dropped in.
2. Exactly like step 2 of the second attached picture: the chilli and garlic fried, garlic golden, the oil stained orange-red.
3. The raw thin deep red beef slices with their cream fat lines just added on top of the chilli and garlic, still raw and red.
4. Seared over high heat after one quick toss: the slices browned and curled at the edges, coated in a thin glossy brown sauce.
5. Finished: the same beef with dark green wilted holy basil leaves and bits of red chilli mixed through, glossy, a little steam. This is the perfect, ready state and looks the most delicious.
6. Burnt: the slices shrunken, dark and dry, the leaves black, the sauce dried to a black crust on the wok, dark smoke.
Every step must be easy to tell apart at a glance by colour alone.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no spatula, no stove, no flames.
```
- เขียง: `refs/food/basil-beef-board.jpg` (2026-12-17, Gemini บัญชีที่ 2 โหมด Auto) 6 ขั้นครบ: สเต๊ก · หั่น 1/3 · เกือบหมด · พัดบางเสร็จ · ชิ้นหนาเหนียว · ฉีกขาดเศษกระเด็น · ไม่มีตัวหนังสือ ไม่มีมือ ไม่มีมีด · ข้อสังเกต: ขั้น 3 กับ 4 ใกล้กัน (3 ยังมีปลายชิ้น) ⏸️ รอผู้ใช้ผ่าน
- กระทะ: `refs/food/basil-beef-wok.jpg` (2026-12-17) ขั้น 1-2 เหมือนหมึก · เนื้อดิบแดงมีมัน · ผัดน้ำตาลขอบงอ · ใส่กะเพรามีไอ · ไหม้ดำควัน · ไม่มีตัวหนังสือ ไม่มีมือ ⏸️ รอผู้ใช้ผ่าน

## เนื้ออื่น: รูปแยกตามมินิเกม (ใช้แม่แบบ B แทนเนื้อ + บรรทัด Realism · แนบ `basil-<เนื้อ>-items-r2.jpg` · กระทะแนบ `basil-squid-wok-states.webp` ด้วย)
มินิเกมเขียงตามตาราง "สูตรจริง" · กระทะ: ไก่ขั้น 4 = สุกครึ่งยังชมพู, หมูกรอบใส่หลังซอส ขั้น 6 = หนังนิ่ม
- หมูสับ เขียง: `refs/food/basil-pork-board-r2.jpg` (รอบ 2 แทน `basil-pork-board.webp`) ก้อนหมูมีลายมัน · หั่นเป็นแท่ง · สับหยาบ · สับละเอียดร่วนเสร็จ · สับแรงเกินกระเด็น · สับน้อยยังเป็นก้อน · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ขั้น 2-3 และ 6 ยังเป็นก้อนเหลี่ยม ⏸️ รอผู้ใช้ผ่าน
- หมูสับ กระทะ: `refs/food/basil-pork-wok.jpg` ขั้น 1-2 เหมือนหมึก · หมูดิบก้อนชมพู · ร่วนน้ำตาล · ใส่กะเพรามีไอ · ไหม้ดำ · ไม่มีตัวหนังสือ ⏸️ รอผู้ใช้ผ่าน
- ไก่ เขียง: `refs/food/basil-chicken-board.jpg` (รอบ 2 บัญชีนิสิต Hydrogen; รอบ 1 กระดูกการ์ตูน ขั้น 4 เป็นเต๋า ไม่ผ่าน) สะโพกมีหนัง · เลาะกระดูก · สับหยาบ · สับร่วนเสร็จ · กระดูกดีดหนี · สับกระเด็น · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: กระดูกยังทรงการ์ตูนนิดหน่อย (เหมือนในรูปของที่ผ่าน), ขั้น 1 ดูคล้ายแฮม ⏸️ รอผู้ใช้ผ่าน
- กุ้ง เขียง: `refs/food/basil-shrimp-board.jpg` (Hydrogen, แนบ `states-2-prawn-fish.jpg` ให้กุ้งดิบเหมือน `PrawnRaw`) ทั้งตัว · เด็ดหัว · แกะ 1 ตัว · แกะครบหางติด+กองเปลือก · กุ้งดีดหนี · แกะเละเปลือกติด · ไม่มีตัวหนังสือ ไม่มีมือ ⏸️ รอผู้ใช้ผ่าน
- **ชุดกะเพรา 5 เนื้อ ครบ 10 แผ่นแล้ว (2026-12-18)** รอผู้ใช้ผ่าน · ไม่มีงานรูปค้างของ session นี้
- กุ้ง กระทะ: `refs/food/basil-shrimp-wok.jpg` ขั้น 1-2 เหมือนหมึก · กุ้งดิบเทา · สุกส้มงอในซอส · ใส่กะเพรามีไอ · ไหม้ดำ · ไม่มีตัวหนังสือ ⏸️ รอผู้ใช้ผ่าน
- ไก่ กระทะ: `refs/food/basil-chicken-wok.jpg` (รอบ 3 แชตใหม่ แนบ `basil-pork-wok.jpg` เป็นแบบ; สั่งแก้ในแชตเดิมได้รูปซ้ำ) ขั้น 1-2 เหมือนหมึก · ไก่ดิบก้อนร่วน · สุกครึ่งยังชมพู · สุกเหลืองอ่อนใส่กะเพรา · ไหม้ดำ · ไม่มีตัวหนังสือ ⏸️ รอผู้ใช้ผ่าน
- หมูกรอบ เขียง: `refs/food/basil-crispypork-board-r2.jpg` (รอบ 2 แทน `basil-crispypork-board.webp`) ทั้งแผ่น · ผ่าเป็นแท่ง · หั่นครึ่ง · ชิ้นพอดีคำเห็น 3 ชั้น · หนังแตกกระเด็น · บี้แบนหนังหลุดมันเยิ้ม · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ชิ้นยังค่อนข้างเหลี่ยม (เหมือนรูปของที่ผ่าน) ⏸️ รอผู้ใช้ผ่าน
- หมูกรอบ กระทะ: `refs/food/basil-crispypork-wok.jpg` (รอบ 4, 2026-12-18, บัญชี gmail Plus /u/0 เพราะในแผงไม่มีบัญชีนิสิต, **ไฮโดรเจน สูง**; รอบ 1-3 ไม่ผ่านหรือ Gemini ล่ม) ขั้น 1-2 เหมือนหมึก · ซอสน้ำตาลเข้มยังไม่มีหมู · ใส่หมูกรอบหนังทอง · ใส่กะเพรามีไอ · หนังนิ่มซีดแช่ซอส (ไม่ไหม้) · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ชิ้นยังค่อนข้างเหลี่ยม ⏸️ รอผู้ใช้ผ่าน
- โหมดที่ใช้: เนื้อวัว/หมูสับ (4 แผ่น) = บัญชีฟรี /u/1 โหมด Auto · ไก่ กุ้ง เขียงหมูกรอบ = บัญชีนิสิต ไฮโดรเจน (ระดับค่าเริ่มต้น = ต่ำ) · ผู้ใช้ 2026-12-18 "อันเก่าไม่เป็นไร" ไม่ต้องเจนใหม่
- **ขั้นต่อไปเดิม (2026-12-17 19:00):** เขียงไก่ใหม่ (กระดูกสะโพกจริงท่อนสั้นงอ, ขั้น 1 สะโพกมีหนังเหลือง, ขั้น 4 เม็ดร่วนไม่ใช่เต๋า) → กระทะไก่ → กุ้ง เขียง/กระทะ → หมูกรอบ เขียง/กระทะ → แล้วไปไฟล์ 63-66 · ใช้บัญชีนิสิต `gemini.google.com/app` (Hydrogen ได้, กด Enter ส่ง)
- แม่แบบเขียงเนื้ออื่น: ประโยคเปิดเดียวกับ B + บรรทัด Realism · ขั้น 1 ของดิบทั้งชิ้น · 2-3 กำลังทำ · 4 เสร็จสวย "exactly like the ... in the attached picture" · 5-6 พลาดตลกตามตาราง · ท้าย `no knife, no cleaver`

## โมเดลกะเพราหลายเนื้อ (session โมเดล 2026-12-17) บรรทัดละชิ้น
- รอบ 1 ไม่ผ่าน (ผู้ใช้): "รูปไม่สวยเลย สไตล์ไม่เหมือนเกมเดิม ไม่ทำตามรูป" "ดูไม่น่ากินเหมือนอันเก่า" · สาเหตุ: ปั้นเป็นกล่องเรียบสีทึม ไม่ได้ใช้วิธีของโมเดลเก่า (ต้มยำ ปลาเผา กุ้งเผา กะเพราหมึก), ใบกะเพราเป็นแท่ง, หมูในจานก้อนใหญ่, หนังไก่เป็นขั้นบันได · แก้: ศึกษา .py ของของเก่าแล้วทำวิธีเดียวกัน ส่งภาพ 3 ช่อง ใหม่|ref|เก่า ทีละชิ้น เริ่มจานหมูสับ
- ไฟล์รอบ 1 (ยังไม่ผ่าน อย่าใช้): `models/basil{pork,chicken,crispy}{kit,raw,prep,cooked,dish}.py` render อยู่ใน `models/out/` ยังไม่ export ลง `src/shared/Models`
- กุ้ง: แก้ `basilshrimpkit.py` ตามรูป r2 แล้ว (สีขาวเทา ตัวอ้วน กองเปลือกไม่มีหัว จาน 7 ตัว) ยังไม่ export · กุ้งดิบใช้ `PrawnRaw` เดิม
- ชื่อที่โค้ดครัวเรียก: `Basil<Pork|Chicken|Crispy>Raw/Food/Dish` ชิ้น `meat1..6` ไก่มีชิ้น `bone` (KitchenLook.Basil.Meats) ส่วนไฟล์โมเดลตั้งชื่อ Raw/Prep/Cooked/Dish ตามเนื้อวัว ต้องตกลงกับ session โค้ด
- ขั้นต่อไป: จานหมูสับแบบใหม่ → ผู้ใช้ผ่าน → ชิ้นถัดไป
- ต้นแบบที่ผู้ใช้ชี้ (2026-12-17) แทนต้มยำ/BasilDish: `prawnraw.py`, `skewer.py`, `saltfish.py`/`saltfishplate.py`, `thaicondiments.py` (ภาพใน `design/refs/kitchen/ingame-*`) = ชิ้นเล็กละเอียดเยอะ หลายเฉด · จานหมูสับลองแบบ BasilDish แล้ว (`out/BasilPorkDish`) ยังไม่ส่ง ทิ้งได้ · ต่อไป: หมูก้อนดิบ (BasilPorkRaw) วิธีของ prawnraw
- หมูก้อนดิบ `BasilPorkRaw` รอบ 2: `models/basilporkraw.py` เขียนใหม่แบบ prawnraw (หน่วยเมตร STUDS=6 ช่อง 1 ซม. หลายเฉด ไม่มีลาย stud บนอาหาร) ภาพ `models/out/BasilPorkRaw/vs_ref_3panel.png` (ใหม่|ref|PrawnRaw ในเกม) ⏸️ ส่งให้ผู้ใช้แล้ว รอผ่าน · ยังไม่ export ลง src
- พบสาเหตุภาพ render เพี้ยน (2026-12-17): studlib ขยายทุกกล่องตามจำนวนกล่อง (0.06 มม. ต่อกล่อง ในหน่วยของโมเดล) โมเดลหลายร้อยกล่องที่ชิ้นเล็กเลยบวมจนลาย/ปุ่มหาย (ภาพของเนื้อวัวและรอบ 1 ก็โดน) · แก้: วาดเป็นหน่วย ซม. ผ่าน `models/basilset.py` (`Cm`, `cm_bones`, STUDS=0.06) · ปุ่ม stud เล็กแบบในรูป = กล่องนูน `basilset.pip` ช่องละปุ่ม
- หมูก้อนดิบ `BasilPorkRaw` รอบ 3: มีปุ่ม stud ตามรูป ลายมันบน/ข้าง ภาพ `models/out/BasilPorkRaw/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-17 · 1,154 กล่อง (Part เยอะ ต้องลองใน Play ว่าไม่แลค) · export แล้ว (src/shared/Models/BasilPorkRawData.luau)

## โค้ด 5 เนื้อ (session basil-meats-code, 2026-12-17)
- ✅ เล่นได้ครบ 5 เนื้อใน Play: เขียง 5 มินิเกม (`src/client/Ui/MeatCuts.luau`) → ครก → กระทะตามลำดับต่อเมนู (`GameConfig.Wok.Steps`) → เท → เสิร์ฟถึงโต๊ะ ไม่มี error · ยังไม่ commit ไม่ได้เซฟ place
- แก้แล้ว: `GameConfig` `Core/Wok` `tests/Wok.spec` `KitchenService` `RunStateService` `Ui/{MeatCuts,SquidGame,WokFood,WokGame,PrepPlate,HeldView,NextStop,FridgeShelves,Pieces}` `Config/{Icons,KitchenLook,Names,StoreroomLook,CustomerLook}` `Lib/Piece`
- gate: rojo, lune 117, selene ผ่าน · stylua ไม่ผ่านแค่ `src/shared/Models/BasilBeef*`/`BasilShrimp*` (ไฟล์ของ session โมเดล ให้รัน stylua)
- สีดิบ/สุกใน `KitchenLook.Basil.Meats` ดูดจากรูป ref แล้ว
- ❌ ยังไม่ตรง ref (ภาพเทียบ: scratchpad `basil-meats-vs-ref.jpg`): ชิ้นบนเขียง กระทะ จานบนมือ ยังเป็น "วงหมึกย้อมสี" (`Pieces.meat`) · จานหมูสับ/ไก่/หมูกรอบเป็นจานหมึกตัวแทน · สเต็ก `BasilBeefRaw` เล็กเกินบนเขียง
- ขั้นต่อไป: พอโมเดล Prep/Cooked ของแต่ละเนื้อมา ให้ `Pieces.meat` / `WokFood` ใช้ชิ้นของโมเดลนั้น (เนื้อวัวชื่อกระดูก `slice{i}` / `bit{i}` ไม่ใช่ `meat{i}`) แล้วลบบรรทัดใน `Icons.luau` STANDIN · ขยายสเต็กบนเขียง · กติกาเขียง/กระทะ/ราคายังเป็นร่าง รอผู้ใช้ผ่าน
- หมูสับบนเขียง `BasilPorkPrep` รอบ 3: `models/basilporkprep.py` วิธีเดียวกับหมูก้อน (ช่อง 1 ซม. ก้อนละ 2-4 ช่อง ร่องระหว่างก้อน มันเม็ดเล็กกระจาย 16 เม็ดหลุดรอบกอง) ชิ้น meat1..6 ภาพ `models/out/BasilPorkPrep/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-17 · 1,277 กล่อง · export แล้ว
- หมูสับผัดสุก `BasilPorkCooked` รอบ 3: `models/basilporkcooked.py` ก้อนน้ำตาล 42 ก้อน กระเทียม 14 พริก 8 (ชิ้นกลาง `basilset.chilli/garlic` ใช้ร่วมทุกเนื้อ) ไม่มีน้ำซอสและใบตามรูป c ชิ้น meat1..6 + bit1..8 ภาพ `models/out/BasilPorkCooked/vs_ref_3panel.png` ❌ ผู้ใช้ไม่ผ่าน 2026-12-18 "มันดูไม่น่ากินอะ" · ยังไม่ export · แจ้ง session โค้ด: ไม่มี pool/leaf แบบ BasilFood
- กุ้ง (ผู้ใช้ 2026-12-18 "กุ้งเผาเราอะเป็นโมเดลเก่าดีกว่า ไม่เอาโมเดลที่ใหม่ อันนี้ไม่สวย เปลี่ยนรูปดีกว่า"): หยุดทำ `basilshrimpkit.py`/`BasilShrimp*` ไม่ export · ใช้ `PrawnRaw` เดิม รอ session รูปเจนรูปกุ้งใหม่ให้ตรงโมเดลเก่า แล้วค่อยทำกุ้งแกะ/กุ้งสุกจาก PrawnRaw
- หมูสับผัดสุก `BasilPorkCooked` รอบ 4: ก้อนกลมร่วน 40 ก้อน (โดมขอบเข้ม กลางสว่าง ขอบบิ่นเหมือนดอกไม้ ร่องระหว่างก้อน) กองเตี้ยลง สีน้ำตาลทองอมแดง 8 เฉด จุดเงาซอส 12% พริกกับกระเทียมสีสดขึ้น (แก้ใน basilset.BITS) ภาพเทียบช่องขวา = กุ้งเผาสุกของเพื่อน `models/out/BasilPorkCooked/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · 1,246 กล่อง · export แล้ว
- จานกะเพราหมูสับ `BasilPorkDish` รอบ 4: `models/basilporkdish.py` กองหมูจาก `basilporkcooked.heap()` (แยกเป็นฟังก์ชัน ผลหมูสุกเหมือนเดิมทุกไบต์) บนจานกลาง `basilset.plate` (ขาว ขอบน้ำเงินบาง เส้นเทาขั้นใน) น้ำซอส ใบกะเพรา 8 + ยอด 4 (`basilset.leaf` ใบรีปลายแหลม เส้นกลางใบอ่อน) bones root/plate/food เหมือน BasilBeefDish ภาพ `models/out/BasilPorkDish/vs_ref_3panel.png` (ขวา = จานกุ้งเสียบไม้ของเพื่อน) ⏸️ ส่งแล้ว รอผ่าน · 2,340 กล่อง (เยอะที่สุด ต้องลอง Play) · ยังไม่ export
- แบ่งงาน (ผู้ใช้ 2026-12-18 "แยกให้ตัวอื่นเลย"): session นี้ทำหมูสับอย่างเดียว และเป็นเจ้าของ `models/basilset.py` คนเดียว ส่วนไก่ เนื้อ และหมูกรอบย้ายไป session basil-chicken-model, basil-beef-model และ basil-crispy-model
- ชิ้นกลางใน `models/basilset.py` ที่เนื้ออื่นใช้ได้ (สถานะ 2026-12-18):
  - `Cm`: วาดเป็นหน่วยซม. ตั้ง `STUDS = 0.06`
  - `pip`: ปุ่ม stud
  - `cm_bones`
  - `BITS` + `chilli()`, `garlic()`: สีสดขึ้นตอนหมูสุกรอบ 4
  - `PLATE` + `plate()`, `PLATE_R` 0.145, `WELL_Z`: จานขาวขอบน้ำเงินบาง
  - `LEAF` + `leaf()`: ใบรีปลายแหลม 10 แถว มีเส้นกลางใบ ไม่มีแถบสว่าง
  - ถ้าแก้ชิ้นไหนจะจดไว้ตรงนี้
- เนื้อวัวดิบ `BasilBeefRaw` รอบ 2 (session เนื้อวัว 2026-12-18): `models/basilbeefraw.py` เขียนใหม่วิธีหมูก้อน (ช่อง 1 ซม. วาดเป็น ซม. ปุ่ม stud ทุกช่อง แดง 6 เฉด มันขอบหลัง/ปลายซ้าย เส้นมันรูป C เส้นมันไต่ขึ้นแยกกลีบขวา รอยเงา) 1,038 กล่อง ภาพ `models/out/BasilBeefRaw/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว (src/shared/Models/BasilBeefRaw*) · ไฟล์ BasilBeef* ใน src ผ่าน stylua แล้ว (ยังเป็นรอบ 1) · `basilbeefkit/prep/cooked/dish.py` ยังเป็นรอบ 1 ต้องทำใหม่ทีละชิ้น

## ไก่ (session basil-chicken-model, 2026-12-18) บรรทัดละชิ้น
- ไก่ดิบ `BasilChickenRaw` รอบ 2: `models/basilchickenraw.py` เขียนใหม่แบบหมูก้อน (ซม. ช่อง 1 ซม. ปุ่ม pip ทุกช่องบน) สะโพกนอนแกน +x หน้าตัดชมพูเป็นวง+ปลายกระดูกที่ -x, หนังครีมคลุมบนและด้าน -y ขอบนูน 6 มม., ชมพูเรียวไปกระดูก+ข้อต่อปลายชมพู · 1,096 กล่อง · ภาพ `models/out/BasilChickenRaw/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว (`src/shared/Models/BasilChickenRawData.luau` 255k ตัวอักษร เกินเพดาน Script.Source ตาม warning เหมือนหมูก้อน 268k ต้องลองใน Studio) · ภาพเทียบทำด้วย scratchpad `panel3.py` (ref crop 50,285,345,480)
- ไก่สับบนเขียง `BasilChickenPrep` รอบ 2: `models/basilchickenprep.py` 14 ก้อนหยาบ (Voronoi) ท็อปเรียบ ขอบลดขั้น ร่องลงถึงเขียง เศษหลุด 7 ชิ้น กระดูกท่อนข้อ 2 ข้างวางขวาล่าง ชิ้น meat1..6 + bone · 789 กล่อง · ภาพ `models/out/BasilChickenPrep/vs_ref_3panel.png` (ref crop 365,290,660,490) ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว
- ไก่ผัดสุก `BasilChickenCooked` รอบ 2: `models/basilchickencooked.py` ใช้ `basilporkcooked.heap` (ที่ผ่านแล้ว) สีทองอ่อน 8 เฉด ก้อน 46 กระเทียม 8 พริก 9 + น้ำซอสสีอำพันใต้กองล้นออกมา 4 เฉด (บาง 4 มม. อยู่ใน meat1..6) ชิ้น meat1..6 + bit1..8 · 1,863 กล่อง (เยอะ ต้องลอง Play) · ภาพ `models/out/BasilChickenCooked/vs_ref_3panel.png` (ref crop 685,290,950,480) ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว (Data 389k ตัวอักษร เกินเพดาน Script.Source ต้องลองใน Studio) · แจ้ง session โค้ด: ไก่มีน้ำซอสในโมเดลแล้ว
- จานไก่ `BasilChickenDish` รอบ 2: `models/basilchickendish.py` แบบ basilporkdish: จานกลาง + น้ำซอสอำพันเต็มหลุมจาน + กองไก่ทอง (heap R 8.2 ซม. 30 ก้อน) ใบ 6 + ยอด 4 พริก 8 กระเทียม 4 · bone plate/food · 2,031 กล่อง (เยอะสุด) · ภาพ `models/out/BasilChickenDish/vs_ref_3panel.png` (ref crop 980,275,1295,485) ⏸️ ส่งผู้ใช้แล้ว รอผ่าน · ยังไม่ export · ใบกะเพรา (basilset.leaf) แคบและเข้มกว่า ref ชิ้นกลาง ห้ามแก้ ถามผู้ใช้แล้ว
- ⚠️ ผู้ใช้ 2026-12-18 หลังดูจานไก่: "โมเดลอันใหม่มายังไม่สวยเท่าไรมีเวลาค่อยแก้" → ชุดไก่ทั้ง 4 ชิ้น (ดิบ เขียง สุก จาน) ใช้ไปก่อน แต่ยังไม่สวย ต้องกลับมาแก้ภายหลัง · จุดที่รู้แล้ว: ไก่ดิบหน้าตัดยังเหลี่ยม หนังข้างเรียบเกิน, เขียงกระดูกตรงไม่โป่งปลาย, สุกก้อนเหลี่ยมไม่ฟูเป็นดอก, จานใบกะเพรา (basilset.leaf) แคบเข้ม ขอบจานน้ำเงินหนา ซอสในเงาเข้ม · จาน export แล้ว 2026-12-18 (ผู้ใช้สั่ง ใช้ไปก่อน)
- ขั้นต่อไป: อกไก่รอรูป `basil-chicken-parts.jpg` · มีเวลาค่อยแก้ความสวยตามรายการข้างบน
- ผู้ใช้สั่ง (2026-12-18, ส่งต่อผ่าน session หลัก): "โมเดลไก่มันเอามาสับได้หลายอย่างนะ อกไก่ไรงี้ น่องสะโพกอะ" → ไก่ดิบมีหลายส่วน (อย่างน้อยอกไก่ + น่อง/สะโพก) หยิบส่วนไหนไปสับก็ได้ ได้ไก่สับแบบเดียวกัน
- รูปที่ผ่านแล้ว (`basil-chicken-items-r2.jpg`, `basil-chicken-board.jpg`) มีแค่ **สะโพกติดน่องมีกระดูก** (ปั้นแล้วคือ BasilChickenRaw) · **อกไก่ยังไม่มีรูป ห้ามปั้นเดา** → ⏸️ รอผู้ใช้เจนรูปจาก prompt ข้างล่าง (แนบ `basil-chicken-items-r2.jpg` เซฟเป็น `design/refs/food/basil-chicken-parts.jpg`)
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached picture: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded colours, the same pale pink meat and cream-yellow skin colours as the chicken thigh in the attached picture.
Realism matters most: every piece must read instantly as the real food at a Thai market stall: real shapes, irregular natural sizes, real colours and textures, never neat identical cubes.
Three raw chicken cuts as bought at a Thai fresh market, in one row, left to right, all in the same 3/4 view and the same scale as the attached thigh, each with a wide empty gap around it, nothing touching:
(a) a whole boneless skinless chicken breast fillet: a plump teardrop shape, thick at one end and tapering to a thinner point, smooth pale pink with faint lengthwise muscle lines, the small inner fillet strip lying along its underside edge,
(b) a raw chicken drumstick: a rounded meaty end covered in pale cream-yellow skin with small bumps, tapering to the bare bone knuckle,
(c) a raw bone-in chicken thigh with skin, exactly like the thigh in the attached picture.
All raw, clearly uncooked.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no plate, no knife.
```
- หมูกรอบก้อนดิบ `BasilCrispyRaw` รอบ 2 (session หมูกรอบ 2026-12-18): `models/basilcrispyraw.py` เขียนใหม่วิธีเดียวกับหมูก้อน (ช่อง 1 ซม. วาดเป็น ซม. ผ่าน basilset.Cm ปุ่ม pip ทุกช่อง) หนังส้มทองหนา 1.3 ซม. แผ่นพองสีอ่อนนูน 8 แผ่น จุดไหม้ 7 จุด ขอบโค้งลงขั้นเดียว ด้านข้างลายชั้นคลื่น 8 ชั้น (น้ำตาลล่าง ชมพู ครีม ชมพู ชมพูอ่อน ครีม มันขาว) 1,308 กล่อง ภาพ `models/out/BasilCrispyRaw/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว (src/shared/Models/BasilCrispyRaw*) · ต่อไป: หั่นบนเขียง (BasilCrispyPrep) → กระทะ → จาน · สคริปต์ภาพ 3 ช่อง: scratchpad ของ session นี้ `panel3.py` (render `_ol` ตัดพื้นเขียว | ครอปรูป ref | กุ้งเผาช่อง 4 ของ ingame-grill-states-v2)
- หมูกรอบหั่นบนเขียง `BasilCrispyPrep` รอบ 2: `models/basilcrispyprep.py` ลูกเต๋า 7 ก้อน ขนาดไม่เท่ากัน (2.7-3.4 ซม.) วงหกเหลี่ยม+กลาง หนังขึ้น 3 ก้อน ตะแคงหันหนังออก 4 ก้อน หน้าตัดลายบางชมพูสลับขาว 9 ชั้น เศษหนังกรอบ 9 ชิ้น ชิ้น meat1..6 (ก้อนกลางอยู่ meat1) ใช้ palette ของก้อนดิบ 704 กล่อง ภาพ `models/out/BasilCrispyPrep/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว
- เนื้อหั่นบาง `BasilBeefPrep` รอบ 2: `models/basilbeefprep.py` 7 แผ่น (กระดูก slice1..7 หน้าไปหลัง) แผ่นแบนลายหินอ่อนไม่มีปุ่ม stud ตามรูป b (ช่อง 0.75 ซม.) แผ่นหน้าราบ แผ่นหลังเอนพิงแผ่นหน้า ห่างกัน 3.5 มม. กันซ้อน เรียงเฉียงแบบพัด 990 กล่อง ภาพ `models/out/BasilBeefPrep/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว · แจ้ง session โค้ด: ชิ้นเป็น slice1..7 (เดิม 6)
- หมูกรอบผัดสุก `BasilCrispyCooked` รอบ 2: `models/basilcrispycooked.py` ใช้ลูกเต๋าของ BasilCrispyPrep (`PREP.cube`) สีสุก (หนังทองเข้ม เนื้อน้ำตาลอ่อน มันครีม) 7 ก้อนวงชิด ตะแคงหันหนังออก 5 ก้อน บนแอ่งน้ำซอสสีคาราเมล มีหยดรอบ 4 หยด ไม่มีพริกกับกระเทียมตามรูป c ชิ้น meat1..6 + sauce 894 กล่อง ภาพ `models/out/BasilCrispyCooked/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว · แจ้ง session โค้ด: กระทะหมูกรอบมีชิ้น `sauce`
- จานกะเพราหมูกรอบ `BasilCrispyDish` รอบ 2: `models/basilcrispydish.py` จานกลาง `BS.plate` แอ่งซอส ลูกเต๋าสุก 7 ก้อน (ใหญ่กว่าในกระทะตามรูป d) ใบกะเพรา 10 ใบในช่องระหว่างก้อน พริก 6 ชิ้น ไม่มีกระเทียมตามรูป ชิ้น plate + food clip Idle/Serve แบบ BasilPorkDish 2,667 กล่อง (เยอะ ต้องลองใน Play) ภาพ `models/out/BasilCrispyDish/vs_ref_3panel.png` ✅ ผู้ใช้ผ่าน 2026-12-18 · export แล้ว
- ✅ หมูกรอบครบ 4 ชิ้น export แล้ว (`src/shared/Models/BasilCrispy{Raw,Prep,Cooked,Dish}{Data,Clips}.luau` รัน stylua แล้ว) · ชื่อกระดูก: Raw=`slab` · Prep=`meat1..6` · Cooked=`meat1..6`+`sauce` · Dish=`plate`+`food` · ขั้นต่อไป (session โค้ด): ให้ KitchenLook ชี้ `BasilCrispy.Food` ไปที่ `BasilCrispyCooked` (ตอนนี้ชี้ `BasilCrispyFood` ที่ไม่มี) และลองใน Play ว่าไม่แลค (จาน 2,667 กล่อง)
- เนื้อผัดสุก `BasilBeefCooked` รอบ 2: `models/basilbeefcooked.py` 11 แผ่นโค้ง (กลางโก่งเป็นอุโมงค์ ปลายงอเป็นขอบ) กองรูปดาวเตี้ย: วง 6 แผ่นบนพื้น + 4 แผ่นแบบกังหันชั้นบน + 1 แผ่นกลางบนสุด วางด้วย height map ไม่มีแผ่นทะลุกัน น้ำตาลซอส 7 เฉด (เข้ม-กลาง-อุ่น-ยอดสว่าง-อำพัน-เงาเปียก) ปุ่ม stud ทุกช่อง ไม่มีพริกกระเทียมตามรูป c ชิ้น slice1..11 1,936 กล่อง ภาพ `models/out/BasilBeefCooked/vs_ref_3panel.png` ⏸️ ส่งผู้ใช้แล้ว รอผ่าน · ยังไม่ export

### กุ้งชุดใหม่จาก PrawnRaw เดิม (ผู้ใช้ 2026-12-18 "กุ้งเผาเราอะเป็นโมเดลเก่าดีกว่า … เปลี่ยนรูปดีกว่า")
แนบ `refs/kitchen/ingame-prawnraw-v3.jpg` + `ingame-grill-states-v2.jpg` + `plating/ingame-plated-A.jpg` (+ `basil-pork-items-r2.jpg` เป็นแบบเลย์เอาต์) · gmail Plus /u/0 **ไฮโดรเจน สูง** · ห้ามออกจากหน้าแชตตอน Gemini ยังเจนอยู่ (คำตอบหาย)
- ของ+จาน: `refs/food/basil-shrimp-items-r3.jpg` (เจน 3 ครั้ง ครั้งแรกกุ้งดิบเทาเข้ม จานพันกันยุ่ง) กุ้งหัวเหลี่ยม ตาดำ ปล้องลายเหลือง ขาชมพูเหมือน PrawnRaw · ดิบเทาฟ้า · แกะเปลือกขาวฟ้า+กองเปลือก · สุกส้มแดง · จานกุ้ง 4 ตัวงอแยกชัด ซอสเงา กะเพราเขียว พริก · ไม่มีตัวหนังสือ ไม่มีข้าว · ข้อสังเกต: ดิบและสุกยังไม่งอเป็นตัว C เท่าในเกม ⏸️ ส่งแล้ว รอผู้ใช้ผ่าน
- เขียง: `refs/food/basil-shrimp-board-r2.jpg` (แทน `basil-shrimp-board.jpg`, แนบ PrawnRaw + grill-states + items-r3 + เขียงเนื้อ) ทั้งตัว 3 ตัว · แกะ 1 ตัว+เปลือก · แกะ 2 ตัว · แกะครบหัวหางติด+กองเปลือก · กุ้งดีดหนี · แกะเละเศษเปลือกติด · ไม่มีตัวหนังสือ ไม่มีมือ · ข้อสังเกต: ขั้น 2 แกะครบไปตัวหนึ่ง ไม่ใช่ครึ่งตัว ⏸️ ส่งแล้ว รอผู้ใช้ผ่าน
- ต่อไป: กระทะ `basil-shrimp-wok-r2.jpg` (แนบ PrawnRaw + grill-states + items-r3 + `basil-squid-wok-states.webp`)
