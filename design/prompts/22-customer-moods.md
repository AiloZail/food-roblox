# 22 ท่ารอคิวของลูกค้า: เพิ่มท่าให้แต่ละอารมณ์ (รูปท่าก่อนทำแอนิเมชัน)

ผู้ใช้ (2026-12-13): "คือเหมือน animation มันแข็งๆไปหน่อยมันมีแบบเดียวมันแปลกๆ เพิ่ม animataion ไปหน่อยในแต่แบบอารมณ์"

ตอนนี้ (`models/peoplekit.py`) มีท่าเดียวต่ออารมณ์ แล้วทุกคนเล่นพร้อมกันเป๊ะ:
- ดีใจ `Happy` = โบกมือไม่หยุด + เด้งเบาๆ (32 เฟรม)
- เบื่อ `Bored` = ไหล่ตก มือเท้าเอว เคาะเท้าข้างเดียว (48 เฟรม)
- โกรธ `Angry` = ชูกำปั้นเขย่า กระทืบเท้า (30 เฟรม)

จะทำ (หลังรูปผ่าน):
1. **ท่าละ 4 แบบต่ออารมณ์** แต่ละคนสุ่มท่า แล้วเปลี่ยนท่าเองทุก 3–6 วินาที คั่นด้วยยืนเฉยๆ สั้นๆ
2. **ไม่ขยับพร้อมกัน**: แต่ละคนเริ่มคนละจังหวะ และเร็วช้าต่างกันนิดหน่อย
3. **คนในกลุ่มเดียวกันเล่นด้วยกัน** เช่น หันไปคุยกัน ชี้ให้เพื่อนดู
4. สัตว์ (นาก ลิง นางนวล เต่า) ได้ท่าแบบเดียวกัน บวกหาง หู ปีกขยับตามอารมณ์
5. **โบกมือ** เก็บไว้ใช้ตอนผู้เล่นเดินมารับ (ขั้นทักทาย) ไม่ใช้ตอนรอแล้ว

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อภาพ** วางส่วนร่วมก่อน แล้วต่อด้วยอารมณ์ที่จะทำ (3 ภาพ)
แนบ 2 ภาพ: `design/refs/customers/B-stud-people.jpeg` และ `C-animals.jpeg`
เซฟเป็น `design/refs/customers/moods-happy.jpg`, `moods-bored.jpg`, `moods-angry.jpg`
→ ⏸️ ผู้ใช้เลือกว่าท่าไหนเอา ท่าไหนไม่เอา (เช่น "ดีใจเอา 1 2 4") → Claude ทำคลิปใน `peoplekit.py` แล้วให้ดูในเกมจริงที่คิวหน้าร้าน

## ส่วนที่ใช้ร่วมกันทุกภาพ

```
Animation pose sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: they show the approved customers, chunky stud-block people and stud-block seaside animals. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold outlines.
The sheet shows customers waiting in line outside a restaurant. Two rows: the top row is the sunburnt tourist in a straw hat and yellow flower shirt; the bottom row is the otter in a flower shirt. Four columns, one pose per column, the same pose for both characters, numbered 1 to 4 in small grey numbers under each column. Each pose is drawn as the key pose with two faint ghost outlines showing how the arms, head and body move before and after, plus a small curved motion arrow, so the movement is clear.
Full body, front three-quarter view, plain light background, even soft light. Cute, exaggerated, readable from far away, like a lively cartoon. No text and no letters anywhere except the small numbers 1 to 4.
```

## ดีใจ (รอได้สบาย)
```
Mood: HAPPY and relaxed, still patient. Happy smiling face in every pose.
1. Looking around: turns the head and upper body slowly left and right, curious, one hand shading the eyes.
2. Chatting: turns sideways toward a friend next to them, one hand moving as if talking, little nods.
3. Pointing: points excitedly at something on the restaurant with one arm, the other hand on the hip.
4. Swaying to music: gentle side-to-side sway, shoulders bouncing, eyes closed with a big smile.
```

## เบื่อ (เริ่มรอนาน)
```
Mood: BORED, waiting too long but not angry yet. Flat, tired face in every pose.
1. Checking the time: lifts the wrist and stares at it, then lets the arm drop with a sigh.
2. Big sigh: shoulders rise then slump heavily, head tips back.
3. Arms crossed, shifting weight: arms folded, leaning from one foot to the other.
4. Yawning and stretching: a big yawn with one hand over the mouth, the other arm stretched up.
```

## โกรธ (ใกล้เดินออก)
```
Mood: ANGRY, about to leave. Frowning face with angled eyebrows in every pose.
1. Fist shaking: one fist raised high and shaken, stomping one foot.
2. Double stomp: both feet stamping in turn, fists clenched at the sides, body bouncing.
3. Turning away: arms crossed tight, body turned half away with the chin up, a huff.
4. Pointing at the door: jabs a finger toward the restaurant door again and again, other hand on the hip, leaning forward.
```
