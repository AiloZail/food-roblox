# 09 หน้าจอตอนเล่นแบบไม่มีตัวหนังสือ และไม่มีอะไรบังจอ

ผู้ใช้ (2026-12-11): "คือตอนระหว่างเล่นเกมเราไม่อยากให้มีอะไรบังหน้าจออะ" · ให้ Gemini ออกแบบทั้งหน้าจอก่อนลงโค้ด
ใช้แทนการ์ด A ขนาดใหญ่ที่ลอยกลางฉาก · ไอคอนการกระทำใน `08-action-icons.md` ยังใช้ได้ถ้าแบบที่เลือกต้องมีไอคอน

วิธีใช้: สร้างใน **Gemini** (ระดับการคิด "สูง") ทีละ prompt (A, B, C) → เซฟเป็น `design/refs/ui/noscreen-A.png`, `-B.png`, `-C.png`
→ ⏸️ ผู้ใช้เลือกแบบเดียว → Claude ทำในเกมแล้วจับภาพมุมเล่นจริงให้ดูอีกรอบ

## ส่วนที่ใช้ร่วมกันทุกแบบ (วางไว้ต้น prompt ทุกครั้ง)

```
Concept screenshot of a Roblox game, 16:9, seen in first person from the player's eyes.
Scene: inside a cheerful open-air Thai seaside restaurant built from chunky LEGO-like stud blocks, warm evening light, sea visible outside, a red barbecue grill, a blue fridge, wooden tables with red-white checked cloths, two blocky customers sitting at a table.
The screen must stay clean: nothing covers the middle of the view, no big panels, no boxes, no menus, no speech bubbles in the middle of the screen.
Absolutely NO letters, NO words anywhere in the image (numbers are allowed). No logos.
```

## A: ไฮไลต์ของที่มองอยู่ + ไอคอนเล็กข้างจุดเล็ง

```
UI style: the only interface is a tiny white aim dot in the exact centre. The object the player looks at (the grill) gets a soft glowing white outline. Next to the aim dot, slightly below and to the right, a very small round icon (about the size of a fingertip on a phone) shows what pressing will do: a small green arrow pointing up with a tiny picture of a shrimp. Every other object has no icon. The two customers have one tiny picture each floating just above their heads, the size of a coin: a small grilled shrimp plate, with a thin coloured line under it showing patience.
```

## B: รูปติดอยู่บนตัวของในฉาก (ไม่มีอะไรลอยบนจอ)

```
UI style: no floating interface at all except a tiny white aim dot in the centre. Information is drawn onto the objects themselves, like real things in a restaurant: a small paper tag hanging on the fridge door with a picture of a shrimp and the number 3; a small chalk drawing of a plate on a little chalkboard standing on the customers' table; the grill has small orange flames and a tiny round clock dial on its front. The object the player looks at glows faintly. It should feel like a real place, with no game interface on the screen.
```

## C: ไอคอนเล็กมากบนของ จางลงเมื่ออยู่ไกล

```
UI style: a tiny white aim dot in the centre. Small flat round icons, about the size of a coin on screen, float just above useful objects: above the grill a small flame icon, above the fridge a small shrimp icon with the number 3, above the customers a small plate icon. Icons far from the player are faded and smaller; the icon of the object the player looks at is a little bigger and fully bright. Icons are simple flat pictures with a thin dark outline, semi-transparent round background, never covering the middle of the screen.
```

## ถ้าผลออกมาไม่ดี
- มีตัวอักษรโผล่ → `Remove every letter and word. Pictures and numbers only.`
- มีแผงหรือกล่องบังจอ → `Remove every panel and box. Keep the screen clean.`
- ไม่ใช่มุมมองบุคคลที่ 1 → `Show it from the player's own eyes, no hands, no body visible.`
