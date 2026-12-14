# 28 ท่ามือทำอาหาร + ของที่ขยับ (มินิเกมในครัว, รูปท่าก่อนทำแอนิเมชัน)

ผู้ใช้ (2026-12-14): ท่าทำอาหาร = **"มือผู้เล่น + ของขยับ"** · ความรู้สึก "เอาแนวๆ cooking mama อะ + plate up + overcook" (ยืมแค่ความรู้สึก ห้ามลอกชื่อ ตัวละคร ภาพ) · ครัวแบบ A สถานีละขั้น ห้อง 48 x 20 ผู้เล่นจัดอุปกรณ์เอง · ขั้นต่อเมนูอยู่ใน `design/kitchen-steps.md`
สถานะ: ✅ ผู้ใช้เจนเองใน Gemini แล้วตอบ "ชอบนะ" (2026-12-14) ทั้ง K1 และ K2 · รูป `design/refs/kitchen/K1-prep-hands.jpg` `K2-fire-hands.jpg`
- ใช้รูปเป็นแบบ **ท่าและจังหวะ** ส่วนหน้าตาอุปกรณ์ใช้โมเดลที่มีอยู่: K1 ใช้มีดปังตอ (มีโมเดล `Cleaver`) · K2 แถวผัดวาดเป็นเตาแก๊สหัวเดียว ใช้ `WokStove` ของเรา · ปลาบนเตาอั้งโล่ในรูปเป็นปลาเทา ของจริงเป็นกะพงแดง · มือ K1 เป็นมือก้ามเหลือง K2 เป็นมือบล็อกสีเนื้อ ในเกมใช้แขนอวาตาร์ของผู้เล่นเอง
- จังหวะที่ชอบในรูป: เฟรม 2 มีประกายระเบิดตรงจุดกระแทก (มีดลง สากลง ไม้เสียบทะลุ) เศษกระเด็น เส้นความเร็ว · K2 กระทะโยนของลอยเป็นโค้ง ไฟพุ่ง · ตักข้าวเป็นโดม ของตกแต่งด้วยประกายตอนจบจาน

**มือคือแขนของตัวละครผู้เล่นเอง** (R15 อวาตาร์ของแต่ละคน หน้าตาไม่เหมือนกัน ดู `design/refs/camera/cam-hands-C.jpg`) → แอนิเมชันจะทำเป็นคลิป R15 ด้วย `roblox-animation` ส่วนของที่ขยับ (มีด กระทะ อาหาร) เป็นคลิปของโมเดล stud เดิม · รูปจึงวาดมือเป็นมือบล็อกเรียบๆ ใส่แขนเสื้อเรียบ ให้ดูท่าอย่างเดียว ไม่ต้องเหมือนอวาตาร์คนไหน

ทำทีละรูป ชุดละ 1 แชตใหม่ · มี 2 รูป:
- **K1 ขั้นเตรียม:** หั่น · ตำ · เสียบไม้กุ้ง · พอกเกลือปลา
- **K2 ขั้นไฟและจัดจาน:** พลิกบนเตาถ่าน · พัดไฟเตาอั้งโล่ · ผัดกระทะไฟพุ่ง · ตักข้าว · จัดจาน

แต่ละแถว = 1 ท่า 3 เฟรม (เตรียม → จังหวะที่แรงที่สุด → ผลลัพธ์) · มุมกล้องเหมือนตอนเล่นจริง: บุคคลที่ 1 กล้องซูมเข้าที่อุปกรณ์ มองลงเฉียง มือเข้ามาจากขอบล่างจอ

หลังอนุมัติ: ทำทีละท่า เริ่มท่าของกุ้งเผา (เมนูเริ่มต้น: เสียบไม้ → พลิก → จัดจาน) → ลองในเกมจริงจากกล้องบุคคลที่ 1 → ผู้ใช้ตัดสิน → ท่าถัดไป

บทเรียนจาก prompt ก่อนๆ: บรรยายรูปร่างกับสีแทนชื่อ · อุปกรณ์ในรูปเป็นแบบที่อนุมัติแล้ว (แนบรูป) · ไม่มีตัวหนังสือ · ท่าแขนต้องไม่ทะลุตัวหรือของ (บทเรียนท่าไหว้ PROFILE)

## K1 ขั้นเตรียม
แนบ: `design/refs/equipment/A-kitchen-starter.jpeg` (เขียงกับมีด) · `design/refs/equipment/R-kitchen-props.jpg` (ครกหิน) · `design/refs/food/H-ingredients.jpeg` (หมึก พริก กุ้ง ปลา เกลือ)
เซฟเป็น `design/refs/kitchen/K1-prep-hands.jpg`

