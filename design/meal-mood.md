# อารมณ์หลังมื้ออาหาร (แขกแต่ละคน)

> ผู้ใช้ 2026-12-13 (ระหว่างทำรับแขกขั้น 4): "การทำอาหารจะมีผลต่ออารมณ์หลังจบมื้ออาหารของแต่ละคนไป แบบถ้ามันเกินเวลาผิดเมนูไรงี้เราอยากให้ทุกๆอย่างมีผลอะ"
> สถานะ: **ร่างออกแบบ** ยังไม่แก้โค้ด · ตัวเลขทุกตัว 📝 รอลองเล่น · ข้อที่ขัดกับ GDD ✅ ทำเป็นคำถามในข้อ 6 ไม่ได้ตัดสินเอง
> อยู่ในช่วงร้านกลางคืน ต่อจาก `design/night-greet.md` (รับแขก → ทำอาหาร → เสิร์ฟ → **กิน → จ่าย → ออก**)

## 1. ตอนนี้โค้ดเก็บอะไรไว้แล้ว และเอาไปใช้ทำอะไร

### ข้อมูลที่มีอยู่แล้ว
| ข้อมูล | เก็บที่ไหน | ตอนนี้ใช้ทำอะไร |
|---|---|---|
| หลอดความอดทน **ของทั้งกลุ่ม** (ไม่ใช่รายคน) | `CustomerService.luau:28-29` (`patience`, `patienceMax`) | ลดทุก tick (`:667-672`) หมดแล้วเดินออก · สีหลอดและอารมณ์ตอนรอ (`:597-611`) |
| หลอดเริ่มใหม่ทุกจังหวะ (รอโต๊ะ / รอสั่ง / รออาหาร) | `_setStage` `:259-263` | ไม่มีใครจำว่าจังหวะก่อนหน้าเคยแดงแค่ไหน |
| เวลาพาเดิน 20 วิ | `leadUntil` `:34`, `:438` · `C.Customers.LeadSeconds` | หลอดตอนพาเดินคือค่าที่น้อยกว่าระหว่างความอดทนกับเวลาพาเดิน (`:598-600`) · หมดแล้วเดินออก (`:664-666`) |
| เกณฑ์อารมณ์ ดีใจ > 0.5 · เบื่อ > 0.2 · ต่ำกว่านั้นโกรธ | `CustomerLook.luau:67-68` (`MoodHappy`, `MoodBored`) | ใช้ใน `_refreshLabel` `:602-607` (เป็นกติกา แต่ไปอยู่ในไฟล์ค่าหน้าตา) |
| แต่ละคนสั่งอะไร | `orders` `:26` + `wants[k]` `:36` (แขกคนที่ k อยากได้จานไหน) | ป้ายเมนูรายคน (`:625-638`) · เสิร์ฟจานไหน ป้ายของ "คนแรกที่สั่งจานนั้น" หาย (`:567-572`) |
| เสิร์ฟถูกหรือผิด | `KitchenService.TakePlateFor` `KitchenService.luau:121-136` | ผิด: ดาว `C.Stars.WrongDish` −0.25 + ไอคอน No (`CustomerService.luau:561-565`) · **จานผิดหายไปเลย** (`KitchenService.luau:133` ดึงออกจากมือแล้วทิ้ง) · ไม่มีผลกับอารมณ์หรือหลอดของใคร |
| ทิป **ต่อจาน** | `Forecast.tip` `Core/Forecast.luau:105-108` เรียกที่ `CustomerService.luau:574-576` | `ราคา × 0.5 × หลอดที่เหลือตอนวางจาน` (`C.Customers.MaxTipFraction` = 0.5) × การ์ด `TipMul` · บวกเข้า `bill` |
| จ่ายเงิน | `_pay` `:408-417` | หลังกินครบ `C.Tuning.EatSeconds` (10 วิ) · `bill × RewardMultiplier × MoneyMul × HotDishMoneyMul` · นักวิจารณ์ +1 ดาว |
| ดาว | `Core/Stars.luau` · `C.Stars` (`GameConfig.luau:24-36`) | เดินออก −0.5 · เสิร์ฟผิด −0.25 · โควตา ±(ปิดวัน `RunStateService.luau:168-171`) · การ์ดนักรีวิว ±0.25 ต่อจานตามเร็ว/ช้า (`CustomerService.luau:578-585`) |
| เวลาทำอาหาร | `KitchenService._cookSeconds` `:329-332` · `readyAt` `:363` | แค่จับเวลา ทำเสร็จแล้วจานวางบนเตาได้ตลอดไป (`:339-345`) |
| ช่องส่งอาหาร | `KitchenService._usePass` `:253-269` | วางจานรอได้ไม่จำกัดเวลา |
| ตอนกิน | stage `Eating` `CustomerService.luau:587-590` | **ทั้งกลุ่ม**เริ่มกินพร้อมกันหลังจานสุดท้ายมาถึง · หลอดหยุด · คลิป `Eat` หน้า H (`models/peoplekit.py:549`) |
| ตอนเดินออก | `_leave` `:360-398` | ตั้ง `Mood` = `Happy` (จ่ายแล้ว) หรือ `Angry` (เดินออก) แต่ฝั่ง client ตอนเดินเล่นแค่ `Walk` และลบเอฟเฟกต์อารมณ์ (`CustomerController.luau:527-531`) ถึงประตูแล้วหายไป (`:536-541`) = **อารมณ์ตอนออกมองไม่เห็นเลย** |
| หน้า 4 ชุด | `models/peoplekit.py:3-5` (faceN ปกติ, faceH ดีใจ, faceB เบื่อ, faceA โกรธ) | ทุกคลิปเลือกหน้าเอง (`SCALES` `:548-551`) |
| สัญลักษณ์บล็อกข้างหัว + ประกาย | `CustomerLook.MoodMarks` `:111-133` (ดาว / เหงื่อ / เส้นเลือด) · `MoodFx` `:94-110` | ใช้ตอนรอเท่านั้น ผู้เล่นเรียนรู้ภาษานี้แล้วจากคิว |
| ท่านั่ง | `CustomerController.luau:548-556` | ขาพับบนเก้าอี้ ท่อนบนเล่นคลิปอะไรก็ได้ = คลิปยืนเดิม (ChatPoint, Sigh, Fist) เล่นตอนนั่งได้เลย |

