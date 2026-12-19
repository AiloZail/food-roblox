# รายงานตรวจประสิทธิภาพ (อ่านอย่างเดียว) 2026-12-14

ขอบเขต: ทุกไฟล์ใน `src/client/Controllers`, `src/server/Services`, `src/shared/Models/ModelBuild.luau`, `ModelAnimator.luau`, `Core/Arrange.luau`, `Ui/` ไม่ได้แก้โค้ดใดๆ ไม่ได้เปิด Studio ไม่ได้วัดจริง ตัวเลขทั้งหมดเป็นการประมาณจากโค้ดและไฟล์ Data (ส่วนที่ไม่แน่ใจติดป้าย "ไม่แน่ใจ")

## 0. ภาพรวม: จำนวน Part ตอนร้านเต็ม

จำนวน box ต่อโมเดล (นับจากบรรทัด `{` ใน `*Data.luau` ซึ่ง ModelBuild สร้างเป็น Part ตัวละหนึ่ง + Weld หนึ่ง และเพิ่ม bone part + Motor6D ต่อกระดูกอีก):

| โมเดล | box | bone |
|---|---|---|
| CustStudent / Gull / Monkey / Otter / Turtle | 71 - 97 | 13 - 16 |
| CustTourist / Granny / Fisher | 116 / 149 / 194 | 13 |
| ShopTable | 251 | 3 |
| PlateRound / WaterGlass / Cutlery | 138 / 96 / 19 | - |
| CounterBell / Counter | 145 / 44 | - |
| Shop5FullK / PierLong / LongtailBoat | 1318 / 1321 / 611 | 13 |

ที่ 4,400 part ตอนนี้คือแมพเปล่า ตอนร้านเต็ม (4 โต๊ะนั่งเต็ม 16 คน + คิว 8 คน) จะเพิ่มประมาณ:

- แขก 24 คน x ประมาณ 110 box + 14 bone = ประมาณ 3,000 part (ทุกตัวมี Weld/Motor6D คู่ และ attribute BaseSize/BaseOffset)
- ชุดจานบนโต๊ะ (TableCueController) ประมาณ 700 part ต่อโต๊ะ = ประมาณ 2,900 part
- ป้ายอารมณ์เหนือหัว ประมาณ 36 part ต่อแขก = สูงสุดประมาณ 860 part
- รวมแล้วอาจเกิน 11,000 part ซึ่งมากกว่าแมพเดิมเกือบ 2.5 เท่า นี่คือสาเหตุหลักที่ FPS จะตกอีก ไม่ใช่ลูปเดียวลูปใด

---

## 1. จัดอันดับ (แพงสุดก่อน)

### อันดับ 1: ชุดจานบนโต๊ะสร้างด้วย ModelBuild เต็มรูปแบบ ประมาณ 700 part ต่อโต๊ะ

- ที่: `src/client/Controllers/TableCueController.luau:86-112` (`prop()`), เรียกจาก `:173`, ข้อมูลที่ `Config/CustomerLook.luau:305-315` (Places)
- เกิดอะไร: ทุกที่นั่งได้ PlateRound (138 box) + Cutlery (19) + WaterGlass (96) = 253 part ฝั่งยาว, ฝั่งสั้น WaterGlass + Cutlery = 115 part โต๊ะ 4 ที่นั่ง ประมาณ 700 part และชุดนี้ค้างอยู่ตลอดที่กลุ่มนั่ง (`clearSet` ทำงานเมื่อโต๊ะว่างเท่านั้น) 4 โต๊ะ ประมาณ 2,900 part ทุก part มี Weld + bone part + Motor6D ติดมาด้วย และ `prop()` ไม่เก็บ template ไว้ใช้ซ้ำ สร้างใหม่ทุกครั้ง ต่อด้วย `ScaleTo`, `GetDescendants` สองรอบ (`:95`, `:64`)
- ทำไมแพง: เป็นของนิ่ง แต่มีจำนวน part ใกล้เคียงกับตัวละคร 3-4 ตัว และตอนสร้างตัวแก้ z-fighting ใน ModelBuild เป็น O(n^2) (ดูข้อ 7) แต่ละที่นั่งสร้าง 3 โมเดล รวม 12 โมเดล ตอนผู้เล่นเดินเข้าใกล้โต๊ะ จึงเกิดอาการกระตุกเป็นร้อยมิลลิวินาที (ไม่แน่ใจตัวเลข)
- แก้เล็กสุด: สร้างจานชามด้วย `ModelBuild` ครั้งเดียวต่อ kind เก็บเป็น template แล้ว `:Clone()` และตั้ง `CastShadow=false` แต่ที่ถูกจริงคือทำเมช/union เดียวต่อชิ้น (PlateRound 138 box สำหรับจานใบเดียวมากเกินไป) หรือกำหนดฉบับ low-poly สำหรับของบนโต๊ะ

