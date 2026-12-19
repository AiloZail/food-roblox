# 69 จอตอนเล่นแบบ clean (HUD น้อยที่สุด)
ผู้ใช้ 2026-12-17: "จอตอนเล่นต้อง clean ที่สุด" · "จอ clean รอออกแบบ ทำตัวเลือกให้ผู้ใช้เลือก" (HANDOFF ข้อ ค.)
กติกาที่ใช้: ไม่มีตัวหนังสือ (ตัวเลขได้) · ไม่ใช้ Stud กับ HUD/UI ใช้ของที่เกมมี (บิลเสียบเหล็กแหลม ป้ายไม้แขวน กระดานชอล์ก ปุ่มติ๊กเขียว) · ไม่มีมือ · กล้องบุคคลที่ 1 มีจุดเล็งกลางจอ (GDD 4)

## สถานะ: ✅ ผู้ใช้เลือกแบบ 2 "มุมเดียว" (2026-12-18) · รูป `design/refs/ui/clean/69-clean-hud-123.jpg`
- เซฟแล้วที่ `design/refs/ui/clean/69-clean-hud-123.jpg`
- ขั้นต่อไปหลังผู้ใช้เลือก: แก้ `HudController.luau` (ตอนนี้ panel ตัวหนังสือปิดอยู่ `Icons.TextPanels = false`) ตามแบบที่เลือก ตัวเลขขนาด/ตำแหน่งใส่ `src/shared/Config`

## 1. HUD ตอนเล่นตอนนี้แสดงอะไร (อ่านจากโค้ด 2026-12-18)
บนจอจริงตอนนี้:
| ของ | ไฟล์ | ขึ้นเมื่อไร |
|---|---|---|
| ใบสั่งกระดาษหนีบไม้บนเชือก มุมซ้ายบน (เลขโต๊ะ รูปจาน หลอดรอ สูงสุด 4 ใบ +N) | `TicketController` | เฉพาะตอนอยู่ในครัว (✅ prompt 33) |
| จุดเล็งกลางจอ | `CameraController` | ตลอด ยกเว้นตอน close-up |
| ป้ายกระดาษเล็กบนของที่กดได้ / ตอนเพิ่งทำอะไร (toast) | `PromptController`, `HudController` | ชั่วคราว 1 ครั้ง |
| วงทอง / ลูกศร บอกว่าต้องแตะหรือลากตรงไหน | `Ui/Guide`, `Ui/NextStop` | ตอนถือของหรืออยู่ในมินิเกม |
| ของที่ถือ (โมเดล 3D ลอยหน้ากล้อง ไม่ใช่ไอคอน) | `Ui/HeldView` | ตอนถือของ |
| วงออกซิเจน O₂ มุมล่างซ้าย | `Ui/OxygenGauge` | เฉพาะตอนอยู่ในน้ำ (ดำน้ำพักอยู่) |
| บิลสรุปวัน / จอการ์ด / ฉากแพ้ | `Receipt`, `CardController`, `LoseScene` | หลังปิดร้านเท่านั้น ไม่ใช่ตอนเล่น |

ข้อมูลที่เซิร์ฟเวอร์มีแต่ **ตอนนี้ไม่ขึ้นจอเลย** (panel ตัวหนังสือเดิมปิดอยู่): เงิน (`Money`), เวลาที่เหลือของช่วง (`PhaseEndsAt`: เช้า 120 วิ, เปิดร้าน 300 วิ), วันที่ (`Day` 1-15), ช่วงของวัน (`Phase`), คนพร้อม (`ReadyCount/PlayerCount` ตอนเช้า), เสิร์ฟแล้ว/เดินออก, การ์ดที่ถืออยู่

ต้องแสดงจริง vs ซ่อนได้:
| ข้อมูล | ต้องเห็นไหม | ควรขึ้นเมื่อไร |
|---|---|---|
| ใบสั่ง + หลอดรอ | ต้อง | ตอนอยู่ในครัว (เดิม) |
| เงิน | ต้อง (แพ้เมื่อเงินหมด, ใช้ซื้อตอนเช้า) | ตอนเช้าตลอด · ตอนเปิดร้านแค่ตอนเงินเปลี่ยน |
| เวลาที่เหลือของช่วง | ต้อง | ตอนเช้าตลอด · ตอนเปิดร้านตัวเล็ก หรือขึ้นแค่ช่วงท้าย |
| วันที่ (x/15) | ไม่ต้องตลอด | ต้นวัน และในบิลสรุป |
| คนพร้อม x/y | เฉพาะเช้า | ตอนเช้าเท่านั้น |
| เสิร์ฟแล้ว / เดินออก / การ์ด | ไม่ต้อง | ซ่อน (มีในบิลสรุปและจอการ์ดแล้ว) |
| ป้าย toast, วงทอง, จุดเล็ง, ออกซิเจน | ตามเดิม | ตามเดิม |

