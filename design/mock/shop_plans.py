"""Floor plans for the new shop, to scale (1 stud = 8 px), with the real footprints of Config/Layout Shop.Sizes.
Packs the kitchen's equipment along its walls and island, then counts how many more 7 x 4 stations still fit.
usage: python design/mock/shop_plans.py  ->  design/refs/shop/plan-ABC.png
"""
import os

from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(__file__), "..", "refs", "shop", "plan-ABC.png")
S = 8
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", n)
HAVE = [("ตู้เย็น", 5, 5), ("หม้อหุง", 7, 4), ("เขียง", 7, 4), ("กระทะ", 4, 4), ("เครื่องปรุง", 7, 4), ("หม้อ", 4, 4), ("จัดจาน", 7, 4),
        ("เตาถ่าน", 6, 4), ("เตาถ่าน", 6, 4), ("เตาถ่าน", 6, 4), ("เตาถ่าน", 6, 4), ("ขยะ", 3, 3)]
# a run = wall line equipment stands along: x, z of its start, length, "h"/"v", which way its depth goes (+1/-1)
WASH = ("จานสกปรก", "อ่างล้าง", "ชั้นจาน")  # user 2026-12-16: a limited set of plates, washed to be used again
PLANS = [
    dict(name="ตอนนี้", size=(81, 58), kitchen=(30, 2, 78, 22), runs=[(30, 2, 35, "h", 1), (78, 5.5, 13, "v", -1), (63.5, 22, 14, "h", -1), (30, 22, 7, "h", -1), (46, 22, 3.2, "h", -1), (30, 7.2, 10, "v", 1)],
         door=(38, 45), hatch=(49.5, 63), store=(65, 75), tables=[(9, 9), (23, 9), (9, 28), (23, 28), (71, 29), (9, 46), (23, 46), (40, 46), (57, 46), (71, 46)]),
    dict(name="A  เกาะกลาง", size=(88, 66), kitchen=(30, 2, 86, 32), runs=[(30, 2, 43, "h", 1), (86, 7, 20, "v", -1), (64, 32, 22, "h", -1), (30, 7, 20, "v", 1), (42, 17, 34, "h", -1), (42, 17, 34, "h", 1)],
         door=(32, 41), hatch=(44, 62), store=(74, 85), tables=[(9, 10), (9, 28), (9, 46), (26, 41), (43, 41), (60, 41), (77, 41), (26, 57), (60, 57), (77, 57)]),
    dict(name="B  ครัวยาวเต็มหลังร้าน", size=(88, 66), kitchen=(2, 2, 86, 26), runs=[(2, 2, 70, "h", 1), (86, 7, 14, "v", -1), (60, 26, 26, "h", -1), (2, 7, 14, "v", 1), (2, 26, 14, "h", -1)],
         door=(18, 27), hatch=(32, 58), store=(74, 85), tables=[(x, z) for z in (36, 54) for x in (10, 27, 44, 61, 78)]),
    dict(name="C  ครัวอยู่ข้าง", size=(88, 66), kitchen=(46, 2, 86, 64), runs=[(51, 2, 22, "h", 1), (86, 7, 52, "v", -1), (51, 64, 35, "h", -1), (46, 2, 14, "v", 1), (66, 14, 36, "v", -1), (66, 14, 36, "v", 1)],
         door=(50, 59), hatch=(20, 46), store=(74, 85), side=True, tables=[(x, z) for z in (9, 22, 35, 48) for x in (9, 24)] + [(38, 9), (38, 55)]),
]


def rect(run, at, w, d):
    x, z, _, way, sign = run
    if way == "h":
        return (x + at, z if sign > 0 else z - d, x + at + w, z + d if sign > 0 else z)
    return (x if sign > 0 else x - d, z + at, x + d if sign > 0 else x, z + at + w)