### ที่ยังไม่มีเลย
- **มินิเกมทำอาหาร**: มีแค่ค่าใน `GameConfig.CookingMiniGame` (`:430-445`, `GoodTipBonus` 0.1) ไม่มีโค้ดใช้ · GDD ✅ "ทำดี = เร็วขึ้นและทิปเพิ่ม · พลาด = แค่ช้าลง ไม่ไหม้ ไม่เสียดาว"
- **ความสุก / ไหม้ / ปรุงรส**: ไม่มี (GDD ✅ ไม่ไหม้)
- **จานร้อน / เย็น**: จานเป็นแค่ชื่อ (`KitchenService.luau:59` `{ string }`) ไม่มีเวลาเสร็จติดไปกับจาน
- **จานบนโต๊ะลูกค้า**: เสิร์ฟแล้วไม่มีจานโผล่บนโต๊ะ (แขกกินอากาศ) · โมเดลที่มีแล้ว: `GrilledPrawns` `SaltFish` `BasilSquid` (`Icons.DishModel`), `PlateRound` `DirtyPlate` `Cutlery` `WaterGlass`
- **โต๊ะสะอาด / จานสกปรก**: ยังเป็นคำถามเปิดใน `night-greet.md`
- อารมณ์ **รายคน** หลังกิน: ไม่มี ทุกคนในกลุ่มออกด้วยอารมณ์เดียวกัน

### ข้อสังเกตสำหรับหัวหน้า (เจอระหว่างอ่าน ไม่ได้แก้)
- กลุ่มที่เสิร์ฟไปแล้วบางคน แล้วหลอดหมด → เดินออกทั้งกลุ่ม **ไม่จ่ายแม้แต่จานที่กินไปแล้ว** (`bill` ทิ้ง `:400-406`)
- `HotDishMoneyMul` (การ์ดมรสุม) คูณเงินทุกจาน ไม่ใช่แค่จานร้อน (`:410`) · ถ้าทำเรื่องจานร้อนในข้อ 3 การ์ดนี้จะมีความหมายจริง
- `MoodHappy`/`MoodBored` เป็นกติกาแต่อยู่ใน `CustomerLook` (ไฟล์หน้าตา ใช้ type ของ Roblox จึงโหลดใน lune ไม่ได้) · ข้อ 3 เสนอให้ย้ายไปที่เดียว
- `GameConfig.luau` **สร้างจาก `design/game.json`** ห้ามแก้มือ ตัวเลขกติกาใหม่ต้องเข้า `game.json` → `config` แล้วรัน `gen_config.py`

## 2. Brief
หลังแขกกินเสร็จ แขก**แต่ละคน**แสดงคำตัดสินของตัวเองต่อมื้อนั้น โดยคำตัดสินมาจากสิ่งที่ผู้เล่นทำจริงกับแขกคนนั้น: รับช้าไหม พาเดินวนนานไหม รับออร์เดอร์ช้าไหม จานของเขามาช้าไหม ได้จานผิดก่อนไหม ทำอาหารดีไหม จานเย็นชืดไหม แล้วคำตัดสินไปเป็นทิปและท่าทางที่เห็นได้ · **การตัดสินใจของผู้เล่น:** เสิร์ฟใครก่อน (คนที่ได้จานก่อนรอน้อยกว่า) · ทิ้งครัวไปรับแขกหรือทำจานนี้ให้เสร็จ · ตั้งใจทำมินิเกมหรือกดข้ามเพื่อความเร็ว · ปล่อยจานรอที่ช่องส่งหรือรีบเสิร์ฟ · **ผ่านเมื่อ** ผู้ใช้เล่นหนึ่งคืนแล้วรู้สึกว่าทุกอย่างที่ทำมีผล และมองโต๊ะที่เพิ่งกินเสร็จแล้วบอกได้ทันทีว่าแขกคนไหนปลื้ม คนไหนไม่พอใจ และเพราะอะไรโดยประมาณ โดยไม่มีตัวหนังสือ (ตัวเลขเงินได้)

