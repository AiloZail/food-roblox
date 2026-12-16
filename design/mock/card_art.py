"""Art of the card screen (prompts 45 look A, 46 pictures): cuts the two approved sheets and draws the wooden frames.
Writes assets/icons/card_*.png (frames, pictures) and ev_*.png (moving bits of the event pictures); run make_icons.py after
it to copy them into Studio. Prints where each bit sits in its picture (fractions), for Config/CardLook.

usage: python design/mock/card_art.py
"""
import os
import random

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
REFS, OUT = os.path.join(ROOT, "design", "refs", "ui"), os.path.join(ROOT, "assets", "icons")
INK = (72, 44, 28)


def save(im, name, scale=2):
    if scale != 1:
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    im.save(os.path.join(OUT, f"{name}.png"))


# --- event scenes -------------------------------------------------------------------------------------------------
sheet = Image.open(os.path.join(REFS, "card-pictures-special.webp")).convert("RGB")
W = 323
SCENES = {"TouristSeason": (101, 38), "Monsoon": (510, 38), "LongHoliday": (920, 38),
          "MorningMarket": (101, 396), "RegularGuest": (510, 396), "MakeUp": (920, 396)}
px = np.array(sheet).astype(float)


def wipe(x0, y0, x1, y1):
    """paint a box away: every row runs from the colour on its left to the colour on its right"""
    t = np.linspace(0, 1, x1 - x0)[None, :, None]
    left, right = px[y0:y1, x0 - 5:x0 - 1].mean(1), px[y0:y1, x1 + 1:x1 + 5].mean(1)
    left, right = (ndimage.gaussian_filter1d(v, 2, axis=0) for v in (left, right))
    px[y0:y1, x0:x1] = left[:, None] * (1 - t) + right[:, None] * t


def bit(name, scene, box, mask, remove):
    x0, y0, x1, y1 = box
    rgb = px[y0:y1, x0:x1].copy()
    if mask == "diff":  # whatever differs from the painted-over background
        keep = px.copy()
        wipe(*box)
        d = np.abs(rgb - px[y0:y1, x0:x1]).sum(2)
        a = np.clip((d - 45) / 50, 0, 1)
        solid = ndimage.binary_fill_holes(a > 0.6)
        a = np.maximum(a, solid)
        if not remove:
            px[:] = keep
    else:
        a = np.array(mask(rgb), float)
        a = ndimage.gaussian_filter(a, 0.7)
        if remove:
            wipe(*box)
    im = Image.fromarray(np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8), "RGBA")
    save(im, f"ev_{name}")
    sx, sy = SCENES[scene]
    print(f"{name}: At = Vector2.new({((x0 + x1) / 2 - sx) / W:.3f}, {((y0 + y1) / 2 - sy) / W:.3f}), "
          f"Size = Vector2.new({(x1 - x0) / W:.3f}, {(y1 - y0) / W:.3f})")


def biggest(m, grow=2):
    lab, n = ndimage.label(m)
    if n > 1:
        m = lab == 1 + np.argmax(ndimage.sum(m, lab, range(1, n + 1)))
    return ndimage.binary_fill_holes(ndimage.binary_dilation(m, iterations=grow))


bit("sun", "TouristSeason", (305, 52, 396, 144), "diff", True)
bit("arrow", "MorningMarket", (345, 553, 406, 637), lambda c: biggest((c[..., 1] > c[..., 0] + 15) & (c[..., 1] > c[..., 2] + 15), 3), True)
bit("coin", "MorningMarket", (343, 638, 406, 696),
    lambda c: [[(x - 31) ** 2 / 27 ** 2 + (y - 29) ** 2 / 27 ** 2 < 1 for x in range(c.shape[1])] for y in range(c.shape[0])], True)