### อันดับ 2: แขกทุกคนสั่ง animation + PivotTo ทุกเฟรม แม้นั่งนิ่ง

- ที่: `src/client/Controllers/CustomerController.luau:632-640` (Heartbeat), `:606` (`g.anim:Step`), `:617` (`PivotTo`), `:612-614` (เขียน `m.Transform` ขา), `ModelAnimator.luau:122-136`
- เกิดอะไร: ทุกเฟรม ทุกแขก 24 คน: เขียน `Motor6D.Transform` ทุกกระดูก (13-16 ตัว) ผ่าน Lerp, ถ้าเป็นแขกนั่งก็เขียนทับขาอีกรอบ, แล้ว `PivotTo` ทั้งโมเดลแม้ตำแหน่ง/ทิศไม่เปลี่ยนเลย (แขกนั่งกับแขกต่อคิวที่ยืนรอ `g.pos` และ `g.rot` คงที่)
- ทำไมแพง: PivotTo ย้ายทุก part ในโมเดล (ประมาณ 125 ตัว x 24 = ประมาณ 3,000 การเขียน CFrame ต่อเฟรม) และการเขียน Transform ทำให้ทุก part ใต้กระดูกนั้นต้องคำนวณใหม่ มีผลทั้งเรนเดอร์และ CPU บนมือถือหนักสุด ส่วนนี้คือรายการที่ใหญ่สุดในลูปต่อเฟรม (ไม่ได้วัดจริง)
- แก้เล็กสุด: (ก) ข้าม `PivotTo` ถ้า pos/rot/lift เท่าค่าเฟรมก่อน (ข) ข้ามหรือลดเหลือ 15-20 Hz การ Step ของแขกที่ไกลเกิน N stud หรืออยู่นอกจอ (ค) ท่า Rest ที่นิ่งไม่ต้อง Step ทุกเฟรม

### อันดับ 3: ป้ายอารมณ์ (Mood mark) เขียน Size + BulkMoveTo ทุกเฟรมทุก part

- ที่: `CustomerController.luau:297-305` (`poseMark`), เรียกทุกเฟรมที่ `:637`; `:267` (`folder.Parent` ทุกเฟรม); สร้างที่ `:196-253`
- เกิดอะไร: ป้ายแต่ละอันคือ 34-40 Part (ช่องพิกเซล x 2: ขอบ + ไส้ ตาม `CustomerLook.luau:247-249`) ทุกเฟรมทุกป้าย: `table.create` ใหม่, เขียน `p.Size` ทุก part (ค่าเปลี่ยนตลอดเพราะ Happy ใช้ twinkle ตลอด), `BulkMoveTo` ด้วยโหมด `FireCFrameChanged`, และ `mark.folder.Parent = marksFolder` ซ้ำ (บางโมดมีเขียน Transparency ทุก part ด้วย)
- ทำไมแพง: 24 แขก x 36 = ประมาณ 860 part ที่เขียน Size และ CFrame ทุกเฟรม การเขียน Size ต้องคำนวณ bounding ใหม่ และ `FireCFrameChanged` ยิงอีเวนต์ต่อ part
- แก้เล็กสุด: เปลี่ยนเป็น `Enum.BulkMoveMode.FireCFrameChanged` -> `DontFire`, เขียน Size เฉพาะเมื่อ `sc` เปลี่ยนเกิน 0.01, ไม่ใช้ `table.create` ต่อเฟรม (ใช้ตารางซ้ำใน mark) และอัปเดตป้ายที่ 20-30 Hz หรือเฉพาะแขกที่อยู่ใกล้กล้อง (MaxDistance 70 ตอนนี้กว้างเกินสำหรับมือถือ) ทางที่เบากว่ามากคือทำป้ายเป็น BillboardGui/ImageLabel รูปเดียว (ไม่แน่ใจว่าตรงกับสไตล์ที่ผู้ใช้อนุมัติ block B หรือไม่ ต้องถามผู้ใช้)