## 3. กติกา: คะแนนมื้อต่อแขก

### 3.1 ปัจจัย 4 ข้อ (ทุกการกระทำของผู้เล่นตกลงในข้อใดข้อหนึ่ง)
| ปัจจัย | วัดอะไร (รายคน) | การกระทำของผู้เล่นที่ไปลงข้อนี้ | คะแนน |
|---|---|---|---|
| **รอ** | หลอดของกลุ่มต่ำสุดแค่ไหน **ตั้งแต่ต่อคิวจนจานของคนนี้มาถึง** (ทุกจังหวะรวมเวลาพาเดิน เป็นค่าเดียวกับที่ผู้เล่นเห็นบนหลอด) | รับช้า · พาเดินวน · เลือกโต๊ะไกล · รับออร์เดอร์ช้า · ทำอาหารช้า · ลำดับเสิร์ฟ | เขียว (> 0.5) 0 · เหลือง (> 0.2) −1 · แดง −2 |
| **ถูกจาน** | จานผิดที่วางให้คนนี้กี่ครั้ง | เสิร์ฟผิดจาน | −1 ต่อครั้ง ต่ำสุด −2 |
| **ฝีมือ** | ดาวเฉลี่ยมินิเกมของจานนี้ (1–3) | ตั้งใจทำมินิเกม | เฉลี่ย ≥ 2.5 = +1 · ต่ำกว่า / กดข้าม / ยังไม่มีมินิเกม = 0 (GDD ✅ พลาดไม่มีโทษนอกจากช้า) |
| **ร้อน** ❓ | จานเสร็จแล้วรอนานเท่าไรก่อนถึงโต๊ะ (บนเตา ช่องส่ง หรือในมือ) | ปล่อยจานรอ | เกิน 40 วิ −1 (กลไกใหม่ ถามผู้ใช้ก่อน ข้อ 6) |

- จานผิดลงที่ใคร: แขกคนแรกตามลำดับที่นั่งที่ยังรอจานอยู่ (คนที่จานผิดไปวางตรงหน้า) แบบร้านจริง คนที่ได้จานผิดคือคนที่ไม่ปลื้ม
- คนที่ได้จานก่อน "หยุดนับรอ" ที่จานของตัวเอง ดังนั้นแขกโต๊ะเดียวกันได้คะแนนต่างกันจริง

### 3.2 คะแนน → คำตัดสิน → ผล
คะแนน = รอ + ถูกจาน + ฝีมือ + ร้อน (ช่วง −5 ถึง +1)

| คำตัดสิน | คะแนน | หน้า | ทิป (ส่วนของราคาจาน) | ดาว ❓ |
|---|---|---|---|---|
| **ปลื้ม** | ≥ +1 | H + ประกายระเบิด | 50% | 0 |
| **พอใจ** | 0 | H | 30% | 0 |
| **เฉยๆ** | −1 | B | 10% | 0 |
| **ไม่พอใจ** | ≤ −2 | A | 0 | −0.1 ต่อคน |

- ทุกคนที่กินแล้ว **จ่ายราคาจานเต็มเสมอ** (คนไทยไม่พอใจก็ยังจ่าย แค่ไม่ทิป) · ทิปรวมเข้าบิลกลุ่มเดียวตอนจ่ายเหมือนเดิม การ์ด `TipMul` `MoneyMul` และตัวคูณผู้เล่นยังใช้เหมือนเดิม
- "ปลื้ม" ต้องได้ +1 จากฝีมือ ก่อนมีมินิเกมสูงสุดคือ "พอใจ" · ทำอาหารเก่งชดเชยการรอนิดหน่อยได้ (เหลือง −1 + ฝีมือ +1 = พอใจ) แต่ชดเชยหลอดแดงไม่ได้ (−2 + 1 = เฉยๆ)
- เทียบของเดิม: ตอนนี้เสิร์ฟตอนหลอดเต็มได้ทิป 50% ครึ่งหลอด 25% · แบบใหม่ก่อนมีมินิเกมได้ไม่เกิน 30% (เงินลดนิดหน่อย จนกว่ามินิเกมมา) 📝
- ดาวเสิร์ฟผิดจาน −0.25 (GDD ✅) ยังอยู่เหมือนเดิม · ดาวของ "ไม่พอใจ" เป็นข้อเสนอใหม่ ต้องถามผู้ใช้เพราะตารางดาว GDD ข้อ 7 เป็น ✅

