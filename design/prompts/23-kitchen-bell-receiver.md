# 23 รับแขก ขั้น 2: กริ่งหน้าร้าน + ตัวรับในครัว (ตัวเลือก A/B/C)

ผู้ใช้ (2026-12-13): เลือกกริ่ง (แบบ A) แล้วทักว่า "กระดิ่งทำไมต้องอยู่ในครัวอะ คือมันก็ต้องอยู่หน้าร้าน เราคุยกันในเรื่องความสมเหตุสมผลนะ"
→ เลือก **"ตัวรับไฟในครัว"**: กริ่งอยู่หน้าร้านเหมือนร้านจริง แล้วมีตัวรับติดผนังครัวที่บอกคนทำอาหารว่าแขกมา (ร้านจริงใช้กริ่งไร้สายแบบนี้)
รอบนี้ตัดสิน **เรื่องเดียว: หน้าตาคู่กริ่งหน้าร้านกับตัวรับในครัว** (ตำแหน่งและท่าเด้งทำในห้องทดลองหลังรูปผ่าน)

ของที่ตกลงแล้วและต้องคงไว้ทุกแบบ:
- ผู้เล่นมองแบบบุคคลที่ 1 ตอนทำอาหารหันหน้าเข้าผนังหลังครัว เห็นผนังแค่ระดับตาลงมา ตัวรับต้องอยู่ข้างเตา ระดับตา (สูงกว่านั้นมองไม่เห็น)
- ไม่มีตัวหนังสือ (ตัวเลขได้) ไม่มี emoji ยังไม่มีเสียง: คนในครัวต้องรู้ได้จาก **ภาพอย่างเดียว** (ไฟกะพริบหรือของขยับ)
- กริ่งตั้งโต๊ะที่อนุมัติแล้ว (`CounterBell`, ไอคอนอัปเกรด "กระดิ่ง") ใช้ซ้ำได้ ถ้าแบบไหนใช้กริ่งอื่นต้องเข้าชุดกัน
- ใช้ได้ทั้งเล่นคนเดียวและหลายคน
- **ผู้เล่นจัดร้านเองได้ในโซนของตัวเอง** (ผู้ใช้ 2026-12-13 "อย่าลืมเรื่องที่เราสามารถขยับสิ่งต่างได้ด้วยนะในโซนของตัวเอง" · GDD "จัดร้านเอง": ตอนเช้า วางบนพื้นแบบล็อกตาราง หมุนได้)
  เตาย้ายได้ ตัวรับเลยติดตายบนผนังไม่ได้ ทุกแบบต้องตามคนทำอาหารไปได้: เป็นของตั้งพื้นที่ผู้เล่นวางเอง หรือติดไปกับเตา
  ส่วนกริ่งหน้าร้านอยู่บนแท่นต้อนรับ (HostStand) ซึ่งอยู่ที่เดิมหน้าร้าน

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อแบบ** วางส่วนร่วมก่อน แล้วต่อด้วยแบบ A, B หรือ C
แนบ 3 ภาพ: `design/refs/equipment/E-bell.jpeg` (กริ่งที่อนุมัติ) `design/refs/equipment/R-kitchen-props.jpg` (ของในครัว)
และ `design/refs/greet/signal/A-kitchen.jpg` (ผนังหลังครัวในเกมจริง มุมคนทำอาหาร)
เซฟเป็น `design/refs/greet/receiver-A.jpg`, `-B.jpg`, `-C.jpg` → ⏸️ ผู้ใช้เลือก (หรือผสม) → Claude สร้างโมเดล แล้ววางในห้องทดลองในเกมจริงและจับภาพให้ดู

## ส่วนที่ใช้ร่วมกันทุกแบบ

```
Prop design sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: the first is the approved brass desk bell, the second shows the approved kitchen props, the third is the real in-game back wall of the kitchen seen by the cook. Keep that look exactly: chunky LEGO-like stud blocks with visible round studs, bold outlines, warm simple colours.
The idea: a matching pair of props that tells the cook a new group of customers has arrived. Part 1 is at the restaurant entrance, where arriving customers use it. Part 2 is a small receiver in the kitchen beside the grill, at the cook's eye height, which reacts at the same moment so the cook knows without leaving the stove. Important: each morning the player rearranges the kitchen, moving and turning the grill and other equipment on a floor grid, so part 2 cannot be built into a wall: it must go wherever the cook works (a free-standing prop the player places, or something fixed onto the grill itself). There is no sound in the game yet, so the receiver must show the arrival clearly by light or movement alone.
Layout of the sheet, three panels side by side:
Panel 1: part 1 at the entrance, 3/4 view, with a stud-block customer using it.
Panel 2: part 2 next to a charcoal grill, seen from the cook's first-person view, in its idle state.
Panel 3: the same view of part 2 at the moment a group arrives, the reaction shown with small motion lines and glow.
Plain light background for the props, soft even light. Cute, readable from far away. No text and no letters anywhere, no numbers, no logos.
```

## แบบ A: กริ่งตั้งโต๊ะ + เสาไฟตั้งพื้น (ผู้เล่นวางเองตอนจัดร้าน)
```
Idea A, "desk bell and light post": part 1 is the approved brass desk bell on the small wooden host stand at the entrance; an arriving customer taps it. Part 2 is a free-standing slim wooden post, as tall as the cook's eyes, on a small square foot, topped by a rounded box with a big round warm-yellow lamp on its front, like a wireless doorbell receiver. The player places it anywhere in the kitchen. Idle: the lamp is dim amber. Arrival: the lamp flashes bright warm yellow a few times and the box gives a small hop on its post.
```

## แบบ B: กริ่งตั้งโต๊ะ + ตัวรับหนีบข้างเตา (ย้ายไปกับเตาเอง)
```
Idea B, "receiver clipped on the grill": part 1 is the approved brass desk bell on the small wooden host stand at the entrance; an arriving customer taps it. Part 2 is a small brass bell on a curly metal spring arm clamped to the side of the charcoal grill, rising to the cook's eye height, with a tiny warm lamp at its base. It is part of the grill, so it moves wherever the player puts the grill and needs no extra space. Idle: the bell is still and the lamp is dim. Arrival: the bell shakes hard side to side on its spring with small shake lines and the lamp blinks.
```

## แบบ C: กริ่งตั้งโต๊ะ + แผงไฟนับคิวบนขาตั้ง (ผู้เล่นวางเองตอนจัดร้าน)
```
Idea C, "desk bell and queue light board": part 1 is the approved brass desk bell on the small wooden host stand at the entrance; an arriving customer taps it. Part 2 is a narrow wooden board with a short row of four round lamps, like a restaurant call board, held at the cook's eye height on a free-standing wooden easel stand that the player places anywhere in the kitchen. Idle: unlit lamps are dark grey glass. Each waiting group lights one lamp, so the cook can count how many groups are waiting. Arrival: the newest lamp pops on with a bright flash, the others stay lit steadily.
```
