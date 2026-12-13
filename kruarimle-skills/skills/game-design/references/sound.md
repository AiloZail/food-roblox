# เสียง — เกณฑ์กลาง

## Sound Sandwich (oddblock ถอดจากเสียงพูด + prompt บนจอ)
เสียงโจมตี 1 ครั้ง = **7 เสียงจริงจากคลัง Pro Sound Effects บน Roblox (ฟรี ใช้ด้วย id ไม่ต้องอัป ไม่กินโควตา)** แบ่งเป็น 2 ส่วน:
- **ตอนปล่อย (shot) 3 ชั้น**: เสียงแหลมแตกอากาศ (snap / air burst) · ตัวเสียงที่เข้าธีม (body เช่น comic pop) · sub thump
- **ตอนโดน (hit) 4 ชั้น**: impact ใหญ่ · texture (เช่น squish) · spray (หางกระจาย) · **เสียงซิกเนเจอร์ตามธีม 1 เสียง**
  (ไฟ = crackle, น้ำแข็ง = crunch, เมือก = splat; ของเขา = berry burst "เหมือนแครนเบอร์รีระเบิด")
- **ยิงถี่ = shot สั้น**
- จบด้วย **AI ตัวที่สองฟังแบบไม่บอก (blind test) เก่า vs ใหม่ แล้วเก็บตัวชนะ** (ของเขา 4 → 7.5/10 ใช้เวลา ~8 นาที)
- prompt ที่เขาใช้ (ปรับคำในวงเล็บ): "Rebuild the sounds for my [skill] in my [Roblox game] using real recordings from the
  Pro Sound Effects library on Roblox. Use them by ID, no uploads. Stack 7 layers: Shot (3): a sharp snap, a body that fits
  the theme, a sub thump. Hit (4): a big impact, a texture, a spray, and one signature sound that matches the [theme].
  Keep the shot short if it fires fast. Then have a second AI blind-test old vs new and keep the winner."
- ของเราที่ไม่ใช่ปืน: skill ที่เกิดที่เป้าทันที → "shot" = เสียงตอนร่าย/ชาร์จ, "hit" = เสียงตอนลงเป้า

## หลัก
- ของเล็ก 2–3 ชั้น ของใหญ่ครบ 7 ชั้น · เหลื่อมเวลาแต่ละชั้นนิดๆ ไม่ให้หัวเสียงซ้อนกันจนแตก
- **ตรงเฟรม**: หัวเสียงลงเฟรมเดียวกับ VFX/ดาเมจที่ server กำหนด · ท่าง้างมีเสียงนำ (whoosh/charge) · แต่ละจังหวะของภาพมีเสียงของมัน
- น้ำหนักตาม game feel: เบา 2 ชั้นเบาๆ · กลาง + sub · หนัก/ไม้ตาย ครบชั้น + ดึงเพลงลงแป๊บก่อนระเบิด
- กันน่ารำคาญ: สุ่ม pitch ~±5% ทุกครั้ง · เสียงที่ถี่ (โจมตีปกติ) สั้นและเบากว่าสกิล · จำกัดจำนวนพร้อมกันต่อชนิด
- เสียงในโลก 3D (ผูก Part/Attachment, RollOff) · UI/เพลง 2D · `SoundGroup` แยก Music / SFX / UI / Ambience
- เพลงตามสถานะ (สู้ ↔ เดิน) crossfade ไม่ตัดฉับ หลุดสู้หลายวิค่อยกลับ · บรรยากาศเสียงต่อโซน/กลางคืนวนเบาๆ
- เสียง UI ทุกการกด (สั้น สะอาด ชุดเดียวกัน)
- แหล่งเสียง: คลังฟรี (Creator Store) ก่อน → เครื่องมือสร้างเสียง → บริการเสียเงิน เฉพาะจำเป็นและถามผู้ใช้ก่อน (ลำดับจริงอยู่ในโปรไฟล์)

## เครื่องมือ: `roblox-sfx`
- ค้น Creator Store ด้วย id (ไม่อัป ไม่ใช้โควตา) → **พิสูจน์ใน Studio** (IsLoaded + วัด TimeLength จริง) → SoundBank ข้อมูล +
  `Sfx.play(role, parent, pitchVary)`
- **ดาวน์โหลดไฟล์เสียงจาก Roblox ไม่ได้** (assetdelivery 401) → ผู้ใช้ฟังใน Studio (audition) หรือตอน Play
- ไฟล์ที่สร้างเอง = ต้องอัป → ถามก่อน

