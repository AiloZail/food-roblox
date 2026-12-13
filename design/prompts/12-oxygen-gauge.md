# 12 ตัวบอกออกซิเจนและกระเป๋าตอนดำน้ำ แบบไม่มีตัวหนังสือ

ผู้ใช้ (2026-12-12): "ลบ text ui ลอยๆไปก่อนไม่อยากได้อะไรบังจอ" → ปิดแผงตัวหนังสือทั้งหมดแล้ว (`Icons.TextPanels = false`)
ตอนดำน้ำเลยไม่มีอะไรบอกออกซิเจนและน้ำหนักในกระเป๋า → ผู้ใช้: "ให้เป็นแบบ gemini ออกแบบก่อนนะขอ prompt ด้วย"

ต้องบอก 2 อย่าง (GDD ข้อ 5): **ออกซิเจนที่เหลือ** (เตือนที่ 30% และ 10%) และ **น้ำหนักในกระเป๋า / ที่ใส่ได้** (เช่น 6/10 กก.)
ต้องเป็นไปตาม GDD ข้อ 4: มุมมองบุคคลที่ 1 · มีจุดเล็งกลางจอ · ไม่มีตัวหนังสือ (ตัวเลขใช้ได้) · ไม่มีอะไรบังกลางจอ · ไอคอนแบบการ์ด stud (A)
โชว์เฉพาะตอนอยู่ในน้ำ บนบกต้องไม่มี

วิธีใช้: สร้างใน **Gemini** (ระดับการคิด "สูง") ทีละ prompt (A, B, C) แชตใหม่ต่อแบบ แล้วเซฟเป็น `design/refs/ui/oxygen-A.png`, `-B.png`, `-C.png`
→ ⏸️ ผู้ใช้เลือกแบบเดียว → Claude ทำในเกมแล้วจับภาพตอนดำน้ำจริงให้ดูอีกรอบ

## ส่วนที่ใช้ร่วมกันทุกแบบ (วางไว้ต้น prompt ทุกครั้ง)

```
Concept screenshot of a Roblox game, 16:9, seen in first person from a scuba diver's eyes, swimming underwater.
Scene: clear turquoise tropical sea in the Andaman style, sunlight rays from the surface, a sandy sea floor with coral and rocks, a few small colourful fish, all built from chunky LEGO-like stud blocks. The water is realistic and clear, the creatures and props are blocky stud models.
The game must show two things without any words: how much air is left in the diver's tank (right now about 40 percent), and how heavy the catch bag is compared to what it can hold (right now 6 out of 10, shown as the numbers 6/10).
The middle of the screen stays clear: only a tiny white aim dot in the exact centre. Nothing big, no panels, no menus, no boxes across the view.
Absolutely NO letters, NO words anywhere in the image (numbers are allowed). No logos. No hands or arms visible.
```

## A: บอกด้วยภาพบนจอ ไม่มีแผงเลย (ฟองอากาศ + ขอบจอ)

```
Display style: no gauge at all. The air left is shown by the view itself: a thin ring of small air bubbles drifts up along the left and right edges of the screen, fewer bubbles as air runs out, and the corners of the view are slightly darker blue. When air is low the edges would pulse red, but right now it is calm. The catch bag is shown as one small stud-style card in the bottom-left corner: a bright card with a thick dark outline, a picture of a mesh catch bag, and the numbers 6/10 under it, about the size of a coin.
```

## B: การ์ด stud เล็กที่มุมล่างซ้าย (ถังอากาศ + กระเป๋า)

```
Display style: two small stud-style cards side by side in the bottom-left corner, each about the size of a coin on screen, never near the centre. Each card is a bright colour with tiny stud bumps, a thick dark ink outline and a soft glow behind it. Card 1: a picture of a yellow scuba air tank with a vertical fill bar beside it, filled 40 percent in light blue. Card 2: a picture of a mesh catch bag with the numbers 6/10. Clean, bold, cartoon game-icon style.
```

## C: กระจกหน้ากากดำน้ำ (มาตรวัดบนขอบหน้ากาก)

```
Display style: the edges of the screen show the rubber rim of a diving mask, very thin and slightly blurred, framing the view without covering it. Printed small on the lower-left corner of the mask glass, like a built-in dive computer: a round dial made of stud blocks showing the air left as a ring filled 40 percent in light blue, with a small air-tank picture in the middle. On the lower-right corner of the glass: a small picture of a mesh catch bag and the numbers 6/10. Everything on the glass is small and semi-transparent.
```

## ภาพเสริม (ถ้าอยากดูตอนใกล้หมด): ต่อท้าย prompt แบบที่เลือก

```
Same picture, but the air is almost gone (10 percent): show clearly how the display warns the player, using colour and movement only, no words.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรโผล่ → `Remove every letter and word. Pictures and numbers only.`
- มีแผงหรือกล่องบังจอ → `Remove every panel and box. Keep the middle of the screen clean.`
- การ์ดใหญ่เกินไป → `Make the cards half the size, tucked into the corner.`
- เห็นมือหรือแขน → `Show it from the diver's own eyes, no hands, no arms visible.`
- น้ำดูเป็นการ์ตูน → `Make the water realistic and clear; only the creatures and props are blocky stud models.`

---

# รอบ 2 (2026-12-12): มุมล่างซ้ายแบบ Subnautica แต่เป็นของเรา

