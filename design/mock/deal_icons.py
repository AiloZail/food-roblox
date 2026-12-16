"""Pictures for the deals on the morning stall (prompt 53, user picked A+B 2026-12-16): the red paper tag that hangs on
the sign's corner (tag_Sale, tag_Gift) and the coloured chalk drawn on the board (chalk_burst behind the price,
chalk_gift beside the picture). Writes assets/icons and the newest Studio's KruaIcons.

usage: python design/mock/deal_icons.py
"""
import math
import os
import shutil

from PIL import Image, ImageDraw

from chalk_icons import chalk
from make_icons import OUT, newest_studio_content

S = 512
INK = (52, 32, 22, 255)
RED, RED_DARK = (214, 56, 46, 255), (160, 36, 30, 255)
WHITE = (255, 250, 238, 255)
GREEN = (70, 170, 80, 255)


def save(im: Image.Image, name: str):
    path = os.path.join(OUT, f"{name}.png")
    im.save(path)
    dest = newest_studio_content()
    if dest:
        shutil.copy(path, os.path.join(dest, "textures", "KruaIcons"))


def tag(mark):
    """A red paper price tag, point to the upper left where its string hole is, `mark` drawn white on it."""
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    body = [(150, 40), (470, 40), (470, 470), (150, 470), (40, 255)]
    d.polygon(body, fill=INK)
    inset = [(162, 62), (448, 62), (448, 448), (162, 448), (66, 255)]
    d.polygon(inset, fill=RED)
    d.polygon([(162, 400), (448, 400), (448, 448), (162, 448)], fill=RED_DARK)  # a fold of shade at the foot
    d.ellipse((108, 222, 166, 280), fill=INK)  # the string hole
    mark(d)
    return im


def arrow_down(d: ImageDraw.ImageDraw):
    for col, g in ((INK, 18), (WHITE, 0)):
        d.rectangle((268 - g, 110 - g, 352 + g, 270), fill=col)
        d.polygon([(206 - g * 1.4, 250 - g * 0.5), (414 + g * 1.4, 250 - g * 0.5), (310, 400 + g * 1.2)], fill=col)


def present(d: ImageDraw.ImageDraw, cx=310, cy=270, s=1.0, body=WHITE, ribbon=RED_DARK, ink=INK):
    def box(x0, y0, x1, y1, fill, g=14):
        d.rectangle((cx + (x0 - g) * s, cy + (y0 - g) * s, cx + (x1 + g) * s, cy + (y1 + g) * s), fill=ink)
        d.rectangle((cx + x0 * s, cy + y0 * s, cx + x1 * s, cy + y1 * s), fill=fill)

    # the bow: two loops over the lid
    for sx in (-1, 1):
        d.ellipse((cx + (sx * 46 - 44) * s, cy - 150 * s, cx + (sx * 46 + 44) * s, cy - 78 * s), fill=ink, width=0)
        d.ellipse((cx + (sx * 46 - 30) * s, cy - 136 * s, cx + (sx * 46 + 30) * s, cy - 92 * s), fill=ribbon)
    box(-110, -70, 110, -20, body)  # lid
    box(-92, -20, 92, 110, body)  # box
    d.rectangle((cx - 18 * s, cy - 70 * s, cx + 18 * s, cy + 110 * s), fill=ribbon)  # ribbon down the middle


def burst() -> Image.Image:
    """A red chalk star burst, an outline only, so the white chalk price stays readable inside it."""
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    pts = []
    for k in range(26):
        r = 236 if k % 2 == 0 else 176
        a = math.pi * 2 * k / 26 + 0.12
        pts.append((S / 2 + r * math.cos(a), S / 2 + r * 0.8 * math.sin(a)))
    d.line(pts + [pts[0]], fill=(226, 70, 60, 255), width=22, joint="curve")
    return chalk(im, 53)


def chalk_gift() -> Image.Image:
    """A green chalk present with a plus beside it: one more comes free."""
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    present(d, cx=300, cy=300, s=1.15, body=GREEN, ribbon=(240, 210, 90, 255))
    for col, g in ((INK, 12), (GREEN, 0)):
        d.rectangle((50 - g, 230 - g, 150 + g, 262 + g), fill=col)
        d.rectangle((84 - g, 196 - g, 116 + g, 296 + g), fill=col)
    return chalk(im, 54)


save(tag(arrow_down), "tag_Sale")
save(tag(lambda d: present(d, s=0.95)), "tag_Gift")
save(burst(), "chalk_burst")
save(chalk_gift(), "chalk_gift")
print("deal icons written")