### อันดับ 4: ModelBuild ไม่ตั้ง CastShadow และ Future Lighting + ไฟจำนวนมาก

- ที่: `ModelBuild.luau:243-245` (ตั้ง CanCollide/CanQuery/CanTouch/Massless แต่ไม่ตั้ง `CastShadow`), `default.project.json:43-45` (`Technology = Future`), `WorldService.luau:137-149` (PointLight ทุกแผงโคม `LT`), `Lib/World.luau:231` (SpotLight `Shadows = true` เหนือกระดานเมนู)
- เกิดอะไร: ทุก part ของแขก ชุดจาน ร้าน เสา เรือ ทำเงาได้หมด (ค่าเริ่มต้น `CastShadow = true`) ใน Future lighting ซึ่ง part ชิ้นเล็กๆ เช่น stud หรือช้อนส้อมก็ทำเงา ร้านมีโคม `LT` ที่ผ่านเงื่อนไขขนาด ประมาณ 17 ดวง (นับจาก Shop5FullKData; อาจถึง 43 ถ้า MinSize ใช้หน่วยอื่น ไม่แน่ใจ) พิสัย 18 และ SpotLight ที่มีเงาอีก 1 ดวง
- ทำไมแพง: จำนวน part ที่ต้องเข้า shadow pass เพิ่มตามจำนวน part ทั้งหมด (ข้อ 0) และจำนวนไฟแต่ละดวงในโหมด Future คิดต่อพิกเซลที่ถูกแสง มือถือรับน้อยกว่าเดสก์ท็อปมาก (ไม่แน่ใจว่า Roblox ลดระดับ Future ให้เองบนมือถือแค่ไหน)
- แก้เล็กสุด: ใน ModelBuild ตั้ง `p.CastShadow = false` สำหรับ part ที่เล็ก (เช่น ปริมาตรน้อยกว่าเกณฑ์) หรือทั้งหมดของแขกและของบนโต๊ะ ตั้ง `Shadows=false` ที่ SpotLight ถ้าไม่จำเป็น และพิจารณาใช้ `ShadowMap` หรือ `Voxel` สำหรับมือถือ

### อันดับ 5: `ModelAnimator.new` แปลง clip ทั้งหมดเป็น CFrame ใหม่ทุกแขก ทุกอินสแตนซ์

- ที่: `ModelAnimator.luau:29-49`, เรียกที่ `CustomerController.luau:459` (ทุกครั้งที่แขกเกิด) และ `PropController.luau:36` (ทุกโมเดลที่ tag Animated)
- เกิดอะไร: ไฟล์ Clips + Wait ของแขกหนึ่ง kind ใหญ่ 140-170 KB ต่อกระดูกต่อคีย์สร้าง `CFrame.new(0,0,0,qx,qy,qz,qw)` และตาราง pose ใหม่ทั้งหมด (คำนวณเป็น 13-16 CFrame ต่อคีย์) แล้วเก็บไว้ในตัว animator ของแขกคนนั้นคนเดียว ไม่แชร์
- ทำไมแพง: คาดว่าหลักพันถึงหมื่นกว่า CFrame + ตารางต่อแขก (ประมาณการ ไม่ได้นับจริง) แขก 24 คนจึงเป็นหน่วยความจำซ้ำซ้อนหลายสิบ MB และเกิดกระตุกตอนแขกเกิด (`add`) ทุกครั้งที่กลุ่มใหม่เข้ามา ยังมีเรื่องโต๊ะ: `RefreshTables` ตั้ง `Parent` ของโต๊ะที่ล็อกเป็น nil แล้วกลับมา ทุกครั้งที่ย้ายของจะสร้าง animator ใหม่ของโต๊ะนั้นอีก
- แก้เล็กสุด: เก็บผลแปลง clips ไว้ใน cache ต่อ kind (ตาราง `Clips` ที่ได้จาก `new`) ให้ทุก animator ใช้ร่วมกัน เก็บเฉพาะ state (Time, Scale, Applied) ต่อคน

