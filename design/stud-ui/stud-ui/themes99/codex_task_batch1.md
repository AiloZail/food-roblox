# Task: concept sheets for UI skins (image generation)

Use your image generation skill ($imagegen). Work only inside this folder:
`G:/My Drive/claude skill/ui/stud-ui/themes99/`. Do not modify any other file.

## What exists
- `layout_ref_hud.jpg` and `layout_ref_window.jpg` = our approved Roblox game UI. LOOK AT BOTH FIRST.
  This is the LAYOUT that must stay the same in every concept:
  - left side: 2 columns of square HUD buttons with big glossy 3D icons + caption (Shop, Rewards, Daily, Codes,
    one wide "Lucky Wheel" button, Settings, Gear Spin, Capsules), money counter bottom-left (cash icon + "12.10K")
  - right side: 3 floating offers stacked (100K Cash, x5 Spins, x2 Speed) with small price tags
  - centre: an open window with a coloured title bar (icon + "LUCKY SPIN" + close X at top-right), a big prize
    wheel with 6 slices and icons on the left, a big main "SPIN" button, "5 left" pill, "MEGA CHEST" progress row.
- `themes99.txt` = 99 skins, one per line: id|name|frame material/motif|4 hex colours (panel,bar,button,ink)|button shape|font vibe.

## Do
Make concept sheets for themes 01 to 16 (4 sheets):
- sheet_01.png = themes 01,02,03,04 ; sheet_02.png = 05-08 ; sheet_03.png = 09-12 ; sheet_04.png = 13-16
- Each sheet is ONE 16:9 image split into a 2x2 grid. Each quarter = one full game screen (16:9) in that theme:
  same layout as the refs (HUD left, offers right, LUCKY SPIN window centre with wheel + SPIN button), but the
  frames, buttons, title bar, close button, fonts and colours follow that theme's line in themes99.txt.
- Under/over each quarter, a small clear label: "<id> <name>".
- Rules: bright, vivid, readable mobile-game UI. Thick dark outline on icons. No dark/dull screens. No real brand
  logos, no copyrighted characters. Plain dark-blue blurred game world background behind the UI is fine.
- Save to `concepts/sheet_01.png` .. `concepts/sheet_04.png` (PNG). If the generator gives other formats, convert.

## Report
List the 4 files written and any theme you could not render.