ผลรอบ 1: ผู้ใช้ "ไม่ชอบสักแบบ" → ถามหา ref → "Subnautica แต่ยังไม่ชอบเท่าไรอะ"
ถามต่อแล้ว ผู้ใช้ตอบ:
- **ชอบ:** อยู่ **มุมล่างซ้าย**
- **ไม่ชอบ:** หน้าตาไซไฟ · มีหลายวงเกินไป (Subnautica มีวงเลือด อาหาร น้ำ เรียงกัน) · **ไม่ตื่นเต้นตอนใกล้หมด**
- ไม่ได้ติ: ทรงวงกลม ตัวเลขกลางวง ความเล็กเรียบ การโชว์ตลอดตอนอยู่ในน้ำ (เลยใช้ได้ แต่ไม่ต้องยึด)

เลยกำหนดว่า: ของชิ้นเดียวที่มุมล่างซ้าย (ออกซิเจนกับกระเป๋าอยู่ด้วยกัน ไม่แยกหลายวง) · หน้าตา stud สีสด อบอุ่นแบบร้านริมทะเล ไม่ใช่ไซไฟ · **ตอนใกล้หมดต้องตื่นเต้น** (สี การขยับ ขอบจอ) · ให้ Gemini วาด 2 ช่องในรูปเดียว ช่องซ้ายตอนปกติ ช่องขวาตอนใกล้หมด จะได้เห็นทั้งสองแบบ

วิธีใช้: เหมือนรอบ 1 (Gemini ระดับการคิด "สูง" แชตใหม่ต่อแบบ วางส่วนร่วมก่อน) เซฟเป็น `design/refs/ui/oxygen2-A.png`, `-B.png`, `-C.png`

## ส่วนที่ใช้ร่วมกันทุกแบบ รอบ 2

```
Two concept screenshots of the same Roblox game side by side in one image, each 16:9, seen in first person from a scuba diver's eyes, swimming underwater.
Scene in both: clear turquoise tropical sea in the Andaman style, sunlight rays from the surface, a sandy sea floor with coral and rocks, a few small colourful fish, all built from chunky LEGO-like stud blocks. The water is realistic and clear, the creatures and props are blocky stud models.
Left screenshot: calm, the diver's air is about 60 percent full.
Right screenshot: danger, the diver's air is almost gone (10 percent). The warning must feel exciting and urgent, using colour, glow, shaking and the edges of the screen, never words.
The air display is ONE single object tucked into the bottom-left corner of the screen, about the size of a large coin, and the same object also shows the catch bag as the small numbers 6/10. There is nothing else on the screen except a tiny white aim dot in the exact centre.
Look: warm, bright, toy-like stud style of a cheerful Thai seaside game, thick dark ink outline, soft glow behind it. NOT sci-fi, NOT a cold technology look, NOT several rings in a row.
Absolutely NO letters, NO words anywhere in the image (numbers are allowed). No logos. No hands or arms visible.
```

## A: ถังอากาศของเล่น

```
The object: a chunky yellow toy scuba tank made of stud blocks, standing upright in the corner. The tank's side is a window showing the air inside as light-blue bubbly liquid that drains down as air runs out. A small mesh catch bag hangs from the tank's strap with the numbers 6/10 on a little tag.
Calm: the tank is still, bubbles rise slowly inside.
Danger: the tank turns red and flashes, it shakes, the last bubbles burst out of the valve on top, and the edges of the whole screen pulse red.
```

## B: สายฟองอากาศ

```
The object: a short curved string of eight chunky round air bubbles made of shiny stud blocks, arching around the bottom-left corner like a quarter circle, ending in a small mesh catch bag with the numbers 6/10. Each bubble is one part of the air; used bubbles pop and leave an empty outline.
Calm: five bubbles left, glossy light blue, gently bobbing.
Danger: only the last bubble is left, it swells, glows red and wobbles, popped bubble fragments fly off, and the edges of the whole screen pulse red with small bubbles rushing past.
```

## C: ปลาปักเป้าคู่หู

```
The object: a cute chunky pufferfish made of stud blocks, sitting in the bottom-left corner like a little companion. How puffed up it is shows the air left: fully round and puffed means full air, smaller and flatter means less air. It carries a tiny mesh catch bag on its back with the numbers 6/10.
Calm: the pufferfish is mostly puffed, smiling, floating gently.
Danger: the pufferfish has shrunk almost flat, it turns red, sweats drops, its eyes go wide and it shakes in panic, and the edges of the whole screen pulse red.
```

## ถ้าผลออกมาไม่ดี
- ได้รูปเดียว ไม่ใช่ 2 ช่อง → `Show two screenshots side by side: calm on the left, almost no air on the right.`
- ตอนใกล้หมดยังไม่ตื่นเต้น → `Make the danger screenshot much more urgent: stronger red pulse at the screen edges, the object shaking and flashing.`
- ดูไซไฟ → `Make it a warm, colourful toy made of stud blocks, not a technology display.`
- มีหลายชิ้น → `Use only one object in the corner that shows both the air and the bag.`
- (ใช้ข้อแก้จากรอบ 1 ได้ด้วย: ตัวอักษรโผล่ ใหญ่ไป เห็นมือ น้ำการ์ตูน)