bit("cloud", "MakeUp", (1138, 416, 1238, 492), lambda c: biggest((c[..., 0] > c[..., 1] + 45) & (c[..., 0] > c[..., 2] + 30), 3), True)
bit("heart", "RegularGuest", (632, 428, 712, 497), lambda c: biggest((c[..., 0] > c[..., 1] + 85) & (c[..., 0] > c[..., 2] + 60), 3), False)
# the guests only ever stretch up from their feet, so what is behind them stays covered
for i, (x0, y0, x1, y1, r) in enumerate(((141, 226, 192, 322, 23), (186, 245, 241, 343, 23), (247, 211, 298, 306, 23),
                                         (288, 235, 343, 331, 23), (336, 211, 388, 304, 21))):
    m = Image.new("L", (x1 - x0, y1 - y0))
    d = ImageDraw.Draw(m)
    w, h = m.size
    d.ellipse((w / 2 - r, 0, w / 2 + r, 2 * r), fill=255)
    d.polygon([(w / 2 - r * 0.8, r * 1.5), (w / 2 + r * 0.8, r * 1.5), (w - 2, h - 18), (1, h - 18)], fill=255)
    d.rounded_rectangle((0, h - 36, w - 1, h - 1), 12, fill=255)
    bit(f"guest{i + 1}", "TouristSeason", (x0, y0, x1, y1), lambda c, m=m: np.array(m) / 255, False)
clean = Image.fromarray(px.clip(0, 255).astype(np.uint8))
for name, (x, y) in SCENES.items():
    save(clean.crop((x, y, x + W, y + W)), f"card_{name}")

