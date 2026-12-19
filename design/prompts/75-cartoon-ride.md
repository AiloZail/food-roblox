# 75 ฉากรถแบบการ์ตูน: ถนนลูกคลื่น รถกระโดด ดริฟต์โชว์ (3 แบบ)
ผู้ใช้ 2026-12-18: "มันไม่มีถนนลูกคลื่น มันดูขยับช้าไปหน่อยไม่มีอะไรตื่นเต้นเลยอะเราอยากได้แบบสนุกๆปั่นๆฮาๆต้้งแต่ตอนต้นเลยแบบเหมือนการ์ตูนที่มันจะเป็นรถกระโดดกระไปที่หน้าคนขับ ดิฟโชว์แนวๆนั้นดีไหมอะให้เหมือนๆการ์ตูนหน่อย"
และก่อนหน้า: "อยากให้ตอนเลี้ยวมัน ดิฟ อะแบบเท่ๆ animtaion สวยๆ ออกแบบก่อนนะค่อยทำ ... ให้มันออกแบบสไตล์เดียวกับตอนร้านระเบิดสวยๆแนวๆนั้น"
ช่วงนี้คือ: (1) รอเพื่อนบนรถ (ล็อบบี้) และ (2) cutscene รถขับไปส่งที่ร้าน · ใช้รถสองแถวตัวใหม่ที่ผ่านแล้ว (`models/out/Songthaew/`)
แนวเดียวกับ cutscene ร้านระเบิดตอนแพ้ (ผู้ใช้ "ดูการทำฉาก ระเบิดตอนจบเป็นตัวอย่างก็ได้เมื่อแพ้อะ", `prompts/51-game-over.md`, `Ui/LoseScene.luau`): จังหวะตลกแบบ ตั้งเรื่อง → นึกว่ารอด → เจอหนักกว่า → สโลว์โมชันกล้องวน, ควัน ฝุ่น ประกายเป็นบล็อก stud ขั้นบันได กล้องจัดมุมแบบฉากหนัง ตัวละครเด้งฮา ไม่มีตัวหนังสือ

## สถานะ: ⏸️ พักไว้ ยังไม่ทำ (2026-12-18) · ผู้ใช้เลือกแบบ 1 แล้ว ("แบบ 1 ก็ํได้แต่ให้มันเท่ๆ ฮาๆ สวยๆ ปั่นๆ") รูป `design/refs/ui/lobby/75-cartoon-ride-123.webp`
ลองทำในเกมแล้ว 2 รอบ ผู้ใช้ไม่ผ่าน เอาออกจากเกมแล้ว: "กากมากๆจังหวะมันไม่เร็วๆไม่ทันใจ" → "ถ้าไม่ได้ยังไม่ต้องทำ animation นี้จดไว้เผื่อทำ จังหวะมันไม่เห็นเท่เลยอะเหมือนปกติด้วยซ้ำไม่สวยไม่ทันใจ ดิฟไม่เท่ขนาดนั้นเหมือนเลี้ยวปกติมันไม่มีได้ดีเลยไม่"
- ที่ลอง: ถนน stud ลูกคลื่น 3 ลูก (สลับขั้นบันได มีเส้นเหลือง) รถยกตามคลื่นแล้วลอยเป็นพาราโบลา 1-1.5 วิ คนบนรถลอยจากที่นั่ง (ยก SeatWeld.C0) สโลว์ 0.3 ตอนลอย กล้องต่ำข้างจุดลงวนช้า ฝุ่นบล็อกวงตอนลง ดริฟต์ = หมุนรถ 55° ในช่วงท้าย + ควันบล็อก + รอยยาง · รอบ 2 เร็วขึ้น 22→12 วิ ตัดกล้องฉับ
- ทำไมไม่เวิร์ก: รถเลื่อนตามเส้นโค้งเรียบ ไม่มีแรงเหวี่ยง ไม่มี squash/stretch ไม่มีจังหวะหยุดก่อนปล่อย (anticipation) กล้องไม่ได้เล่าทีละจังหวะ ดริฟต์แค่หมุนตัวรถ ไม่มีท้ายปัดเกินแล้วตีกลับ รอบแรกกล้องตอนลอยไปอยู่ในตึก
- ถ้าทำใหม่: เริ่มจากรูปหน้ามังงะ (prompt 76) แล้วทำทีละช็อตแบบ LoseScene (ตาราง T, ช็อตสั้น ตัดแรง, ท่ารถคีย์มือทีละช็อต ไม่ใช่ตามเส้นทาง) วัดใน Studio ด้วยคลิปก่อนส่ง

