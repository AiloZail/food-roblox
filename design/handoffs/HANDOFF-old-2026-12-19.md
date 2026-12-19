<!-- section: 2 -->
# HANDOFF: section 2 of 6 closed (Code and the playable loop)

Game: `D:\Roblox\food`
Written: 2026-12-09T03:39:25+07:00

## ตอนนี้อยู่ตรงไหน (2026-12-15)
Section 3 (World and visuals) ยังไม่ปิด · บันทึกเต็มก่อนหน้านี้ทั้งหมดอยู่ที่ `design/handoffs/HANDOFF-log-2026-12-15.md` (259 KB **อย่าอ่านทั้งไฟล์** ใช้ Grep หาหัวข้อที่ต้องการ)

| เรื่อง | สถานะ | รายละเอียดอยู่ที่ |
|---|---|---|
| ครัว: กุ้งเผา, ปลาเผาเกลือ | เล่นได้ทั้งวงจร ปลาเผาผู้ใช้ "ผ่าน" | `design/kitchen-port.md` รอบ 1–6 |
| ครัว: กะเพราหมึก + ข้าว | เล่นได้ทั้งวงจร ผ่านพร้อมรอบ 8 | `kitchen-port.md` รอบ 7 |
| ครัว รอบ 8: เครื่องหมายบอกวิธีทำทุกจอ + หั่นตามจังหวะ | ✅ ผู้ใช้ "ผ่าน" (2026-12-15) · โค้ดอยู่ใน place และเซฟแล้ว · commit แล้ว | `kitchen-port.md` รอบ 8 |
| รับแขกขั้น 1–7, ใบสั่ง, เก้าอี้ | อยู่ในเกมแล้ว | `design/night-greet.md` |
| ร้าน + แผง | ร้าน ของแต่ง รถเข็น ป้ายราคา หลังคา ✅ · ระบบเล็ง + แผงตลาดสด `Market_*` รอผู้ใช้ผ่าน | `design/shop-notes.md` · `design/handoffs/HANDOFF-details.md` "ร้าน + แผง" |

วิธีลอง: Play แล้วกด K (ครัวทดลอง) · หลัง Studio อัปเดตต้องคัดลอก `assets/icons` ไป `content/textures/KruaIcons` · เพิ่มเติม: `design/handoffs/HANDOFF-details.md` "วิธีลอง"

## ต้องทำอะไรต่อ
**ทุก session อ่าน `design/BRIEF-ALL.md` ก่อนเริ่ม** · เมนูกับมินิเกม: `design/menu-minigames.md` · แบ่งงานหลาย session: `design/ORCHESTRATOR-PROMPT.md` · เพิ่มเติม: `design/handoffs/HANDOFF-details.md` "ไฟล์ที่ต้องอ่าน"

**ผู้ใช้ตัดสินแล้ว 2026-12-17:** ไม่มี Lv เชฟ · ถาด 4 จานตายตัว · จอเล่นต้อง clean · ข้ามความวุ่นวาย · ปลดของด้วยร้านเช้า/การ์ด · เลิกท่าไหว้ · ข้อเต็ม: `design/handoffs/HANDOFF-details.md` "ผู้ใช้ตัดสิน 2026-12-17"

