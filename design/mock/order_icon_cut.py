"""Cut the chosen spoon-and-fork icon (prompt 31, picture 1) out of the Gemini sheet for act_Order.png.
The sheet is 3 options A/B/C left to right on flat #FF00FF. Takes one third (same grid crop as the kit's
slice.py, which is hard-wired to its 4x4 sheet), then runs the kit's key_flood.py on it unchanged:
flood-fill magenta from the border, unmix the edge, despill, trim, pad 1.06, square 128 px like act_*.png.
make_icons.py picks the result up for ACTIONS["Order"].

usage: python design/mock/order_icon_cut.py design/refs/ui/order-icon/31-icon-gemini.png B
writes design/refs/ui/order-icon/31-icon-<opt>-cut.png and 31-icon-<opt>-preview.png
"""
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
KEY_FLOOD = os.path.join(ROOT, "design", "stud-ui", "stud-ui", "scripts", "key_flood.py")
OUT = os.path.join(ROOT, "design", "refs", "ui", "order-icon")
SIZE = 128  # every act_*.png is 128x128


def cut(src: str, opt: str, out_dir: str = OUT) -> str:
    i = "ABC".index(opt)
    im = Image.open(src).convert("RGB")
    W, H = im.size
    with tempfile.TemporaryDirectory() as tin, tempfile.TemporaryDirectory() as tout:
        name = f"31-icon-{opt}-cut.png"
        im.crop((i * W // 3, 0, (i + 1) * W // 3, H)).save(os.path.join(tin, name))
        subprocess.run([sys.executable, KEY_FLOOD, tin, tout, str(SIZE)], check=True)
        icon = Image.open(os.path.join(tout, name)).convert("RGBA")
    a = np.asarray(icon).astype(int)
    a[a[..., 3] < 8] = 0  # near-clear edge pixels still carry pure magenta colour
    icon = Image.fromarray(a.astype(np.uint8), "RGBA")
    vis = a[..., 3] > 0
    pink = vis & (a[..., 0] > 200) & (a[..., 1] < 80) & (a[..., 2] > 200)
    assert icon.size == (SIZE, SIZE) and vis.any(), "cut came out empty"
    assert pink.sum() <= vis.sum() * 0.002, f"{pink.sum()} magenta pixels left in the icon"
    os.makedirs(out_dir, exist_ok=True)
    dst = os.path.join(out_dir, name)
    icon.save(dst)
    preview(icon).save(os.path.join(out_dir, f"31-icon-{opt}-preview.png"))
    return dst


def preview(icon: Image.Image) -> Image.Image:
    """40 px and 128 px over a light and a dark backdrop."""
    sheet = Image.new("RGBA", (2 * (40 + 128 + 48), 128 + 32))
    for k, bg in enumerate([(245, 238, 220, 255), (40, 44, 56, 255)]):
        x0 = k * (40 + 128 + 48)
        sheet.paste(bg, (x0, 0, x0 + 40 + 128 + 48, 128 + 32))
        sheet.alpha_composite(icon.resize((40, 40), Image.LANCZOS), (x0 + 16, 16 + 44))
        sheet.alpha_composite(icon, (x0 + 40 + 32, 16))
    return sheet


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2].upper() not in ("A", "B", "C"):
        sys.exit(__doc__)
    print("cut ->", cut(sys.argv[1], sys.argv[2].upper()))
