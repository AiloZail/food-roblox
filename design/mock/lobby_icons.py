"""Lobby / settings bill icons, cut from the approved sheet design/refs/ui/lobby/68-lobby-icons.png (user 2026-12-18
"ใช้ชุดนี้"). The cream paper is flooded out (as receipt_icons.py). Writes assets/icons/lobby_*.png and the newest
Studio's KruaIcons.

usage: python design/mock/lobby_icons.py
"""
import os
import shutil

from PIL import Image, ImageDraw, ImageFilter

from make_icons import OUT, R, newest_studio_content

SHEET = R("design", "refs", "ui", "lobby", "68-lobby-icons.png")
# 4 x 3 grid in the 1344x756 sheet
NAMES = ["Gear", "Mouse", "CameraBob", "Music", "Sfx", "Graphics", "Seat", "Person", "Minus", "Plus", "Crown", "Cross"]
COLS = [(100, 310), (400, 640), (720, 950), (1040, 1260)]
ROWS = [(60, 260), (300, 480), (520, 700)]
# paper shut inside an icon (the gear's hole, the gaps between bench legs), sheet coords
HOLES = [(205, 150), (759, 445), (899, 428), (1074, 458), (1214, 432)]
TOL = 34
MARK = (255, 0, 255)


def cut(box: tuple[int, int, int, int]) -> Image.Image:
    x0, y0, x1, y1 = box
    rgba = Image.open(SHEET).convert("RGBA").crop(box)
    w, h = rgba.size
    seeds = [(x, 0) for x in range(0, w, 4)] + [(x, h - 1) for x in range(0, w, 4)]
    seeds += [(0, y) for y in range(0, h, 4)] + [(w - 1, y) for y in range(0, h, 4)]
    seeds += [(x - x0, y - y0) for x, y in HOLES if x0 <= x < x1 and y0 <= y < y1]
    for s in seeds:
        if rgba.getpixel(s)[:3] != MARK:
            ImageDraw.floodfill(rgba, s, MARK + (255,), thresh=TOL)
    px = rgba.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][:3] == MARK:
                px[x, y] = (0, 0, 0, 0)
    rgba.putalpha(rgba.split()[3].filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8)))
    return rgba


def main() -> None:
    studio = newest_studio_content()
    for i, name in enumerate(NAMES):
        (x0, x1), (y0, y1) = COLS[i % 4], ROWS[i // 4]
        im = cut((x0, y0, x1, y1))
        im = im.crop(im.getbbox())
        path = os.path.join(OUT, f"lobby_{name}.png")
        im.save(path)
        if studio:
            dst = os.path.join(studio, "textures", "KruaIcons")
            os.makedirs(dst, exist_ok=True)
            shutil.copy(path, dst)
        print(name, im.size)


if __name__ == "__main__":
    main()
