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
| ร้าน | ศาลาไม้ 96 x 66 ครัว 40 x 62 ด้านขวา (📝 รอผู้ใช้ดู) | `Lib/Shop` · `refs/shop/shop-ingame-1.jpg` |

วิธีลอง: Play ใน Studio แล้วกด K (ครัวทดลอง) · `SkewerPlayLab` ใน place ปิดไว้แล้ว เพราะแย่งกล้อง (จะใช้ห้องทดลองเสียบไม้ของ Mac ให้เปิดคืน) · หลัง Studio อัปเดต ต้องคัดลอก `assets/icons` ไป `content/textures/KruaIcons` ของเวอร์ชันใหม่ แล้วปิดเปิด Studio

## ต้องทำอะไรต่อ
1. **ต้มยำกุ้ง** เล่นได้ทั้งเมนูแล้ว (`design/prompts/41-tom-yum.md`) ✅ ผู้ใช้ "ผ่าน" (2026-12-15) · commit แล้ว · วงจรลูกค้าจริงผ่าน (กุ้งเผา ปลาเผาด้วย) · เพิ่มอาหารวางบนโต๊ะจนลูกค้าลุก (`CustomerLook.TableFood`, ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว) · ร่าง: ราคา 70, ตะไคร้/เห็ด/พริกเผา/นมแจกฟรี, แถวหลังครัวขยับซ้าย ~2 studs
2. **งานถัดไป: ซื้อวัตถุดิบทุกอย่าง + โกดัง** (✅ ผู้ใช้ 2026-12-16 "ซื้อทุกอย่าง พักดำน้ำ", GDD ข้อ 2 และ 12): ปิดดำน้ำ (`DiveSeconds = 0`) กับสวน (`Plots = 0`) แล้ว ตลาดขาย 13 อย่างเฉพาะตอนเช้า (ราคาร่าง) ลองใน Play แล้ว · ✅ เลือกแบบ 1 + 3 · ห้องตั้งหลังครัวแล้ว เดินเข้าได้ (`Lib/Storeroom`, `Config/StoreroomLook`) · หน้าลังเป็นตราปั๊มหมึก (เลือก A, prompt 44) ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว (2026-12-16) · ใส่สตั๊ดทั้งห้อง ✅ "ผ่าน" เซฟแล้ว · โกดังใช้งานจริงแล้ว: ซื้อเข้าโกดัง (`StoreService`, `Core/Store`) หยิบใส่ตะกร้า เทลงตู้เย็น เขียงหักกระเทียม/ตะไคร้/เห็ด/พริกเผา/นมเอง (`Extras`) ลองใน Play แล้ว ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว commit แล้ว · **กติกาแพ้ใหม่** (GDD ข้อ 7): เดินออก 3 กลุ่ม (`Core/Strikes`) หรือเงินหมด (`RunState:Broke`) ตัดดาวและโควตาแล้ว ลองใน Play แล้ว เซฟ place แล้ว · **การ์ด 3 ช่วง** (GDD ข้อ 9): จอเลือกการ์ดหลังปิดร้าน `CardController` + `Ui/EventArt` + `Config/CardLook` + `Core/CardFacts` (ป้ายบอกผล คิดจากค่าจริงใน GameConfig), รูปจาก `design/mock/card_art.py` (แล้วรัน `make_icons.py`; ถ้าแก้รูปชื่อเดิม Studio จะจำรูปเก่าจนกว่าจะเปิดใหม่) โหวต เท่ากันสุ่ม · ป้ายนับลูกค้าเดินออก `Lib/WoodCards` · ลองแล้ว · ท่าพลิกใหม่เป็นแผ่นไม้ 3 มิติ (`Ui/CardFlip`, ท่าใน `CardLook.Screen.Flip`) ✅ ผู้ใช้เลือก A ฟาด จาก `refs/ui/card-flip-ABC.mp4` · เมาส์บนจอการ์ดเป็นจุดกลมเหมือนมินิเกม · หลังการ์ด = เรือหางยาว (เลือก A, prompt 47, `card_boat_*`) ✅ ผู้ใช้ "ผ่าน" ทั้งหลังการ์ดและท่าพลิก (2026-12-16) เซฟ place แล้ว commit แล้ว · **ตอนนี้: ร้านใหม่ไทยโมเดิร์น ครัวใหญ่** (GDD ข้อ 12) ✅ ผัง C (`refs/shop/plan-C.png`) ⏸️ หน้าตา ✅ B (prompt 49) ผิว ✅ 2 ผสม (stud หลังคากับพื้น) · ร้านเต็มหลังสร้างแล้ว รอผู้ใช้ดู (`Lib/Shop` + `Config/ShopLook`, ตำแหน่งใน `Layout.Shop.Build`, ภาพ `refs/shop/shop-ingame-1.jpg`) · ป้ายวาดเอง (`SignService` `SignController` `Config/SignLook`) ⚠️ วาดให้คนอื่นเห็น = 16+ แต่ผู้ใช้อยากได้ทุกวัย คงไว้แบบนี้ก่อน เลือกทางก่อน publish (GDD ข้อ 12) · ตอนนี้แขวนใต้ชายคา (B) รอยืนยัน แล้วลบแบบที่เหลือใน `Lib/ShopSign` · รูปยังหายเมื่อปิดเซิร์ฟเวอร์ (รอระบบเซฟ) · เซฟ place แล้ว commit แล้ว · ต่อไป: ภาพตอนแพ้ · ครัวที่เหลือ: ลองเล่นพร้อมกันหลายคนจริง · ของในมือ: คนอื่นเห็นแล้ว และจาน/ถาดที่ถือขึ้นแล้ว (`Ui/HeldView`, เทส 2 ผู้เล่นผ่าน ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว commit แล้ว) · ท่าถือ (ผู้ใช้เลือก ถาด B ที่เหลือ A): ทำและเทส 2 ผู้เล่นแล้ว (`Ui/CarryArms`, ตำแหน่งใน `KitchenLook.Others`) ปรับขนาดของให้ใกล้จริงแล้ว (`design/refs/kitchen/carry-ingame.jpg`) ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว commit แล้ว
   - **จานจำกัดและล้างจาน** (GDD ข้อ 6): เล่นครบวงจรใน Play แล้ว (`Core/Plates`, `KitchenService` ส่วน plates, `Ui/WashGame`) ยังไม่ลอง 2 ผู้เล่น · ✅ เลือกรูปแล้ว (P1 = B, P2 = A) โมเดลจริงกับท่าถูอยู่ในเกมแล้ว คราบต่างกันตามเมนู ✅ ผู้ใช้ "ผ่าน" 2026-12-16 · เอาป้ายบนเตากับกระดาษรูปบนกระดานเมนูออกแล้ว รอแบบใหม่ · กันของซ้อน: เคาน์เตอร์กว้าง 8, กระดานเมนูและโคมยกสูงขึ้น · เซฟ place แล้ว commit แล้ว