0. ✅ จอสรุปวัน = บิลเสียบเหล็กแหลม (`Ui/Receipt`) รอผู้ใช้ผ่าน · ⏸️ รอรูป prompt 60 เล่นต่อ/ตั้งค่า · `design/handoffs/HANDOFF-details.md` "ข้อ 0 จอสรุปวัน"
1. ✅ ต้มยำกุ้ง ผู้ใช้ผ่าน commit แล้ว (`design/prompts/41-tom-yum.md`) · อาหารบนโต๊ะ ✅ · ร่างราคา/ของแจกฟรี: `design/handoffs/HANDOFF-details.md` "ต้มยำกุ้ง"
- **cutscene ตอนแพ้** ✅ ผู้ใช้ "ผ่าน" (2026-12-16) อยู่ใน `src/` และ `KruaRimLe.rbxl` แล้ว (`Controllers/LoseController`, `Ui/LoseScene`, `GameState.Lost`) · ลองครบทั้งแพ้เพราะลูกค้าและเงินหมด ข้าม เล่นใหม่ · ยังไม่ได้ลอง: หลายคน มือถือ
- **หลังคาและไฟร้านตอนกลางวัน** ✅ ผู้ใช้ "ผ่าน" (2026-12-16 `refs/shop/shop-ceiling-day-ingame.jpg`): เพดานไม้ใต้หลังคา (`ShopLook.Soffit`) กลางวันโคมดับและห้องสว่างขึ้น (`Atmosphere` Day) · อยู่ใน place แล้ว
- **texture ซ้อน** ✅ แมพเหลือ 0 จุด (`design/mock/zfight_scan.luau`) · ยังไม่สแกนของซ้อนระหว่างเล่น · `design/handoffs/HANDOFF-details.md` "texture ซ้อน"
   - **จานจำกัดและล้างจาน** ✅ ผู้ใช้ผ่าน 2026-12-16 เซฟ+commit แล้ว · ยังไม่ลอง 2 คน · ป้ายเตา/กระดาษกระดานเมนูรอแบบใหม่ · `design/handoffs/HANDOFF-details.md` "จานจำกัดและล้างจาน"
2b. เกมวุ่นวาย: ข้ามไปก่อน (`design/research-*.md`) · ⛔ กะเพราหลายเนื้อเริ่มใหม่หมด อ่าน ⛔ บนสุดของ `design/prompts/62-basil-meats.md` ก่อน · `design/handoffs/HANDOFF-details.md` "กะเพราหลายเนื้อ + เกมวุ่นวาย"
2b. ⏸️ ล็อบบี้รถสองแถว + ตั้งค่า + cutscene + balance: โค้ดครบ ยังไม่ commit · ยังไม่ลอง 2 คน · หน้ารอในรถรอบ 1 รอผู้ใช้ดู · สถานะ: `design/lobby-balance.md` "สถานะตอนหยุด" · `design/handoffs/HANDOFF-details.md` "ล็อบบี้"
2c. ⏸️ แกะกล่องจัดร้านหลัง cutscene (2026-12-18): ผู้ใช้ตอบครบ 15 ข้อ · รอเลือกรูปกล่อง 1/2/3 (`prompts/74-shop-unbox.md`) แล้วค่อยปั้นและเขียนโค้ด · ข้อตกลง+รายการงาน: `design/shop-unbox.md`
3. ระบบที่ยังขาด (ล็อบบี้ ตี้ settings เซฟ ฯลฯ) และลำดับที่จะทำ: `PLAN.md` หัวข้อ "ระบบที่ยังขาด" · Section 3 ที่เหลือ: แมพเต็มด้วย `roblox-map`, UI จาก Stud UI, ออกแบบร้านใหม่ให้อัปเกรดขนาดได้ (ดู `PLAN.md`)
⏸️ **พักเมนูใหม่ทั้งหมด ทำ gameplay ให้ได้ก่อน** (ผู้ใช้ 2026-12-18, BRIEF-ALL ข้อ 2)
3a. **บอร์ดงาน 1–15 (แตกงาน 2026-12-18): `design/task-board.md`** · ✅ งาน 1 ห้องทดลองย้ายไป `ServerStorage.DevLabs` (เข้าเกมยัง ~15 วิ จาก `WorldService`) · ✅ งาน 3 Lv เชฟลบครบ · ห้ามรัน `gen_config.py` · แผน commit 9 กลุ่ม + ที่ต้องกดเองใน Studio: `design/commit-plan.md`
3b. ✅ ค้นสูตร 4 เมนูใหม่ `design/recipes/*.md` · ✅ prompt 69 (จอ clean) และ 70 (กะเพราบล็อก) · ✅ ลบ Lv เชฟ/ถาด 4 ครบ gate ผ่าน · `design/handoffs/HANDOFF-details.md` "3b งาน agent ย่อย 2026-12-18"
4. ท่าไหว้ของกลุ่มเบื่อ/โกรธ: ผู้ใช้เลิกทำแล้ว (2026-12-17)
5. พักไว้: คนเดินชนกัน (ผู้ใช้บอกไม่ใช่ปัญหาใหญ่) · ท่าหาวกับชูกำปั้นไม่เล่นในคิวเพราะแขนเหวี่ยงไกล

