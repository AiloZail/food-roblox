# 51 ภาพตอนแพ้
สถานะ: ✅ ผู้ใช้ให้เป็น **cutscene ร้านโดนระเบิดลงพังเละ** (2026-12-16 "เอาแบบตอนแพ้มี animation ร้านโดนระเบิดลงพังเละ animation สวยๆอะ ... ให้เหมือนเป็น cutscene ตอนแพ้") · ✅ ผู้ใช้ผ่านรอบ 3 · กติกาใน GDD ข้อ 7 และ 8 · โค้ดตอนนี้ยังเป็นข้อความ "GAME OVER" ค้าง 8 วินาที แล้วเริ่มวันที่ 1 ใหม่เอง (`DayCycleService`)

## รอบ 3: ฉากทดลองในเกม (2026-12-16) ✅ ผู้ใช้ "ผ่าน ใส่เกมเลย"
ผู้ใช้ตอบรอบ 2 (`refs/ui/game-over-cutscene-ABC.webp`): "อยากได้แบบ ฮาๆ แบบจริงจังๆ แบบนี้อะทำได้ไหมอะ" และ "สไตล์ทุกอย่างต้องเข้ากับเกมของเรานะ"

คลิป `design/refs/ui/game-over-cutscene-ingame.mp4` · โค้ด `src/client/Ui/LoseScene.luau` (จังหวะทั้งหมดอยู่ในตาราง `T`) · รูปปุ่มและกระเป๋า: `python design/mock/lose_icons.py`

- ลูกเล็กตกหลังคา เด้งลงหน้าร้าน พ่อครัวก้มดู → ชนวนดับ "ฟู่" พ่อครัวโล่งใจ → เงาทาบ ลูกยักษ์ลงมา → ร้านดำบนแสงส้ม → ระเบิดสโลว์โมชัน กล้องวน → ซาก ป้ายหล่น หน้าแดงปั๊มทีละหน้า เลขวัน เก้าอี้ตัวสุดท้ายตกลงมา ปุ่มเล่นใหม่ (ปุ่มขึ้นวินาทีที่ 15)
- ใช้ของในเกม: ชิ้นร้านจริง (แตกเป็น 2,045 ชิ้น), ตัวลูกค้าใส่ชุดพ่อครัว, ป้ายไม้นับลูกค้า, เก้าอี้แดง · ระเบิด ไฟ ควัน ฝุ่น เป็นบล็อกขั้นบันได ไม่มีทรงกลมเกลี้ยง
- วัดใน Studio เครื่องเจ้าของเกม: เฉลี่ย 58 fps เฟรมช้าสุด 100 ms (ตอนสลับร้านเป็นชิ้น) · ยังไม่ได้ลองมือถือ
- พ่อครัวมีสองคนเสมอ ไม่ตามจำนวนผู้เล่น · สถานะการใส่เกมดู HANDOFF

## รอบ 2: cutscene ร้านโดนระเบิด
📝 ร่าง: ภาพจบใช้แบบ A ของรอบ 1 (หน้าร้านตอนกลางคืน ป้ายไม้ เลขวัน ปุ่มเล่นใหม่) แต่ร้านเป็นซาก · **รูปบนลูกระเบิดบอกสาเหตุ** (หน้าโกรธ = ลูกค้าเดินออก, กระเป๋าเงินว่าง = เงินหมด) ฉากเดียวใช้ได้ทั้งสองสาเหตุ · ไม่มีใครเจ็บ ตัวละครแค่หน้าดำเขม่า

| แบบ | จังหวะ | ยาวราว |
|---|---|---|
| A ลูกเดียว ตลก | ระเบิดตกบนหลังคา เด้ง กลิ้งลงมาหยุดหน้าร้าน เงียบ แล้วตูม ร้านกระจายเป็นชิ้น | 7 วินาที |
| B สามลูก พังทีละส่วน | ลูกละกลุ่มที่เดินออก: หลังคาปลิว → ห้องกินข้าวยุบ → ลูกใหญ่ลงครัว | 8 วินาที |
| C ลูกยักษ์ สโลว์โมชัน | เงาทาบร้านทั้งหลัง ระเบิดยักษ์ทะลุหลังคา ภาพช้าลงให้เห็นทุกชิ้นลอย กล้องวนรอบ แล้วร่วงพร้อมกัน | 9 วินาที |