# --- things on flat magenta ---------------------------------------------------------------------------------------
sheet = np.array(Image.open(os.path.join(REFS, "card-pictures-items.webp")).convert("RGB")).astype(float)
KEY = np.median(sheet[:20].reshape(-1, 3), axis=0)
k = np.minimum(sheet[..., 0] / KEY[0], sheet[..., 2] / KEY[2]) - sheet[..., 1] / 255
k = np.clip(k, 0, 1)
lab, _ = ndimage.label(k > 0.45)  # reds of the roof and the grill stay under this
sizes = np.bincount(lab.ravel())
sizes[0] = 0
bg = np.isin(lab, np.flatnonzero(sizes > 6))  # the sheet's ground, and the holes where it shows through
bg = ndimage.binary_dilation(bg, iterations=2)
k = np.where(bg, np.clip(k * 1.06, 0, 1), 0)
rgb = (sheet - k[..., None] * KEY) / np.maximum(1 - k[..., None], 0.05)
rgba = np.dstack([rgb, (1 - k) * 255]).clip(0, 255).astype(np.uint8)
rgba[rgba[..., 3] < 10] = 0
for i, name in enumerate("CharcoalGrillExtra DoorBell RiceCookerBig SharpKnife ShopLevel Tray BasilSquid TomYumGoong".split()):
    x, y = i % 4 * 336, i // 4 * 378
    cell = Image.fromarray(rgba[y:y + 378, x:x + 336], "RGBA")
    cell = cell.crop(cell.getchannel("A").point(lambda v: 255 * (v > 30)).getbbox())
    s = max(cell.size) + 8
    sq = Image.new("RGBA", (s, s))
    sq.paste(cell, ((s - cell.width) // 2, (s - cell.height) // 2))
    save(sq.resize((600, 600), Image.LANCZOS), f"card_{name}", 1)


# --- wooden frames, look A ----------------------------------------------------------------------------------------
def notched(d, box, n, fill):
    x0, y0, x1, y1 = box
    d.rectangle((x0 + n, y0, x1 - n, y1), fill=fill)
    d.rectangle((x0, y0 + n, x1, y1 - n), fill=fill)


def wood(size, base, seed, planks):
    """upright planks with a soft grain"""
    rnd, (w, h) = random.Random(seed), size
    im = Image.new("RGB", size, base)
    d = ImageDraw.Draw(im)
    for i in range(planks):
        x0, x1, t = w * i // planks, w * (i + 1) // planks, rnd.uniform(-7, 7)
        d.rectangle((x0, 0, x1, h), fill=tuple(round(c + t) for c in base))
        for _ in range(7):
            x, y, ln = rnd.uniform(x0 + 8, x1 - 8), rnd.uniform(-60, h), rnd.uniform(80, 320)
            pts = [(x + 3 * np.sin(s / 34 + x), y + s) for s in range(0, int(ln), 8)]
            d.line(pts, fill=tuple(round(c * 0.91) for c in base), width=3)
        if i:
            d.line((x0, 0, x0, h), fill=tuple(round(c * 0.82) for c in base), width=4)
    return im.filter(ImageFilter.GaussianBlur(0.8))


def frame(name, w, h, edge, band=0, seed=1, n=44):
    """w x h card; its panel starts `rim` in, the band is that tall at the panel's foot"""
    mask = Image.new("L", (w, h))
    notched(ImageDraw.Draw(mask), (0, 0, w - 1, h - 1), n, 255)
    card = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(card)

    def inlay(inset, pic, n=n):
        m = Image.new("L", (w, h))
        notched(ImageDraw.Draw(m), (inset, inset, w - 1 - inset, h - 1 - inset), n, 255)
        card.paste(pic, (0, 0), m)

    inlay(9, wood((w, h), (196, 148, 100), seed, 5))
    light = Image.new("RGB", (w, h), (226, 182, 134))  # a lit top edge
    m = Image.new("L", (w, h))
    notched(ImageDraw.Draw(m), (9, 9, w - 10, h - 10), n, 255)
    lit = ImageChops.subtract(m, ImageChops.offset(m, 0, 8))
    lit.paste(0, (0, h // 2, w, h))
    card.paste(light, (0, 0), lit)
    inlay(46, Image.new("RGB", (w, h), INK))
    inlay(53, Image.new("RGB", (w, h), edge))
    inner = 0 if name == "Special" else n  # a scene fills its panel to straight corners
    inlay(84, Image.new("RGB", (w, h), INK), inner)
    panel = wood((w, h), (238, 214, 174), seed + 5, 4)
    if band:
        y = h - 91 - band
        panel.paste(wood((w, h), (212, 174, 128), seed + 9, 4).crop((0, y, w, h)), (0, y))
        ImageDraw.Draw(panel).line((0, y, w, y), fill=(160, 116, 78), width=6)
    inlay(91, panel, inner)
    card.putalpha(mask)
    save(card, f"card_wood_{name}", 1)


# the backs: the long-tail boat (prompt 47, user picked A 2026-12-16) in our own frame, its purples moved to each round's colour
boat = Image.open(os.path.join(REFS, "card-back-ABC.webp")).convert("RGB").crop((120, 188, 396, 566))
boat = np.array(boat.resize((432, 592), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2, 80, 2))).astype(float)
r, g, b = boat[..., 0], boat[..., 1], boat[..., 2]
purple = np.clip((b - g) / 60, 0, 1.3) * np.clip((r - g) / 35, 0, 1)  # the sun, the wood and the blue trim are not
for name, edge, seed, sea in (("Special", (150, 92, 196), 2, None), ("Equipment", (66, 138, 206), 3, (84, 146, 206)),
                              ("Menu", (240, 132, 52), 4, (252, 130, 62))):
    frame(f"back_{name}", 640, 800, edge, 0, seed)
    path = os.path.join(OUT, f"card_wood_back_{name}.png")
    im = Image.open(path).copy()
    os.remove(path)
    pic = boat if sea is None else boat + purple[..., None] * (np.array(sea) - (162, 112, 178))
    scene = Image.new("RGB", im.size)
    scene.paste(Image.fromarray(pic.clip(0, 255).astype(np.uint8)), (104, 104))
    for inset, fill in ((84, INK), (90, (232, 190, 120)), (99, INK), (104, scene)):
        m = Image.new("L", im.size)
        notched(ImageDraw.Draw(m), (inset, inset, 639 - inset, 799 - inset), 44, 255)
        im.paste(fill if inset == 104 else Image.new("RGB", im.size, fill), (0, 0), m)
    save(im, f"card_boat_{name}", 1)
frame("Special", 640, 800, (150, 92, 196), 160, 2)
frame("Equipment", 640, 800, (66, 138, 206), 150, 3)
frame("Menu", 640, 800, (240, 132, 52), 150, 4)
frame("Skip", 400, 400, (178, 70, 56), 0, 6, 34)

# more or less of something, on the event cards' band: white, the game tints it
im = Image.new("RGBA", (400, 400))
d = ImageDraw.Draw(im)
pts = [(200, 30), (360, 200), (265, 200), (265, 370), (135, 370), (135, 200), (40, 200)]
d.line(pts + pts[:2], fill=INK + (255,), width=52, joint="curve")
d.polygon(pts, fill=(255, 255, 255, 255))
save(im, "card_up", 0.5)
save(im.rotate(180), "card_down", 0.5)
m = Image.new("L", (680, 840))  # the light behind the card you point at: the frame's shape, grown by 20
notched(ImageDraw.Draw(m), (6, 6, 673, 833), 44, 255)
m = m.filter(ImageFilter.GaussianBlur(3))
save(Image.merge("RGBA", (Image.new("L", m.size, 255),) * 3 + (m,)), "card_glow", 1)