### อันดับ 6: `replan` ถอด JSON ทั้งผังร้าน + สร้างกริดและ flood-fill ทุกครั้งที่ anchor ขยับ

- ที่: `CustomerController.luau:72-80` (`shopItems` ทำ `JSONDecode` + `Arrange.fromLayout`), `:107-112` (`route` เรียก `shopItems()` ทุกเส้นทาง), ตัวเรียก `:498-506` (ทุกครั้งที่ `CFrame` ของ anchor เปลี่ยน หรือ `Leaving` เปลี่ยน), `Core/Arrange.luau:122-162` (`grid`), `:308-350` (`path`, ใช้ `table.insert(cells, 1, k)` เป็น O(n^2))
- เกิดอะไร: ทุกครั้งที่เซิร์ฟเวอร์ขยับ anchor (ตอนผู้เล่นพากลุ่มเดิน ทุก 1.5 stud `FollowStep`, หรือตอนคิวขยับขึ้นเมื่อกลุ่มหนึ่งออก `_placeLine`) แขกแต่ละคนเรียก `replan` ซึ่งถอด JSON ผังร้านใหม่ สร้างกริดโซน Dining (ประมาณ 76 x 46 เซลล์ ประมาณ 3,000 เซลล์ x ตรวจ rect + 9 เซลล์ข้างเคียง) และ flood-fill ต่อหนึ่งเส้นทาง บางกรณีเรียกสองเส้นทาง
- ทำไมแพง: 4 คนที่ตามผู้เล่น = 4 x (JSONDecode + ประมาณ 50-100k การดำเนินการ) ต่อก้าว 1.5 stud, และตอนคิว 8 คนขยับพร้อมกัน = 8 ครั้งในเฟรมเดียว ก่อให้เกิดการสะดุดเป็นช่วงๆ (spike) มากกว่าภาระต่อเฟรมคงที่ (ไม่ได้วัด)
- แก้เล็กสุด: cache ผลของ `shopItems()` (decode เฉพาะเมื่อ attribute `Layout` เปลี่ยน) และ cache `grid` ต่อ (layout, zone) ไว้ใช้ซ้ำทุกแขก ส่วน flood-fill ทำครั้งเดียวต่อจุดเริ่ม (ENTRY) แล้วใช้ซ้ำ

### อันดับ 7: ตัวแก้ z-fighting ใน ModelBuild เป็น O(n^2 x 18) ที่รันตอนสร้างทุกครั้ง (รวมฝั่ง client)

- ที่: `ModelBuild.luau:124-209`
- เกิดอะไร: ทุก box ที่ไม่ใช่ Wedge/Cyl วนเทียบกับ box ก่อนหน้าทุกตัว (`for i = 1, j - 1`) สำหรับ 3 แกน และวนซ้ำสูงสุด 6 รอบ ภายในสร้างตารางและ closure ใหม่ทุกรอบ (`cur`, `fh`, `fl`, `clear`, `solve`) หลักการ: Shop5FullK 1,318 box -> ประมาณ 870k คู่ x 3 แกน x 1-6 รอบ
- ทำไมแพง: เป็นต้นทุนตอนโหลด ไม่ใช่ต่อเฟรม แต่บนเซิร์ฟเวอร์ตอนเริ่มเกมมีการสร้าง Shop (1,318), Pier (1,321), Boat (611) และโต๊ะ MAX_TABLES ตัว (`CustomerService.luau:114`, ตัวละ 251) ส่วนฝั่ง client ถูกเรียกตอนสร้างจานชาม (ข้อ 1) และแขกแต่ละ kind ครั้งแรก (`CustomerController.luau:95`) จึงเป็นสาเหตุของอาการกระตุกที่ข้อ 1 และเวลาเข้าเกมที่ช้า (บนมือถือยิ่งช้า)
- แก้เล็กสุด: ผลลัพธ์เป็น deterministic ต่อ Data จึงคำนวณล่วงหน้าตอน export (ให้ studlib/Blender ปรับ box แล้วเขียนลง Data) หรือจำกัดการเทียบให้เฉพาะ box ที่ AABB ซ้อนกัน (spatial hash) อย่างน้อยที่สุดให้ cache template ต่อ kind

