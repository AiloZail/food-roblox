# 29 ถุงมือและปลอกแขนเชฟ (มือที่เห็นตอนทำอาหาร)

ผู้ใช้ (2026-12-14): "มือทำให้เหมือนกันทุกคนไหมใส่ถุงมือเป็นเชฟอะไรงี้"
ที่มา: ใน lab ท่าเสียบไม้กุ้ง (`design/refs/kitchen/ingame-skewer-prawn-v1-v2.jpg`) มือซ้ายเป็นถุงมือดำ ปลอกแขนทองของอวาตาร์ทดสอบ มือขวาเป็นมือเปล่าสีขาว · อวาตาร์แต่ละคนต่างกันหมด (สี รูปทรง ของประดับที่ข้อมือ) → ภาพในมินิเกมคุมไม่ได้
สถานะ: ✅ **ผู้ใช้เลือก A** (2026-12-14 "แบบ A ดีกว่า", รูป `design/refs/kitchen/gloves-ABC.jpg`): ถุงมือขาว ปลอกแขนผ้าขาวพับขอบ แถบแดงที่ขอบ · ✅ ใส่**ตอนอยู่ในครัว** (ผู้ใช้เลือก 2026-12-14): เดินเข้าครัวแล้วใส่เอง ออกจากครัวก็ถอด ตอนดำน้ำ/ตลาด/รับแขกเป็นอวาตาร์ของตัวเอง

วิธีที่คิดไว้ (ทำหลังเลือกแบบ): ถุงมือ + ปลอกแขนเป็นโมเดล stud ติดกับ `LeftHand` `RightHand` `LeftLowerArm` `RightLowerArm` ของตัวละคร · ในจอของผู้เล่นเอง ซ่อนมือและแขนท่อนล่างเดิม + ของประดับที่แขน → ทุกคนเห็นมือแบบเดียวกันจากกล้องบุคคลที่ 1 · คนอื่นมองมาเห็นอวาตาร์ของเราใส่ถุงมือ
ขนาด: มือ R15 ~1 stud ปลอกแขนคลุมแขนท่อนล่าง ~1.2 stud ต้องหนาพอไม่ให้แขนเดิมทะลุ

วิธีใช้: Gemini (ระดับการคิด "สูง") แชตใหม่ แนบ `design/refs/kitchen/K1-prep-hands.jpg` (ท่ามือที่ชอบ) และ `design/refs/equipment/A-kitchen-starter.jpeg` (สไตล์ stud) → เซฟเป็น `design/refs/kitchen/gloves-ABC.jpg`

```
Concept sheet of three chef glove and sleeve designs for a cozy, lively Roblox Thai seaside street-food cooking game, in the chunky stud voxel style of the attached pictures: built from small stepped boxes, visible round studs on top faces, bold dark outline, flat cel-shaded bright colours. These gloves are what every player sees as their own hands in first person while cooking, so they must read clearly from above at 45 degrees against a light wooden cutting board, and look friendly and fun, not medical.
Three columns, labelled with a big letter A, B and C above each column. In every column show the same pair: a right hand and forearm and a left hand and forearm, chunky blocky toy-figure hands with four fingers in a mitten-like block and a separate thumb, covering the forearm up to just below the elbow. Under each pair, show the right hand again in two poses: gripping a bamboo skewer, and holding a stone pestle.
A: clean white chef gloves with a thick white cotton sleeve cuff that rolls over at the forearm, a thin red trim stripe at the cuff, like a tidy cook.
B: bright sky-blue kitchen gloves with a white chef jacket sleeve showing at the forearm, two small round buttons on the sleeve cuff.
C: soft cream cloth gloves with an indigo blue Thai-pattern cotton sleeve cover (simple geometric stripe pattern, like a farmer's sleeve) tied with a small cord at the wrist, warm and homely.
Plain light grey background, soft even light, three-quarter view from above. No text anywhere except the letters A, B and C. No faces, no bodies, only hands and forearms.
```
