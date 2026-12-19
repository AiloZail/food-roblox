# 76 ฉากรถแบบมังงะ: ตัดเร็ว แบ่งเป็นช่องเป็นหน้า (3 แบบ)
ผู้ใช้ 2026-12-18 (ดูคลิปรอบแรกของแบบ 1 ถนนลูกคลื่น prompt 75): "กากมากๆจังหวะมันไม่เร็วๆไม่ทันใจเราอยากได้อะไรที่มันเร็วๆ สไตล์ manga การ์ตูนแบ่งเป็น pageๆ สิ"
ท่ารถยังเป็นแบบ 1 (ถนนลูกคลื่น ลอย ลงกระแทก ดริฟต์เข้าร้าน) ที่เปลี่ยนคือการเล่า: ตัดภาพเร็วแบบหน้ามังงะ · ยังคุมสไตล์ฉากร้านระเบิด (บล็อก stud) · ไม่มีตัวหนังสือ (เสียงประกอบแบบมังงะใช้รูปทรง/ดาว/เส้น ไม่ใช่ตัวอักษร)

## สถานะ: ⏸️ พักไว้พร้อม prompt 75 (ผู้ใช้ "ถ้าไม่ได้ยังไม่ต้องทำ animation นี้จดไว้เผื่อทำ") · ถ้าทำต่อ เซฟรูปเป็น `design/refs/ui/lobby/76-manga-ride-123.jpg`

## Prompt (ไฮโดรเจน สูง)
แนบตามลำดับ: 1 `refs/ui/lobby/75-cartoon-ride-123.webp` (ท่ารถแบบ 1 ที่เลือก) · 2 `models/out/Songthaew/compare.png` · 3 `refs/ui/game-over-cutscene-ABC.webp`

```
Create an image. Three versions side by side (small corner numbers 1, 2, 3 only, no letters) of how a fast, punchy cutscene is shown on a game screen in the style of a Japanese manga action page, for a chunky blocky Roblox seaside restaurant game. The story is version 1 of the first attached picture: the red studded songthaew truck of the second picture races over a wavy stud road, launches off a crest with the blocky riders flying up off the benches, slams down in a burst of block dust, and drifts sideways into the restaurant in block smoke. Everything inside the panels is the blocky studded toy world with chunky stepped block effects, like the third attached picture. The frame around it is pure manga: bold black panel borders on white paper, tilted and broken panels, speed lines, impact bursts, screen-tone dots, a character's face breaking out over a panel border.

There is NO text at all: no words, no letters, no sound-effect lettering, no speech bubbles with writing. Use impact stars, burst shapes, motion lines and sweat drops instead. No emoji.

Version 1, "one page fills up": the whole screen is one manga page; each beat slams in as a new tilted panel in about half a second (the truck on the waves, the riders flying, the landing, the drift), the page fills, then it flips away to the restaurant.
Version 2, "panel cut camera": the full game view stays live, but every camera cut is framed as a single bold manga panel that changes shape and tilt with each cut, with heavy speed lines on the edges and a white flash and a burst shape on the landing; a quick page-turn wipe between beats.
Version 3, "split hits": at each big moment the screen splits into 2 or 3 slanted panels at once (the truck in the air on the left, a close-up of a screaming rider on the right, the wheel hitting the road at the bottom), then snaps back to one full view; speed lines everywhere.
```

## สรุปแต่ละแบบ (ไทย)
- **แบบ 1 หน้ามังงะเต็มจอ:** ทั้งจอเป็นกระดาษหนึ่งหน้า แต่ละช่วงฉากเด้งขึ้นมาเป็นช่องใหม่เอียงๆ ช่องละราวครึ่งวิ (รถบนคลื่น คนลอย ลงกระแทก ดริฟต์) เต็มหน้าแล้วพลิกหน้าไปที่ร้าน
- **แบบ 2 กล้องในกรอบมังงะ:** ภาพเกมยังเต็มจอ แต่ทุกครั้งที่ตัดกล้อง กรอบช่องมังงะเปลี่ยนรูปทรงและองศา มีเส้นความเร็วที่ขอบ ตอนลงกระแทกมีแฟลชขาวกับรูประเบิด และพลิกหน้าระหว่างช่วง
- **แบบ 3 แยกจอตอนจังหวะใหญ่:** ช่วงสำคัญจอแบ่งเป็น 2-3 ช่องเฉียงพร้อมกัน (รถลอย หน้าคนร้อง ล้อกระแทกถนน) แล้วกลับเป็นภาพเต็ม

## หมายเหตุทำในเกม
- แบบ 2 ทำได้เร็วสุดและลื่นสุด (กล้องเดียว กรอบเป็น UI) · แบบ 1 กับ 3 ต้องใช้หลายมุมกล้องพร้อมกัน (ViewportFrame) ภาพจะหยาบกว่าและหนักเครื่องกว่า
