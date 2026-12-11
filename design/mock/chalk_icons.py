"""Chalk-drawn versions of the icons, for the standing chalkboards (GDD 4; user 2026-12-11 asked for coloured chalk
drawings like design/refs/ui/sign-B.jpg). Reads assets/icons/item_*.png and act_*.png (from make_icons.py) and
writes chalk_<same name>.png next to them, then copies them into the newest Studio's content/textures/KruaIcons/.
Re-run after make_icons.py and after every Studio update.

usage: python design/mock/chalk_icons.py
"""
import glob
import os
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from make_icons import OUT, newest_studio_content

LINE = np.array([240, 236, 224], dtype=np.float32)  # white chalk for the outline
LINE_PX = 3  # the 8 px ink outline of make_icons becomes a thinner chalk line
SAT, LIFT = 1.35, 0.45  # chalk colours: more saturated, and lifted so they read on the dark green board
GRAIN = (0.6, 1.0)  # alpha range of the chalk dust
FILL = 0.85  # colour areas are rubbed in a little lighter than the lines


def chalk(src: Image.Image, seed: int) -> Image.Image:
    src = src.convert("RGBA")
    rgba = np.asarray(src, dtype=np.float32)
    alpha = rgba[..., 3] / 255
    hsv = np.asarray(src.convert("RGB").convert("HSV"), dtype=np.float32) / 255
    hsv[..., 1] = np.clip(hsv[..., 1] * SAT, 0, 1)
    hsv[..., 2] = LIFT + (1 - LIFT) * hsv[..., 2]
    colour = np.asarray(
        Image.fromarray((hsv * 255).astype(np.uint8), "HSV").convert("RGB"), dtype=np.float32
    )
    lum = rgba[..., :3] @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    ink = Image.fromarray(((lum < 70) & (alpha > 0.5)).astype(np.uint8) * 255)
    # keep only the outer LINE_PX of the outline: the rest of the old ink goes, so the line is thin
    shape = Image.fromarray((alpha > 0.5).astype(np.uint8) * 255)
    inner = shape.filter(ImageFilter.MinFilter(LINE_PX * 2 + 1))
    line = (np.asarray(ink) > 0) & (np.asarray(inner) == 0)
    drop = (np.asarray(ink) > 0) & ~line
    out = np.where(line[..., None], LINE, colour)
    h, w = lum.shape
    rng = np.random.default_rng(seed)
    # dust: fine speckle times diagonal streaks, like chalk dragged across a board
    speckle = rng.uniform(*GRAIN, size=(h, w)).astype(np.float32)
    streak = Image.fromarray((rng.uniform(0, 255, size=(h // 6, w // 2))).astype(np.uint8)).resize((w, h))
    streak = np.asarray(streak.rotate(35, resample=Image.BILINEAR, fillcolor=128), dtype=np.float32) / 255
    dust = np.clip(speckle * (0.75 + 0.45 * streak), 0, 1)
    a = alpha * dust * np.where(line, 1.0, FILL) * np.where(drop, 0.0, 1.0)
    img = Image.fromarray(np.dstack([out, a * 255]).clip(0, 255).astype(np.uint8), "RGBA")
    return img.filter(ImageFilter.GaussianBlur(0.5))


DIGIT_FONT = r"C:\Windows\Fonts\segoeprb.ttf"  # Segoe Print Bold: a hand-written look; only rendered into PNGs


def digit(ch: str, seed: int) -> Image.Image:
    """One hand-written chalk digit, white with dust (chalk_digit_<n>.png)."""
    size = 160
    font = ImageFont.truetype(DIGIT_FONT, int(size * 0.9))
    im = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(im)
    box = d.textbbox((0, 0), ch, font=font)
    d.text(((size - box[2] - box[0]) / 2, (size - box[3] - box[1]) / 2), ch, font=font, fill=(*LINE.astype(int), 255))
    a = np.asarray(im, dtype=np.float32)[..., 3] / 255
    rng = np.random.default_rng(1000 + seed)
    dust = rng.uniform(0.45, 1.0, size=a.shape).astype(np.float32)
    out = np.dstack([np.broadcast_to(LINE, a.shape + (3,)), a * dust * 255])
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA").filter(ImageFilter.GaussianBlur(0.6))


def smudge(seed: int = 7) -> Image.Image:
    """Faint eraser smears for a chalkboard face (chalk_smudge.png), so a board is never clean and flat."""
    w, h = 512, 256
    rng = np.random.default_rng(seed)
    im = Image.new("L", (w, h))
    d = ImageDraw.Draw(im)
    for _ in range(14):  # broad wiped arcs
        x, y = rng.uniform(-60, w), rng.uniform(-40, h)
        d.ellipse((x, y, x + rng.uniform(120, 300), y + rng.uniform(30, 90)), fill=int(rng.uniform(20, 45)))
    im = im.filter(ImageFilter.GaussianBlur(14))
    a = np.asarray(im, dtype=np.float32) * rng.uniform(0.6, 1.0, size=(h, w))
    out = np.dstack([np.full((h, w, 3), 235, np.float32), a])
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")


# coloured chalk for doodles: sea blue, shell pink, sun yellow, starfish orange, white
DOODLE = {
    "blue": (120, 200, 235),
    "pink": (245, 160, 175),
    "yellow": (250, 225, 120),
    "orange": (250, 165, 95),
    "white": tuple(LINE.astype(int)),
}


def dusty(im: Image.Image, seed: int, blur: float = 0.8) -> Image.Image:
    """Rub a clean drawing into chalk: grainy alpha, slightly soft edges."""
    a = np.asarray(im, dtype=np.float32)
    rng = np.random.default_rng(seed)
    a[..., 3] *= rng.uniform(*GRAIN, size=a.shape[:2]).astype(np.float32)
    return Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA").filter(ImageFilter.GaussianBlur(blur))


def wave(d: ImageDraw.ImageDraw, x0: float, x1: float, y: float, amp: float, period: float, col, w: int) -> None:
    pts = [(x, y + amp * np.sin((x - x0) / period * 2 * np.pi)) for x in np.arange(x0, x1, 4)]
    d.line(pts, fill=col, width=w, joint="curve")


def star(d: ImageDraw.ImageDraw, cx: float, cy: float, r: float, col, w: int, rot: float = 0) -> None:
    pts = []
    for k in range(11):
        rr = r if k % 2 == 0 else r * 0.45
        t = rot + k * np.pi / 5 - np.pi / 2
        pts.append((cx + rr * np.cos(t), cy + rr * np.sin(t)))
    d.line(pts, fill=col, width=w, joint="curve")


def shell(d: ImageDraw.ImageDraw, cx: float, cy: float, r: float, col, w: int) -> None:
    """A scallop: fan of ribs over a small hinge."""
    d.arc((cx - r, cy - r, cx + r, cy + r), 200, 340, fill=col, width=w)
    for t in np.linspace(np.radians(205), np.radians(335), 6):
        d.line((cx, cy + r * 0.25, cx + r * np.cos(t), cy + r * np.sin(t)), fill=col, width=w)
    d.rectangle((cx - r * 0.18, cy + r * 0.2, cx + r * 0.18, cy + r * 0.38), outline=col, width=w)


def border(seed: int = 11) -> Image.Image:
    """Chalk doodles round a menu board's edge (chalk_border.png, 9 x 5.5 board): waves below, stars and shells,
    a dashed frame line. The middle stays empty for the dish pictures (user picked A, 2026-12-11)."""
    W, H = 1640, 1000
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(seed)
    C = {k: (*v, 255) for k, v in DOODLE.items()}
    # hand-drawn frame: dashes with wobble, inset from the wooden frame
    m = 46
    for (xa, ya, xb, yb) in ((m, m, W - m, m), (W - m, m, W - m, H - m), (W - m, H - m, m, H - m), (m, H - m, m, m)):
        n = int(np.hypot(xb - xa, yb - ya) // 46)
        for k in range(n):
            if k % 2:
                continue
            f0, f1 = k / n, (k + 1) / n
            j = rng.uniform(-4, 4, 4)
            d.line((xa + (xb - xa) * f0 + j[0], ya + (yb - ya) * f0 + j[1],
                    xa + (xb - xa) * f1 + j[2], ya + (yb - ya) * f1 + j[3]), fill=C["white"], width=7)
    # two waves along the bottom
    wave(d, 110, W - 110, H - 130, 16, 150, C["blue"], 10)
    wave(d, 170, W - 170, H - 95, 11, 110, C["blue"], 7)
    # shells in the bottom corners, starfish in the top corners
    shell(d, 140, H - 190, 62, C["pink"], 8)
    shell(d, W - 140, H - 190, 62, C["pink"], 8)
    star(d, 150, 160, 62, C["orange"], 9, 0.2)
    star(d, W - 150, 160, 62, C["orange"], 9, -0.25)
    # small twinkles along the top between the starfish
    for x in np.linspace(330, W - 330, 6):
        y = 105 + rng.uniform(-12, 12)
        r = rng.uniform(14, 22)
        d.line((x - r, y, x + r, y), fill=C["yellow"], width=6)
        d.line((x, y - r, x, y + r), fill=C["yellow"], width=6)
    return dusty(im, seed)


def swoosh(seed: int = 5) -> Image.Image:
    """A curved underline drawn under each dish (chalk_swoosh.png)."""
    W, H = 600, 120
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    pts = [(x, 40 + 30 * np.sin((x - 40) / 520 * np.pi) - 14 * (x / W)) for x in np.arange(40, 560, 4)]  # a smile, rising right
    d.line(pts, fill=(*DOODLE["yellow"], 255), width=16, joint="curve")
    d.line([(x, y + 22) for x, y in pts[20:-30]], fill=(*DOODLE["yellow"], 255), width=8, joint="curve")
    return dusty(im, seed, 1.0)


def main() -> None:
    names = sorted(glob.glob(os.path.join(OUT, "item_*.png")) + glob.glob(os.path.join(OUT, "act_*.png")))
    made = []
    for i, path in enumerate(names):
        name = "chalk_" + os.path.basename(path)
        chalk(Image.open(path), i).save(os.path.join(OUT, name))
        made.append(name)
    for n in range(10):
        name = f"chalk_digit_{n}.png"
        digit(str(n), n).save(os.path.join(OUT, name))
        made.append(name)
    smudge().save(os.path.join(OUT, "chalk_smudge.png"))
    made.append("chalk_smudge.png")
    border().save(os.path.join(OUT, "chalk_border.png"))
    swoosh().save(os.path.join(OUT, "chalk_swoosh.png"))
    made += ["chalk_border.png", "chalk_swoosh.png"]
    assert made and all(os.path.getsize(os.path.join(OUT, n)) > 0 for n in made)
    content = newest_studio_content()
    if content:
        dst = os.path.join(content, "textures", "KruaIcons")
        os.makedirs(dst, exist_ok=True)
        for n in made:
            shutil.copy(os.path.join(OUT, n), dst)
        print(f"{len(made)} chalk icons -> {OUT} and {dst}")
    else:
        print(f"{len(made)} chalk icons -> {OUT} (no Studio found, not copied)")


if __name__ == "__main__":
    main()