### 3.3 ตัวเลข (เสนอ ยังไม่ใส่)
กติกา → `design/game.json` → `config.Meal` → `gen_config.py` → `GameConfig.Meal`:
```lua
Meal = {
	HappyAbove = 0.5, -- worst bar above this: 0 points (same line as the waiting mood; CustomerLook.MoodHappy should read this)
	BoredAbove = 0.2, -- above this: BoredPoints, else AngryPoints (CustomerLook.MoodBored should read this)
	BoredPoints = -1,
	AngryPoints = -2,
	WrongPlatePoints = -1, -- per wrong plate put in front of this guest
	WrongPlateFloor = -2,
	CookPerfectAt = 2.5, -- average mini-game stars (1..3) for the bonus
	CookPerfectPoints = 1,
	ColdAfterSeconds = 40, -- a finished plate older than this when served is cold (needs the user's yes, section 6)
	ColdPoints = -1,
	VerdictAt = { Delighted = 1, Happy = 0, Bored = -1 }, -- score at least this; below Bored = Angry
	TipFraction = { Delighted = 0.5, Happy = 0.3, Bored = 0.1, Angry = 0 },
	Stars = { Delighted = 0, Happy = 0, Bored = 0, Angry = -0.1 }, -- needs the user's yes (GDD 7 is agreed)
},
```
ค่าหน้าตา → `CustomerLook.MealEnd` (ไฟล์ค่าหน้าตาเดิม):
```lua
MealEnd = {
	Stagger = 0.25, -- seconds between guests' reactions, in seat order (like Greet.Stagger)
	ReactSeconds = 3, -- each guest's reaction before standing up
	Marks = { Delighted = "Happy", Happy = "Happy", Bored = "Bored", Angry = "Angry" }, -- MoodMarks to show
	BurstOn = { Delighted = true }, -- MoodFx Happy burst
},
```
- `CookingMiniGame.GoodTipBonus` (0.1) จะซ้ำกับ `CookPerfectPoints` · เสนอลบตอนทำมินิเกม (ทิปเพิ่มเพราะคำตัดสินขึ้นขั้นแทน)

### 3.4 ฟังก์ชัน Core (เสนอ `src/shared/Core/Meal.luau` ไม่มี Roblox type ทดสอบใน lune ได้)
```lua
--!strict
-- Meal - each guest's verdict on their meal, from what the player actually did for them. Pure.
export type Config = {
	HappyAbove: number, BoredAbove: number, BoredPoints: number, AngryPoints: number,
	WrongPlatePoints: number, WrongPlateFloor: number,
	CookPerfectAt: number, CookPerfectPoints: number,
	ColdAfterSeconds: number, ColdPoints: number,
	VerdictAt: { Delighted: number, Happy: number, Bored: number },
	TipFraction: { [Verdict]: number },
	Stars: { [Verdict]: number },
}
export type Guest = {
	worstBar: number, -- 0..1, lowest group bar from joining the queue until this guest's plate arrived (lead bar included)
	wrongPlates: number, -- wrong plates put in front of this guest
	cookStars: number?, -- average mini-game stars of this guest's dish; nil = no mini-game or skipped
	plateAge: number, -- seconds from the dish being done to it reaching the table
}
export type Verdict = "Delighted" | "Happy" | "Bored" | "Angry"
export type Result = { score: number, verdict: Verdict, tip: number, stars: number }

function Meal.score(g: Guest, cfg: Config): number
function Meal.verdict(score: number, cfg: Config): Verdict
--- tip = floor(price * TipFraction[verdict] + 0.5); card multipliers stay in the service, as now
function Meal.result(g: Guest, price: number, cfg: Config): Result
```