```
First-person animation key-pose sheet for a cozy, lively Roblox Thai seaside street-food cooking game. Match the colours and the chunky stud voxel style of the attached pictures, and use the cutting board, knife, stone mortar and ingredients exactly as they look in them.
Camera: first-person view from the cook's eyes, zoomed in on the kitchen tool on a counter, looking down at about 45 degrees. The cook's two hands and forearms come in from the bottom edge of the frame. The hands are simple chunky blocky toy-figure hands with plain short sleeves, the same in every frame, drawn bold and big so the motion is easy to read. Fun, bouncy, energetic, with motion lines, little sparkles and small bursts on the strongest frame, like a cheerful cartoon cooking minigame. Every tool stays the same size and in the same place in its row.
Four rows, each row is one action shown as three frames from left to right (1 ready, 2 the strongest moment, 3 result), with small grey numbers 1 2 3 under the columns:
Row 1, slicing squid: (1) left hand holds a whole pale pink squid body on the wooden board, right hand raises the knife high; (2) the knife chops down through the body with a motion arc and a small chop burst, a thick ring falls away; (3) a neat pile of thick squid rings and the tentacles on the board, the knife resting beside them.
Row 2, pounding chillies in the stone mortar: (1) left hand steadies the dark speckled stone mortar holding whole small red and green chillies, right hand lifts the wooden pestle high; (2) the pestle slams down into the bowl, chilli bits and seeds jump out a little, a small burst; (3) the chillies are a rough lumpy red mash in the bottom of the mortar, the pestle leaning in it.
Row 3, skewering prawns: (1) left hand holds three raw grey-blue tiger prawns lined up, right hand holds a long thin bamboo skewer pointed at them; (2) the skewer pushes through all three prawns at once with a quick swoosh line; (3) three prawns neatly on one skewer, held up proudly.
Row 4, salt-crusting a red snapper: (1) a whole raw red snapper lies on the board, right hand scoops a big handful of coarse white salt from a small pot; (2) both hands pat and rub the salt onto the fish in a circular motion, salt grains flying; (3) the whole fish is covered in a thick white salt crust with only the tail and head showing.
Plain light grey background behind the counter, soft even light, readable from far away. No text, no letters, no words anywhere except the small numbers 1 2 3. No faces, no bodies, only hands and forearms.
```

## K2 ขั้นไฟและจัดจาน
แนบ: `design/refs/equipment/A-kitchen-starter.jpeg` (เตาถ่าน หม้อหุงข้าว) · `design/refs/equipment/B-kitchen-upgrade.jpeg` (เตาผัด) · `design/refs/equipment/U-thai-cookware.jpg` (เตาอั้งโล่) · `design/refs/equipment/R-kitchen-props.jpg` (พัดไม้ไผ่ ที่คีบ) · `design/refs/food/G-dishes.jpeg` (จานเสร็จ)
เซฟเป็น `design/refs/kitchen/K2-fire-hands.jpg`

```
First-person animation key-pose sheet for a cozy, lively Roblox Thai seaside street-food cooking game. Match the colours and the chunky stud voxel style of the attached pictures, and use the charcoal grill, clay bucket stove, wok burner, rice cooker, bamboo fan, tongs and finished dishes exactly as they look in them.
Camera: first-person view from the cook's eyes, zoomed in on the cooking tool, looking down at about 45 degrees. The cook's two hands and forearms come in from the bottom edge of the frame. The hands are simple chunky blocky toy-figure hands with plain short sleeves, the same in every frame, drawn bold and big so the motion is easy to read. Fun, bouncy, energetic, with motion lines, little sparkles and small bursts on the strongest frame, like a cheerful cartoon cooking minigame. Every tool stays the same size and in the same place in its row.
Five rows, each row is one action shown as three frames from left to right (1 ready, 2 the strongest moment, 3 result), with small grey numbers 1 2 3 under the columns:
Row 1, flipping prawn skewers on the charcoal grill: (1) a skewer of three prawns lies on the grill bars, the bottom side already orange-red, glowing coals and smoke; (2) the right hand flips the skewer over in a quick arc with a small spark burst; (3) the prawns are orange-red and curled on both sides, grill marks showing.
Row 2, fanning the small clay bucket stove: (1) a fish lies on the small round grill on top of the clay bucket stove, the coals dim and dark red; (2) the right hand waves the bamboo fan fast at the stove opening, wind lines, the coals flare bright orange with sparks; (3) bright glowing coals and a steady flame under the fish.
Row 3, stir-frying in the wok with a flame burst: (1) left hand holds the wok handle, right hand holds the metal spatula, squid rings, chilli mash and holy basil leaves in the wok; (2) the wok is tossed up, the food flies in an arc above it and a big orange flame bursts up from the burner; (3) the food lands back glossy and cooked, the basil leaves dark green and wilted, steam rising.
Row 4, scooping rice: (1) the rice cooker lid is open with fluffy white rice inside, the right hand holds a rice paddle above it, an empty plate beside it; (2) the paddle lifts a big round scoop of rice with a puff of steam; (3) a neat round dome of rice sits on the plate.
Row 5, plating: (1) the plate with the dome of rice, the left hand holds the wok tilted over it; (2) the stir-fry pours down beside the rice in a smooth arc; (3) the finished dish of rice with the stir-fry and a few basil leaves on top, a small happy sparkle.
Plain light grey background, soft even light, readable from far away. No text, no letters, no words anywhere except the small numbers 1 2 3. No faces, no bodies, only hands and forearms.
```