ทำได้จริง: ร้านในเกมต่อจากแผ่นไม้และกระเบื้องแยกชิ้นอยู่แล้ว (`Lib/Shop`) ตอนระเบิดให้ชิ้นจริงปลิวได้

แนบ `design/refs/shop/shop-ingame-1.jpg` และ `design/refs/ui/game-over-ABC.webp` · เซฟ `design/refs/ui/game-over-cutscene-ABC.webp`

```
A storyboard sheet for a short funny and spectacular losing cutscene in a cozy Thai seaside restaurant game. The world is the chunky studded toy-brick world of the first attached screenshot, and the restaurant is exactly the one in that screenshot: a long open wooden restaurant on a sandy beach, stepped red roof, brown wooden posts, low railing, wide front steps, round layered rattan lamps, red plastic stools, red and white checked tablecloths, potted palms. It is night with a big moon over the sea.

Three rows, one big letter at the left of each row: A, B, C. Each row is one version of the cutscene, told in five wide pictures from left to right, all the same size. The bombs are round, black and glossy like in old cartoons, with a burning rope fuse, and an angry red face is painted on them. The restaurant is built from many separate planks, posts, roof tiles and bricks, and it breaks into exactly those pieces, like a toy brick set. The explosions are beautiful and stylised: a white-hot centre, then bright yellow and orange in big rounded blocky puffs, a thin shock ring racing over the sand, long curved trails of sparks, dark blocky smoke at the edges. The night around them turns darker so the blast glows. Nobody is hurt.

Row A, ONE BOMB, COMEDY: 1 the quiet restaurant seen from the beach, one bomb falling out of the sky with a trail of sparks. 2 the bomb bounces on the roof and knocks a few red tiles loose. 3 close view: the bomb has rolled down the front steps and lies still on the sand, the fuse almost gone, two blocky cooks in aprons stare at it with wide eyes. 4 a huge explosion, the whole restaurant bursting into planks, tiles, stools, lamps and pans that fly toward the viewer. 5 the ending.

Row B, THREE BOMBS: 1 three bombs fall in a line from the sky, each with its own spark trail. 2 the first one blows the red roof up into the air in one piece. 3 the second one blows the dining floor apart, tables and red stools spinning through the air. 4 the third and biggest one hits the kitchen, a tall column of fire with pots, pans and plates thrown high. 5 the ending.

Row C, GIANT BOMB, SLOW MOTION: 1 a huge round shadow covers the whole restaurant, the moon half hidden behind a bomb as big as the building. 2 seen from inside the dining room, the bomb breaks through the red roof, lamps swinging. 3 one blinding moment: the restaurant is a black outline against pure white and orange light. 4 frozen slow motion seen from the side: every plank, tile, stool, lamp, plate and prawn hangs in the air around a glowing ball of fire, with a shock ring pushing the sand and the sea away. 5 the ending.

The ending, picture 5, is the same in all three rows: the restaurant is a smoking pile of planks and red tiles, only two crooked posts still stand, a few small flames and slow glowing sparks. A big wooden board with stepped corners hangs crooked between the two posts and shows three round face tokens, all angry, red and crossed out. The number 7 is on a small wooden tag hanging under it. The two cooks stand in front covered in black soot, blinking. A round green wooden button with a curved white arrow that turns back to its start is in the lower right corner.

Every picture must be understood at a glance without words. No writing, no sound-effect words, no letters except A B C, no numbers except 7, no logos, no emoji, no blood, no realistic weapons, no aeroplanes.
```

ถ้าไม่ตรง:
- มีตัวหนังสือเช่น BOOM → `Remove all writing. Keep only the letters A B C and the number 7.`
- ระเบิดดูสมจริงไป → `Make the explosion blocky and toy-like, with big rounded puffs and flying toy bricks.`
- ร้านไม่เหมือนในเกม → `Make the restaurant match the first attached screenshot: long and open, stepped red roof, brown posts, low railing.`

## รอบ 1: ภาพนิ่ง (รูป `design/refs/ui/game-over-ABC.webp`)

