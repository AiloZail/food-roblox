# Star icons for the HUD mock (gold / empty), ink outline like the kit's icons_ink. Usage: python make_star.py <outdir>
import math, sys
from PIL import Image, ImageDraw
out = sys.argv[1]
def star(fill_top, fill_bot, path):
    S = 512; im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    pts = []
    for i in range(10):
        r = 230 if i % 2 == 0 else 105
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((256 + r * math.cos(a), 270 + r * math.sin(a)))
    # vertical gradient fill through a mask
    mask = Image.new("L", (S, S), 0); ImageDraw.Draw(mask).polygon(pts, fill=255)
    grad = Image.new("RGBA", (S, S))
    gd = ImageDraw.Draw(grad)
    for y in range(S):
        t = y / S
        gd.line([(0, y), (S, y)], fill=tuple(int(fill_top[k] * (1 - t) + fill_bot[k] * t) for k in range(3)) + (255,))
    im.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(im)
    d.line(pts + [pts[0]], fill=(25, 20, 30, 255), width=22, joint="curve")
    # glossy highlight
    d.ellipse((170, 120, 260, 170), fill=(255, 255, 255, 110))
    im.save(path)
star((255, 236, 90), (255, 150, 0), f"{out}/v6_star_ink.png")
star((120, 120, 135), (70, 70, 85), f"{out}/v6_star_empty_ink.png")
print("ok")