✅ **เสียงทำทีเดียวท้ายสุด ด้วย ElevenLabs** (ผู้ใช้ 2026-12-15) ระหว่างนี้ไม่ต้องทำหรือเสนอเสียงทีละส่วน

❓ รอผู้ใช้ตัดสิน: อารมณ์ตอนกิน/สถานะวัตถุดิบ ยกเลิกคำถามไว้ก่อน ค่อยถามใหม่เป็นภาษาง่ายๆ เมื่องานไหนต้องใช้

## กติกาของไฟล์นี้
เก็บแค่สถานะปัจจุบันกับงานถัดไป **ไม่เกินราว 25 KB** · รายละเอียดของแต่ละรอบเขียนในไฟล์ของเรื่องนั้นใน `design/` แล้วใส่ลิงก์ที่นี่ · งานจบแล้วแก้บรรทัดเดิม ไม่ต่อท้าย

## ใครถืออะไร (ตกลง 2026-12-12)
- **ใหม่ 2026-12-17 แบ่งตามเมนู (ผู้ใช้ "เอาตามนั้นเลย" แทนการแบ่งตามประเภทงานด้านล่าง เพราะทำงานซ้ำกัน):** แต่ละคนถือเมนูของตัวเองครบทุกขั้น ทั้งรูป ref, โมเดล (`models/*.py` + `*Data.luau`), โค้ดมินิเกม และการลองใน Play
  - **เครื่องเจ้าของเกม (Windows):** กะเพรา 5 เนื้อ (หมูสับ ไก่ เนื้อวัว กุ้ง หมูกรอบ) + เมนูเดิมทั้งหมด (กุ้งเผา ปลาเผาเกลือ กะเพราหมึก ต้มยำ) และระบบที่ไม่ใช่เมนู (ร้าน แมพ UI การ์ด ล้างจาน)
  - **เพื่อน (Mac):** 4 เมนูใหม่ ยำมาม่าทะเล · ส้มตำปู · หอยแมลงภู่อบหม้อดิน · ปลาหมึกทอดกระเทียม (`design/menu-minigames.md`, prompt 63–66)
  - **ไฟล์กลาง ต้องบอกอีกคนก่อนแก้:** `GameConfig.luau`, `KitchenLook.luau`, `Icons.luau`, `KitchenService.luau`, `ModelBuild.luau`, `ModelAnimator.luau`, `models/basilset.py` (ชิ้นกลาง พริก กระเทียม ใบกะเพรา จาน) และ `KruaRimLe.rbxl`
  - ทั้งคู่ทำตาม `design/BRIEF-ALL.md` · รายการเก่าด้านล่างเก็บไว้อ้างอิง
- รายการแบ่งงานเก่า (2026-12-12/15) เก็บไว้อ้างอิง: `design/handoffs/HANDOFF-details.md` "ใครถืออะไร (เก่า 2026-12-12/15)"
- **`KruaRimLe.rbxl` แก้ได้ทีละคน:** บอกอีกคนก่อนเปิดแก้ แล้ว commit ทันทีที่เซฟ

A cleared session starts from this file alone. Read it in full, then run:

```bash
python ~/.claude/skills/create-roblox-game/scripts/section.py resume --dir "D:\Roblox\food"
```

