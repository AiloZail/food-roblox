# 63 ยำมาม่าทะเล

**คืออะไร:** เมนูข้อ 1 ใน `design/menu-ideas.md` · ผู้ใช้ 2026-12-17 "สนุกๆปั่นๆ ... cooking mama ไรงี้ สนุกๆ ชิวๆ" · ท่าใหม่: **เขย่าชามคลุก**
**ต้องคงไว้:** ไม่มีตัวหนังสือ ไม่มีมือ · สไตล์เดียวกับ `design/refs/food/basil-squid-items.webp` (แนบทุกรูป) · จานขาวขอบน้ำเงินแบบ `RicePlate`

## สูตรจริง
ลวกเส้นพอนุ่ม (ไม่ให้อืด) พักไว้ → ลวกกุ้งกับหมึกพอสุก → ผสมน้ำยำ มะนาว น้ำปลา น้ำตาล ราว 1:1:1 + พริกขี้หนูซอย (บางสูตรใส่ซองเครื่องปรุงของมาม่าด้วย) → คลุกเส้น ทะเล หอมแดงซอย มะเขือเทศ ขึ้นฉ่าย ให้ทั่ว → ตักใส่จาน
ที่มา: [shopee ยำมาม่า](https://shopee.co.th/blog/spicy-salad-menu-recipes/amp/), [sanook ยำมาม่ากะละมัง](https://www.sanook.com/women/168417/), [wongnai ยำทะเล](https://www.wongnai.com/recipes/spicy-seafood-salad), [cookpad ยำมาม่า](https://cookpad.com/th/recipes/13615413)

## ของที่ต้องมี
| ของ | สถานะ | ใช้ตัวไหน / ต้องปั้น |
|---|---|---|
| กุ้ง | มีแล้ว | `Shrimp` → `PrawnRaw` |
| หมึก | มีแล้ว | `Squid` → `Squid` (ต้องมีหมึกหั่นแว่นลวกเพิ่ม) |
| มะนาว พริก กระเทียม | มีแล้ว | `Limes` `ChiliPile` `GarlicPile` |
| น้ำปลา น้ำตาล | มีพร็อพแล้ว | `fishsauce.py` `sugarjar.py` |
| หม้อลวก กระชอน | มีแล้ว | `AluPot` `Strainer` |
| มาม่า (ก้อนเส้นแห้ง ไม่มีซอง ไม่มียี่ห้อ) | **ใหม่** | `YumMama` bone `block` |
| มะเขือเทศ หอมแดง ขึ้นฉ่าย | **ใหม่** (มีแค่ของตกแต่งในแผงตลาด `fm_veg.py`) | bones `tomato` `shallot` `celery` |
| ของเตรียมแล้ว: เส้นลวก กุ้งลวก หมึกแว่นลวก มะเขือเทศผ่า หอมซอย ขึ้นฉ่ายท่อน | **ใหม่** | bones ใน `YumMama` |
| ชามคลุกสแตนเลสมีฝา (ไว้เขย่า) + ถ้วยน้ำยำ | **ใหม่** | `YumMamaBowl` |
| จานเสร็จ | **ใหม่** | `YumMamaDish` |

## ขั้นทำในเกม + มินิเกม (📝 ร่าง รอผู้ใช้)
1. **ลวกเส้น** ที่หม้อ (`AluPot`): ก้อนเส้นลงน้ำเดือด คลายตัว ตักขึ้นทันเวลา · ช้าไป = เส้นอืดพองยาวล้นกระชอน (ตลก) ลูกค้าทำหน้าเบื่อ
2. **ลวกทะเล** หม้อเดียวกัน: กุ้งเทาเป็นส้ม หมึกใสเป็นขาว ตักก่อนหด
3. **ผสมน้ำยำ** ถ้วยเล็ก: กดใส่มะนาว น้ำปลา น้ำตาล พริก (รูปไอคอนเท่านั้น) · บีบมะนาวเมล็ดดีด
4. **เขย่าชามคลุก** (ท่าใหม่): ใส่ทุกอย่างลงชาม ปิดฝา เขย่าตามจังหวะ เกจ 3 โซน
   - เบาไป = น้ำยำนองก้นชาม เส้นจืด
   - พอดี = ทุกเส้นแดงมันวาว มีประกาย
   - แรงไป = ฝาเด้ง เส้นพุ่งติดเพดานห้อยลงมา (ค้างไว้ครู่หนึ่งเป็นมุก) ได้ครึ่งจาน
5. **ตักใส่จาน** ขาวขอบน้ำเงิน

## Prompt (Gemini hydrogen high แท็บใหม่ แนบ `basil-squid-items.webp`)
```
A game asset concept sheet for a cozy, funny Roblox Thai seaside street-food restaurant, in exactly the same style as the attached picture: chunky stud voxel / toy-brick look built from small stepped boxes, visible round studs on the top faces, bold dark silhouette outline, flat cel-shaded bright saturated colours. The food must look like the real thing, true to Thai street-food stalls, appetising and pretty.
The dish is Thai spicy instant noodle seafood salad (yum mama talay). Three rows, every item in the same 3/4 view and scale, each with a wide empty gap around it, nothing touching:
Row 1, raw ingredients: (1) one square block of dry wavy instant noodles, pale gold, no packet; (2) two whole red tomatoes; (3) three small purple-red shallots with papery skin; (4) a small bunch of thin Chinese celery with leaves.
Row 2, prepared: (5) a loose heap of soft blanched wavy yellow noodles; (6) blanched shrimp, curled and orange-pink, peeled with tails on; (7) blanched white squid rings; (8) tomato wedges; (9) thin sliced shallot rings; (10) short cut celery pieces.
Row 3, cookware and the finished dish: (11) a big round stainless steel mixing bowl with a matching dome lid sitting on top, shiny metal; (12) a small cup of red-orange chilli lime dressing with chopped red chilli floating; (13) the finished dish: a round white plate with a thin blue rim, a generous glossy mound of noodles coated red-orange in dressing, mixed with orange shrimp, white squid rings, tomato wedges, shallot rings, green celery and red chilli pieces, exactly as pretty as the finished dish in the attached picture.
Raw, prepared and finished must be easy to tell apart at a glance.
Plain flat light grey background, soft even light. Pictures only: no text, no letters, no numbers, no logos, no hands, no people, no cutting board, no rice.
```

## ผลรูป
- รอบ 1: ⏸️ ยังไม่ได้รูป 2026-12-17 16:53 Gemini แจ้งโควตาเต็ม รีเซ็ต 19:59 · แชท `gemini.google.com/app/c379d797226815a9` (แนบ ref แล้ว เปิดเครื่องมือสร้างรูปแล้ว) ส่งซ้ำได้หลังรีเซ็ต
- รอบ 1 (ใหม่ 2026-12-17 บัญชีนิสิต Hydrogen + บรรทัด Realism): `refs/food/yum-mama-items.jpg` ครบ 13 ชิ้น: มาม่าก้อน มะเขือเทศ หอมแดง ขึ้นฉ่าย · เส้นลวก กุ้งลวก หมึกแว่น มะเขือเทศผ่า หอมซอย ขึ้นฉ่ายท่อน · ชามสแตนเลสมีฝา ถ้วยน้ำยำ จานขาวขอบน้ำเงิน · ไม่มีตัวหนังสือ ไม่มีมือ ไม่มีข้าว · ข้อสังเกต: มะเขือเทศทั้งลูกเหลี่ยมไปหน่อย หมึกแว่นเป็นหกเหลี่ยม ⏸️ รอผู้ใช้ผ่าน