### อันดับ 8: PropController Step ทุกโมเดลที่ tag `Animated` ทุกเฟรม ไม่สนระยะ

- ที่: `PropController.luau:86-92`, `ModelAnimator.luau:103-140`
- เกิดอะไร: โมเดลที่ tag Animated ได้แก่ ร้าน (Shop5FullK 1,318 part, 13 กระดูก), ท่าเรือ, เรือ, โต๊ะที่เปิดทั้งหมด (clip Flutter), เคาน์เตอร์, ระฆัง, แมวกวัก ทุกตัวถูก `Step` ทุกเฟรม เขียน `Transform` ทุกกระดูกแม้อยู่นอกจอหรือไกลมาก และแม้ clip วนที่ท่าแทบนิ่ง
- ทำไมแพง: ร้านหนึ่งหลังคือ 13 Motor6D ที่ขับ part หลายร้อยตัว (ไม่แน่ใจว่า Roblox ข้ามการอัปเดตถ้าค่า Transform เท่าเดิมหรือไม่ ต้องวัดจริง) และไม่มี LOD เลย
- แก้เล็กสุด: ข้าม Step เมื่อกล้องห่างจากโมเดลเกินระยะที่กำหนด หรือ Step ที่ 15-30 Hz สำหรับของตกแต่ง และไม่ Step ถ้า clip เป็นท่าคงที่

### อันดับ 9: ป้ายและแถบสถานะ BillboardGui จำนวนมาก (UIStroke + UICorner)

- ที่: `PromptController.luau:296-338` (`addStatus` สร้าง BillboardGui 2 ใบต่อ status: tag + slim bar), `:206-217` (ป้ายตอนแสดง prompt), `:351-426` (SurfaceGui ป้ายไม้/กระดานชอล์ก 2 หน้า), `Ui/Card.luau` (ทุก Card มี UICorner/UIStroke/UIScale)
- เกิดอะไร: กลุ่มแขกหนึ่งกลุ่ม = 1 status (+ป้ายจานรายคนตอนรอของ) ร้านเต็มอาจมี 20-30 status = 40-60 BillboardGui ที่มี UIStroke และ UICorner ทุกครั้งที่เซิร์ฟเวอร์ตั้ง `Bar` (4 ครั้งต่อวินาที ตาม `TickSeconds = 0.25` ใน `CustomerService:_refreshLabel`) client ทำ `refresh` ปรับ UI ใหม่
- ทำไมแพง: UI 3D ที่มี stroke/corner เป็นต้นทุนต่อ GUI ต่อเฟรมบนมือถือ (ไม่แน่ใจขนาดจริง ควรเช็กด้วย MicroProfiler)
- แก้เล็กสุด: ลด `T.MaxDistance`, ตั้ง `Enabled = false` ของ slim bar/tag ที่ไม่ใช้ (ตอนนี้ปิดแค่ `card.root.Visible`) และ throttle การอัปเดต Bar ให้เปลี่ยนเฉพาะเมื่อค่าต่างเกิน 2-3 เปอร์เซ็นต์

### อันดับ 10: ของเล็กต่อเฟรม (ถูกที่ต้องรวมกัน)

