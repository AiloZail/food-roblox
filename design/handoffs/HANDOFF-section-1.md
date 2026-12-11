<!-- section: 1 -->
# HANDOFF: section 1 of 6 closed (Research and design)

Game: `D:\Roblox\food`
Written: 2026-12-09T03:19:03+07:00

A cleared session starts from this file alone. Read it in full, then run:

```bash
python ~/.claude/skills/create-roblox-game/scripts/section.py resume --dir "D:\Roblox\food"
```

## Where things are
- `design/game.json`: สัญญาเต็ม (pitch, core_loop, systems 10 ตัว, config ทุกตัวเลข, plan 23 หัวข้อ, asset_plan)
- `design/map.json` `meshes.json` `ui.json` `animations.json` `vfx.json` `sfx.json`: spec ของทุกส่วน (โมเดล/ภาพจริงรอรูปที่อนุมัติ)
- `design/GDD.md`: กติกาทั้งหมดหลัง grilling 2 รอบ · `design/research.md`: ผลค้นตลาด Roblox (ต่อท้าย)
- `PLAN.md`: ตัดค่าเช่า เพิ่มกระดานพยากรณ์และร้านค้าตอนเช้า
- `build-runs/kruarimle/`: ledger
- Studio: ไม่ได้แก้อะไรใน place

## Done this section
- MCP `list_roblox_studios` เห็น `KruaRimLe.rbxl` (Edit mode) · ได้สิทธิ์จับหน้าจอ Roblox Studio
- `preflight.py`: required ผ่านทั้งหมด · degraded: blender, open cloud key, kaggle
- ledger: market-research ok · design-spec ok (16 นาที)
- `validate.py`: contract valid · plan ตอบ 21 ปฏิเสธ 2 (monetisation, social)
- grilling 2 รอบ ผู้ใช้ตอบครบ

## Decisions and why
- ไม่มีค่าเช่า (ผู้ใช้): เงินใช้ซื้อวัตถุดิบ อุปกรณ์ อัปเกรด ขยายร้าน
- คลังเรือ 30 กก. ไม่หายเมื่อออกซิเจนหมด (ผู้ใช้) · ทุ่นส่งของส่งเข้าคลังเรือ
- กระดานพยากรณ์ตอนเช้า (ผู้ใช้อยากรู้ว่าคืนนี้ต้องทำเมนูอะไร)
- ร้านค้าตอนเช้า รายการตายตัว ของขั้นแรกถูก ขั้นถัดไปแพงขึ้น (ผู้ใช้อยากมีของใหม่บ่อย และเริ่มจากของถูก)
- ลูกค้ามาเป็นกลุ่ม 1–4 คน หลอดเดียว 3 จังหวะ (ผู้ใช้: แนวเกมร้านอาหาร roguelite)
- ดาวเริ่ม 0 ไต่ขึ้นถึง 5 · วันที่ 1–3 แพ้ไม่ได้ (ดาวไม่ต่ำกว่า 0) · ตั้งแต่วันที่ 4 ดาวติดลบ = Game Over (ผู้ใช้เสนอเริ่ม 0 และติดลบแล้วแพ้ · Claude เพิ่มช่วงคุ้มครอง เพราะถ้าเริ่ม 0 โดยไม่มีช่วงนี้ วันที่ 2 จะแพ้ง่ายเกิน)
- มินิเกมทำอาหาร 2–3 วิ ไม่ไหม้ ไม่เสียดาว กดข้ามได้ + ท่าทำอาหาร 5 ท่า (ผู้ใช้ขอแนว Cooking Mama ห้ามลอก)
- โควตา = 60/70/80% ของลูกค้าในพยากรณ์ (Claude ตัดสิน: ปรับตามจำนวนผู้เล่นเองจึงแฟร์)
- เช้าจบเมื่อทุกคนกดพร้อม สูงสุด 120 วิ (Claude: ผู้ใช้ไม่อยากให้โดนเร่ง)
- ตลาด: Roblox ไม่มีเกมไหนเอาของที่จับได้มาทำเมนูในรอบ roguelite (research.md)

## Unproven
- ตัวเลขทั้งหมดยังไม่ได้ลองเล่น ต้องปรับหลังเล่นจริงใน section 2
- ❓ สไตล์ภาพ A/B/C ยังไม่ได้รับรูป → ยังไม่มี `design/PROFILE.md` และ `design/style-prompt.md`
- ❓ หน้าตาลูกค้า NPC ยังไม่ตัดสิน
- Blender 5.1 ยังไม่ได้ทดสอบกับ skill · ยังไม่มี R15 rig `.blend`
- `save_place` ทาง MCP ถูกระบบ permission ปฏิเสธ (place ไม่ได้ถูกแก้ใน section นี้)