## Where things are
- `src/shared/Config/GameConfig.luau`: แก้มือ **ห้ามรัน `gen_config.py`** (`design/game.json` เก่าแล้ว จะทับกติกาใหม่) · เพิ่มส่วน `Tuning` และ `UpgradeEffects` ใน game.json (ตัวเลขการเล่นที่โค้ดต้องใช้)
- `src/shared/Config/Layout.luau`: ตำแหน่งทุกอย่างในแมพบล็อกเอาต์ (บก x<0 ทะเล x>0 ผิวน้ำ y=0) · `Names.luau`: ชื่อภาษาไทย
- `src/shared/Core/` (pure + spec): `Strikes` (ลูกค้าเดินออก) `Dive` (โซน ออกซิเจน น้ำหนัก ฝากของ) `Recipes` (จับคู่สูตร เมนูคืนนี้) `Forecast` (จำนวนกลุ่ม ขนาด ออร์เดอร์ ความอดทน ทิป กระดานพยากรณ์) `Economy` (ราคาขั้นถัดไป XP การ์ด)
- `tests/Rules.spec.luau`: 28 spec
- `src/server/Services/`: `RunStateService` `DayCycleService` `DiveService` `GardenService` `MarketService` (ตลาด + ร้านค้าตอนเช้า) `KitchenService` `CustomerService` `ProgressService` (DataStore) `WorldService` (บล็อกเอาต์) · `src/server/Lib/World.luau` (part/label/prompt)
- `src/client/Controllers/`: `HudController` (แสดงผลอย่างเดียว) `InteractController` (ปุ่มเลือกการ์ดและเปิดสาขา)
- `src/shared/Net.luau`: remote 2 ตัว `ChooseCard` `Franchise` · การกระทำในโลกทั้งหมดใช้ ProximityPrompt (ฝั่งเซิร์ฟเวอร์ตรวจ)
- ลบตัวอย่าง scaffold: ExampleService, ExampleController, Health + spec
- Studio: Rojo 7.4.1 (port 34872) เชื่อมแล้ว · แมพสร้างตอนรันใน `Workspace.KruaMap` + Terrain (ไม่มีอะไรวางมือใน place)

