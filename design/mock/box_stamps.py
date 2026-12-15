"""Ink stamps on the storeroom's boxes: row A of design/refs/kitchen/box-pictures-ABC.webp -> assets/icons/box_<item>.png.
Run make_icons.py after it: that copies assets/icons into Studio."""
import numpy as np
from PIL import Image

SRC = Image.open("design/refs/kitchen/box-pictures-ABC.webp").convert("RGB")
XS = [159, 302, 446, 588, 731, 874, 1017, 1160, 1300]
NAMES = ["Garlic", "Lemongrass", "Mushroom", "Chili", "Lime", "HolyBasil", "Milk", "Paste"]
W, SIZE = SRC.width / 1344, 512

for i, name in enumerate(NAMES):
    cut = SRC.crop([round(v * W) for v in (XS[i], 105, XS[i + 1], 240)])
    cut = cut.resize((cut.width * 4, cut.height * 4), Image.LANCZOS)
    g = np.asarray(cut.convert("L")).astype(float)
    paper, ink = np.percentile(g, 90), np.percentile(g, 2)
    t = np.clip(((paper - g) / (paper - ink) - 0.22) / 0.5, 0, 1)  # cardboard -> clear, ink -> solid, its edges crisp
    a = Image.fromarray((t * t * (3 - 2 * t) * 235).astype("uint8"))
    a = a.crop(a.point(lambda v: 255 * (v > 60)).getbbox())
    s = (SIZE - 16) / max(a.size)
    a = a.resize((round(a.width * s), round(a.height * s)), Image.LANCZOS)
    mask = Image.new("L", (SIZE, SIZE))
    mask.paste(a, ((SIZE - a.width) // 2, (SIZE - a.height) // 2))
    out = Image.new("RGBA", (SIZE, SIZE), (70, 40, 22, 0))
    out.putalpha(mask)
    out.save(f"assets/icons/box_{name}.png")