ภาพต้องบอก 3 อย่างโดยไม่มีตัวหนังสือ: **ร้านปิดแล้ว** · **แพ้เพราะอะไร** (ลูกค้าเดินออก 3 กลุ่ม หรือเงินหมด) · **ไปได้ถึงวันที่เท่าไหร่**

| แบบ | ผู้เล่นเห็นอะไร |
|---|---|
| A ร้านปิดไฟ | กล้องถอยออกไปหน้าร้านตอนกลางคืน โคมดับ มู่ลี่ลง ป้ายไม้แขวนหน้าร้านบอกสาเหตุ |
| B การ์ดไม้ใบใหญ่ | การ์ดไม้แบบเดียวกับจอเลือกการ์ด หล่นลงมาแล้วแตกร้าว รูปบนการ์ดคือสาเหตุ |
| C โต๊ะคิดเงิน | มองลงเคาน์เตอร์ในร้านมืดๆ ไฟดวงเดียว ของบนโต๊ะบอกสาเหตุ ปฏิทินบอกวัน |

แถวซ้าย = แพ้เพราะลูกค้าเดินออก · แถวขวา = แพ้เพราะเงินหมด · เลข 7 คือวันที่ไปถึง (ตัวอย่าง)

แนบ `design/refs/shop/shop-ingame-1.jpg` และ `design/refs/ui/cards-ABC.webp` · เซฟ `design/refs/ui/game-over-ABC.webp`

```
A design sheet for the losing screen of a cozy first-person cooking game set in a small Thai seaside restaurant. The world is the chunky studded toy-brick world of the first attached screenshot: the same open wooden restaurant on a sandy beach, stepped red roof, brown wooden posts, round layered rattan lamps, red plastic stools, red and white checked tablecloths, potted palms. Painted wooden things copy row A of the second attached sheet: light brown wood, stepped corners, dark brown outlines, flat warm colours.

Three rows, one big letter at the left of each row: A, B, C. Each row shows one idea in two wide pictures of the same size and the same camera. Left picture: the restaurant closed because three groups of guests walked out angry. Right picture: the restaurant closed because the money ran out. The number 7, the day the player reached, appears once in every picture. The mood is quiet and a little sad but still warm and cute, so the player wants to try again.

Row A, LIGHTS OUT: seen from the beach in front of the restaurant at night under a big moon. All lamps are off, the bamboo blinds are rolled down, the stools are stacked upside down on the tables. One warm light shines on a big wooden board hanging over the front steps. Left picture: the board holds three round wooden face tokens, all angry, red and crossed out, and three small groups of blocky guests walk away along the beach. Right picture: the board holds a picture of an empty open purse with one small moth flying out, and the beach is empty. The number 7 is on a small wooden tag hanging under the board.

Row B, BROKEN CARD: one very large wooden card fills the middle of the view, standing on the restaurant counter, the dark kitchen blurred behind it. The card has a red painted edge and one big crack running across it, with a few wood splinters on the counter. Left picture: the painting on the card shows an angry red guest walking away from an untouched table. Right picture: the painting on the card shows an empty cash box with a spider web. The number 7 is carved in a small round medallion at the top of the card.

Row C, AFTER CLOSING: the player looks down at the wooden counter inside the dark restaurant, lit by a single hanging rattan lamp. A tear-off wall calendar showing the number 7 hangs behind the counter. Left picture: three plates of cold untouched food stand in a row on the counter, and one round wooden face token, angry, red and crossed out, lies in front of each plate. Right picture: an open empty wooden cash drawer, one last coin lying beside it and a small pile of unpaid paper bills with only drawn pictures of fish and vegetables on them.

In the lower right corner of every picture stands the same round green wooden button with a curved white arrow that turns back to its start, meaning play again.

Every picture must be understood at a glance without words. No writing, no letters except A B C, no numbers except 7, no logos, no emoji, no people's hands.
```

ถ้าไม่ตรง:
- มีตัวหนังสือ → `Remove all writing. Keep only the letters A B C and the number 7.`
- ร้านไม่เหมือนในเกม → `Make the restaurant match the first attached screenshot: open sides, stepped red roof, brown posts, low railing, wide front steps.`
- ภาพซ้ายกับขวาดูเหมือนกัน → `Make the cause of losing the biggest and brightest thing in each picture.`
