# 67 ล็อบบี้บนรถ + cutscene ขับรถเลียบทะเลไปร้าน + ตั้งค่า
สถานะ: ✅ ผู้ใช้เลือกแบบ 1 สองแถวแดง + บิลเสียบเหล็กแหลม (2026-12-18) · รอบ 2 ไม่มีเก้าอี้แดง ใช้ม้านั่งยาวโครงเหล็ก
ผู้ใช้ 2026-12-18: "ให้ gemini ออกแบบก่อนนะ" · "อยากได้ cutscene ตอนเริ่มแมพด้วยนะแบบขับรถไปที่ร้านผ่านทะเล lobby อยู่บนรถไรงี้" · ไม่เอาสไตล์ Stud ("สไตล์ stud มันไม่เข้ากับเกมเรา") ใช้ของที่เกมมีอยู่: บิลเสียบเหล็กแหลม ป้ายไม้แขวน กระดานชอล์ก ปุ่มติ๊กเขียว
ผู้ใช้ 2026-12-18 "ตามจำนวนคนนะ": ที่นั่งบนรถเท่ากับจำนวนคนที่เลือก ไม่มีที่นั่งปิดค้าง
รายละเอียดงาน: `design/lobby-balance.md`

## รูป 1: ล็อบบี้บนรถ + ตั้งค่า (3 แบบ)
แนบ `design/refs/shop/shop-ceiling-day-ingame.jpg` (สไตล์ในเกม), `design/refs/shop/K-beach-overview.jpeg` (ทะเลในเกม), `design/refs/ui/summary-ABC.webp` (บิลแบบ 3 ที่ผ่าน) · เซฟ `design/refs/ui/lobby/67-lobby-truck-123.jpg`

```
Three versions (small corner numbers 1, 2, 3 only, no letters) of the lobby of a chunky blocky Roblox restaurant game, in exactly the blocky toy look of the first attached in-game screenshot and the sea of the second. Before the game starts, the players sit together on a real Thai vehicle parked at the start of a sunny coastal road, the blue sea and the beach beside it. Up to 4 players. The look of every on-screen piece comes from the game itself (third attached picture): a cream paper bill stuck on a metal bill spike, hanging wooden signs on ropes, small chalkboards, and the chunky green tick button. No glossy toy-brick UI panels, no stud patterns on the UI. There is NO text at all: no titles, no labels, no words or letters anywhere, only pictures, icons and numbers. Keep it very clean: few large shapes, lots of empty space.

Every version shows the same facts: the vehicle has exactly as many seats as the number of players chosen, here 3 (red plastic stools); 2 players sitting (blocky Roblox characters, one with a tiny gold crown = the host, one with a green tick = ready); 1 empty stool waiting; a small picker to set how many players are coming (a minus, a red plastic stool with the number 3, a plus), which adds or takes away stools on the vehicle; the green tick button to set off; a small gear to open the settings.

Version 1: a red Thai songthaew pickup with two long benches in the covered back, seen from behind with the tailgate open; the seat picker and the tick are a cream paper bill on a bill spike fixed inside the tailgate.
Version 2: an old blue-and-cream wooden Thai country bus with open windows, seen from the side; each seat has a hanging wooden sign above it; the picker and tick are a wooden sign hanging off the back door.
Version 3: a small pickup truck with an open load bed, an ice cooler and fishing nets in it, players sitting on the bed's edge; the picker and tick are drawn in chalk on a small chalkboard leaning on the cooler.

Below the three, one more row: the settings opened in each version's own material (paper bill / wooden board / chalkboard), rows of icon and control only: a computer mouse with a slider; a camera with a wavy line and an on/off tick; a music note with a slider; a speaker with a slider; a small mountain picture with three steps low, middle, high.
```

## รูป 2: cutscene ตอนเริ่ม (สตอรีบอร์ด 4 ช่อง)
แนบ `design/refs/shop/shop-ceiling-day-ingame.jpg`, `design/refs/shop/K-beach-overview.jpeg`, `design/refs/shop/I-shop5-night.jpeg` · เซฟ `design/refs/ui/lobby/67-cutscene-board.jpg`

```
A storyboard of 4 panels in a row (small corner numbers 1 to 4 only, no letters) for the short opening cutscene of a chunky blocky Roblox restaurant game, in exactly the blocky toy look of the attached in-game screenshots. Funny, chill and bright. No text, no speech bubbles, no words or letters anywhere.
1. Early morning: a red Thai songthaew pickup with up to 4 blocky players on its back benches pulls away from the start of a coastal road; the host honks, one player nearly falls off and grabs the rail.
2. Driving along the beach road: the blue sea and the sand right beside the road, palm trees, a longtail boat out on the water, wind in the players' hair, a seagull flying alongside; camera tracking from the side.
3. Arriving at the wooden Thai seaside restaurant from the attached pictures, the truck bouncing to a stop in front of it, a puff of dust.
4. The players hop off and run up the steps into the restaurant, the camera following the last player in, ready to start the first morning.
```
