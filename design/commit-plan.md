# แผน commit (งาน 14+15, 2026-12-18)

สำรวจจาก `git status` ตอน 2026-12-18 เย็น: แก้ 46 ไฟล์ + ไฟล์ใหม่ ~265 ไฟล์ · **ยังไม่ได้ commit อะไร** · ผู้ใช้สั่งทีละกลุ่ม (เช่น "commit กลุ่ม 1")
ก่อน commit แต่ละกลุ่ม: รัน `git status` ใหม่ เพราะ session อื่นยังเพิ่มไฟล์อยู่ (hud-clean, songthaew-truck, drift-design, perf-cleanup)

## ไฟล์ที่ไม่ควร commit
- ไม่มีไฟล์ลับหรือไฟล์ที่ `.gitignore` กันไว้หลุดมาในรายการ (`.env`, `.claude/settings.local.json`, `*.rbxl.lock`, `sourcemap.json`, `Packages/`, `models/out/**/*.png|gif`, `*.blend1` ถูกกันแล้ว)
- ไม่มีไฟล์ใหญ่เกิน 5 MB · ใหญ่สุดคือ `KruaRimLe.rbxl` 3.4 MB · `.blend` ใหม่ทั้งหมดรวม ~8 MB (โปรเจกต์ commit `.blend` อยู่แล้ว)
- ต้องถามผู้ใช้ก่อน (ไม่ใช่ไฟล์ลับ แต่อาจไม่อยากเก็บ):
  - `models/out/Songthaew/inside.py`, `zscan.py`: สคริปต์ตรวจของ session รถสองแถว อาจเป็นไฟล์ทดลอง
  - `design/mock/old_food_models.jpg`: ภาพเทียบเก่า
  - โมเดลกะเพราหลายเนื้อทั้งชุด (กลุ่ม 6): ผู้ใช้สั่ง "เอาใหม่หมด" จะเก็บไว้ดูเป็นประวัติหรือไม่ commit ก็ได้

## ลำดับที่แนะนำ

### กลุ่ม 1: เอกสารและกติกา (commit ได้เลย)
`CLAUDE.md`, `HANDOFF.md`, `design/BRIEF-ALL.md`, `design/ORCHESTRATOR-PROMPT.md`, `design/task-board.md`, `design/commit-plan.md`, `design/handoffs/HANDOFF-details.md`, `design/PROFILE.md`, `design/GDD.md` (ตัด Lv เชฟ), `design/perf-audit-2026-12-14.md`, `design/lobby-balance.md`, `design/party-join.md`, `design/shop-unbox.md`, `design/songthaew-model.md`

### กลุ่ม 2: โค้ดทั้งหมด `src/` + `tests/` + `design/game.json` + `design/ui.json` (ก้อนเดียว)
**แยกตามงานไม่ได้** เพราะไฟล์เดียวมีหลายงานปนกัน เช่น `GameConfig.luau` มีทั้งกะเพราหลายเนื้อ ล็อบบี้ และการลบ Lv เชฟ · `Icons`, `KitchenLook`, `KitchenService`, `Net` ก็เหมือนกัน · ถ้าแยก commit จะได้ commit กลางทางที่ build ไม่ผ่าน
ก่อน commit: รัน gate `python ~/.claude/skills/roblox-code/scripts/check.py` ต้องผ่าน 4 ข้อ และรอ session hud-clean กับ perf-cleanup เสร็จก่อน
ข้างในมีงานเหล่านี้ (ไว้เขียนข้อความ commit):
- ล็อบบี้ ตั้งค่า cutscene (ไฟล์ใหม่): `Controllers/CutsceneController`, `LobbyController`, `LobbyRideController`, `SettingsController` · `Ui/Bill`, `Ui/SettingsBill` · `Lib/Truck` · `Services/CutsceneService`, `LobbyService` · `Config/BillLook`, `Cutscene`, `Lobby`, `Settings` · `Core/Cutscene`, `Lobby`, `Settings` · `tests/Cutscene|Lobby|Settings.spec` · แก้ `CameraController`, `DayCycleService`, `ProgressService` (เซฟค่าตั้ง), `Net`, `Sfx` (SoundGroup)
- HUD clean (งาน 4): `Ui/HudCorner` (ใหม่), `HudController`, `Ui/Receipt`, `Config/ReceiptLook`, `Ui/InfoCard`
- ลบ Lv เชฟ + ถาด 4 จาน (งาน 3): `Core/Economy`, `Core/CardFacts`, `MarketService`, `ProgressService`, `GameConfig`, `tests/Rules.spec`, `design/game.json`, `design/ui.json`
- เกมค้างตอนเริ่ม + ความลื่น (งาน 1): `Lib/Shop` (unfight ข้ามชิ้นเนื้อ voxel), `WorldService`, `RunStateService` (task.wait กัน Script timeout), `Lib/Piece`
- ความอดทนลูกค้าตามเมนู: `Core/Forecast`, `CustomerService`, `Config/CustomerLook`, `Ui/NextStop`
- กะเพราหลายเนื้อ (พักไว้ ผู้ใช้สั่งเริ่มใหม่): `Ui/MeatCuts` (ใหม่), `SquidGame`, `WokFood`, `WokGame`, `Pieces`, `PrepPlate`, `HeldView`, `FridgeShelves`, `KitchenController`, `KitchenService`, `Core/Wok`, `tests/Wok.spec`, `Config/Icons|KitchenLook|Names|StoreroomLook` · `src/shared/Models/Basil*Data|Clips.luau` 36 ไฟล์ (โค้ดอ้างถึง ต้องไปด้วยกัน)
- รถสองแถว: `src/shared/Models/SongthaewData|Clips.luau` (รอ session songthaew-truck เสร็จ)