def draw(p, have=HAVE):
    W, D = p["size"]
    im = Image.new("RGB", ((W + 8) * S, (D + 14) * S) if have is not HAVE else (96 * S, 80 * S), "white")
    d = ImageDraw.Draw(im)
    ox, oy = 4 * S, 12 * S
    box = lambda r, **k: d.rectangle([ox + r[0] * S, oy + r[1] * S, ox + r[2] * S, oy + r[3] * S], **k)
    def text(x, z, t, n, fill="#3a2418"):
        d.text((ox + x * S, oy + z * S), t, font=F(n), fill=fill, anchor="mm", stroke_width=2, stroke_fill="#48301f")
    box((0, 0, W, D), fill="#e9cfa6", outline="#48301f", width=4)
    k = p["kitchen"]
    box(k, fill="#f6ead6", outline="#48301f", width=7)
    for x, z in p["tables"]:
        box((x - 6, z - 6, x + 6, z + 6), outline="#c99a62", width=2)
        box((x - 2.5, z - 1.8, x + 2.5, z + 1.8), fill="#b97b45")
    gap = "#f6ead6"
    if p.get("side"):
        d.line([ox + k[0] * S, oy + p["hatch"][0] * S, ox + k[0] * S, oy + p["hatch"][1] * S], fill="#f0a030", width=12)
        d.line([ox + k[0] * S, oy + p["door"][0] * S, ox + k[0] * S, oy + p["door"][1] * S], fill="#4aa55a", width=12)
    else:
        d.line([ox + p["hatch"][0] * S, oy + k[3] * S, ox + p["hatch"][1] * S, oy + k[3] * S], fill="#f0a030", width=12)
        d.line([ox + p["door"][0] * S, oy + k[3] * S, ox + p["door"][1] * S, oy + k[3] * S], fill="#4aa55a", width=12)
    d.line([ox + p["store"][0] * S, oy + k[1] * S, ox + p["store"][1] * S, oy + k[1] * S], fill="#7a5cc0", width=12)
    todo, used = list(have), [0.0] * len(p["runs"])
    for name, w, dep in todo:  # what there is today, first run with room
        i = next(i for i, r in enumerate(p["runs"]) if used[i] + w <= r[2])
        r = rect(p["runs"][i], used[i], w, dep)
        box(r, fill="#4d8fd0" if name in WASH else "#d8664c", outline="#48301f", width=2)
        text((r[0] + r[2]) / 2, (r[1] + r[3]) / 2, name, 12, "white")
        used[i] += w
    free = 0
    for i, r in enumerate(p["runs"]):
        while used[i] + 7 <= r[2]:
            q = rect(r, used[i], 7, 4)
            box(q, fill="#bfe3c0", outline="#4aa55a", width=2)
            used[i] += 7
            free += 1
    kw, kd = k[2] - k[0], k[3] - k[1]
    d.text((ox, 10), p["name"], font=F(34), fill="#3a2418")
    d.text((ox, 56), f"ครัว {kw} x {kd}  ·  วางเพิ่มได้อีก {free} ชิ้น  ·  โต๊ะ {len(p['tables'])}", font=F(20), fill="#3a2418")
    print(p["name"], kw, kd, "free", free, "tables", len(p["tables"]))
    return im


# the pick (C, 2026-12-16): a wider floor so guests pass between tables, and the plates' loop beside the door and the hatch
FINAL = dict(name="C  ครัวอยู่ข้าง + โซนจาน", size=(96, 66), kitchen=(54, 2, 94, 64),
             runs=[(54, 2, 18, "v", 1), (60, 2, 20, "h", 1), (94, 7, 52, "v", -1), (60, 64, 34, "h", -1), (74, 14, 36, "v", -1), (74, 14, 36, "v", 1)],
             door=(50, 59), hatch=(21, 46), store=(81, 92), side=True,
             tables=[(9, z) for z in (9, 25, 41, 57)] + [(26, z) for z in (9, 25, 41, 57)] + [(43, 9), (43, 57)])
draw(FINAL, [("ชั้นจาน", 5, 4), ("อ่างล้าง", 7, 4), ("จานสกปรก", 5, 4)] + HAVE).save(os.path.join(os.path.dirname(OUT), "plan-C.png"))
ims = [draw(p) for p in PLANS]
w, h = ims[0].size
sheet = Image.new("RGB", (w * 2, h * 2 + 50), "white")
for i, im in enumerate(ims):
    sheet.paste(im, (i % 2 * w, i // 2 * h))
d = ImageDraw.Draw(sheet)
x = 32
for c, t in (("#d8664c", "อุปกรณ์ที่มีตอนนี้"), ("#bfe3c0", "ที่ว่างวางเพิ่มได้"), ("#b97b45", "โต๊ะลูกค้า"), ("#f0a030", "ช่องส่งอาหาร"), ("#4aa55a", "ประตูครัว"), ("#7a5cc0", "ไปโกดัง")):
    d.rectangle([x, h * 2 + 10, x + 26, h * 2 + 36], fill=c, outline="#48301f")
    d.text((x + 34, h * 2 + 8), t, font=F(20), fill="#3a2418")
    x += 250
sheet.save(OUT)