### 3.5 spec (แบบ `tests/*.spec.luau` เสนอเป็น `tests/Meal.spec.luau`)
```lua
--!strict
-- Specs for each guest's meal verdict (Core/Meal). Paths are relative to tests/.
local C = require("../src/shared/Config/GameConfig")
local Meal = require("../src/shared/Core/Meal")

-- a guest served quickly, right dish, no mini-game yet, plate straight from the stove
local function guest(o: { [string]: any }?): Meal.Guest
	local g: any = { worstBar = 0.9, wrongPlates = 0, cookStars = nil, plateAge = 5 }
	for k, v in o or {} do
		g[k] = v
	end
	return g
end

local function check(o: { [string]: any }?, price: number, verdict: string, tip: number)
	local r = Meal.result(guest(o), price, C.Meal)
	assert(r.verdict == verdict, `verdict {r.verdict}, want {verdict}`)
	assert(r.tip == tip, `tip {r.tip}, want {tip}`)
end

return {
	["fast, right dish, no mini-game: Happy, 30% tip"] = function()
		check(nil, 20, "Happy", 6)
	end,
	["fast and a perfect mini-game: Delighted, 50% tip (22.5 rounds to 23)"] = function()
		check({ cookStars = 3 }, 45, "Delighted", 23)
	end,
	["the bar went yellow before the plate came: Bored, 10% tip"] = function()
		check({ worstBar = 0.35 }, 50, "Bored", 5)
	end,
	["the bar went red: Angry, no tip, a star down"] = function()
		local r = Meal.result(guest({ worstBar = 0.1 }), 50, C.Meal)
		assert(r.verdict == "Angry" and r.tip == 0)
		assert(r.stars == C.Meal.Stars.Angry)
	end,
	["bar lines match the waiting mood: exactly 0.5 is already yellow, exactly 0.2 is already red"] = function()
		assert(Meal.score(guest({ worstBar = 0.51 }), C.Meal) == 0)
		assert(Meal.score(guest({ worstBar = 0.5 }), C.Meal) == C.Meal.BoredPoints)
		assert(Meal.score(guest({ worstBar = 0.2 }), C.Meal) == C.Meal.AngryPoints)
	end,
	["one wrong plate on a quick table: Bored"] = function()
		check({ wrongPlates = 1 }, 20, "Bored", 2)
	end,
	["wrong plates stop counting at the floor: three wrong plates score like two"] = function()
		assert(Meal.score(guest({ wrongPlates = 3 }), C.Meal) == Meal.score(guest({ wrongPlates = 2 }), C.Meal))
	end,
	["good cooking makes up for a yellow wait, not for a red one"] = function()
		check({ worstBar = 0.35, cookStars = 3 }, 20, "Happy", 6)
		check({ worstBar = 0.1, cookStars = 3 }, 20, "Bored", 2)
	end,
	["a missed or skipped mini-game costs nothing (GDD: a miss is only slower)"] = function()
		assert(Meal.score(guest({ cookStars = 1 }), C.Meal) == Meal.score(guest(), C.Meal))
	end,
	["a plate left waiting past the line is cold: one point down; exactly on the line is still hot"] = function()
		check({ plateAge = 41 }, 20, "Bored", 2)
		check({ plateAge = 40 }, 20, "Happy", 6)
	end,
	["everything wrong at once is still just Angry, and the tip never goes below 0"] = function()
		check({ worstBar = 0, wrongPlates = 2, plateAge = 999 }, 50, "Angry", 0)
	end,
}
```

### 3.6 ตัวอย่างโต๊ะ 3 คน (ไว้เล่าให้ผู้ใช้ฟัง)
| แขก | เกิดอะไรขึ้น | คะแนน | คำตัดสิน | จ่าย |
|---|---|---|---|---|
| 1 กุ้งเผา 20 | ได้จานแรก หลอดยังเขียว | 0 | พอใจ | 20 + 6 |
| 2 ปลาเผาเกลือ 45 | ได้จานผิดก่อน 1 ครั้ง หลอดยังเขียว | −1 | เฉยๆ | 45 + 5 |
| 3 ผัดกะเพราหมึก 50 | ได้ช้าสุด หลอดเหลืองแล้ว แต่มินิเกม 3 ดาว | −1 + 1 = 0 | พอใจ | 50 + 15 |

### 3.7 ข้อมูลต้องไหลยังไงในโค้ด (สำหรับคนลงมือ ไม่ได้แก้)
1. `Group` เพิ่ม `worst` (เริ่ม 1) อัปเดตใน `_refreshLabel` ด้วย `frac` ค่าเดียวกับที่หลอดโชว์ · และ `meal: { [k]: Meal.Guest }` บันทึกตอนจานของคน k มาถึง
2. จานในมือ / ช่องส่ง / บนเตา เปลี่ยนจาก `string` เป็น `{ dish, doneAt, cookStars? }` (`KitchenService` `TakePlateFor` `_usePass` `_use` `ClearAll` `_publishHeld`) ถึงจะรู้ `plateAge` และ `cookStars`
3. จานผิด: `wrongPlates += 1` ให้แขกที่นั่งลำดับแรกที่ยังรออยู่ · ดาว −0.25 เดิมยังอยู่
4. `_useTable` เลิกคิดทิปตอนวางจาน (`Forecast.tip` `:574`) ย้ายไปคิดตอนจ่าย · การ์ดนักรีวิว (เร็ว/ช้าต่อจาน) คงเดิม
5. `_pay`: ทุกคน `Meal.result` → บิล = Σ(ราคา + ทิป × TipMul) · ดาว Σ · ตั้ง attribute `Verdict` ให้แต่ละคน → รอ `MealEnd.ReactSeconds` + stagger → `_leave(g, mood ตามคำตัดสิน)` (ตอนนี้ `_pay` สั่งออกทันที)
6. client: `CustomerController` ฟัง `Verdict` แล้วเล่นท่าตามแบบที่ผู้ใช้เลือก (ข้อ 4) · ตอนเดินออกต้องไม่ลบสัญลักษณ์อารมณ์ (ตอนนี้ลบที่ `:527-531`)
7. `CustomerLook.MoodHappy/MoodBored` อ่านค่าจาก `GameConfig.Meal.HappyAbove/BoredAbove` ให้เส้นอารมณ์ตอนรอกับคำตัดสินเป็นเส้นเดียวกันเสมอ

