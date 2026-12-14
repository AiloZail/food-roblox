"""The wooden hanging sign every floating tag sits on (prompt 31 picture 2, user chose B 2026-12-14: "แบบ B").
Takes the middle third of the Gemini sheet, keys the magenta off with the Stud UI kit's key_flood.py (unchanged),
also clears the magenta enclosed by the rope loops (the flood cannot reach it), paints the plate and the "3" out of
the board (each plank row refilled with its own wood colour), then widens only the middle of the board so the
sign is 4:3 like Icons.Tag.Studs: the borders and ropes keep their shape.

usage: python design/mock/frame_wood_cut.py
writes assets/icons/frame_wood.png (+ Studio's KruaIcons), design/refs/ui/order-icon/31-frame-B-empty.png and
prints the inner board rect as fractions for Icons.Tag.Frame.Inner
"""
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SHEET = os.path.join(ROOT, "design", "refs", "ui", "order-icon", "31-frame-gemini.png")
KEY_FLOOD = os.path.join(ROOT, "design", "stud-ui", "stud-ui", "scripts", "key_flood.py")
OUT = os.path.join(ROOT, "assets", "icons", "frame_wood.png")
REF = os.path.join(ROOT, "design", "refs", "ui", "order-icon", "31-frame-B-empty.png")
STUDIO = os.path.join(
    os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "version-1c723b482cbb4ba4", "content", "textures",
    "KruaIcons",
)
W, H = 320, 240  # 4:3 like Icons.Tag.Studs

# in the 512x512 crop of option B (measured from the sheet): the board's inner planks and the two ropes
INNER = (80, 140, 431, 388)
ROPES = [(80, 50, 130, 170), (380, 50, 432, 170)]


def key(crop: Image.Image) -> np.ndarray:
    with tempfile.TemporaryDirectory() as tin, tempfile.TemporaryDirectory() as tout:
        crop.save(os.path.join(tin, "b.png"))
        subprocess.run([sys.executable, KEY_FLOOD, tin, tout, "0"], check=True)
        a = np.asarray(Image.open(os.path.join(tout, "b.png")).convert("RGBA")).astype(float)
    return a


def main():
    crop = Image.open(SHEET).convert("RGB").crop((512, 0, 1024, 512))
    src = np.asarray(crop).astype(float)
    # key_flood trims; key ourselves the same way instead so the crop coordinates above stay valid
    r, g, b = src[..., 0], src[..., 1], src[..., 2]
    mag = np.clip(np.minimum(r - g, b - g) / 255.0, 0, 1)  # 1 = pure magenta, 0 = nothing of it
    wood_like = (r - b > 25) | (np.abs(r - g) < 25) & (np.abs(g - b) < 25)  # browns, rope, greys/ink
    alpha = np.where(mag > 0.55, 0.0, 1.0)
    edge = (mag > 0.2) & (mag <= 0.55)
    alpha[edge] = 1 - (mag[edge] - 0.2) / 0.35
    out = src.copy()
    # unmix the magenta from soft edge pixels (c = a*fg + (1-a)*magenta)
    m = np.array([255.0, 0.0, 255.0])
    a3 = np.clip(alpha, 0.05, 1)[..., None]
    out = np.clip((out - (1 - a3) * m) / a3, 0, 255)
    out[alpha == 0] = 0

    # paint out the plate and the number: inside the inner rect, anything that is not plank-brown (and a halo for
    # its ink outline and drop shadow) gets its plank row's median wood colour
    x0, y0, x1, y1 = INNER
    reg = out[y0:y1, x0:x1]
    rr, gg, bb = reg[..., 0], reg[..., 1], reg[..., 2]
    plank = (rr - bb > 35) & (rr > 120) & (rr - gg > 8)
    obj = ~plank
    for rx0, ry0, rx1, ry1 in ROPES:  # the ropes hang into the board: keep them
        obj[max(ry0 - y0, 0) : max(ry1 - y0, 0), max(rx0 - x0, 0) : max(rx1 - x0, 0)] = False
    halo = np.asarray(Image.fromarray((obj * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(13))) > 0
    for rx0, ry0, rx1, ry1 in ROPES:
        halo[max(ry0 - y0, 0) : max(ry1 - y0, 0), max(rx0 - x0, 0) : max(rx1 - x0, 0)] = False
    # each row's colour comes only from thin clean strips at the board's left and right ends: a median over the
    # whole row picked up the plate's drop shadow and left a dark streak across the middle
    strips = np.concatenate([reg[:, 1:10], reg[:, -9:]], axis=1)
    fill = reg.copy()
    # every plank is repainted, not just where the plate was: a patch next to the untouched grain showed the plate's
    # ghost (user wants the frame clean). Only the ropes stay as drawn.
    keep = np.zeros(halo.shape, bool)
    for rx0, ry0, rx1, ry1 in ROPES:
        keep[max(ry0 - y0, 0) : max(ry1 - y0, 0), max(rx0 - x0, 0) : max(rx1 - x0, 0)] = True
    for y in range(reg.shape[0]):
        fill[y, ~keep[y]] = np.median(strips[y], axis=0)
    # the plank seams are horizontal; a vertical seam under the plate is just lost (fine for a flat cartoon board)
    out[y0:y1, x0:x1] = fill
    rgba = np.dstack([out, alpha * 255]).astype(np.uint8)
    img = Image.fromarray(rgba, "RGBA")
    bbox = img.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
    img = img.crop(bbox)
    bx, by = bbox[0], bbox[1]
    ix0, iy0, ix1, iy1 = x0 - bx, y0 - by, x1 - bx, y1 - by

    # widen only a middle band (between the ropes) to reach 4:3 at the board's height
    w, h = img.size
    target_w = round(h * W / H)
    cut0, cut1 = 200 - bx, 300 - bx  # between the ropes, crop coords 200..300
    if target_w > w:
        left, mid, right = img.crop((0, 0, cut0, h)), img.crop((cut0, 0, cut1, h)), img.crop((cut1, 0, w, h))
        mid = mid.resize((mid.width + target_w - w, h), Image.LANCZOS)
        wide = Image.new("RGBA", (target_w, h))
        wide.paste(left, (0, 0))
        wide.paste(mid, (cut0, 0))
        wide.paste(right, (cut0 + mid.width, 0))
        ix1 += target_w - w
        img, w = wide, target_w
    final = img.resize((W, H), Image.LANCZOS)
    inner = (ix0 / w, iy0 / h, ix1 / w, iy1 / h)

    a = np.asarray(final).astype(int)
    vis = a[..., 3] > 40
    pink = vis & (a[..., 0] > 180) & (a[..., 1] < 90) & (a[..., 2] > 180)
    assert pink.sum() == 0, f"{pink.sum()} magenta pixels left"
    final.save(OUT)
    final.save(REF)
    if os.path.isdir(STUDIO):
        shutil.copyfile(OUT, os.path.join(STUDIO, "frame_wood.png"))
    print("frame ->", OUT, final.size)
    print("Inner = {%.3f, %.3f, %.3f, %.3f}" % inner)


if __name__ == "__main__":
    main()