## Debts
- Interventions 11 ครั้ง ทั้งหมดเป็นการตัดสินใจเรื่องกติกาของผู้ใช้ผ่าน grilling ซึ่ง CLAUDE.md ให้ถามได้ (ไม่ต้องแก้)
- Fallback 0 · Stall 0
- External: preflight หา Blender ไม่เจอ (`D:\Blender\blender.exe` มีอยู่แต่ไม่ได้ตั้ง env `BLENDER`) ต้องแก้ก่อน section 3 · ยังไม่มี ROBLOX_API_KEY (ต้องใช้ตอน upload และ publish)

## Ledger

Initialised once in section 1. Never run `init` again.

```bash
python ~/.claude/skills/roblox-build-orchestrator/scripts/run_log.py counter --dir "D:\Roblox\food\build-runs" --run "kruarimle"
```

## Place
- `D:\Roblox\food\KruaRimLe.rbxl` (ไฟล์ในเครื่อง ไม่ได้อยู่บน cloud) · section นี้ไม่ได้แก้ place
- ยังไม่มี universe หรือ place id · ห้ามกด Ctrl+S ให้ใช้ File > Save to File As

## Rules

1. ONE SECTION PER SESSION. Finish this section's whole scope, then stop. Inside a section the skill's 'the run does not stop' rule applies in full; `section.py close N` passing is the only place you stop. Never start the next section's work, even with budget left.
2. STAY INSIDE CLAUDE CODE AND ROBLOX STUDIO. Work through the skills, MCPs and CLIs. No browser-driving tools (browser pane, Chrome), no web-GUI generators. WebSearch and WebFetch inside Claude Code are fine. Screen access is for Roblox Studio only.
3. NOTHING IN STUDIO BY THE USER'S HAND. Never ask the user to place, type, edit or configure anything in Studio, and never ask them to leave Claude Code or Studio. You may ask for: pressing Play or Stop, clicking Publish, approving a tool call, restarting a stuck MCP, or something purely mechanical no API or screen action of yours can reach.
4. LOG INTERVENTIONS AS THEY HAPPEN (run_log.py event --kind intervention): the user writes or edits code, makes a design or art decision (a genre named in the section 1 prompt is the brief, not an intervention), chooses between options, tells you WHAT is wrong rather than THAT something is wrong, or does something in Studio by hand. So never offer options: decide, and say why.
5. TIER 2 FIRST, fallback pre-authorised: take it without asking and log it as a fallback. 30-minute stall rule: one problem eats 30 minutes, fall back, log it, keep moving.
6. EVERY SESSION: ask for Roblox Studio screen access first (a grant does not survive a cleared session). 'Continue with the development of the <genre> game' means `section.py resume --game "<genre>"`: it finds the game and says which section is next.
7. THE LEDGER IS INITIALISED ONCE, in section 1. Every later call passes the --dir and --run recorded in HANDOFF.md. Bracket each ledger stage with start/end.
8. BEFORE CLOSING: save the place, write HANDOFF.md with `section.py handoff N`, replace every placeholder, run `section.py close N`. Then stop and ask the user to approve. Approval is free. If the user asks for changes, make them, log an intervention if they named what was wrong, update HANDOFF.md and close again. When the user approves ("approved", "yes that's all good"), run `section.py approve N` and say it is safe to clear the chat. Do not start the next section.

## Next section: first step
Section 2: Code and the playable loop (3 code, 4 map BLOCKOUT only, then play the loop on placeholder art).
1. ขอสิทธิ์จับหน้าจอ Studio และเช็ก `list_roblox_studios`
2. `python ~/.claude/skills/create-roblox-game/scripts/gen_config.py --dir D:/Roblox/food` → สร้าง `src/shared/Config/GameConfig.luau` จาก `config`
3. เขียน Core แบบ pure พร้อม spec (ดาว โควตา ออกซิเจน สูตรอาหาร พยากรณ์ ราคาร้านค้า) → `check.py` ต้องผ่านทั้ง 4
4. ทำตาม M1–M8 ใน PLAN.md ด้วยกล่องเปล่า แล้วให้ผู้ใช้กด Play
- ยังรอผู้ใช้: รูปสไตล์ A/B/C (`design/prompts/01-style-test.md`) และหน้าตาลูกค้า ไม่ขวาง section 2 เพราะใช้กล่องเปล่า

## Earlier handoffs

- `D:\Roblox\food\design\handoffs\HANDOFF-section-unknown.md`
