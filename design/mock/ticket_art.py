"""Kitchen order tickets on a rope (prompt 33, user chose A 2026-12-14: "แบบ 1"), drawn to match
design/refs/ui/order-queue/33-queue-ABC-gemini.jpg column A: cream paper with torn top and bottom edges and a dark
ink edge, a light wooden clothes peg, a twisted rope that tiles sideways.

usage: python design/mock/ticket_art.py
writes assets/icons/ticket_paper.png, ticket_peg.png, ticket_rope.png and copies them into the newest Studio's
content/textures/KruaIcons (new file names show in Studio at once, a changed one only after a Studio restart)
"""
import os
import random
import shutil

from PIL import Image, ImageDraw, ImageFilter

from make_icons import newest_studio_content

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "icons")
INK = (66, 50, 38, 255)
PAPER = (242, 233, 208, 255)
SS = 2  # drawn at 2x, then halved: smooth edges


def torn(w: int, y: int, depth: int, rnd: random.Random, down: bool) -> list:
    """Jagged edge points left to right along y; teeth point outwards (down=True: below y)."""
    pts, x = [], 0
    while x < w:
        d = rnd.randint(depth // 2, depth)
        pts.append((x, y + (d if down else -d)))
        x += rnd.randint(depth, depth * 2)
        pts.append((min(x, w), y))
    return pts


def paper(w: int = 240, h: int = 300) -> Image.Image:
    rnd = random.Random(33)
    W, H, e, t = w * SS, h * SS, 14 * SS, 2 * SS
    top = torn(W - 2 * t, e + t, e // 2, rnd, False)
    bottom = torn(W - 2 * t, H - e - t, e, rnd, True)
    poly = [(x + t, y) for x, y in top] + [(x + t, y) for x, y in reversed(bottom)]
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon(poly, fill=INK)
    # paper inset by the ink thickness: shrink the mask
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).polygon(poly, fill=255)
    inner = mask.filter(ImageFilter.MinFilter(2 * t + 1))
    face = Image.new("RGBA", (W, H), PAPER)
    # soft tea stain near the edges so it reads as paper, not a flat card
    stain = Image.new("L", (W, H), 0)
    sd = ImageDraw.Draw(stain)
    for _ in range(6):
        cx, cy, r = rnd.randint(0, W), rnd.choice([rnd.randint(0, H // 4), rnd.randint(3 * H // 4, H)]), rnd.randint(W // 6, W // 3)
        sd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=40)
    stain = stain.filter(ImageFilter.GaussianBlur(20 * SS))
    face = Image.composite(Image.new("RGBA", (W, H), (214, 196, 160, 255)), face, stain)
    im.paste(face, (0, 0), inner)
    return im.resize((w, h), Image.LANCZOS)


def peg(w: int = 48, h: int = 112) -> Image.Image:
    W, H, t = w * SS, h * SS, 3 * SS
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    wood, dark = (214, 176, 124, 255), (170, 128, 84, 255)
    d.rounded_rectangle((0, 0, W - 1, H - 1), radius=6 * SS, fill=INK)
    d.rounded_rectangle((t, t, W - 1 - t, H - 1 - t), radius=5 * SS, fill=wood)
    d.line((W // 2, t, W // 2, H - t), fill=INK, width=t)  # the gap between the two halves
    for gx in (W // 4, 3 * W // 4):  # wood grain
        d.line((gx, 10 * SS, gx + SS * 2, H - 12 * SS), fill=dark, width=SS * 2)
    band = int(H * 0.42)  # the spring
    d.rectangle((t, band, W - 1 - t, band + 8 * SS), fill=(120, 112, 104, 255), outline=INK, width=SS * 2)
    return im.resize((w, h), Image.LANCZOS)


def rope(w: int = 64, h: int = 16) -> Image.Image:
    """Twisted rope, tiles left-right with no seam (stripe period divides the width)."""
    W, H = w * SS, h * SS
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, H - 1), fill=INK)
    d.rectangle((0, 2 * SS, W, H - 1 - 2 * SS), fill=(206, 176, 128, 255))
    period = W // 4
    for k in range(-1, 6):
        x = k * period
        d.polygon([(x, 2 * SS), (x + period // 2, 2 * SS), (x + period, H - 2 * SS), (x + period // 2, H - 2 * SS)], fill=(168, 134, 90, 255))
    d.rectangle((0, 3 * SS, W, 5 * SS), fill=(232, 208, 164, 255))  # highlight along the top
    return im.resize((w, h), Image.LANCZOS)


def main() -> None:
    made = {"ticket_paper": paper(), "ticket_peg": peg(), "ticket_rope": rope()}
    for name, im in made.items():
        im.save(os.path.join(OUT, f"{name}.png"))
    content = newest_studio_content()
    if content:
        dst = os.path.join(content, "textures", "KruaIcons")
        os.makedirs(dst, exist_ok=True)
        for name in made:
            shutil.copy2(os.path.join(OUT, f"{name}.png"), dst)
    print(f"{list(made)} -> {OUT}" + (f" and {dst}" if content else " (no Studio found)"))


if __name__ == "__main__":
    main()