| ที่ | เกิดอะไร | แก้เล็กสุด |
|---|---|---|
| `Ui/OxygenGauge.luau:138-142`, `:130-136`, เรียกจาก `HudController.luau:132-140` | ทุก RenderStepped ตอนไม่ได้อยู่ใต้น้ำ (เวลาส่วนใหญ่) เรียก `edges(0)` สร้าง `NumberSequence` ใหม่ + เขียน `Transparency` ของ UIGradient 4 ตัว + `edgeGui.Enabled` | return ทันทีถ้า `inWater` กับ `opacity` ไม่เปลี่ยนจากครั้งก่อน |
| `CameraController.luau:160-164` | ทุก RenderStep `char:GetDescendants()` (สร้างตารางใหม่) แล้วเขียน `LocalTransparencyModifier` ทุก part และเรียก `FindFirstChildWhichIsA("Weld")` ต่อ accessory | cache รายชื่อ part ตอน `CharacterAdded`/`DescendantAdded` และเขียนเมื่อสถานะ swimming เปลี่ยนเท่านั้น |
| `TableCueController.luau:258-298` | ทุก Heartbeat: `GetTagged("DiningTable")` (ตารางใหม่), `modelOf` = `FindFirstChild("Drawn")` ต่อโต๊ะ, เขียน `glow.Adornee` และ `glow.Enabled` ทุกเฟรมแม้ไม่เปลี่ยน | เขียนเฉพาะเมื่อค่าเปลี่ยน, cache รายการโต๊ะ (ใช้ InstanceAdded/Removed) |
| `TableCueController.luau:325-330` | ขณะโต๊ะว่างและมีชุดจานอยู่ เขียน `CFrame` ของที่นั่ง 4 ตัวทุกเฟรมแม้ `easeOutBack` อิ่มตัวแล้ว | หยุดเมื่อ `e >= 1` |
| `CustomerController.luau:554-587` | ทุกแขกที่กำลังเดินวนเทียบกับแขกทุกคน (O(n^2)) และเรียก `o.anchor:GetAttribute("Seated")` ต่อคู่ 24 คนเดินพร้อมกัน = ประมาณ 550 คู่ต่อเฟรม | ตั้งค่า Seated ไว้ใน field ของ Guest (อัปเดตจาก AttributeChanged) และใช้ spatial grid อย่างง่าย |
| `CustomerController.luau:311-327` (`roomFor`) | O(n) ต่อการเลือกท่า ไม่ใช่ต่อเฟรม ถือว่าเบา | ไม่ต้องแก้ |
| `LightController.luau:109-116` | ทำงานเฉพาะระหว่างเปลี่ยนเฟสแสง แต่ `apply` เรียก `GetTagged("ShopLamp")` และ `FindFirstChildOfClass` ทุกเฟรมระหว่างเปลี่ยน | cache รายการไฟ ถือว่าเบา |
| `GreetController.luau:79-94` | RenderStepped ว่างเมื่อไม่มีใครโบก (วนตารางว่าง) | ไม่ต้องแก้ |
| `ArrangeController.luau:271-276` | ทำงานเฉพาะตอนถือของ ไม่ต้องแก้ | - |

### อันดับ 11: ฝั่งเซิร์ฟเวอร์

ฝั่งเซิร์ฟเวอร์เบากว่าฝั่ง client มาก ลูปทั้งหมดเป็น `task.wait(0.25)` ไม่มีลูปต่อเฟรม

