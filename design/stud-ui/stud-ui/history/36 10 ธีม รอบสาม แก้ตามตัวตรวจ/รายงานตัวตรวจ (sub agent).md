# Stud UI: 10 themes v2, independent check (2026-12-08)

Checked: all 10 full renders in `t10_v2\`, the sheet `t10_v2.png`, and `t10_before\` for comparison. I zoomed into the title bars, strips, cards, HUD tiles and floating offers (crops: `chk_titles.png`, `chk_cards1/2.png`, `chk_hud.png`, `chk_float.png`, `chk_zoom.png`, `chk_pat.png` in the scratchpad). I also measured colours and ran a thumbnail-distance test on every pair.

Overall: this is a big step up from the "before" round, where all 10 had a yellow bar and looked the same. Each theme now has its own bar colour, window colour, font and pattern. What still holds it back: (a) the 8 card colours are the same in every theme, and the cards cover about 60% of the window, so the middle of every screenshot looks the same; (b) five themes (Pixel, Lava, Space, Royal, Spooky) share a near-black window, so they blur together in a thumbnail; (c) one real readability bug (Lava) and one bug that affects every theme (the close button).

## Scores

| # | Theme | Score | Why |
|---|---|---|---|
| 1 | Stud | 9/10 | The approved look. Clean, bright, every label reads. No changes proposed. |
| 2 | Candy | 8/10 | Clearly sweet and cute: pink bar, lilac window, polka studs, LuckiestGuy, round tiles. Weak spot: the red close button on the pink bar (contrast 1.37). |
| 3 | Wood | 7/10 | Green signboard on an oak window says farm. The window back is flat brown with no grain, so it reads as cardboard. The cards are the same bright Stud colours, not earthy. |
| 4 | Pixel | 6/10 | PressStart2P title and mono text sell "arcade". But the HUD captions are tiny (Settings, Gear Spin, Capsules), the money shows "12. 10K", and the near-black window plus magenta bar is the closest pair in the kit (vs Spooky). |
| 5 | Frost | 8/10 | The only light window. Snowflakes on the bar and cards read as winter at once, and all text is clean. The DEALS strip is a slightly dull grey-blue. |
| 6 | Lava | 5/10 | Readability bug: Sarpanch Heavy closes up 0 and D, so "10K" reads "1IIK", "100K Cash" reads "IIIIK Cosh" and the money reads "12.1IIK". The brown window plus hex pattern reads as chocolate or turtle shell, not glowing lava. |
| 7 | Space | 6/10 | Clean and readable, but generic: a cyan bar on a navy window in a plain sans looks like Stud with a new colour. The circuit pattern is barely visible. |
| 8 | Ocean | 7/10 | Coral and teal, Bangers italic, scallop waves: says beach at once. Bug: the red close button melts into the coral bar (contrast 1.07, same hue). Would be 8 once that is fixed. |
| 9 | Royal | 6/10 | The serif font is good, but a sapphire bar on a wine window reads "red and blue", not "kingdom". The theme's gold `text` does not show anywhere on this screen: title, strip, names and money are all white (measured). |
| 10 | Spooky | 6/10 | Bats and cobwebs are nice up close, but it is purple on purple. In a thumbnail it is the twin of Pixel (closest pair, distance 34) and close to Royal (39). The 3 px text stroke hides Creepster's drips, so the title reads as a plain condensed font. |

Closest thumbnail pairs (lower = more alike, window area): Pixel–Spooky 34, Royal–Spooky 39, Pixel–Lava 44, Space–Royal 45, Lava–Spooky 46, Pixel–Space 47. Every close pair is inside the dark-window group. The light and mid themes (Stud, Candy, Wood, Frost, Ocean) are all clearly apart.

## Ranked fixes

1. **Lava: prices and captions misread (worst bug).** Sarpanch at weight 900 fills in the 0 and D shapes, and its lowercase a looks like o. Affected: card prices, money, "100K Cash", "Daily", the DEALS strip and "-50%". Fix: `title = { "Oswald", B }`. Oswald's top weight is 700, so `H` would fall back anyway. It is a punchy fight-poster font and very readable. If you want to keep Sarpanch, `title = { "Sarpanch", B }` opens the 0 and D (I test-rendered it), but "Cash" still reads "Cosh".

2. **All themes: the close button is the same red everywhere and disappears on warm bars.** Contrast with the bar: Ocean 1.07, Pixel 1.11, Lava 1.21, Candy 1.37 (Stud is 2.31). **Needs kit code:** add a theme field `close`, map it in `Skins.style()` as `close = { color = f.close }`, and have KitUI use `S.close.color or S.color.bad`. Values:
   - Ocean: `close = rgb(8, 62, 120)`
   - Lava: `close = rgb(40, 12, 6)`
   - Pixel: `close = rgb(0, 220, 255)`
   - Candy: `close = rgb(140, 70, 220)`
   - Keep the white edge on all of them.

3. **Spooky: same as Pixel in a thumbnail, and does not say Halloween.** Fix: `bar = rgb(140, 235, 30)` (toxic slime) and keep `panel = rgb(44, 18, 58)`. The earlier worry that lime is too close to Wood does not hold: Wood's window is a mid oak (148,101,54) and Spooky's is almost black, so the two never look alike. Lime on black-purple is the classic Halloween pair, and it also splits Spooky from Pixel's magenta and Royal.

4. **Royal: no gold, so no kingdom.** Fix:
   - `bar = rgb(214, 160, 24)`: a deep orange-gold, darker than Stud's (253,201,0); the wine window and crown pattern keep it apart from Stud.
   - `panel = rgb(104, 22, 54)`: a richer, lighter velvet, so it leaves the dark group.
   - `ink = rgb(48, 10, 20)`
   - Also note: `text = rgb(255,222,120)` has no visible effect on the Shop, HUD or offers. Either drop the "GOLD text everywhere" comment, or (**kit code**) let the DEALS strip and money counter use `S.color.text`.

5. **Space: reads as recoloured Stud.** Fix:
   - `title = { "Michroma", R }`: a wide sci-fi face, installed (weight 400 only). Check that HUD captions like "Gear Spin" stay at least as tall as Stud's. If they shrink, use `title = { "Zekton", R }`.
   - `panel = rgb(18, 34, 92)`: a bluer hull, further from Stud's slate and Pixel's black.
   - `pt = 0.05`, so the circuit lines show on the bar and cards.

6. **Lava: chocolate, not volcano.** Fix:
   - `panel = rgb(38, 26, 24)` and `track = rgb(18, 10, 8)`: black basalt instead of red-brown.
   - The hex crack lines in `pat_lava` are thin and brownish, so they read as a turtle shell. In `scripts/make_patterns.py`, draw the cracks thick and bright (yellow core, orange edge), then use `pt = 0.15` so they glow on the bar. This is an asset change, not a table change.

7. **Pixel: tiny captions and "12. 10K".** BuilderMono is wide, so the HUD captions scale down to about 7 px. Fix: `body = { "Inconsolata", H }`: still mono and retro, but about 17% narrower and has a 900 weight, so captions grow and get heavier. "12. 10K" is the mono full-width dot; see fix 10 for the money format.

8. **All themes: the cards are the same in every theme.** This is the biggest "they still look alike" factor left. The icon rule ties each card to its hue, so keep the hues and theme the frame and finish instead:
   - **Kit code:** add a theme field `rim` → `card.bevel.rimColor` (today the rim is white at 0.4). Values: Royal `rim = rgb(255, 205, 70)` (gold), Lava `rim = rgb(255, 140, 20)` (ember), Spooky `rim = rgb(150, 240, 40)`, Wood `rim = rgb(255, 222, 160)` (straw), Frost: keep white, Pixel `rim = rgb(255, 255, 255)` with the rim at full strength (a hard pixel edge).
   - Data only: Wood `vivid = { top = { 0.95, 1.0 }, bottom = { 1.1, 0.72 } }` (sunbaked and earthy, less neon); Lava `vivid = { top = { 1.2, 1.25 }, bottom = { 1.35, 0.6 } }` (cards glow from the top like embers).

9. **Spooky: Creepster drips hidden by the stroke.** The 3 px title stroke (2.5 on heads) fills the drips, so "SHOP" reads like Oswald. **Kit code:** let a theme set `text.stroke.title` / `head`, mapped in `style()`. Spooky: `title = 1.5`, `head = 1.5`. Also enlarge the title bar text, since Creepster needs size.

10. **All themes: money shows "12.10K".** Two decimals with a trailing zero looks odd everywhere and causes the Pixel gap. **Kit code:** trim trailing zeros in the number formatter ("12.1K", "1.2K", "25K"). The money colour is also Stud's pale green (235,255,225) in every theme. **Kit code:** map `hud.moneyColor = f.money or P.yellow` (Royal gold, Frost icy white `rgb(235, 248, 255)`).

11. **Wood: flat window back.** Only the bar and cards have grain, so the oak window reads as cardboard. **Kit code:** let the panel take the pattern (e.g. `panel.texture = true` when `f.panelPattern`), with Wood using pat_wood at `pt = 0.35`. Without kit code: `panel = rgb(160, 106, 58)` and `ink = rgb(60, 32, 12)` for a warmer, more orange oak.

12. **Small polish:**
    - Frost: the DEALS strip is a dull grey-blue (100,130,169); an icier `track = rgb(70, 130, 200)` should brighten it, if the strip is drawn from track. I could not confirm that from the data, so check in KitUI.
    - Candy: price pills come out pale mint (65,215,140 under the bevel), so the white price has the lowest pop of all themes. `palette.green = rgb(50, 215, 120)` stays cute but gives a firmer pill.

## What is good (keep)
- Every bar colour is now different. The jump from the "before" sheet is very large.
- Patterns are well judged. None is too loud behind the icons: polka (Candy), snowflakes (Frost) and bats/webs (Spooky) are readable but quiet behind the bursts. Only the Space circuit is too faint, and the Lava cracks are too dull (fixes 5 and 6).
- Icons pop on every theme. No icon is lost on its card, and the opposite-colour pairs survive all palettes.
- Item names and prices read on every theme except Lava (fix 1). The fonts give each theme a voice: LuckiestGuy, DenkOne, PressStart2P, Montserrat, Bangers italic, Merriweather.
- HUD tiles and floating offers follow each theme's font, corner and outline correctly. Tiles round in Candy, square in Pixel, planks in Wood, and so on. Nothing overlaps or clips. Tags (HOT, NEW, -50%) hang cleanly over the top edges.
