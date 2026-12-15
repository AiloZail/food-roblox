# 41 ต้มยำกุ้ง
สถานะ: ✅ จาน C หม้อไฟ ผ่าน `models/tomyumdish.py` · ✅ วัตถุดิบ T2 ผ่าน `models/tomyumbits.py` (หัวกุ้งใช้ของ `PrawnRaw` แทนรูป T2 ตามผู้ใช้สั่ง) (ชิ้นร่วมอยู่ `tomyumkit.py` สีสุกอยู่ `COOK`) · T3 หม้อ `models/tomyumpot.py` · โค้ดเล่นได้ทั้งเมนู (`Ui/PrawnGame`, `Ui/PotGame`, `Core/Pot`) ✅ ผู้ใช้ "ผ่าน" 2026-12-15
✅ ขั้นตอน **B กลาง** (ผู้ใช้ 2026-12-15): เขียง ดึงหัวกุ้ง + ทุบตะไคร้ → หม้อ ต้มหัวกุ้งจนน้ำส้มแล้วตักออก → สมุนไพร รอเดือด → พริกเผา เห็ด กุ้ง รอสุก → นมข้นจืด (เฉพาะน้ำข้น) → ปิดไฟ → น้ำปลา มะนาว → ตักใส่ชาม · ข่ากับใบมะกรูดเตรียมไว้ให้ · หม้อเป็นสถานีใหม่
สูตรจริงที่ใช้: [SBS](https://www.sbs.com.au/food/the-cook-up-with-adam-liaw/recipe/tom-yum-goong/z8yptkdgw) (ต้มหัวกับเปลือกกุ้ง 10 นาที → กรอง → สมุนไพร 10-15 นาที → เห็ดกับกุ้ง 2-3 นาที → ยกลงจากไฟแล้วค่อยใส่น้ำปลา มะนาว) · [Wongnai น้ำข้น](https://www.wongnai.com/recipes/ugc/7c9b796ee8ef493fbbde72b4d25a8820) (พริกเผา นมข้นจืด มะนาวท้ายสุด) · [Wongnai](https://www.wongnai.com/recipes/ugc/a964eb60a63b4c089174a073af93cd59) (กุ้งแกะเปลือกไว้หาง ทุบตะไคร้ ฝานข่า) · [Not Quite Nigella](https://www.notquitenigella.com/2025/09/08/tom-yum-soup-recipe/) (ต้มหัวกุ้งแล้วตักออก ปิดไฟก่อนใส่นมข้นจืด มะนาว น้ำปลา) · [Cookpad](https://cookpad.com/th/recipes/1680488) (พริกสดบุบลงพร้อมพริกเผา ปิดไฟแล้วใส่มะนาว)
มีโมเดลแล้ว: `AluPot` `AngleStove` `CoconutLadle` `CurryBowl` `PrawnRaw` `ChiliPile` `Limes` `LimeJuice` · ตะไคร้กับใบมะกรูดจาก `HerbBundle`

## T1 หน้าตาจาน A/B/C
แนบ `design/refs/food/G-dishes.jpeg` · เซฟ `design/refs/food/tomyum-ABC.webp`
```
A game asset concept sheet in exactly the same chunky stud voxel / toy-brick style as the attached picture: small stepped boxes, visible round studs, bold dark outline, flat cel-shaded colours. Three versions of the same Thai dish, tom yum goong (hot and sour prawn soup), side by side with wide gaps, same 3/4 view from above, same scale:
A. CLEAR broth: a round white bowl with a thin blue rim, filled with see-through pale amber soup with small orange oil drops on top.
B. CREAMY broth: the same round white bowl, filled with opaque orange-red milky soup with darker red chilli oil drops on top.
C. HOT POT: a silver metal Thai ring-shaped hot pot with a short chimney in the middle and a small round base, its ring filled with the same orange-red creamy soup.
In all three, the same toppings stick out of the soup and are easy to recognise: three cooked prawns that are PEELED and have NO heads, curled into a C shape, orange-pink with white stripes, with only the red tail fan left on, halved straw mushrooms (small, egg-shaped, grey-brown cap, cream inside), two short pieces of pale green lemongrass stalk, two dark green kaffir lime leaves (each shaped like a figure 8), three small crushed red chillies and a little chopped coriander. No rice, no noodles, no coconut.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people.
```

## T2 วัตถุดิบบนเขียง
แนบ `design/refs/food/H-ingredients.jpeg` และ `design/refs/food/herb-bundle.png` · เซฟ `design/refs/food/tomyum-items.webp`
```
A game asset concept sheet in exactly the same chunky stud voxel / toy-brick style as the attached pictures: small stepped boxes, visible round studs, bold dark outline, flat cel-shaded colours. Eight separate items in two rows of four, wide gaps, same 3/4 view from above:
Row 1, left to right:
1. ONE whole raw river prawn, grey-blue and see-through, head on, slim blue claws.
2. The same prawn taken apart: on the left the pulled-off head with a little orange fat and the loose grey shell, on the right the peeled raw grey-white body with only the tail fan left on.
3. ONE lemongrass stalk cut into three short pieces, each piece bruised: flattened, with a visible split showing pale fibres.
4. A knob of fresh galangal root (pale cream-pink skin, thin darker rings, small pink shoots) with three thin round slices beside it.
Row 2, left to right:
5. ONE dark green kaffir lime leaf shaped like a figure 8, whole, and beside it the same leaf torn into two pieces.
6. Two whole straw mushrooms (small, egg-shaped, grey-brown on top, cream at the bottom) and two cut in half lengthwise, cream inside.
7. A small open glass jar of Thai roasted chilli paste: thick, dark red-brown and oily, with a small metal spoon standing in it, no label.
8. A small plain silver tin can of evaporated milk with a plain light-blue band and no label, opened, tipped, with a thin white stream pouring out.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people.
```

## T3 ของในหม้อทีละขั้น
แนบ `design/refs/food/tomyum-ABC.webp` `design/refs/food/tomyum-items.webp` และ `design/refs/equipment/U-thai-cookware.jpg` (หม้ออะลูมิเนียม) · เซฟ `design/refs/food/tomyum-pot-states.webp` · ถ้าเลือกน้ำใส ไม่ใช้ช่อง 5
```
A game asset concept sheet in exactly the same chunky stud voxel / toy-brick style as the attached pictures: small stepped boxes, bold dark outline, flat cel-shaded colours. The SAME plain silver aluminium cooking pot from the attached cookware picture, drawn six times in two rows of three, always the same size and the same view from above at 3/4 so the inside is clearly visible. The pot is open, no lid. Only what is inside changes, showing the steps of cooking Thai tom yum prawn soup:
Row 1, left to right:
1. Clear water with three raw grey-blue prawn heads and loose grey shells floating in it, a few small bubbles.
2. The same heads and shells now cooked bright orange-red, and the water has turned into a light see-through orange stock, many bubbles.
3. The heads and shells are gone. Clean light orange see-through stock with three bruised lemongrass pieces, three round galangal slices and torn dark green kaffir lime leaves floating, gentle bubbles, a little steam.
Row 2, left to right:
4. The same soup and herbs, now deeper red-orange with dark red chilli oil drops, with halved straw mushrooms and three peeled prawns that are still RAW: grey-white, barely curled, tail fan on.
5. The same, but the prawns are COOKED: curled into a C shape, orange-pink with white stripes and red tail, and the broth has turned opaque creamy orange from milk, exactly like the creamy bowl in the attached picture.
6. RUINED: the pot has boiled over, dull brown-orange foam rising above the rim and running down the outside, the prawns shrunken into tight small balls, pale and dry.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no arrows, no logos, no hands, no people, no stove, no flames.
```