- `DiveService.luau:189-200` และ `:55-62`: ปลา 52 ตัว (MaxAlive 24 + 12 + 16 ตาม `GameConfig.luau:74,79,84`) แต่ละตัวมีลูป Tween บนเซิร์ฟเวอร์ตลอดเวลา (แม้ไม่ใช่เฟสดำน้ำ) การเลื่อน `Position` ของ part ฝั่งเซิร์ฟเวอร์ทุกเฟรม ต้อง replicate ไปทุก client (ไม่แน่ใจว่า part Anchored หรือไม่ ต้องดูใน `World.part`) พร้อม ProximityPrompt 52 ตัว และไม่มี StreamingEnabled (`default.project.json:39-42` ตั้งแค่ FilteringEnabled) ทำให้ client ได้ข้อมูลทุกตัว ทางแก้เล็กสุด: ปล่อยปลาให้ลอยเฉพาะตอน `self.Open` (เฟสดำน้ำ) หรือให้ client เป็นผู้ Tween ปลาเอง (เหมือนที่ทำกับแขก) และเก็บเซิร์ฟเวอร์แค่ตำแหน่งเริ่มต้น
- `CustomerService.luau:157-205` (`_place`, `_placeLine`): `_place` วน Active ทุกกลุ่มและคำนวณ `Huddle.spots` + `Huddle.depth` ซ้ำสำหรับกลุ่มก่อนหน้าทุกกลุ่ม ทำให้ `_placeLine` เป็น O(G^2) กลุ่ม G <= ประมาณ 12 จึงเบาอยู่ ถือเป็นความเสี่ยงต่ำ
- `CustomerService.luau:702-755` (`_refreshLabel`): ทุก tick เรียก `SetAttribute` ราว 8-10 ครั้งต่อกลุ่ม ค่าที่ไม่เปลี่ยนไม่ replicate แต่ `Bar` เปลี่ยนทุก tick (4 Hz) ต่อกลุ่ม ปริมาณเล็กน้อย ให้ถือเป็นข้อเสนอเสริมข้อ 9
- `WorldService.luau:47-79` (`buildBeach`): กริด 3 มิติใหญ่บนเซิร์ฟเวอร์ตอนเริ่ม มี `task.wait()` แทรกแล้ว ถือเป็นเวลาโหลด ไม่ใช่ต่อเฟรม

---

## 2. การตั้งค่า part ใน ModelBuild (ตามที่ถาม)

- anchored: มีแค่ `Root` ที่ anchored (บรรทัด 19) ส่วน part ทั้งหมดไม่ anchored แต่ `Massless` และต่อ Weld/Motor6D เข้ากับ root จึงเป็น assembly ที่ถูกตรึง ไม่ถูกจำลองฟิสิกส์ แต่ยังอยู่ในกราฟ assembly และทุกการเขียน `Transform`/`PivotTo` ต้องไล่ทั้งต้นไม้ joint (ไม่แน่ใจว่า anchor ทุก part จะถูกกว่าได้เท่าไร เพราะ Motor6D ต้องการ part ที่ขยับได้)
- weld: ทุก box มี `Weld` ของตัวเอง (บรรทัด 246-251) และมี attribute `BaseSize` (บรรทัด 245) กับ `BaseOffset` (บรรทัด 250) ต่อ part ซึ่งเพิ่ม instance และหน่วยความจำเป็นสองเท่า และถูก replicate ไปด้วยสำหรับโมเดลที่เซิร์ฟเวอร์สร้าง (ร้าน ท่าเรือ เรือ โต๊ะ)
- CanCollide / CanQuery / CanTouch: ปิดหมดทุก part ที่เป็นภาพ (บรรทัด 243) ดีแล้ว กล่อง Collide ปิดแค่ `CanTouch` (บรรทัด 30) ถูกต้องเพราะต้องให้เดินบนได้
- CastShadow: ไม่ได้ตั้ง = เปิดทั้งหมด (ดูข้อ 4)
- พื้นผิว: part ที่ไม่ใช่ Neon/Glass/NoStud ตั้ง Studs ทั้ง 6 ด้าน (บรรทัด 239-241) ทุกด้านวาด texture ของ stud (แพงบนเครื่องอ่อน) และ part ที่ถูกบังไม่มีทางเห็น
- เทมเพลตแขก: `template()` สร้างครั้งเดียวต่อ kind แล้ว `Clone` (`CustomerController.luau:82-99`, `:440`) ดี แต่ `Clone` ยังต้องสร้าง instance ประมาณ 250 ตัวต่อแขก

---

## 3. สิ่งที่ตรวจแล้วและถือว่าไม่เป็นปัญหา

