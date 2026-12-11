"""Icon-look options A/B/C for the no-text rule (GDD 4). Same 4 in-world prompts in three looks, drawn over a real
in-game screenshot. Icons are our own stud model renders (models/out/<M>/render/view_q34 + mask).
usage: python design/mock/icon_options.py  ->  design/refs/ui/icons-ABC.jpg
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
R = lambda *p: os.path.join(ROOT, *p)  # noqa: E731
FONT = "C:/Windows/Fonts/arialbd.ttf"
INK = (25, 20, 30, 255)


VIEW = {"Prawn": "view_side"}  # q34 hides the prawn's shape


def model_icon(name: str, size: int) -> Image.Image:
    v = VIEW.get(name, "view_q34")
    im = Image.open(R("models", "out", name, "render", f"{v}.png")).convert("RGBA")
    mask = Image.open(R("models", "out", name, "render", f"{v}_mask.png")).split()[3]
    im.putalpha(mask)
    im = im.crop(im.getbbox())
    s = size / max(im.size)
    im = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)
    out = Image.new("RGBA", (size, size))
    out.alpha_composite(im, ((size - im.width) // 2, (size - im.height) // 2))
    return out


def outline(icon: Image.Image, px: int, color) -> Image.Image:
    a = icon.split()[3].filter(ImageFilter.MaxFilter(px * 2 + 1))
    base = Image.new("RGBA", icon.size, color)
    base.putalpha(a)
    base.alpha_composite(icon)
    return base


def glyph(kind: str, size: int) -> Image.Image:
    """Action glyphs: buy (coin), take (arrow up), no (red X). Seat uses a guest model instead."""
    g = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(g)
    m = size * 0.1
    if kind == "buy":
        d.ellipse((m, m, size - m, size - m), fill=(255, 200, 40), outline=INK, width=max(3, size // 14))
        d.ellipse((m * 2.2, m * 2.2, size - m * 2.2, size - m * 2.2), outline=(200, 140, 20), width=max(2, size // 20))
    elif kind == "take":
        w = size * 0.18
        pts = [(size / 2, m), (size - m, size * 0.48), (size / 2 + w, size * 0.48), (size / 2 + w, size - m),
               (size / 2 - w, size - m), (size / 2 - w, size * 0.48), (m, size * 0.48)]
        d.polygon(pts, fill=(80, 220, 110), outline=INK, width=max(3, size // 14))
    elif kind == "no":
        d.ellipse((m, m, size - m, size - m), fill=(235, 60, 60), outline=INK, width=max(3, size // 14))
        k, t = size * 0.3, max(4, size // 9)
        d.line((k, k, size - k, size - k), fill="white", width=t)
        d.line((size - k, k, k, size - k), fill="white", width=t)
    return g


def burst(size: int, color=(255, 255, 255)) -> Image.Image:
    b = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(b)
    c = size / 2
    for k in range(12):
        a0 = k / 12 * 2 * math.pi
        a1 = a0 + math.pi / 12
        d.polygon([(c, c), (c + math.cos(a0) * c, c + math.sin(a0) * c), (c + math.cos(a1) * c, c + math.sin(a1) * c)], fill=color + (90,))
    d.ellipse((c * 0.45, c * 0.45, c * 1.55, c * 1.55), fill=color + (120,))
    return b.filter(ImageFilter.GaussianBlur(size / 40))


def studs(card: Image.Image, color, box) -> None:
    d = ImageDraw.Draw(card)
    x0, y0, x1, y1 = box
    step = 22
    hi = tuple(min(255, int(v * 1.18)) for v in color[:3])
    lo = tuple(int(v * 0.82) for v in color[:3])
    for y in range(int(y0) + 12, int(y1) - 8, step):
        for x in range(int(x0) + 12, int(x1) - 8, step):
            d.ellipse((x - 6, y - 5, x + 6, y + 7), fill=lo)
            d.ellipse((x - 6, y - 7, x + 6, y + 5), fill=hi)


def number(n: str, size: int) -> Image.Image:
    f = ImageFont.truetype(FONT, size)
    w = int(f.getlength(n)) + 12
    t = Image.new("RGBA", (w, size + 12))
    ImageDraw.Draw(t).text((6, 4), n, font=f, fill="white", stroke_width=max(3, size // 8), stroke_fill=INK)
    return t


# ---- the three looks: each returns one prompt widget for (action glyph, item icon, optional number) ----

def look_A(action: str, item: str, num: str | None, color) -> Image.Image:
    """A: vivid stud card, thick ink border, burst behind, ink-outlined icon (the kit's approved 'pop' recipe)."""
    W, H = 230, 170
    card = Image.new("RGBA", (W + 40, H + 40))
    d = ImageDraw.Draw(card)
    d.rounded_rectangle((20, 26, 20 + W, 26 + H), radius=24, fill=(0, 0, 0, 110))  # shadow
    d.rounded_rectangle((20, 20, 20 + W, 20 + H), radius=24, fill=color, outline=INK, width=7)
    studs(card, color, (30, 30, 10 + W, 10 + H))
    d.rounded_rectangle((20, 20, 20 + W, 20 + H), radius=24, outline=INK, width=7)
    card.alpha_composite(burst(170), (W - 115, 20))
    ic = outline(model_icon(item, 120), 5, INK)
    card.alpha_composite(ic, (W - 85, 45))
    gl = glyph(action, 66) if action != "seat" else outline(model_icon("CustTourist", 66), 3, INK)
    card.alpha_composite(gl, (38, 60))
    if num:
        t = number(num, 40)
        card.alpha_composite(t, (W + 20 - t.width, H - 18))
    return card


def look_B(action: str, item: str, num: str | None, color) -> Image.Image:
    """B: no frame. Icons float as stickers: thick white outline + thin ink + soft shadow."""
    W, H = 260, 200
    out = Image.new("RGBA", (W, H))
    ic = outline(outline(model_icon(item, 130), 7, (255, 255, 255, 255)), 2, INK)
    gl = glyph(action, 70) if action != "seat" else model_icon("CustTourist", 70)
    gl = outline(outline(gl, 5, (255, 255, 255, 255)), 2, INK)
    sh = Image.new("RGBA", (W, H))
    sh.alpha_composite(ic, (100, 10))
    sh.alpha_composite(gl, (20, 50))
    a = sh.split()[3].filter(ImageFilter.GaussianBlur(6)).point(lambda v: v * 0.5)
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    shadow.putalpha(a)
    out.alpha_composite(shadow, (4, 7))
    out.alpha_composite(sh)
    if num:
        t = number(num, 40)
        out.alpha_composite(t, (W - t.width - 6, 140))
    return out


def look_C(action: str, item: str, num: str | None, color) -> Image.Image:
    """C: white paper speech bubble with a tail, thin ink line, plain icons inside (matches the notice-board paper)."""
    W, H = 240, 150
    out = Image.new("RGBA", (W + 20, H + 50))
    d = ImageDraw.Draw(out)
    tail = [(W / 2 - 18, H), (W / 2 + 18, H), (W / 2, H + 34)]
    d.rounded_rectangle((10, 14, 10 + W, 14 + H), radius=40, fill=(0, 0, 0, 70))
    d.rounded_rectangle((10, 8, 10 + W, 8 + H), radius=40, fill=(252, 248, 236), outline=INK, width=4)
    d.polygon(tail, fill=(252, 248, 236))
    d.line([tail[0], tail[2], tail[1]], fill=INK, width=4)
    out.alpha_composite(model_icon(item, 110), (W - 115, 22))
    gl = glyph(action, 60) if action != "seat" else model_icon("CustTourist", 60)
    out.alpha_composite(gl, (62, 52))
    if num:
        f = ImageFont.truetype(FONT, 34)
        ImageDraw.Draw(out).text((W - 4, H - 6), num, font=f, fill=INK, anchor="rs")
    return out


PROMPTS = [  # (action, item model, number, card colour opposite the icon, position on the screenshot)
    ("buy", "SaltJar", "3", (70, 120, 235), (40, 300)),
    ("take", "Prawn", "2", (60, 170, 230), (330, 250)),
    ("seat", "ShopTable", None, (250, 190, 40), (600, 300)),
    ("no", "Fridge", None, (250, 200, 60), (800, 120)),
]


def panel(look, tag: str, line: str) -> Image.Image:
    bg = Image.open(R("models", "out", "game_shop_inside.jpg")).convert("RGBA")
    for action, item, num, color, pos in PROMPTS:
        w = look(action, item, num, color)
        s = 0.85
        w = w.resize((int(w.width * s), int(w.height * s)), Image.LANCZOS)
        bg.alpha_composite(w, pos)
    d = ImageDraw.Draw(bg)
    f = ImageFont.truetype("C:/Windows/Fonts/leelawdb.ttf", 34)
    d.rectangle((0, 0, bg.width, 56), fill=(0, 0, 0, 170))
    d.text((16, 8), f"{tag}  {line}", font=f, fill="white")
    return bg


def main() -> None:
    panels = [
        panel(look_A, "A", "การ์ด stud สีสด ขอบหมึกดำ แสงหลัง (สูตรเด่นของชุด Stud UI)"),
        panel(look_B, "B", "สติกเกอร์ลอย ขอบขาว ไม่มีกรอบ (โล่งที่สุด)"),
        panel(look_C, "C", "ฟองคำพูดกระดาษขาว (เข้าชุดกับกระดาษบนบอร์ด)"),
    ]
    W, H = panels[0].size
    sheet = Image.new("RGB", (W, H * 3 + 8 * 2), (20, 20, 20))
    for i, p in enumerate(panels):
        sheet.paste(p.convert("RGB"), (0, i * (H + 8)))
        p.convert("RGB").save(R("design", "refs", "ui", f"icons-{'ABC'[i]}.jpg"), quality=90)
    sheet.save(R("design", "refs", "ui", "icons-ABC.jpg"), quality=90)


if __name__ == "__main__":
    main()