## Prompt (ไฮโดรเจน สูง)
แนบตามลำดับ: 1 `models/out/Songthaew/compare.png` · 2 `refs/ui/lobby/72-lobby-ride-123.jpg` · 3 `refs/shop/K-beach-overview.jpeg` · 4 `refs/ui/game-over-cutscene-ABC.webp` (ฉากร้านระเบิดที่ผ่านแล้ว ใช้เป็นแบบของจังหวะและเอฟเฟกต์)

```
Create an image. Three versions side by side (small corner numbers 1, 2, 3 only, no letters), each a comic storyboard strip of 4 panels stacked top to bottom, for the ride scene of a chunky blocky Roblox seaside restaurant game. Everything is in the blocky studded toy look of the first attached picture: the red Thai songthaew pickup truck with two long wooden benches in the back, red roof and steel rails. Blocky Roblox players ride on the benches. The road runs along a sunny beach with palm trees and the glittering sea of the third picture. The mood is a crazy, funny, slapstick cartoon chase: squash and stretch, speed lines, big exaggerated motion, but all effects are made of chunky stepped stud blocks (block dust clouds, block smoke puffs, block sparkles, block skid marks), never smooth wisps. Copy the style, comic timing and effects of the fourth attached picture (our approved shop explosion scene): a setup, a moment where it looks fine, then a bigger funnier payoff shown in slow motion with a swinging camera.

There is NO text at all: no titles, no labels, no words, no sound-effect lettering, no signs with writing. Only pictures. No emoji.

Version 1, "bouncy wave road": the road itself rolls in big cartoon waves like a roller coaster. Panel 1 the truck squashes down into a dip, panel 2 it launches off the crest with all four wheels in the air and the riders floating up off the benches with surprised faces, hats flying, panel 3 it lands with a big squash and a ring of block dust, panel 4 it skids into the shop in a sideways drift, block smoke pouring from the back tyres and the riders leaning hard sideways.

Version 2, "stunt driver show": the view swings like an action movie. Panel 1 low camera at the road as the truck rushes straight at it, panel 2 the truck hits a sand ramp and jumps over a fallen palm tree, slow motion, riders holding on to the swinging hand loops, panel 3 it lands on two wheels and tips, riders all sliding to one side, panel 4 a full showy 180 degree drift stop in front of the restaurant, a big block dust cloud, the riders pop out of the back in a tumble.

Version 3, "runaway seaside ride": everything goes wrong in a funny way. Panel 1 the truck bounces over bumps so hard the benches hop and the riders bounce like popcorn, panel 2 a flock of seagulls bursts across the windscreen in block feathers, panel 3 the truck swerves along the edge of the sea, one wheel splashing block water, a coconut bonks a rider on the head, panel 4 it drifts and stops just at the restaurant steps, smoking, the riders dizzy with little circling block stars over their heads.
```

## สรุปแต่ละแบบ (ไทย)
- **แบบ 1 ถนนลูกคลื่น:** ถนนเป็นคลื่นใหญ่แบบรถไฟเหาะ รถยุบลงหลุม พุ่งลอยข้ามยอดคลื่น คนบนรถลอยจากม้านั่ง ลงกระแทกมีฝุ่นบล็อก แล้วดริฟต์ข้างเข้าร้าน
- **แบบ 2 สตันต์โชว์:** กล้องแบบหนังแอ็กชัน รถพุ่งขึ้นเนินทรายกระโดดข้ามต้นมะพร้าวล้ม (สโลว์) ลงล้อสองข้าง คนไถลไปข้างเดียว จบด้วยดริฟต์หมุน 180 องศาหน้าร้าน คนกลิ้งตกท้ายรถ
- **แบบ 3 รถเตลิดริมทะเล:** ทุกอย่างพังแบบฮา ม้านั่งเด้ง คนเด้งเหมือนป๊อปคอร์น นกนางนวลบินชนกระจก ล้อกระเด็นน้ำทะเล มะพร้าวหล่นใส่หัว ดริฟต์หยุดหน้าบันไดร้าน คนมึนมีดาวหมุน

## หลังเลือก: ทำแบบเดียวกับฉากร้านระเบิด
- รอบถัดไปทำฉากทดลองในเกมจริงด้วยรถตัวใหม่ จังหวะทั้งหมดในตารางเวลาเดียว (แบบ `LoseScene` ตาราง `T`) อัดคลิปส่งผู้ใช้ตัดสิน

## ส่วนที่ไม่ต้องรอรูป (ปรับในโค้ดได้เลยหลังเลือก)
- ช่วงรอเพื่อนเร็วขึ้น (`Cutscene.Wait.Speed`) และถนนเป็นลูกคลื่นจริง (รถ ฉาก กล้องขึ้นลงตามคลื่น ไม่ใช่แค่สั่น)