- ParticleEmitter: 1 ตัวต่อแขก `Rate` สูงสุด 1.2 ต่อวินาที อายุ 0.8-1.2 วินาที Burst 6 รวมสูงสุดไม่กี่สิบอนุภาค ถือว่าเล็กน้อย (`CustomerController.luau:480-485`, `CustomerLook.luau:229-234`)
- Light: PointLight ของแมวกวัก (Brightness 0 เมื่อไม่โบก) 1 ดวง; รวมกับไฟร้านข้อ 4
- Highlight: `lookGlow` + `noGlow` + กลุ่มแขกไม่เกินประมาณ 5 + โต๊ะละ 1 (ปิดไว้) รวมไม่ถึงเพดาน 31
- `GreetController`, `HudController` (ส่วน text ปิดอยู่เพราะ `Icons.TextPanels` น่าจะเป็น false), `InteractController`, `ArrangeController`: ไม่มีลูปต่อเฟรมที่หนัก
- ลูปฝั่งเซิร์ฟเวอร์ Kitchen/Garden/DayCycle/Dive tick: 4 Hz วนไม่กี่รายการ ไม่เป็นปัญหา

---

## 4. ลำดับแก้ที่แนะนำ (คุ้มสุดก่อน)

1. ข้อ 2: ข้าม `PivotTo` เมื่อนิ่ง + จำกัด Step ของแขกที่ไกล (แก้ไม่กี่บรรทัด ผลมากสุด)
2. ข้อ 3: `DontFire` + เขียน Size เมื่อเปลี่ยนจริง + ไม่ `table.create` ต่อเฟรม
3. ข้อ 4: `CastShadow = false` ใน ModelBuild (บรรทัดเดียว)
4. ข้อ 1: cache template จานชาม และลดจำนวน part ของจาน/แก้ว
5. ข้อ 5: cache clips ต่อ kind ใน ModelAnimator
6. ข้อ 6: cache `shopItems()` และกริดเดิน
7. ข้อ 8-10: LOD ของ PropController, early-out ของ OxygenGauge, cache part ใน CameraController

ข้อที่ต้องวัดจริงก่อนตัดสิน (ไม่แน่ใจ): ต้นทุนจริงของ `Transform` ที่ค่าเท่าเดิม, Future lighting บนมือถือ, ผลของ Atomic streaming เมื่อไม่ได้เปิด StreamingEnabled, ปลาใน Dive ว่า Anchored หรือไม่ แนะนำเปิด MicroProfiler ตอนร้านเต็มแล้วดู label ของ Heartbeat/RenderStepped และ `Render` ก่อนลงมือ

## 5. ผลแก้ 2026-12-18: ย้ายห้องทดลองออกจากตอนเล่น
- ย้าย `Lab_KitchenA/B/C`, `Lab_Skewer`, `Cap_GrillSkewer` (~14,700 ชิ้น) จาก Workspace ไป `ServerStorage.DevLabs` (ไม่ลบ ไม่ส่งไป client) · เอากลับมาใช้: ลากโมเดลกลับเข้า Workspace (ปุ่ม DevLab จะขึ้นเอง) · เซฟลง `KruaRimLe.rbxl` แล้ว (ไฟล์ local)
- วัดใน Play (ตัวจับเวลาชั่วคราวใน Workspace ลบแล้ว): เซิร์ฟเวอร์ถึงล็อบบี้ 15.4 วิ → 15.7 วิ (เท่าเดิม) · part ฝั่งเซิร์ฟเวอร์ 19,084 → 11,748 · ของใน Workspace ฝั่ง client 44,905 → 30,198 · fps 60 ทั้งก่อนและหลัง
- สรุป: ห้องทดลองไม่ใช่ตัวทำให้เข้าเกมช้า ~15 วิ มาจากการสร้างแมพใน `WorldService:KnitInit` (ยังไม่ได้วัดว่าส่วนไหน) · zfight_scan หลังย้าย hits=0 · ภาพ `refs/shop/labs-out-lobby-2026-12-18.jpg`
- ขั้นต่อไป: วัดเวลาทีละขั้นใน `WorldService`/`Shop.build` ว่าอะไรกิน 15 วิ
