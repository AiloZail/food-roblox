"""Carved faces for the walkout tokens (cards-ABC.webp row A) -> assets/icons/face_{happy,angry}.png. Then run make_icons.py."""
from PIL import Image, ImageDraw

N = 1024
for name, ink in (("happy", (92, 56, 28, 255)), ("angry", (70, 16, 14, 255))):
    im = Image.new("RGBA", (N, N), ink[:3] + (0,))
    d = ImageDraw.Draw(im)
    for x in (330, 694):
        d.ellipse((x - 62, 300, x + 62, 470), fill=ink)
    if name == "happy":
        d.chord((230, 330, 794, 850), 8, 172, fill=ink)
    else:
        d.arc((290, 620, 734, 1000), 200, 340, fill=ink, width=64)
        d.line((210, 190, 420, 290), fill=ink, width=60)
        d.line((814, 190, 604, 290), fill=ink, width=60)
        for a, b in (((90, 90), (934, 934)), ((934, 90), (90, 934))):
            d.line((a, b), fill=(122, 12, 14, 235), width=84)
    im.resize((256, 256), Image.LANCZOS).save(f"assets/icons/face_{name}.png")