## 4. ผู้เล่นเห็นยังไง (ไม่มีตัวหนังสือ): 3 แบบ
ทุกแบบใช้ช่วงเวลาเดียวกัน: กิน 10 วิ (คลิป `Eat` เดิม) → แขกแต่ละคนแสดงคำตัดสินไล่ตามที่นั่งห่างกัน 0.25 วิ (3 วิ) → ลุกเดินออก · ใช้หน้า faceH/B/A และสัญลักษณ์บล็อกข้างหัว (ดาว เหงื่อ เส้นเลือด) ที่ผู้เล่นรู้จากคิวแล้ว · ไม่มีฟองคำพูด หัวใจลอย หรือดาวให้คะแนนเหนือหัว (ไม่ให้ไปทางเกมอื่น) · ฝั่งคนในครัว: เห็นแค่ตัวเลขเงินบน HUD ขึ้น (ตัวเลขใช้ได้)

### A ท่าบนเก้าอี้ (ภาษาท่าทางล้วน)
แขกยังนั่งอยู่ แสดงด้วยตัวทั้งตัว
- ปลื้ม: ชูสองแขน ยกนิ้วโป้ง เด้งบนเก้าอี้ + ประกายระเบิด + ดาวข้างหัวกะพริบ
- พอใจ: เอนหลัง ลูบท้อง พยักหน้า + ดาวข้างหัว
- เฉยๆ: ดันจานออกนิดหนึ่ง ยักไหล่ ถอนหายใจ + เหงื่อ
- ไม่พอใจ: ตบโต๊ะ กอดอก ส่ายหัว + เส้นเลือดเต้น
- **ทำได้ทันทีด้วยของเดิม** (ตัวชั่วคราว): คลิปยืนเล่นตอนนั่งได้ (`HappyChat` / `HappyRest` / `BoredSigh` / `AngryFist`) + `MoodMarks` + `MoodFx` burst
- ตัวจริงต้องมี **คลิปนั่ง 4 ท่าใหม่** → ต้องมีรูปที่ผู้ใช้อนุมัติก่อน (prompt A ข้อ 5)
- ดี: ภาษาเดียวกับตอนรอคิว ไม่มีโมเดลใหม่ · อ่อน: แขกลุกไปแล้วไม่เหลืออะไรให้ดู ถ้าผู้เล่นอยู่ในครัวตอนนั้นก็พลาด

### B โต๊ะเล่าเรื่อง (จานที่เหลือ + ถาดทิป)
แบบร้านไทยจริง: ดูจากของที่เหลือบนโต๊ะ
- ปลื้ม: จานเกลี้ยง ช้อนส้อมวางคู่กันบนจาน (สัญญาณ "อิ่มแล้ว" แบบคนไทย) เหรียญ 3 กองในถาดบิล
- พอใจ: จานเกลี้ยง ช้อนส้อมวางเฉยๆ เหรียญ 2 กอง
- เฉยๆ: เหลือครึ่งจาน เหรียญ 1 กอง
- ไม่พอใจ: แทบไม่แตะ จานถูกดันเข้ากลางโต๊ะ ถาดว่าง
- หน้า H/B/A ตอนลุก + สัญลักษณ์ข้างหัว · ของบนโต๊ะอยู่ต่อหลังแขกออก (เดินกลับมาก็ยังอ่านได้)
- ต้องมีของใหม่: **จานบนโต๊ะตอนเสิร์ฟ** (ตอนนี้ไม่มี) · **โมเดลอาหารเหลือ** 3 จาน × 2 สถานะ (เข้ากับ TODO ของผู้ใช้ "โมเดลวัตถุดิบเปลี่ยนตามขั้น") · **ถาดบิล + เหรียญ** → รูปก่อน (prompt B)
- ดี: สมจริงที่สุด อยู่ในฉาก ไม่ใช่ UI · อ่อน: ของชิ้นเล็ก ต้องลองระยะเล่นจริง 10–25 stud (บทเรียนป้ายเล็กใน PROFILE) · เชื่อมกับเรื่องเก็บจานสกปรกที่ยังไม่ได้ตัดสิน

