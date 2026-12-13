# 21 รับแขก ขั้น 1: ลูกค้ามาถึงและต่อคิวหน้าร้าน (ตัวเลือก A/B/C)

ผู้ใช้ (2026-12-13): "เราจะเริ่มที่รับแขก ตาม step ที่ผู้เล่นต้องทำอะ" → ขั้น 1 ใน `design/night-greet.md`
รอบนี้ตัดสิน **เรื่องเดียว: แขกมาจากไหนและรอแบบไหน** (ท่าทักทาย สัญญาณแขกมา และท่านั่ง เป็นรอบถัดไป)

ของที่ตกลงแล้วและต้องคงไว้ทุกแบบ:
- ลูกค้ามาเป็นกลุ่ม 1–4 คน ปนกันระหว่างคน stud กับสัตว์ริมทะเล stud (GDD: B + C)
- ทั้งกลุ่มใช้หลอดความอดทนเดียว ดีใจ → เบื่อ → โกรธ แล้วเดินออก · อ่านจากท่าและสี ไม่มีตัวหนังสือ
- ผู้เล่นมองแบบบุคคลที่ 1 (first person) และต้องเดินไปรับเองที่หน้าร้าน
- ร้านเป็นศาลาไทยหลังคาแดงริมหาดตอนค่ำ ทางเข้าลูกค้าอยู่ด้านหน้าร้าน มีบันได

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อแบบ** วางส่วนร่วมก่อน แล้วต่อด้วยแบบ A, B หรือ C
แนบ 3 ภาพ: `design/refs/shop/I-shop5-night.jpeg` (ร้านตอนค่ำ) `design/refs/customers/B-stud-people.jpeg` และ `C-animals.jpeg` (หน้าตาลูกค้าที่อนุมัติแล้ว)
เซฟเป็น `design/refs/greet/arrival-A.jpg`, `-B.jpg`, `-C.jpg` → ⏸️ ผู้ใช้เลือก (หรือผสม) → Claude ทำในห้องทดลองในเกมจริงแล้วจับภาพให้ดู

## ส่วนที่ใช้ร่วมกันทุกแบบ

```
Game design storyboard for a cozy Roblox Thai seaside restaurant game, one image with 3 panels side by side. Use the attached pictures: the first shows the approved restaurant at night, the other two show the approved customers (stud-block people and stud-block seaside animals such as an otter, a turtle, a monkey and a seagull). Keep their look exactly.
The moment shown: in the evening a small group of 1 to 4 customers arrives at the restaurant and waits at the entrance until the player (the restaurant owner) comes to welcome them. Several groups can be waiting at once.
Panel 1: the arrival, seen from a wide 3/4 view, showing where the groups come from and where they wait.
Panel 2: three waiting groups side by side showing their mood through body language and a small coloured bar floating over each group: a happy group (green bar, relaxed, looking around, chatting), a bored group (yellow bar, arms crossed, tapping a foot, looking at the sky), an angry group (red bar, stomping, fists up, about to leave).
Panel 3: what the player sees in first person when walking up to the waiting group: the group turns toward the camera, ready to be welcomed. No hands or arms of the player in view.
Style: chunky LEGO-like stud block models with visible round studs and bold outlines for every character, building and prop; warm lantern light, soft realistic sand, water and night sky. Cute, lively, readable from far away. Plain colours only: no text, no letters, no numbers, no speech bubbles with words, no logos.
```

## แบบ A: เดินมาตามทางเดินริมหาด ต่อแถวบนบันได
```
Layout idea A, "walk in along the beach path": the groups stroll in along a sandy footpath lit by small lanterns, coming from the end of the bay. They line up one group behind another on the wide wooden steps and the small deck in front of the restaurant entrance, each group standing together in a little cluster. A wind chime hangs over the entrance and swings when a new group arrives.
```

## แบบ B: ม้านั่งรอหน้าร้าน
```
Layout idea B, "waiting benches": in front of the restaurant entrance, under a small awning with string lights, there are a few long wooden benches and colourful plastic stools, one bench per group. Arriving groups sit down on a free bench and wait there, swinging their legs, sipping from a small cup of water. When all benches are full, extra groups stand in a short line beside them. A welcome sign with only a picture of a grilled fish hangs over the entrance.
```

## แบบ C: มาทางเรือที่ท่า
```
Layout idea C, "arrive by boat": the groups arrive on a small colourful longtail taxi boat that pulls up at the end of the long wooden pier next to the restaurant. They step off, walk up the pier together, and wait in a line on the pier's landing right in front of the restaurant entrance, with lanterns on posts along the pier. The boat putters away to fetch the next group.
```
