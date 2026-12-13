# 24 รับแขก ขั้น 2: แมวกวักประจำร้าน บอกคนในครัวว่าแขกมา (ตัวเลือก A/B/C)

ผู้ใช้ (2026-12-13): prompt 23 (กล่องไฟ เสา แผงไฟ) → "มันไม่สวยเลยอะสักแบบอะ" → เสนอ 3 ทางใหม่ → **"1 ก็น่าสนใจ"** = แมวกวัก
รอบนี้ตัดสิน **เรื่องเดียว: หน้าตาแมวกวัก** (ตำแหน่งในครัวและจังหวะท่าทำในห้องทดลองหลังรูปผ่าน)

ของที่ตกลงแล้วและต้องคงไว้ทุกแบบ:
- กริ่งตั้งโต๊ะที่อนุมัติแล้ว (`CounterBell`) อยู่บนแท่นต้อนรับหน้าร้าน แขกกดเมื่อมาถึง
- แมวกวักอยู่ในครัวข้างเตา ระดับตาคนทำอาหาร บนแท่นไม้เล็กๆ ของตัวเอง **ผู้เล่นย้ายได้ตอนจัดร้าน** (เตาย้ายได้ แมวต้องตามไปได้)
- ปกติแมวกวักช้าๆ พอแขกกดกริ่ง แมวกวักเร็วและแรงจนคนในครัวเห็นได้แม้มองหางตา ยังไม่มีเสียง
- ไม่มีตัวหนังสือ ไม่มีโลโก้ (แมวกวักมักมีป้ายเหรียญเขียนตัวอักษร ต้องไม่มี)

วิธีใช้: **Gemini** (ระดับการคิด "สูง") **แชตใหม่ต่อแบบ** คัดลอกก้อนของแบบนั้นทั้งก้อน
แนบ 3 ภาพ: `design/refs/equipment/E-bell.jpeg` (กริ่งที่อนุมัติ) `design/refs/equipment/R-kitchen-props.jpg` (ของในครัว)
และ `design/refs/customers/C-animals.jpeg` (สัตว์ stud ที่อนุมัติ)
เซฟเป็น `design/refs/greet/luckycat-A.jpg`, `-B.jpg`, `-C.jpg` → ⏸️ ผู้ใช้เลือก (หรือผสม) → Claude สร้างโมเดลและท่า วางในห้องทดลองในเกมจริงและจับภาพให้ดู

แต่ละแบบคัดลอกทั้งก้อนไปวางได้เลย (รวมส่วนร่วมไว้แล้ว)

## แบบ A: แมวกวักขาวคลาสสิก ปลอกคอกระดิ่ง (เข้าชุดกับกริ่งหน้าร้าน)
```
Prop design sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: the first is the approved brass desk bell, the second shows the approved kitchen props, the third shows the approved stud-block seaside animals. Keep that look exactly: chunky LEGO-like stud blocks with visible round studs, bold outlines, warm simple colours.
The prop: a lucky beckoning cat figurine, the kind Thai shops keep for good luck, sitting on its own small stand at the cook's eye height beside a charcoal grill. It tells the cook that new customers have arrived: when a customer taps the brass desk bell at the restaurant entrance, the cat waves its raised paw fast and hard. The player can move the cat and its stand anywhere in the kitchen.
Layout of the sheet, three panels side by side:
Panel 1: the cat on its stand, front 3/4 view, idle, raised paw waving slowly (one faint ghost outline of the paw).
Panel 2: the same cat at the moment customers arrive: paw waving very fast with several ghost outlines and motion lines, eyes bright and sparkling, a small happy hop.
Panel 3: what the cook sees in first person while grilling: the cat beside the grill at the edge of the view, mid fast wave. No hands or arms of the cook in view.
Plain light background for panels 1 and 2, soft even light. Cute, readable from far away. No text, no letters, no numbers, no logos, no writing on any coin or plaque.
Look A, "classic white": a white cat with a few orange and black patches, a red collar with a small brass bell that matches the desk bell, the other paw holding a plain gold coin with no markings, sitting on a small square wooden stand on four short legs.
```

## แบบ B: แมวส้มลายเสือแบบแมวไทย ผูกผ้าขาวม้า
```
Prop design sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: the first is the approved brass desk bell, the second shows the approved kitchen props, the third shows the approved stud-block seaside animals. Keep that look exactly: chunky LEGO-like stud blocks with visible round studs, bold outlines, warm simple colours.
The prop: a lucky beckoning cat figurine, the kind Thai shops keep for good luck, sitting on its own small stand at the cook's eye height beside a charcoal grill. It tells the cook that new customers have arrived: when a customer taps the brass desk bell at the restaurant entrance, the cat waves its raised paw fast and hard. The player can move the cat and its stand anywhere in the kitchen.
Layout of the sheet, three panels side by side:
Panel 1: the cat on its stand, front 3/4 view, idle, raised paw waving slowly (one faint ghost outline of the paw).
Panel 2: the same cat at the moment customers arrive: paw waving very fast with several ghost outlines and motion lines, eyes bright and sparkling, a small happy hop.
Panel 3: what the cook sees in first person while grilling: the cat beside the grill at the edge of the view, mid fast wave. No hands or arms of the cook in view.
Plain light background for panels 1 and 2, soft even light. Cute, readable from far away. No text, no letters, no numbers, no logos, no writing on any coin or plaque.
Look B, "Thai ginger cat": a chubby ginger tabby with darker orange stripes, a blue-and-white checked Thai cotton cloth tied as a scarf around its neck, sitting on an upturned small wooden fish crate used as its stand.
```

## แบบ C: แมวกวักสีทอง ผ้ากันเปื้อนแดง มีประกายทองตอนกวัก
```
Prop design sheet for a cozy Roblox Thai seaside restaurant game. Use the attached pictures: the first is the approved brass desk bell, the second shows the approved kitchen props, the third shows the approved stud-block seaside animals. Keep that look exactly: chunky LEGO-like stud blocks with visible round studs, bold outlines, warm simple colours.
The prop: a lucky beckoning cat figurine, the kind Thai shops keep for good luck, sitting on its own small stand at the cook's eye height beside a charcoal grill. It tells the cook that new customers have arrived: when a customer taps the brass desk bell at the restaurant entrance, the cat waves its raised paw fast and hard. The player can move the cat and its stand anywhere in the kitchen.
Layout of the sheet, three panels side by side:
Panel 1: the cat on its stand, front 3/4 view, idle, raised paw waving slowly (one faint ghost outline of the paw).
Panel 2: the same cat at the moment customers arrive: paw waving very fast with several ghost outlines and motion lines, eyes bright and sparkling, a small happy hop.
Panel 3: what the cook sees in first person while grilling: the cat beside the grill at the edge of the view, mid fast wave. No hands or arms of the cook in view.
Plain light background for panels 1 and 2, soft even light. Cute, readable from far away. No text, no letters, no numbers, no logos, no writing on any coin or plaque.
Look C, "gold good-luck cat": a shiny gold cat with a red bib and a small brass bell, sitting on a small red lacquered cushion on a short wooden stand; when it waves fast, a few small gold sparkles pop around the paw.
```