### C ลาแบบไทย (ไหว้ตอนออก ตามอารมณ์)
ปิดท้ายคู่กับการไหว้ตอนรับ (ผู้ใช้อนุมัติแล้ว "แยกตามอารมณ์"): แขกลุก หันหาผู้เล่นที่อยู่ใกล้สุด แล้วลา
- ปลื้ม: เด้ง ไหว้ แล้วโบกมือลา เดินออกเด้งๆ
- พอใจ: ไหว้ยิ้ม เดินออกสบายๆ
- เฉยๆ: ไหว้ต่ำสั้นๆ ถอนหายใจ เดินคอตก
- ไม่พอใจ: ไม่ไหว้ เชิดคาง กอดอก หันหนี เดินกระทืบออก
- **ใช้ของเดิมได้เยอะ**: `GreetHappy` + `Happy` (โบกมือ) มีแล้ว · `GreetBored` `GreetAngry` คือรูปจาก prompt 26 ที่รออยู่ (ใช้ซ้ำได้ ไม่ต้องเจนใหม่) · ต้องมีใหม่: **ท่าเดินออก 3 แบบ** (เด้ง / คอตก / กระทืบกอดอก) → prompt C · ถ้าไม่มีผู้เล่นในห้องกิน หันไปทางช่องส่งอาหาร
- ดี: ไทย สุภาพ เห็นชัดจากมุมบุคคลที่ 1 เพราะแขกหันมาหาเรา · ท่าเดินออกบอกอารมณ์ไปถึงประตู · อ่อน: คนในครัวพลาดเหมือน A

แบบ A/B/C ใช้ร่วมกันได้ (ผู้ใช้เคยถาม "ใช้ทั้งหมดไม่ได้หรอ"): เช่น B บอก "เกิดอะไรขึ้น" ที่ค้างอยู่บนโต๊ะ + C เป็นช่วงที่แขกลาเรา

## 5. prompt Gemini (หัวหน้าย้ายไป `design/prompts/28-meal-mood.md (27 ใช้กับสถานะวัตถุดิบแล้ว)`)
เจนเฉพาะแบบที่ผู้ใช้เลือก · **Gemini** แชตใหม่ แนบรูปตามที่บอกในแต่ละอัน · ตรวจก่อนส่งว่าไม่มีตัวอักษรเลย (ยกเว้นตัวเลข) · เซฟที่ `design/refs/meal/` → ⏸️ ผู้ใช้อนุมัติ → ค่อยทำคลิป/โมเดล

**A: ท่าบนเก้าอี้ 4 ท่า** แนบ `design/refs/customers/B-stud-people.jpeg`, `C-animals.jpeg`, `moods-happy.jpg`, `moods-angry.jpg` → `design/refs/meal/seated-reactions-sheet.jpg`
```
Animation pose sheet for a cozy Roblox Thai seaside restaurant game. The attached pictures are the approved customers (chunky stud-block people and stud-block seaside animals) and their approved waiting moods. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold outlines, the same happy, bored and angry faces.
Draw guests SEATED on a small red plastic stool at a wooden table, having just finished their meal, showing what they thought of it. An empty white plate and a spoon and fork sit on the table in front of them.
Four rows, one per feeling, each with 3 key poses from left to right, numbered 1 to 3 in small grey numbers under each column:
Row 1 DELIGHTED: 1. leans back with both hands on the belly, eyes closed in bliss. 2. both arms up with thumbs up, a little hop on the stool. 3. claps once, big smile, a small burst of yellow sparkles beside the head.
Row 2 SATISFIED: 1. leans back and pats the belly. 2. a slow content nod. 3. rests one arm on the table, relaxed smile.
Row 3 DISAPPOINTED: 1. nudges the plate a little away with one hand. 2. shrugs with both palms up, tired half-closed eyes. 3. sighs, shoulders drop, a blue sweat drop beside the head.
Row 4 UPSET: 1. flat hand slaps the table, frown with angled eyebrows. 2. folds the arms tight across the chest. 3. shakes the head with chin up, a red cartoon anger vein beside the head.
In every row the left half is the sunburnt tourist in a straw hat and yellow flower shirt, the right half is the otter in a flower shirt. Each key pose has two faint ghost outlines showing how the arms and head move before and after, plus a small curved motion arrow. Hands always clearly visible, never hidden by the hat or the table. Add one small inset per row showing pose 2 as the player sees it: standing about 3 metres away at eye level.
Plain light background, even soft light. Cute and readable from far away, like a lively cartoon, never mean or scary. No speech bubbles, no floating hearts, no star ratings, no emoji. No text and no letters anywhere except the small numbers 1 to 3.
```