## วิธี
- เขียน "แผนที่เสียง": เวลาแต่ละจังหวะ (จาก Defs/คีย์ท่า) × ชั้นที่ต้องมี
- ตัวเลือก: sandwich 2–3 ชุดให้ผู้ใช้ฟังใน Studio บอกว่าแต่ละชุดเน้นอะไร · ถ้าคลิปที่อัดมีเสียง (`ffprobe` เช็ก audio stream) ส่งคลิปได้
- ทดสอบในเกมพร้อม VFX + ท่า ตอนมีศัตรูหลายตัว (ไม่รก ไม่ดังแตก)

## Checklist
- [ ] หัวเสียงตรงเฟรมโดน · ง้างมีเสียงนำ · ของหนักมี sub/tail · ของถี่ไม่รำคาญ
- [ ] ทุก id พิสูจน์แล้ว · ระดับเสียงสมดุลระหว่างกลุ่ม · เพลงสลับลื่น


## จากงานวิจัย 2026 (รายงานเต็ม + ลิงก์: `research-2026.md`) — ✔ = มีแหล่งอ้างอิง · ~ = ค่าเริ่มต้นที่ยังต้องเทสในเกม
- ✔ เสียงกระแทกหนัก 3 ชั้นเฟรมเดียวกัน: **crack** (สั้น แหลม > 1 kHz) · **body** (กลาง "บูม" = น้ำหนัก) · **sub** (sine 30–60 Hz
  pitch ตก 200–400 ms ไม่มี reverb) · reverb เฉพาะ body · ตัดต่ำกว่า 25 Hz · เสียงเกมตัดให้เหลือไม่กี่ร้อย ms (เล่นซ้ำบ่อย) ·
  ระวัง: body 2 ชั้นที่ ~200 Hz = ขุ่น · sub ไม่ตั้งคีย์ชนเพลง · compress เกินจน crack แบน
- ✔ ความหลากหลาย: 1 semitone ≈ PlaybackSpeed ×1.06 · footstep ใช้ 0.9–1.1 · มี 3–4 แบบขึ้นไป + สุ่ม pitch/ดังนิดๆ
- ~ ระดับ (กฎชุมชน): SFX ผู้เล่น −3~−6 dB · ศัตรู −6~−9 · เพลง −6~−12 · บรรยากาศ −12~−18 · กดเพลงลง 6–9 dB ใต้เสียงสำคัญ ·
  ✔ มือถือ ~−18 LUFS (±2) peak −1 dBTP
- ✔ เพลง: **สลับทั้งเพลง** ระหว่างสถานะ (เดิน↔สู้) · เพิ่ม/ลดชั้นเฉพาะความเข้มภายในสถานะ · stinger ปิดรอยต่อ · ชั้นต้องคีย์/เทมโปเดียวกัน ·
  เพลง APM ในคลัง Roblox มีชุดตัด (Hit, Sting, Link, 15 วิ, 30 วิ) ใช้เป็น stinger ได้ · ~ เข้าสู้ 0.5–1 วิ, ไม่มีสู้ 5–8 วิค่อยออก, เฟดกลับ 2–4 วิ
- ✔ Roblox: คลังลิขสิทธิ์ 100k+ (Pro Sound Effects, APM) สาธารณะใช้ได้ทุกเกม — Toolbox คลิกขวา Copy Asset ID ·
  อัปเอง: mp3/ogg/wav/flac < 20 MB ≤ 7 นาที, 2,000 ไฟล์/30 วัน (ยืนยันตัวตน) หรือ 100 · **Audio API ใหม่ออกจากเบต้าแล้ว**
  (AudioPlayer → Wire → AudioEmitter/Listener) · `AudioCompressor` มี Sidechain สำหรับ ducking (docs มีตัวอย่าง) · AudioEmitter ตั้งเส้นโค้งระยะเองได้ ·
  Sound เดิม: Volume เกิน ~2 แทบไม่จำเป็น, PlaybackSpeed 2 = ขึ้นหนึ่ง octave, เช็ก IsLoaded/TimeLength
- ✔ ElevenLabs SFX ใช้เชิงพาณิชย์ได้ แต่แผนฟรีต้องให้เครดิต · **ห้ามเอาเสียงจากเกมอื่น** (ลิขสิทธิ์)
