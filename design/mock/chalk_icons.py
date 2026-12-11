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
from PIL import Image, ImageFilter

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


def main() -> None:
    names = sorted(glob.glob(os.path.join(OUT, "item_*.png")) + glob.glob(os.path.join(OUT, "act_*.png")))
    made = []
    for i, path in enumerate(names):
        name = "chalk_" + os.path.basename(path)
        chalk(Image.open(path), i).save(os.path.join(OUT, name))
        made.append(name)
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
