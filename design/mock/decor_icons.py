"""Price-card pictures for the 18 shop decorations (prompt 57, user picked A 2026-12-16): each piece cut from the approved
concept sheet design/refs/shop/decor-ABC.webp, as a sticker with a cream rim and a thick dark outline. Replace with
model renders (make_icons.py) once the stud models exist. Writes assets/icons/item_Decor*.png and the newest Studio's
KruaIcons, plus a contact sheet in the scratch dir given as argv[1] (optional).

usage: python design/mock/decor_icons.py [contact_sheet.png]
"""
import os
import shutil
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from make_icons import OUT, R, newest_studio_content

SHEET = R("design", "refs", "shop", "decor-ABC.webp")
# rows and columns of the sheet, in the order of prompt 52 / GameConfig.Decor.Items
NAMES = [
    ["CoconutPalm", "GlassFloats", "OarNet", "ShellJar", "RopeLantern", "Longtail"],
    ["Frangipani", "FishMobile", "TeakPanel", "OrchidVase", "WaterJar", "Bench"],
    ["BirdOfParadise", "OrchidBasket", "FernWall", "Cactus", "LotusBowl", "Arch"],
]
SIZE = 240  # like the other item_ icons
BG_TOL = 22  # how far from the sheet's grey still counts as background
RIM, LINE = 9, 6  # sticker rim and dark outline, px at SIZE
CREAM, INK = (255, 250, 238, 255), (52, 32, 22, 255)


def bands(profile: list[int], n: int, gap: int) -> list[tuple[int, int]]:
    """The n widest runs of non-empty lines in a projection, separated by at least `gap` empty lines."""
    runs, start, empty = [], None, 0
    for i, v in enumerate(profile + [0] * gap):
        if v:
            if start is None:
                start = i
            empty, end = 0, i
        elif start is not None:
            empty += 1
            if empty >= gap:
                runs.append((start, end + 1))
                start = None
    runs.sort(key=lambda r: r[1] - r[0], reverse=True)
    assert len(runs) >= n, f"found {len(runs)} pieces, want {n}"
    return sorted(runs[:n])


def sticker(piece: Image.Image) -> Image.Image:
    a = piece.getchannel("A")
    pad = RIM + LINE + 4
    side = SIZE - 2 * pad
    piece.thumbnail((side, side), Image.LANCZOS)
    a = piece.getchannel("A")
    out = Image.new("RGBA", (SIZE, SIZE))
    at = ((SIZE - piece.width) // 2, (SIZE - piece.height) // 2)
    mask = Image.new("L", (SIZE, SIZE))
    mask.paste(a, at)
    mask = mask.point(lambda v: 255 if v > 40 else 0)
    # blur then threshold grows the shape with round corners (a square MaxFilter left stepped ones)
    def grow(m: Image.Image, r: int) -> Image.Image:
        return m.filter(ImageFilter.GaussianBlur(r * 0.6)).point(lambda v: 255 if v > 12 else 0).filter(
            ImageFilter.GaussianBlur(0.8))

    # holes inside the shape (the arch's opening) get rim, not a dark ring: fill what the outside cannot reach
    outside = mask.copy()
    ImageDraw.floodfill(outside, (0, 0), 128)
    mask = outside.point(lambda v: 0 if v == 128 else 255)
    rim = grow(mask, RIM)
    line = grow(rim, LINE)
    out.paste(Image.new("RGBA", out.size, INK), (0, 0), line)
    out.paste(Image.new("RGBA", out.size, CREAM), (0, 0), rim)
    out.alpha_composite(piece, at)
    return out


def main():
    src = Image.open(SHEET).convert("RGB")
    bg = Image.new("RGB", src.size, src.getpixel((4, 4)))
    diff = ImageChops.difference(src, bg).convert("L").point(lambda v: 255 if v > BG_TOL else 0)
    diff = diff.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))  # drop speckle
    w, h = diff.size
    px = diff.load()
    rows = bands([sum(1 for x in range(w) if px[x, y]) for y in range(h)], 3, 12)
    icons = {}
    for (y0, y1), names in zip(rows, NAMES):
        cols = bands([sum(1 for y in range(y0, y1) if px[x, y]) for x in range(w)], 6, 12)
        for (x0, x1), name in zip(cols, names):
            box = (x0, y0, x1, y1)
            rgb = src.crop(box).convert("RGBA")
            m = diff.crop(box).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
            rgb.putalpha(m)
            icons[name] = sticker(rgb.crop(m.getbbox()))
    dest = newest_studio_content()
    for name, im in icons.items():
        path = os.path.join(OUT, f"item_Decor{name}.png")
        im.save(path)
        if dest:
            shutil.copy(path, os.path.join(dest, "textures", "KruaIcons"))
    print(f"{len(icons)} icons -> {OUT}" + (f" and {dest}" if dest else " (no Studio found)"))
    if len(sys.argv) > 1:
        sheet = Image.new("RGBA", (SIZE * 6, SIZE * 3), (245, 200, 60, 255))
        for r, names in enumerate(NAMES):
            for c, name in enumerate(names):
                sheet.alpha_composite(icons[name], (c * SIZE, r * SIZE))
        sheet.save(sys.argv[1])


if __name__ == "__main__":
    main()
