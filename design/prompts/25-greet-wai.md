# 25 ท่าไหว้ตอนกดรับกลุ่ม (รับแขกขั้น 4, รูปท่าก่อนทำแอนิเมชัน)

ผู้ใช้ (2026-12-13) เลือกจากตัวเลือกในเกมจริง (`design/refs/greet/take/take-ABC-ingame.jpg`): **"B ไหว้"**
= พอผู้เล่นกดรับกลุ่ม แขกทุกคนหันมาหาผู้เล่น เด้งตัว 1 ครั้ง แล้วพนมมือไหว้ ไล่ทีละคน แล้วค่อยเดินตาม

ท่าไหว้ใน mock ตั้งข้อต่อด้วยมือ (มือชนกันใต้คาง ก้มนิดเดียว) จึงต้องมีรูปท่าที่อนุมัติก่อนทำคลิปจริงใน `models/peoplekit.py`
จะทำเป็นคลิป `Wai` ของลูกค้าทั้ง 8 ตัว (คน 4 + สัตว์ 4)

วิธีใช้: **Gemini** (ระดับการคิด "สูง") แชตใหม่ วาง prompt ด้านล่าง
แนบ 2 ภาพ: `design/refs/customers/B-stud-people.jpeg` และ `C-animals.jpeg`
เซฟเป็น `design/refs/greet/take/wai-sheet.jpg`
→ ⏸️ ผู้ใช้อนุมัติ (หรือบอกว่าเฟรมไหนไม่เอา) → Claude ทำคลิปแล้วให้ดูในเกมจริงที่คิวหน้าร้าน

```
Animation pose sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: they show the approved customers, chunky stud-block people and stud-block seaside animals. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold outlines.
The moment: the restaurant owner has just come to welcome a waiting group, and each guest greets the owner with a polite, happy Thai wai.
Show the motion as 4 key poses from left to right, numbered 1 to 4 in small grey numbers under each column:
1. Turn and notice: the guest turns to face the viewer, eyes light up, a small happy surprise, arms still relaxed at the sides.
2. Little hop: a short happy hop straight up, both feet just off the ground, arms slightly out, big smile.
3. Wai: lands softly, presses both palms flat together in front of the chest with the fingertips pointing up and the fingertips just under the chin, elbows close to the body, a small bow of the head and upper body (not a deep bow), eyes closed in a warm smile.
4. Back up: straightens up with the hands still together for a moment, then lowers them, ready to follow.
Rows, the same 4 poses in every row: row 1 the sunburnt tourist in a straw hat and yellow flower shirt; row 2 the grandmother with grey hair in a bun holding a small basket (the basket hangs from the wrist during the wai); row 3 the otter in a flower shirt (paws together); row 4 the seagull (wing tips pressed together in front of the chest like hands).
Each key pose has two faint ghost outlines showing how the arms, head and body move before and after, plus a small curved motion arrow. The hat stays on the head and must not cover the hands in pose 3: the hands are clearly visible below the chin.
Full body, front three-quarter view, plain light background, even soft light. Cute, gentle, respectful, readable from far away, like a lively cartoon. No text and no letters anywhere except the small numbers 1 to 4.
```
