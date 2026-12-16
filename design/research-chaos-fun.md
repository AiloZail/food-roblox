# วิจัย: อะไรทำให้เกมครัววุ่นๆ สนุก และอะไรทำให้หงุดหงิด (2026-12-17)
> ยืมได้แค่กลไก ห้ามลอกชื่อ ตัวละคร ภาพ ด่าน · ของที่ตกลงแล้วอยู่ใน `kitchen-steps.md` และ GDD ข้อ 4, 6

## 1. แรงกดดันที่สนุก vs ไม่แฟร์
- ความวุ่นหลักมาจาก "งานมากกว่าคน" + ตัวจับเวลาหลายตัวซ้อนกัน แล้วครัวพังเร็ว ([MCV postmortem](https://mcvuk.com/the-develop-post-mortem-overcooked/))
- ใช้เวลาจำกัดแทนระบบชีวิต เพราะระบบชีวิตทำให้เกมหนืด (ที่เดียวกัน)
- เปลี่ยนผังกลางด่านเพื่อตัดนิสัยทำซ้ำ ผู้ทดสอบชอบปริศนาจากผังมากกว่าการประกอบสูตร (ที่เดียวกัน)
- เพิ่มสูตรใหม่ทีไร ต้องลดความยากของผังลง ไม่งั้นท่วม (ที่เดียวกัน)
- ความยากที่ต้องเลือกตอนเริ่มพัง: คนไม่เปลี่ยนโหมด เลิกเล่นแทน และ 16-20% ของคำขอคืนเงินบอกว่ายากไป ([Cook Serve Forever deep dive](https://gamedeveloper.com/design/deep-dive-cook-serve-forever-and-difficulty-levels))
- โหมดง่ายที่จำกัดรางวัล = รู้สึกโดนลงโทษ ให้รางวัลคนเลือกยากแทน (ที่เดียวกัน)
- วันแรกง่าย วันท้ายยากมากและต้องพึ่งดวง คนรู้สึกไม่แฟร์ / ยากกระโดดบางวัน ([Geeky Hobbies](https://www.geekyhobbies.com/plateup-indie-video-game-review/), [TheGamer](https://www.thegamer.com/plate-up-review-pc/))
- แพ้แล้วความท้าทายเดิมหายไป รอบใหม่ต่างไปเลย = ความยากไม่ค้างใจ ([TechRadar](https://techradar.com/gaming/consoles-pc/chaotic-cooking-game-plateup-was-created-to-be-an-accessible-and-endlessly-replayable-co-op-title-says-developer))
- คิวรอหลายกลุ่มใช้หลอดเดียว และลดเร็วขึ้น 10% ต่อกลุ่มที่มาเพิ่ม ([PlateUp wiki](https://wiki.plateupgame.com/gameplay/Customers))

## 2. เล่นคนเดียว vs หลายคน
- เกมที่ต้องสลับตัวละครตอนเล่นเดี่ยวโดนติหนักสุด ด่านท้ายแทบเป็นไปไม่ได้ ([PC Gamer](https://pcgamer.com/overcooked-review), [Cubed3](https://www.cubed3.com/games/reviews/nintendo-switch/overcooked-special-edition))
- ผู้รีวิวขอให้ตัดงานรอง (ล้างจาน) ออกตอนเล่นเดี่ยว ([God is a Geek](https://godisageek.com/reviews/overcooked-2-review/))
- ออกแบบให้คนเดียวจบได้ แล้วปรับยากตามจำนวนคนเอง · ไม่มีอาชีพตายตัว เพราะ "คนทำอาหาร" คนเดียวจะรับแรงกดดันทั้งหมด · คนใหม่ช่วยได้เสมอและไม่ขวางทาง ([GoNintendo](https://www.gonintendo.com/contents/31727-plateup-devs-discuss-how-they-avoid-putting-too-much-pressure-on-players), [TechRadar](https://techradar.com/gaming/consoles-pc/chaotic-cooking-game-plateup-was-created-to-be-an-accessible-and-endlessly-replayable-co-op-title-says-developer))
- ไม่มีหน้าร้านค้าเต็มจอที่คนเดียวต้องยึด · เข้าร่วมกลางรอบได้ ([Xbox Hub](https://www.thexboxhub.com/exclusive-interview-why-its-happening-and-yogscast-games-want-us-to-plateup/))
- 4 คนวุ่นกว่า 2 คนชัดเจน ([Gaming Trend: Tools Up!](https://gamingtrend.com/feature/reviews/cooperative-chaos-for-four-tools-up-review/))

## 3. อ่านออกตอนวุ่น (ไม่มีตัวหนังสือ)
- ปัญหาใหญ่คือบอกสูตรโดยไม่ให้ต้องอ่านหลายขั้น · การกระทำมีน้อยชุด (หั่น ต้ม ทอด อบ) และผังเล็กพอให้กล้องไม่ถอยไกล ([MCV](https://mcvuk.com/the-develop-post-mortem-overcooked/))
- คนมองขอบจอ ไม่มองอาหารกลางจอ · คนใหม่ "ไม่รู้ว่าเกิดอะไรขึ้น" → แยกข้อมูลสำคัญ (สูตร ปุ่ม) ออกจากข้อมูลรอง ([CSF deep dive](https://gamedeveloper.com/design/deep-dive-cook-serve-forever-and-difficulty-levels))
- ไอคอนเล็กลงในภาคใหม่ คนต้องเพ่ง โดนบ่น ([Steam AYCE](https://steamcommunity.com/app/1243830/discussions/0/4141690215245819856))
- ป้ายบนหลอดความอดทนโชว์แค่ 1 ไอคอน (ตัวที่สำคัญสุด) ([PlateUp wiki](https://wiki.plateupgame.com/gameplay/Customers))
- ขาดไอคอนบอก "ต้องกดซ้ำ" หรือ "ยังไม่ได้รับออร์เดอร์" ทำให้คนเดา ([itch.io](https://itch.io/post/12240581))

## 4. ความฟิน (juice) และโมเมนต์สังคม
- juice = ทำให้ตอบสนองมากขึ้นโดยไม่เปลี่ยนกลไก (แฟลช สั่น อนุภาค เสียง) · ขนาดต้องตามเหตุการณ์ ตีโดนแรงกว่าพลาด ([Mega Cat guide](https://megacatstudios.com/blogs/game-development/mega-cat-developer-juice-guide-v1-0-08-23-17), [Game Developer](https://gamedeveloper.com/design/squeezing-more-juice-out-of-your-game-design-))
- คอมโบทิป: เสิร์ฟตามลำดับต่อเนื่อง ทิปคูณสะสม ปล่อยหมดเวลา = รีเซ็ต ([Twinfinite](https://twinfinite.net/guides/overcooked-2-tips-tricks-beginners/))
- โยนของได้ เพื่อแก้ช่วงที่ผู้เล่นยืนว่าง และทำให้เล่นด้วยกันเร็วขึ้น ([Wikipedia](https://en.wikipedia.org/wiki/Overcooked_2), [Red Bull](https://www.redbull.com/int-en/overcooked-2-ghost-town-games-interview))
- คนสื่อสารแบบไม่คาดคิด หมุนตัว โยนไก่ใส่กัน ([PlayStation Blog](https://blog.playstation.com/archive/2018/08/07/why-it-took-a-partnership-between-overcooked-2s-creator-and-team-17-to-create-the-ambitious-culinary-sequel))
- ตะโกน โทษกัน คือแก่นความสนุก แต่ก็ทำเพื่อนทะเลาะจริง ("เหมือนไปทำงาน") ([Kotaku](https://kotaku.com/playing-overcooked-can-tear-people-apart-and-thankfull-1826672317), [SVG](https://www.svg.com/2062935/co-op-video-games-start-argument))
- ออนไลน์สนุกน้อยกว่านั่งข้างกัน ([GameSpot](https://Gamespot.com/videos/overcooked-2-video-review/2300-6445429/)) → Roblox ต้องมีวิธีสื่อสารในเกมแทนเสียง
- ฟิสิกส์ + หลายทางจบด่าน = ความวุ่นที่ขำ ([PlayStation Blog: Moving Out 2](https://blog.playstation.com/2023/08/14/designing-moving-out-2-to-be-more-fun-diverse-and-inclusive/))

## 5. หลุมพราง
- มินิเกมซ้ำๆ "รอ prompt กดลำดับ ทำซ้ำเป็นพันครั้ง" = grind (Roblox Restaurant Tycoon 2) ([earnaldo](https://earnaldo.com/blog/cook-and-sell-vs-restaurant-tycoon-2)) → มินิเกมต้องข้ามได้หรือมีของช่วยอัตโนมัติ
- ระบบอัตโนมัติช่วงท้ายช่วยลดภาระ แต่เพิ่มของให้ดูแล ([Geeky Hobbies](https://www.geekyhobbies.com/plateup-indie-video-game-review/))
- คนใหม่บนเกม Roblox แนวนี้ "หลงทาง" เป็นคำบ่นซ้ำ ([DevForum](https://devforum.roblox.com/t/need-feedback-on-my-restaurant-simulator-game/3964865))
- แลคตอนลูกค้าเยอะช่วงท้าย ([vaporlens](https://vaporlens.app/app/1599600/plate_up))
- เวียนหัว: ภาพโยกตัว (head-bob) ขัดกับร่างที่นั่งนิ่ง · ควรมีที่ปิดโยก ปรับ FOV ([Xbox XAG 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)) · CSD3 เพิ่มปิดสั่นจอ ลดการขยับฉากหลัง ([CSF](https://gamedeveloper.com/design/deep-dive-cook-serve-forever-and-difficulty-levels))

## ไอเดียสำหรับเกม
1. [ทำง่าย] คอมโบกลุ่ม: เสิร์ฟครบกลุ่มติดกันโดยไม่มีใครเดินออก ทิปคูณ x2 x3 เป็นตัวเลขเด้งบนจอ แขกเดินออก = รีเซ็ต (หน้าตาตัวเลข: ผู้ใช้เลือก)
2. [ทำง่าย] รอดหวุดหวิด: เสิร์ฟตอนหลอดสีแดง แขกกระโดดดีใจ ขอบจอแฟลชเขียว + ทิปเล็กๆ (ท่าทาง: ผู้ใช้เลือก)
3. [ทำง่าย] คลื่นแขก 2-3 ระลอกต่อคืน มีช่วงหายใจระหว่างคลื่น ระลอกท้ายหนักสุด (ตัวเลขใน Config)
4. [ทำง่าย] เตือนไหม้เห็นจากทุกมุมครัว: ควันดำพุ่งสูง + ลูกศรสีแดงขอบจอชี้ทิศเตาที่ใกล้ไหม้ (หน้าตา: ผู้ใช้เลือก)
5. [ทำง่าย] แขกใจร้อนมีท่า: เคาะโต๊ะ โบกมือ พัดตัวเอง แทนตัวหนังสือ (ต้องมีรูปอนุมัติก่อนทำท่า)
6. [ทำง่าย] ปุ่ม ping ชี้ของหรือสถานีให้เพื่อนเห็นเป็นไอคอนลอยสั้นๆ แทนการพิมพ์แชต (ไอคอน: ผู้ใช้เลือก)
7. [ทำยาก] ส่ง/โยนของสั้นๆ ข้ามเคาน์เตอร์ให้เพื่อน ลดการเดินและเกิดโมเมนต์รับพลาด (ต้องถามผู้ใช้ เพราะเกี่ยวกับกติกา "ถือในมือ")
8. [ทำยาก] เหตุการณ์ริมเลสุ่มบางคืน: ลมทะเลพัดถ่านลุกแรง / ฝนตกแขกแห่เข้าพร้อมกัน / ไฟดับเหลือแต่แสงโคม (เลือกเหตุการณ์และหน้าตา: ผู้ใช้เลือก)
9. [ทำง่าย] ใบเสร็จสรุปวันมีรางวัลขำๆ รายคนเป็นไอคอน+ตัวเลข: ล้างจานมากสุด ทำไหม้มากสุด เสิร์ฟมากสุด (ให้โทษกันแบบขำ, หน้าตา: ผู้ใช้เลือก)
10. [ทำง่าย] ตัวเลือกปิดกล้องโยกและปิดสั่นจอในตั้งค่า กันเวียนหัวตอนวิ่งในครัวบุคคลที่ 1 (ข้อมูลประกอบ GDD ข้อ 10 ด้วย: คนเดียวต้องจบได้ ไม่มีงานรองบังคับ)
