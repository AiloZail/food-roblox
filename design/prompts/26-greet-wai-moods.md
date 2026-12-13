# 26 ท่าไหว้ตอนกดรับ แยกตามอารมณ์: เบื่อ และ โกรธ (รับแขกขั้น 4)

ผู้ใช้ (2026-12-13) อนุมัติรูปท่าไหว้แบบดีใจ (`design/refs/greet/take/wai-sheet.webp`) แล้วถาม
"และมันจะทำตอนอารมณ์เสีย หรืออารมณ์อื่นๆได้ไหมอะ" → **"อนุมัติ แยกตามอารมณ์"**

อารมณ์ตอนถูกกดรับมาจากหลอดความอดทนของกลุ่ม (ดีใจ > 50% · เบื่อ 20–50% · โกรธ < 20%)
ทุกอารมณ์ยังไหว้ (สุภาพแบบคนไทย) แต่ต่างกันให้ผู้เล่นรู้ว่ารับช้าไป:
- ดีใจ: เด้งดีใจแล้วไหว้ ยิ้มหลับตา (รูปที่อนุมัติแล้ว)
- เบื่อ: ไม่เด้ง ไหว้สั้นๆ หน้าเหนื่อย แล้วถอนหายใจโล่งอก
- โกรธ: ไม่เด้ง ไหว้ห้วนๆ แทบไม่ก้ม หน้าบึ้ง แล้วกอดอกพร้อมเดินตาม

วิธีใช้: **Gemini** แชตใหม่ แนบ 3 ภาพ: `design/refs/greet/take/wai-sheet.webp` (ท่าที่อนุมัติ),
`design/refs/customers/B-stud-people.jpeg`, `design/refs/customers/C-animals.jpeg` แล้ววาง prompt ด้านล่าง
เซฟเป็น `design/refs/greet/take/wai-moods-sheet.jpg` → ⏸️ ผู้ใช้อนุมัติ → Claude ทำคลิป `GreetBored` `GreetAngry`

```
Animation pose sheet for a cozy Roblox Thai seaside restaurant game. The first attached picture is the approved happy greeting: a hop, then a polite Thai wai (palms pressed together under the chin, small bow). The other two pictures are the approved customers: chunky stud-block people and stud-block seaside animals. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold outlines.
Now draw the same Thai wai greeting done by guests who waited too long, so the player can see at a glance that they were slow. The guest is still polite and still does a wai, but the feeling is different.
Two blocks, each with 4 key poses from left to right, numbered 1 to 4 in small grey numbers under each column:
BORED block (waited a long time, tired but relieved): 1. turns to the viewer slowly with half-closed tired eyes, shoulders low, no hop. 2. a short, low wai: palms together at the chest, a quick small dip of the head. 3. lowers the hands and lets out a big relieved sigh, shoulders rising then dropping, head tipped back a little. 4. ready to follow, still a little slumped.
ANGRY block (nearly walked out, annoyed): 1. turns to the viewer with a frown and angled eyebrows, no hop. 2. a stiff, curt wai: palms together quickly at the chest, chin up, almost no bow. 3. drops the hands at once and folds the arms tight across the chest with a little huff. 4. follows with arms still folded, chin up, glancing away.
In each block: row 1 the sunburnt tourist in a straw hat and yellow flower shirt; row 2 the otter in a flower shirt (paws together). Each key pose has two faint ghost outlines showing how the arms, head and body move before and after, plus a small curved motion arrow. Hands are clearly visible during the wai, never hidden by the hat.
Full body, front three-quarter view, plain light background, even soft light. Cute and readable from far away, like a lively cartoon, never mean or scary. No text and no letters anywhere except the small numbers 1 to 4.
```
