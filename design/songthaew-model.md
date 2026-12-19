# รถสองแถวแดง (Songthaew): โมเดล stud แทนรถกล่องใน Cutscene.Truck

- refs: `design/refs/ui/lobby/67-lobby-truck-123-r2.jpg` ช่อง 1 (ข้างนอก), `72-lobby-ride-123.jpg` ช่อง 1-2 (ข้างใน)
- builder: `models/songthaew.py` (studlib แบบเดียวกับ LongCart, STUDS = 1 คือหน่วยเป็น stud ตรงๆ) สร้างด้วย `./run_win.sh songthaew.py all` ในโฟลเดอร์ `models`
- ผล: `models/out/Songthaew/` (sheet.png, compare.png, render/in_*.png) + `src/shared/Models/SongthaewData.luau`, `SongthaewClips.luau`
- ตรวจ texture ซ้อน: `python models/out/Songthaew/zscan.py models/out/Songthaew/songthaew.json` (ทำแบบเดียวกับที่ ModelBuild ดันหน้าออก แล้วสแกน) ต้องได้ hits=0
- มุมในรถ: `blender -b models/out/Songthaew/Songthaew.blend --python models/out/Songthaew/inside.py -- <dir>`

## ต่อกับเกม (งานของ session หลัก หลังผู้ใช้ผ่าน)
- จุดกำเนิดโมเดล = พื้นใต้กลางรถ: วางที่ `vehicle.CFrame * CFrame.new(0, -1.5, 0)` (Vehicle สูง 3) หน้ารถ = -Z เหมือนเดิม
- ขนาดเท่ารถกล่องเดิม: ที่นั่งบนสุด vehicle y 1.75, ม้านั่ง x 1.5..2.6 (ผู้เล่นนั่ง x ±1.8 พอดี), ล้อ z -3.8 / 4.2 รัศมี 1
- bones `wheelF`, `wheelR` + clip `Roll` (ล้อหมุน 1 รอบต่อ clip 30 เฟรม) ให้ ModelAnimator เล่นตอนรถวิ่ง: รอบต่อวินาที = speed / (2π)

## สถานะ
- 2026-12-18 รอบ 1: 515 ชิ้น hits=0 · agent ตรวจได้ข้างนอก 6/10 ข้างใน 4/10 (หลังคาสูงลอย มีช่องเหนือห้องคนขับ เสาหนา ห่วงเล็ก ราวจับบาง)
- รอบ 2: ลดหลังคาลง (ชายคา z 6.95) ปิดช่องเหนือห้องคนขับด้วยแผงแดง ทำเสาบางลง ขยายห่วงจับ ราวจับท้าย และบันไดท้าย · 516 ชิ้น hits=0 · gate ผ่าน · ✅ ผู้ใช้ผ่านแล้ว 2026-12-18 · ส่งงานต่อให้ session หลัก (ต่อ Truck.build เข้ากับ ModelBuild แล้วลองใน Play)
- กล้องตอนรอเพื่อน: Eye เดิม (vehicle y 5.2) ชิดเพดานจนห่วงบังหน้าต่าง · ถ้าลดเป็น vehicle y 4.3 (ภาพ `render/in_side_low.png`) จะได้ภาพเหมือน ref 72 ช่อง 1 · เป็นงานของ session หลัก
- ม้านั่งเป็นไม้ระแนงตาม ref 72 (ไม่มีเบาะ) · ไม่มีราวกั้นแนวนอนข้างตัวรถตามรูป 67 เพราะจะบังวิวทะเลใน ref 72
- รอบ 3 (2026-12-18, งาน 6): เอาราวหลังคาออก (ไม่มีใน ref 67) · เอาบันไดใต้กันชนท้ายออก (ฝาท้ายที่พับลงคือบันไดตาม ref) · ห่วงจับเป็นห่วงเชือกรูปหยดน้ำ + ตัวหนีบทองเหลือง (ref 72) · ชายคาแดงเป็นซี่ห้อยใต้คานข้างด้านใน (ref 72 ช่อง 1, 3) · 584 ชิ้น hits=0 · rebuild คัดลอก `SongthaewData.luau` เข้า `src/shared/Models` แล้ว (เกมใช้ไฟล์นี้อยู่) · ภาพเทียบ `out/Songthaew/compare_out_r3.png`, `compare_in_r3.png` · สำรอง builder รอบ 2 ที่ scratchpad · ขั้นต่อไป: agent ตรวจ → ส่งผู้ใช้
- รอบ 3 ต่อ: agent ตรวจ ข้างนอก 7.5/10 ข้างใน 6/10 → แก้แล้ว: ตัวรถแดงสด (RD d6382a) พื้นเทาเข้ม ห่วงเล็กลง เอาไฟเหลืองหน้าหลังคาออก (เดาเพิ่ม) ชายคาแดงขอบฟันเลื่อย ราวจับท้ายสีเหล็ก · 579 ชิ้น hits=0 · gate: rojo/lune/selene ผ่าน, stylua ไม่ผ่านที่ `CutsceneController`, `LobbyRideController` (ไฟล์ของ session อื่น ไม่ได้แตะ) · ยังเหลือตามที่ agent ติ: ตะแกรงเทาท้ายรถ (ref 67) · ✅ ผู้ใช้ผ่านรอบ 3 แล้ว 2026-12-18 ("ผ่าน") · อยู่ในเกมแล้ว (Truck.luau ใช้ SongthaewData) ยังไม่ได้ลองใน Play
