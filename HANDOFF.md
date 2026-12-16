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
| ร้าน | ศาลาไม้ 96 x 66 ครัว 40 x 62 ด้านขวา ✅ ผ่าน · แต่งร้าน = B ของแต่งวางเอง (2026-12-16) ของแต่งชุดแรก ✅ เลือกครบ 18 ชิ้น (`prompts/52-decor.md`) รอเพื่อนสร้างโมเดล stud ทีละแถว · โค้ดซื้อในรอบ + ความหรูเพิ่มทิปเขียนแล้ว (`Config.Decor`, `DecorService`, รถเข็น 4 ช่องสุ่มรวมอุปกรณ์ (จากการ์ด) กับของแต่ง ยิ่งแพงยิ่งหายาก (`Shop.Rarity`, `Cards.rarity` + spec, ลองใน Play 2026-12-16), `Economy.luxury` + spec) gate ผ่าน · ลองใน Play แล้ว (2026-12-16): แผงขาย 2 ช่อง ซื้อตัดเงิน ของไปตั้งในร้าน ย้ายในโหมดจัดร้านได้ · ยังไม่ลอง: ทิปทั้งคืน, หายตอน Game Over, 2 คน · **โปรที่แผงตอนเช้า** (`GameConfig.Promo`: ลดจริง / แถมของแต่ง / ป้ายลดหลอก) โค้ดทำแล้ว ลองใน Play ผ่าน (ลด 70→49, แถมได้ของแต่งฟรี) · ป้ายโปร A+B (prompt 53) อยู่บน **ป้ายราคากระดาษเหลืองเสียบไม้** (✅ prompt 55 A, โมเดล stud `models/pricecard.py` ในชุด `shopfront.py` ของเพื่อน สร้างจากเครื่องเจ้าของเกม 2026-12-16, `World.priceCard`, `refs/ui/price-card-ingame.jpg`) ไม่มีกล่องฟ้าแล้ว · ✅ แผง = รถเข็นคันยาว โมเดล stud `models/longcart.py` อยู่ในเกมแล้ว (prompt 56, สร้างจากเครื่องเจ้าของเกม) ✅ ของที่ขายวางบนรถ (2026-12-16 ผู้ใช้ "ผ่าน", `MarketService:_goods`, `Icons.OfferModel`, `Layout.ShopRow.Goods*`, ป้ายอยู่ขวาของของ, `refs/ui/cart-goods-ingame.jpg`) ยังว่าง: ShopLevel และของแต่งที่ยังไม่มีโมเดล · กันชนรถเข็น กล่องล่องหนกล่องเดียวจากเก้าอี้ถึงปลายมือจับ (`Layout.ShopRow.CartBump`, ไม่บังปุ่มซื้อ, ลองเดินชน 3 ทางใน Play แล้ว `refs/ui/cart-bump-ingame.jpg`) · ป้ายของแต่งมีรูปแล้ว: แบบ A ตัดจาก decor-ABC เป็นสติกเกอร์ (prompt 57, `design/mock/decor_icons.py`, `refs/ui/decor-icons-ingame.jpg`) เปลี่ยนเป็นภาพจากโมเดลเมื่อมีโมเดล · โอกาสป้ายลดราคา 10% ต่อช่อง (`Promo.Weights`, ผู้ใช้ขอให้น้อย 2026-12-16) · ป้ายมีเหรียญหน้าราคา + คลิกของบนรถเปิดการ์ดใหญ่ (แบบ 2 prompt 58, `Ui/InfoCard`, `CardFacts.stall` + spec) คลิกการ์ด = ซื้อ คลิกที่มืด = ปิด ใช้คลิกอย่างเดียว ลองใน Play ซื้อได้ ✅ ผู้ใช้ผ่าน 2026-12-16 (`refs/ui/stall-info-ingame.jpg`) · คลิกทะลุ part ล่องหน (กันชนรถเคยบังคลิก) · **กำลังทำ (ยังไม่ผ่าน ต่อรอบหน้า):** เลือก/เรืองแสงชิ้นที่จุดเล็งชี้ ไม่ใช่ชิ้นที่ใกล้สุด (PromptController `aimAt`/`refocus`/`claim`: หาจุดกดในระยะเอง ปุ่ม F15 แทน E เพราะ KeyCode.None ตรงกับคลิกเมาส์ ClickablePrompt ปิด) แสงเข้มขึ้น (`Glow.Fill` 0.6) การ์ดมีปุ่มยกเลิก/ยืนยัน (`Stall.Buttons`) และแอนิเมชันเปิด/ปิด/ชี้ปุ่ม (`Stall.Anim`) gate ผ่าน · ลองใน Play แล้ว: ชี้ถูกช่องทั้ง 4, คลิกเปิดการ์ดไม่ซื้อ, ยืนยันซื้อได้ · ยังไม่ได้ลอง: ยกเลิกแล้วการ์ดไม่เด้งกลับ (`InfoCard.justClosed`), แอนิเมชัน, การกดอย่างอื่นทั้งเกม (ครัว โต๊ะ ลูกค้า ห้องเก็บของ) หลังเปลี่ยนวิธีเลือก · กล่องกดล่องหนเรืองแสงของที่มองเห็นข้างในแทน (`Icons.Glow.Fit/Most`) ของบนรถเรืองแสงตัวของหรือป้าย (Drawn) · ยังไม่ได้ทำ: Market_* ที่ (-125,2,30) เป็นกล่องล่องหนไม่มีของให้เห็นเลย · ยังไม่ได้ทำ: หลังคารถเข็นดูสลับฝั่ง (ผู้ใช้ 2026-12-16, `refs/ui/cart-awning-flipped.png`) · ยังขาด: ไอคอนป้ายราคา, โมเดลจริง (ชื่อ `<id>Data` เช่น `DecorCactusData`) ตอนนี้เป็นกล่องไม้แทน, จุดวางผนัง/โต๊ะ/ทราย | `Lib/Shop` · `refs/shop/shop-ingame-1.jpg` |