3. ระบบที่ยังขาด (ล็อบบี้ ตี้ settings เซฟ ฯลฯ) และลำดับที่จะทำ: `PLAN.md` หัวข้อ "ระบบที่ยังขาด" · Section 3 ที่เหลือ: แมพเต็มด้วย `roblox-map`, UI จาก Stud UI, ออกแบบร้านใหม่ให้อัปเกรดขนาดได้ (ดู `PLAN.md`)
4. ⏸️ ท่าไหว้ของกลุ่มเบื่อ/โกรธ: รอไฟล์ `design/refs/greet/take/wai-moods-sheet.jpg` และคำอนุมัติ
5. พักไว้: คนเดินชนกัน (ผู้ใช้บอกไม่ใช่ปัญหาใหญ่) · ท่าหาวกับชูกำปั้นไม่เล่นในคิวเพราะแขนเหวี่ยงไกล

✅ **เสียงทำทีเดียวท้ายสุด ด้วย ElevenLabs** (ผู้ใช้ 2026-12-15) ระหว่างนี้ไม่ต้องทำหรือเสนอเสียงทีละส่วน

❓ รอผู้ใช้ตัดสิน: ถาดจุกี่จาน (GDD 4 แต่ Config อัปเกรด 1/2/3) · อารมณ์ตอนกิน (`night-greet.md` ข้อ 5) · สถานะวัตถุดิบ (ข้อ 7)

## กติกาของไฟล์นี้
เก็บแค่สถานะปัจจุบันกับงานถัดไป **ไม่เกินราว 25 KB** · รายละเอียดของแต่ละรอบเขียนในไฟล์ของเรื่องนั้นใน `design/` แล้วใส่ลิงก์ที่นี่ · งานจบแล้วแก้บรรทัดเดิม ไม่ต่อท้าย

## ใครถืออะไร (ตกลง 2026-12-12)
- **เพื่อน: งานโมเดล** (section 3 ข้อ 5 meshes + colour + materials)
  - แก้ได้: `models/*.py`, `models/stand/` (StandItems, StandBuild), `src/shared/Models/*Data.luau` และ `*Clips.luau` (ไฟล์ที่ได้จากการสร้างโมเดล), prompt โมเดลใน `design/prompts/` และรูปใน `design/refs/`
  - ต้องคุยกับเจ้าของเกมก่อน: แก้ `src/shared/Models/ModelBuild.luau` หรือ `ModelAnimator.luau` (โค้ดเกมเรียกใช้)
  - กติกาเดิมยังใช้: ทุกโมเดลต้องมีรูปที่**เจ้าของเกมอนุมัติ**ก่อนสร้าง (ดู CLAUDE.md)
- **เจ้าของเกม (AiloZail): ที่เหลือทั้งหมด** ได้แก่ แมพและทะเล, UI, โค้ดใน `src/` (services, controllers, Config) รวมถึงการนำโมเดลไปวางในเกม (`WorldService`, `Icons.DishModel`) และไอคอน (`design/mock/make_icons.py`, `chalk_icons.py`)
- **ครัว (ตกลง 2026-12-15):** เครื่องเจ้าของเกม (Windows) ถือ **กุ้งเผาครบวงจรในเกมจริง** (`src/`: เขียง เตา จัดจาน ถาด เสิร์ฟถึงโต๊ะลูกค้า ย้ายจากห้องทดลอง `design/mock/skewer_play_lab.client.luau` + `plate_station_lab.luau`) · **Mac ไม่แก้ห้องทดลองกุ้งเผาแล้ว** ไปทำมินิเกมเมนูอื่นในห้องทดลองต่อ **ยกเว้นปลาเผาเกลือ (เสร็จแล้ว) และผัดกะเพราหมึก: เครื่องเจ้าของเกมถือแล้ว** (ผู้ใช้ 2026-12-15 ต้องบอกเพื่อน) · เมนูที่ยังไม่มีมินิเกมยังใช้แบบกด E เดิมไปก่อน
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