**B: จานที่เหลือ + ถาดบิล** แนบ `design/refs/food/G-dishes.jpeg`, `design/refs/equipment/Q-tableware.jpg` → `design/refs/meal/plates-tips-sheet.jpg`
```
Prop sheet for a cozy Roblox Thai seaside restaurant game, chunky stud voxel style: blocky shapes, visible round studs on flat tops, bold dark outlines, matching the attached approved dishes and tableware exactly.
Show what is left on a Thai restaurant table after a meal. Three rows, one per dish: grilled river prawns on a plate, salt-crusted grilled fish on a plate, stir-fried holy basil squid with a mound of rice on a plate. Four columns, numbered 1 to 4 in small grey numbers:
1. plate wiped completely clean, the spoon and fork laid side by side together on the plate (the Thai sign for "I am finished").
2. plate clean, spoon and fork left loose beside it.
3. about half the food left, a few scattered grains or pieces.
4. food barely touched, the plate pushed away toward the middle of the table.
Below the dishes, one more row: a small round stainless steel bill tray like the ones in Thai street restaurants, shown four times holding 0, 1, 2 and 3 small stacks of plain silver and gold coins. The coins have no markings, no numbers and no letters.
Items are seen from a three-quarter top view, the same scale in every column, each on a small square of wooden table so the size reads. Plain light background, even soft light. Food stays appetising and real, never gross. No text and no letters anywhere except the small numbers 1 to 4.
```

**C: เดินออกตามอารมณ์** แนบ `design/refs/greet/take/wai-sheet.webp` (+ `wai-moods-sheet.jpg` ถ้าผู้ใช้เจน prompt 26 แล้ว), `B-stud-people.jpeg`, `C-animals.jpeg` → `design/refs/meal/farewell-walks-sheet.jpg`
```
Animation pose sheet for a cozy Roblox Thai seaside restaurant game. The first attached pictures are the approved greeting: a polite Thai wai (palms pressed together under the chin, small bow). The others are the approved customers: chunky stud-block people and stud-block seaside animals. Keep their look exactly: blocky bodies, big square heads, simple dot eyes, visible round studs, bold outlines.
Draw the same guests LEAVING the restaurant after their meal. Each one stands up from a small red plastic stool, turns to the viewer to say goodbye, then walks away toward the door. The way they walk out shows how they felt about the meal.
Four blocks, one per feeling, each with 4 key poses from left to right, numbered 1 to 4 in small grey numbers:
DELIGHTED: 1. hops up from the stool. 2. a happy wai with closed smiling eyes. 3. waves goodbye with one hand high. 4. walking away with a bouncy springy step, arms swinging, a few yellow sparkles.
SATISFIED: 1. stands up calmly. 2. a polite wai with a smile. 3. pats the belly. 4. walking away at an easy relaxed pace.
DISAPPOINTED: 1. stands up slowly, shoulders low. 2. a short low wai, palms at the chest. 3. a big sigh, head tipped back. 4. walking away slumped, head down, dragging the feet, a blue sweat drop beside the head.
UPSET: 1. stands up abruptly. 2. no wai: chin up, arms folded tight. 3. turns the head away with a huff. 4. stomping away with arms still folded, heavy steps, a red cartoon anger vein beside the head.
In each block: row 1 the sunburnt tourist in a straw hat and yellow flower shirt; row 2 the otter in a flower shirt. For pose 4 also draw the walk as a strip of 4 small frames showing one full step cycle. Each key pose has two faint ghost outlines and a small curved motion arrow. Hands are clearly visible during the wai, never hidden by the hat.
Full body, front three-quarter view, plain light background, even soft light. Cute and readable from far away, like a lively cartoon, never mean or scary. No speech bubbles, no floating hearts, no star ratings, no emoji. No text and no letters anywhere except the small numbers 1 to 4.
```

## 6. คำถามถึงผู้ใช้ (ตัดสินได้คนเดียว)
1. **หน้าตา:** A ท่าบนเก้าอี้ / B จานที่เหลือ + ถาดทิป / C ลาแบบไทย หรือรวมกัน (เช่น B + C)?
2. **ดาว:** แขกที่ "ไม่พอใจ" ให้ดาวร้านลดด้วยไหม (เสนอ −0.1 ต่อคน) หรือให้มีผลแค่ทิปกับท่าทาง? (ตารางดาว GDD ข้อ 7 ตกลงไว้แล้ว เลยต้องถาม)
3. **อาหารเย็นชืด:** เพิ่มกติกาใหม่ "จานเสร็จแล้วปล่อยรอเกิน 40 วิ = เย็น แขกไม่ปลื้ม" (เห็นได้จากควันบนจานที่จางลง) เอาไหม?
4. **มินิเกมพลาด:** GDD ✅ บอกว่าพลาด = แค่ช้าลง ไม่มีโทษอื่น ร่างนี้จึงให้มินิเกมมีแต่ "ทำดีได้แต้มเพิ่ม" · ยังเอาแบบนี้ไหม หรืออยากให้จานที่ทำพลาดทำให้แขกไม่ปลื้มด้วย?
5. **จานผิด:** ตอนนี้จานผิดหายไปเลย (เสียของ) · แบบร้านจริงแขกจะคืนจาน แล้วจานกลับมาอยู่ในมือเราให้เอาไปเสิร์ฟคนที่สั่งจานนั้น · เอาแบบไหน?
