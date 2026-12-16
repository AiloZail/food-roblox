"""Receipt (day summary) icons, cut from the approved sheet design/refs/ui/summary-ABC.webp, version 3 (user 2026-12-17).
The cream paper (and the purse's yellow highlight) is flooded out from the border. Writes assets/icons/rcpt_*.png and
the newest Studio's KruaIcons.

usage: python design/mock/receipt_icons.py
"""
import os
import shutil

from PIL import Image, ImageDraw, ImageFilter

from make_icons import OUT, R, newest_studio_content

SHEET = R("design", "refs", "ui", "summary-ABC.webp")
# boxes in the 1344x756 sheet, version 3 (top right)
BOXES = {
    "rcpt_Day": (1041, 126, 1079, 164),
    "rcpt_Plate": (1040, 168, 1082, 199),
    "rcpt_WalkOut": (1043, 201, 1084, 245),
    "rcpt_WalkIn": (1089, 201, 1129, 245),
    "rcpt_Coin": (1044, 248, 1077, 280),
    "rcpt_Purse": (1044, 289, 1079, 320),
    "rcpt_Chef": (1043, 328, 1079, 360),
    # the green studded buttons: version 3's tick, and the day 15 panel's keep going / new branch
    "rcpt_BtnDone": (1209, 386, 1303, 438),
    "rcpt_BtnKeep": (573, 659, 668, 718),
    "rcpt_BtnBranch": (677, 659, 772, 718),
}
SCALE = 4
TOL = 34


def cut(box: tuple[int, int, int, int]) -> Image.Image:
    im = Image.open(SHEET).convert("RGB").crop(box)
    im = im.resize((im.width * SCALE, im.height * SCALE), Image.LANCZOS)
    rgba = im.convert("RGBA")
    w, h = rgba.size
    seeds = [(x, 0) for x in range(0, w, 4)] + [(x, h - 1) for x in range(0, w, 4)]
    seeds += [(0, y) for y in range(0, h, 4)] + [(w - 1, y) for y in range(0, h, 4)]
    mark = (255, 0, 255)
    for s in seeds:
        if rgba.getpixel(s)[:3] != mark:
            ImageDraw.floodfill(rgba, s, mark + (255,), thresh=TOL)
    px = rgba.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][:3] == mark:
                px[x, y] = (0, 0, 0, 0)
    a = rgba.split()[3].filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    rgba.putalpha(a)
    return rgba


def main() -> None:
    studio = newest_studio_content()
    for name, box in BOXES.items():
        im = cut(box)
        path = os.path.join(OUT, f"{name}.png")
        im.save(path)
        if studio:
            dst = os.path.join(studio, "textures", "KruaIcons")
            os.makedirs(dst, exist_ok=True)
            shutil.copy(path, dst)
        print(name, im.size)


if __name__ == "__main__":
    main()