### กลุ่ม 3: ไอคอน
`assets/icons/hud_Moon.png`, `assets/icons/lobby_*.png` 12 ไฟล์, สคริปต์ `design/mock/hud_moon.py`, `design/mock/lobby_icons.py` · commit พร้อมหรือหลังกลุ่ม 2 (โค้ดเรียกใช้)

### กลุ่ม 4: prompt + รูป ref ล็อบบี้/HUD/QA
`design/prompts/67`, `69`, `71`–`78`, `design/prompts/friend-lobby-continue.md` · `design/refs/ui/lobby/*`, `design/refs/ui/clean/*`, `design/refs/qa-lobby/*`, `design/refs/shop/labs-out-lobby-2026-12-18.jpg` · ถ้า session drift-design (prompt 78) ยังทำอยู่ ให้รอ

### กลุ่ม 5: 4 เมนูใหม่ของเพื่อน (สูตร + prompt + ref)
`design/menu-ideas.md`, `design/menu-minigames.md`, `design/recipes/*.md` 4 ไฟล์, `design/prompts/63`–`66`, `design/refs/food/fried-squid-*`, `mussels-*`, `som-tam-*`, `yum-mama-items.jpg`

### กลุ่ม 6: กะเพราหลายเนื้อที่พักไว้ (ถามผู้ใช้ก่อนว่าจะเก็บไหม)
`design/prompts/62-basil-meats.md`, `70-basil-block-refs.md` · `design/refs/food/basil-*` ที่ยังไม่ commit 23 ไฟล์ (ไม่รวม basil-squid ที่ commit แล้ว) · `models/basilset.py`, `models/basil{beef,chicken,crispy,pork,shrimp}*.py` ที่ยังไม่ commit · `models/out/Basil*/` (BasilPorkDish มีแค่ `.blend` ไม่ครบชุด)
หมายเหตุ: `src/shared/Models/Basil*.luau` อยู่ในกลุ่ม 2 แล้ว เพราะโค้ดอ้างถึง

### กลุ่ม 7: โมเดลรถสองแถว (หลังงาน 6 เสร็จ)
`models/songthaew.py`, `models/out/Songthaew/` (`.blend`, `Data`, `Clips`, `.json`; ส่วน `inside.py`, `zscan.py` ถามก่อน)

### กลุ่ม 8: ไฟล์ของเพื่อน (บอกเพื่อนก่อน)
`models/out/PrawnRaw/PrawnRaw.blend` ถูกแก้ในเครื่องนี้ (BRIEF-ALL: ไฟล์ใน `models/` เป็นงานเพื่อน ต้องแจ้ง)

### กลุ่ม 9: ไฟล์ place `KruaRimLe.rbxl` (ท้ายสุด)
commit หลังทุก session ที่ใช้ Studio เซฟเสร็จแล้ว (คิว Studio: งาน 4 → งาน 1) · เซฟด้วย File > Save to File As เท่านั้น · บอกเพื่อนก่อน เพราะ merge ไม่ได้

## สิ่งที่ผู้ใช้ต้องกดเองใน Studio (งาน 15)
สคริปต์ตั้งค่าเหล่านี้ไม่ได้ · ตอนนี้เกมยังไม่มี universe/place id จึงต้อง publish ก่อนข้อ 2–3 ถึงจะมีให้ตั้ง

1. **Publish แบบ Private ครั้งแรก:** File > Publish to Roblox As… > สร้างเกมใหม่ · แล้ว Game Settings > Permissions > Playability = Private (ห้ามกด Ctrl+S เอง เพราะมันจะ publish ทุกครั้ง) · หลัง publish ให้ File > Save to File As ทับ `KruaRimLe.rbxl` แล้ว commit (กลุ่ม 9)
2. **Max Players = 4** (`design/lobby-balance.md` ข้อ 3): Game Settings > Places > เลือก place > Max Players = 4
3. **แยก 2 place** (`design/party-join.md` งานโค้ดข้อ 1, ทำตอนเริ่มงาน 10):
   - Asset Manager > Places > คลิกขวา Add New Place = place ลาน (ตั้งเป็น start place, Max Players ~24)
   - place เดิม = place ร้าน, Max Players 4
   - ตั้ง Access Control for Places = Secure within universe (ให้วาร์ปได้เฉพาะ place ในเกมเดียวกัน)
   - ฝั่งโค้ด (Claude ทำ): Rojo project แยก 2 ไฟล์ ใช้โค้ด shared ร่วม
4. (แนะนำ) Game Settings > Security > Enable Studio Access to API Services: ให้ DataStore/MemoryStore (เซฟค่าตั้ง, กระดานห้องข้ามเซิร์ฟ) ลองใน Studio ได้
