"""Moon badge for the clean HUD clock (Icons.Corner.Moon), cut from the Gemini picture design/refs/ui/clean/77-hud-moon.jpg.
White background becomes transparent, cropped to the drawing and sized like ev_sun.png.
Usage: python design/mock/hud_moon.py [out.png]   (default assets/icons/hud_Moon.png, also copied to the newest Studio's KruaIcons)
"""

import os
import shutil
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from make_icons import newest_studio_content

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "design" / "refs" / "ui" / "clean" / "77-hud-moon.jpg"
SIZE = 184  # same height as ev_sun.png


def main() -> None:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets" / "icons" / "hud_Moon.png"
    im = Image.open(SRC).convert("RGB")
    # background = near-white region connected to the border (the pale moon body is near-white too, so no plain key)
    dark = ImageChops.invert(im).convert("L")
    mask = dark.point(lambda v: 255 if v > 14 else 0)
    ImageDraw.floodfill(mask, (0, 0), 128)
    alpha = mask.point(lambda v: 0 if v == 128 else 255).filter(ImageFilter.GaussianBlur(1.5))
    rgba = im.copy()
    rgba.putalpha(alpha)
    rgba = rgba.crop(alpha.getbbox())
    w, h = rgba.size
    s = SIZE / max(w, h)
    rgba = rgba.resize((round(w * s), round(h * s)), Image.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    canvas.paste(rgba, ((SIZE - rgba.width) // 2, (SIZE - rgba.height) // 2))
    canvas.save(out)
    studio = newest_studio_content()
    if studio and len(sys.argv) == 1:  # only the real icon goes to Studio
        dst = os.path.join(studio, "textures", "KruaIcons")
        os.makedirs(dst, exist_ok=True)
        shutil.copy(out, dst)
        print("copied to", dst)
    print(out, canvas.size)


if __name__ == "__main__":
    main()