## Debts
- Fallback (OPEN): มินิเกมทำอาหาร (หั่น พลิก ผัด) ยังไม่ได้ทำ การทำอาหารเป็นแค่ตัวจับเวลา ต้องทำคู่กับท่าทำอาหารใน section 4
- Fallback (OPEN): `save_place` ทาง MCP ถูก permission classifier ปฏิเสธอีกครั้ง → place ไม่ได้บันทึกใน session นี้ ไม่มีอะไรหาย เพราะโค้ดอยู่บนดิสก์ผ่าน Rojo และแมพสร้างตอนรัน · แก้ได้โดยผู้ใช้อนุญาต `mcp__Roblox_Studio__save_place`
- Note: แมพ section นี้เป็นบล็อกเอาต์ตอนรัน (`WorldService` + `Layout.luau`) ยังไม่ผ่าน prover ของ `roblox-map` ซึ่งเป็นงาน section 3
- Intervention 1 (healed): ผู้ใช้ไม่ชอบ emoji และหน้าตา UI กล่องเทา → ลบ emoji ออกจากข้อความในเกมทั้งหมดแล้ว (ตรวจในเกม: 35 ป้าย ไม่มี emoji) ส่วนหน้าตา UI ยกไป section 3
- Intervention 3: ผู้ใช้ติชมทะเล สัตว์ และแมพหลังลองเล่น → เพิ่มสัตว์ 2 เท่าแล้ว ส่วนหน้าตายกไป section 3
- Stall: 0
- Debts เก่าจาก section 1 (#8–#11 design-spec) ยัง OPEN ใน `run_log.py debts` เป็นการตัดสินใจของผู้ใช้ผ่าน grilling ตาม CLAUDE.md

## Ledger

Initialised once in section 1. Never run `init` again.

```bash
python ~/.claude/skills/roblox-build-orchestrator/scripts/run_log.py counter --dir "D:\Roblox\food\build-runs" --run "kruarimle"
```

## Place
- `D:\Roblox\food\KruaRimLe.rbxl` ไฟล์ในเครื่อง บันทึกล่าสุด 2026-12-09 02:55 (ก่อน section นี้) · section นี้ไม่ได้บันทึก (ดู Debts) · ไม่จำเป็นต่อการเล่น เพราะ Rojo sync โค้ดทุกครั้งที่เชื่อม (Studio ถูกเปิดใหม่ระหว่าง session และ place ไม่มีโค้ด ต้องกด Connect ใหม่ ซึ่งยืนยันว่าต้องพึ่ง Rojo)
- ยังไม่มี universe หรือ place id · ห้ามกด Ctrl+S ให้ใช้ File > Save to File As
- เริ่มทำงานใน Studio: `rojo serve default.project.json` ใน `D:\Roblox\food` แล้วกด Connect ที่แผง Rojo (เชื่อมได้ทีละ 1 session)

## Rules

1. ONE SECTION PER SESSION. Finish this section's whole scope, then stop. Inside a section the skill's 'the run does not stop' rule applies in full; `section.py close N` passing is the only place you stop. Never start the next section's work, even with budget left.
2. STAY INSIDE CLAUDE CODE AND ROBLOX STUDIO. Work through the skills, MCPs and CLIs. No browser-driving tools (browser pane, Chrome), no web-GUI generators. WebSearch and WebFetch inside Claude Code are fine. Screen access is for Roblox Studio only.
3. NOTHING IN STUDIO BY THE USER'S HAND. Never ask the user to place, type, edit or configure anything in Studio, and never ask them to leave Claude Code or Studio. You may ask for: pressing Play or Stop, clicking Publish, approving a tool call, restarting a stuck MCP, or something purely mechanical no API or screen action of yours can reach.
4. LOG INTERVENTIONS AS THEY HAPPEN (run_log.py event --kind intervention): the user writes or edits code, makes a design or art decision (a genre named in the section 1 prompt is the brief, not an intervention), chooses between options, tells you WHAT is wrong rather than THAT something is wrong, or does something in Studio by hand. So never offer options: decide, and say why.
5. TIER 2 FIRST, fallback pre-authorised: take it without asking and log it as a fallback. 30-minute stall rule: one problem eats 30 minutes, fall back, log it, keep moving.
6. EVERY SESSION: ask for Roblox Studio screen access first (a grant does not survive a cleared session). 'Continue with the development of the <genre> game' means `section.py resume --game "<genre>"`: it finds the game and says which section is next.
7. THE LEDGER IS INITIALISED ONCE, in section 1. Every later call passes the --dir and --run recorded in HANDOFF.md. Bracket each ledger stage with start/end.
8. BEFORE CLOSING: save the place, write HANDOFF.md with `section.py handoff N`, replace every placeholder, run `section.py close N`. Then stop and ask the user to approve. Approval is free. If the user asks for changes, make them, log an intervention if they named what was wrong, update HANDOFF.md and close again. When the user approves ("approved", "yes that's all good"), run `section.py approve N` and say it is safe to clear the chat. Do not start the next section.

## Earlier handoffs

- `D:\Roblox\food\design\handoffs\HANDOFF-section-1.md`
- `D:\Roblox\food\design\handoffs\HANDOFF-section-unknown.md`
- `design/handoffs/HANDOFF-log-2026-12-15.md` (บันทึกเต็มของ section 2 ถึง 3 ก่อนย่อ รวม Done this section, Decisions and why, Unproven, Loop playtest)

- ✅ ชั้นเครื่องปรุงข้างเตา (2026-12-15): ผ่าน เซฟลง place แล้ว commit แล้ว · กติกา `Core/Rack.luau` · ยังไม่ลอง: ลากย้ายตอนจัดร้าน, 2 คน