วิธีลอง: Play ใน Studio แล้วกด K (ครัวทดลอง) · `SkewerPlayLab` ใน place ปิดไว้แล้ว เพราะแย่งกล้อง (จะใช้ห้องทดลองเสียบไม้ของ Mac ให้เปิดคืน) · หลัง Studio อัปเดต ต้องคัดลอก `assets/icons` ไป `content/textures/KruaIcons` ของเวอร์ชันใหม่ แล้วปิดเปิด Studio

## ต้องทำอะไรต่อ
1. **ต้มยำกุ้ง** เล่นได้ทั้งเมนูแล้ว (`design/prompts/41-tom-yum.md`) ✅ ผู้ใช้ "ผ่าน" (2026-12-15) · commit แล้ว · วงจรลูกค้าจริงผ่าน (กุ้งเผา ปลาเผาด้วย) · เพิ่มอาหารวางบนโต๊ะจนลูกค้าลุก (`CustomerLook.TableFood`, ✅ ผู้ใช้ "ผ่าน" เซฟ place แล้ว) · ร่าง: ราคา 70, ตะไคร้/เห็ด/พริกเผา/นมแจกฟรี, แถวหลังครัวขยับซ้าย ~2 studs
- **cutscene ตอนแพ้** ✅ ผู้ใช้ "ผ่าน" (2026-12-16) อยู่ใน `src/` และ `KruaRimLe.rbxl` แล้ว (`Controllers/LoseController`, `Ui/LoseScene`, `GameState.Lost`) · ลองครบทั้งแพ้เพราะลูกค้าและเงินหมด ข้าม เล่นใหม่ · ยังไม่ได้ลอง: หลายคน มือถือ
- **หลังคาและไฟร้านตอนกลางวัน** ✅ ผู้ใช้ "ผ่าน" (2026-12-16 `refs/shop/shop-ceiling-day-ingame.jpg`): เพดานไม้ใต้หลังคา (`ShopLook.Soffit`) กลางวันโคมดับและห้องสว่างขึ้น (`Atmosphere` Day) · อยู่ใน place แล้ว
- **texture ซ้อนทั้งแมพ** (2026-12-16 ผู้ใช้เจอที่ราวระเบียง): แก้ 1,185 จุดในแมพเหลือ 0 (`design/mock/zfight_scan.luau` สแกนใน Play) · `ModelBuild` แก้คู่สีเดียวกันด้วย, `Shop.luau` เพิ่ม `unfight()` + กระเบื้องหน้าจั่ว, ตะกร้าห้องเก็บของกลางยก 0.02, แขนโคมกระดาน 0.18 · fps 60 เท่าเดิม · ภาพ `refs/shop/zfight-before-after.jpg` · ยังไม่แก้: ห้องทดลอง `Lab_*` ในไฟล์ place (ต้อง rebuild ใน Edit), โมเดลทั้ง 258 ตัวใน `Models` สแกนแยกทีละตัวได้ 0 แต่ยังไม่ได้สแกนตอนของซ้อนกันระหว่างเล่น (จานบนโต๊ะ ของในตู้)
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
