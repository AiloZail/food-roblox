# โน้ตจาก LihFolk Vault V2 ที่ใช้กับครัวริมเล

Vault: `E:\lihfolk\pack\LihFolk Vault V2\LihFolk Vault V2\` (1,333 โน้ต เปิดใน Obsidian ได้) · Asset pack: `E:\lihfolk\pack\LihFolk Asset Pack\`
ใบอนุญาต asset pack: ใช้ในเกมเราได้ฟรี อัปเป็น asset ส่วนตัวได้ ห้ามขายหรือแจกต่อ

## ทะเลชิวๆ (งานถัดไปของ section 3)
- `07 Lighting VFX and Audio/Stylized Lighting Recipes.md` §3.7 Underwater: ค่าเริ่ม Lighting/Atmosphere/Bloom/ColorCorrection ตอนอยู่ใต้น้ำ + caustic บนพื้น ฟองลอย low-pass เสียง · §3.1 bright cartoon สำหรับบนบก
- `06 World Building and Art/Terrain Deep Dive - Materials Water and Performance.md` §Underwater effects: ตรวจว่ากล้องอยู่ใต้น้ำ (เทียบ Y กับระดับน้ำ 0 ก็พอ เพราะทะเลเราแบน) แล้วสลับสี หมอก เสียง · `WaterColor` เปลี่ยนฝั่ง client ตามโซนได้ (ตื้น/ปะการัง/ลึก คนละสี)
- `06 World Building and Art/Water Sky and Atmosphere Art.md`: ค่า Water* ทั้งหมด ตัดสินใน Play ไม่ใช่ Edit · ทะเลไกลๆ ที่ไม่ได้ว่ายใช้ Part แบนแทน terrain ได้ (เกมใน vault เคยค้างเพราะ terrain ทะเลใหญ่)
- `09 Gameplay Systems/Wildlife and Ambient Creature AI - Passive, Neutral and Hostile.md` §Flocks: ฝูงปลาตกแต่งทำฝั่ง client เท่านั้น (boids 3 กฎ + หลบผู้เล่น อัปเดต 10–20 Hz จำกัดจำนวนตามคุณภาพกราฟิก)
- `07 Lighting VFX and Audio/Ambient Soundscapes - Layer Stacks, Overlapping Zones and Voice Pools.md` + `09 Gameplay Systems/Zone Detection - Area Enter and Exit for Music, Lighting and Ambience.md`: เสียงคลื่น/ใต้น้ำ/ร้านตามโซน
- Skies ใน asset pack: `Skies/clear_day_*`, `Skies/underwater_tropical_*`, `underwater_lagoon_*`

## สไตล์ stud/voxel (โมเดลและแมพ)
- `06 World Building and Art/Voxel Art - Studs Outlines and Style Kits.md`: รวม Part ตามสี, palette จำกัด, ห้ามแทรกทรงกลมเรียบ
- `53 Voxel Modelling Deep Dive/` (palette, stud grid, ของตกแต่งแบบ modular)

## Gameplay อ้างอิง
- `32 Case Studies of Top Roblox Games/Case Study - Fisch.md`: แต่ละโซนมีรายการสะสมที่จบได้ (ตรงกับสมุดสะสมของเรา ใช้แบ่งตามโซน ตื้น/ปะการัง/ลึก)
- `59 Viral and Trend Game Teardowns/Teardown - Fish It.md`: จับตัวแรกภายใน 30 วิ สุ่มของฝั่งเซิร์ฟเวอร์
- `10 Game Design and Genres/Genre Playbook - Tycoons.md` (ขยายร้าน)

## UI / มือถือ
- `05 UI and UX/HUD Design.md` · `58 Player QoL and Game Tweaks/UI Scale HUD Hide and Compact Mode.md` · `47 Game Feel and Juice/Juice on a Budget - Mobile and Low-End.md`

## ไม่เหมาะ
- โมเดลใน asset pack (หิน ถัง ลัง โคมไฟ โต๊ะ เก้าอี้ อาวุธ) เป็นสไตล์แฟนตาซีเรียบ ไม่ใช่ stud: ไม่ตรงสไตล์ที่ผู้ใช้เลือก