## 2. Prompt สำหรับ Gemini (3 แบบในรูปเดียว)
ตั้ง "ไฮโดรเจน สูง" ก่อนส่ง · แนบรูปตามลำดับนี้:
1. `design/refs/shop/shop-ceiling-day-ingame.jpg` (หน้าตาเกมจริง)
2. `design/refs/ui/order-queue/33-A-game.jpg` (ใบสั่งบนเชือกที่ผ่านแล้ว ในเกม)
3. `design/refs/ui/summary-ABC.webp` (บิลเสียบเหล็กแหลมที่ผ่านแล้ว)
4. `design/refs/ui/ingame-chalk-kitchen.jpg` (กระดานชอล์กในเกม)

```
Three versions side by side (small corner numbers 1, 2, 3 only, no letters) of the same in-game screenshot of a chunky blocky Roblox cooking game, in exactly the blocky toy look of the first attached in-game screenshot. First-person view from the cook's eyes, NO hands and NO arms visible, standing in a small wooden Thai seaside restaurant kitchen at night during service: a charcoal grill with prawns on skewers in front, a wok burner to the side, warm lamp light, the dark blue sea and sky through an open window. A tiny white dot with a thin black outline sits in the exact middle of the screen (the aim point). The same camera angle and the same kitchen in all three versions; only the on-screen info changes.

The screen must be as clean as possible: few small pieces, hugging the edges, lots of empty view. There is NO text at all: no titles, no labels, no words or letters anywhere, only pictures, icons and numbers. Every on-screen piece is made from the game's own materials (second, third and fourth attached pictures): cream paper order tickets clipped with wooden pegs on a rope, a cream paper bill on a metal bill spike, small hanging wooden signs on ropes, chalk drawn on a dark green chalkboard, the chunky green tick. No glossy toy-brick panels, no stud patterns on the UI, no grey boxes, no emoji.

Every version shows the same facts: 3 order tickets (table numbers 2, 5, 1, each with small pictures of its dishes and a thin wait bar going green to red), money 340 next to a gold coin, 85 seconds left of tonight's service, day 4 of 15.

Version 1, "all in the room": the only things on the screen are the order tickets on their rope at the top-left and the aim dot. Money, time and day live inside the kitchen itself: a round wall clock above the window whose face is a chalk ring running out, with 85 in chalk; a small chalkboard on the kitchen wall with a chalk coin and 340, and 4/15 drawn in chalk tally marks under it.

Version 2, "one corner": everything sits together in one small cluster at the top-left, the rest of the screen completely empty: the rope of order tickets, and hanging from the end of the same rope one small wooden sign showing a gold coin and 340, with a small round paper clock ring next to it showing 85 and a tiny moon for night, and a tiny 4/15 burnt into the wood. Nothing at the other corners.

Version 3, "only when needed": show this version as two small stacked frames. Top frame, calm moment: the screen is empty except the aim dot and the order tickets shrunk into small paper stubs at the top edge, each showing only its table number and its coloured wait bar. Bottom frame, a busy moment: the stubs drop down into full tickets, a paper tag with a gold coin and +45 pops up from the grill as money goes up, and a chalk ring with 30 appears at the top-centre only because the service is almost over.
```

## 3. สรุปแต่ละแบบ (ภาษาไทย)
- **แบบ 1 ทุกอย่างอยู่ในห้อง:** จอมีแค่ใบสั่งบนเชือกกับจุดเล็ง ส่วนเงิน เวลา วันที่ ไปอยู่บนนาฬิกาผนังและกระดานชอล์กในครัว ต้องหันไปมองเอง
- **แบบ 2 มุมเดียว:** ทุกอย่างรวมกันที่มุมซ้ายบนมุมเดียว ใบสั่งบนเชือก ปลายเชือกแขวนป้ายไม้เงินกับวงนาฬิกากระดาษ มุมอื่นว่างหมด
- **แบบ 3 โผล่เมื่อจำเป็น:** ปกติจอเกือบว่าง ใบสั่งหดเป็นแถบเล็กขอบบน เงินโผล่เป็นป้ายกระดาษตอนได้เงิน เวลาโผล่เป็นวงชอล์กแค่ตอนใกล้หมดเวลา
