"""Order icon options A/B/C (user 2026-12-14: "รูปของการจดเมนูเราจะเปลี่ยนหน่อยอะมันไม่สวย").
The picture over a table whose guests want to order. Writes design/refs/ui/order-icon/order-{A,B,C}.png and a
side-by-side sheet with the current one. Nothing goes into the game until the owner picks.

usage: python design/mock/order_icon_options.py
"""
import os

from PIL import Image, ImageDraw

from icon_options import INK, R

ICONS = R("assets", "icons")
OUT = R("design", "refs", "ui", "order-icon")
DISHES = ["GrilledShrimp", "SaltCrustedSeaBass", "BasilSquidRice"]


def dish(key: str, size: int) -> Image.Image:
    return Image.open(os.path.join(ICONS, f"item_{key}.png")).convert("RGBA").resize((size, size), Image.LANCZOS)


def bubble(size: int) -> Image.Image:
    """A: a speech bubble with one of our dishes in it, the guests saying what they want."""
    S = size * 4
    g = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(g)
    lw = S // 22
    d.polygon([(S * 0.24, S * 0.7), (S * 0.14, S * 0.92), (S * 0.42, S * 0.74)], fill=(255, 255, 255), outline=INK, width=lw)
    d.rounded_rectangle((S * 0.06, S * 0.08, S * 0.94, S * 0.76), radius=S * 0.2, fill=(255, 255, 255), outline=INK, width=lw)
    d.polygon([(S * 0.25, S * 0.68), (S * 0.18, S * 0.86), (S * 0.4, S * 0.7)], fill=(255, 255, 255))
    g.alpha_composite(dish("GrilledShrimp", int(S * 0.56)), (int(S * 0.22), int(S * 0.13)))
    return g.resize((size, size), Image.LANCZOS)


def menu(size: int) -> Image.Image:
    """B: the shop's menu card held open, our three dishes on it (pictures, no words)."""
    S = size * 4
    g = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(g)
    lw = S // 22
    d.polygon([(S * 0.5, S * 0.14), (S * 0.06, S * 0.08), (S * 0.06, S * 0.9), (S * 0.5, S * 0.96)], fill=(255, 248, 225), outline=INK, width=lw)
    d.polygon([(S * 0.5, S * 0.14), (S * 0.94, S * 0.08), (S * 0.94, S * 0.9), (S * 0.5, S * 0.96)], fill=(255, 248, 225), outline=INK, width=lw)
    d.line((S * 0.5, S * 0.14, S * 0.5, S * 0.96), fill=(235, 80, 70), width=lw * 2)
    big = dish(DISHES[0], int(S * 0.4))
    g.alpha_composite(big, (int(S * 0.08), int(S * 0.3)))
    for k, key in enumerate(DISHES[1:]):
        g.alpha_composite(dish(key, int(S * 0.34)), (int(S * 0.55), int(S * (0.14 + k * 0.38))))
    return g.resize((size, size), Image.LANCZOS)


def hand(size: int) -> Image.Image:
    """C: a raised hand waving the waiter over, with two wave lines."""
    S = size * 4
    g = Image.new("RGBA", (S, S))
    lw = S // 22
    skin = (255, 205, 150)
    h = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(h)
    for k, (x, top) in enumerate([(0.3, 0.2), (0.42, 0.12), (0.54, 0.14), (0.66, 0.22)]):
        d.rounded_rectangle((S * x, S * top, S * (x + 0.11), S * 0.6), radius=S * 0.055, fill=skin, outline=INK, width=lw)
    d.rounded_rectangle((S * 0.28, S * 0.46, S * 0.78, S * 0.9), radius=S * 0.12, fill=skin, outline=INK, width=lw)
    d.rectangle((S * 0.3 + lw, S * 0.48, S * 0.76 - lw, S * 0.6), fill=skin)
    t = Image.new("RGBA", (S, S))  # the thumb, drawn over the palm edge so it joins
    ImageDraw.Draw(t).rounded_rectangle((S * 0.12, S * 0.58, S * 0.42, S * 0.7), radius=S * 0.06, fill=skin, outline=INK, width=lw)
    h.alpha_composite(t.rotate(-35, center=(S * 0.36, S * 0.68)))
    d.rectangle((S * 0.31, S * 0.62, S * 0.4, S * 0.74), fill=skin)
    g.alpha_composite(h.rotate(12, center=(S * 0.5, S * 0.7)))
    d = ImageDraw.Draw(g)
    for k in range(2):
        r = S * (0.12 + k * 0.08)
        d.arc((S * 0.84 - r, S * 0.24 - r, S * 0.84 + r, S * 0.24 + r), -70, 20, fill=(90, 170, 240), width=lw)
        d.arc((S * 0.12 - r, S * 0.24 - r, S * 0.12 + r, S * 0.24 + r), 160, 250, fill=(90, 170, 240), width=lw)
    return g.resize((size, size), Image.LANCZOS)


def card(icon: Image.Image, label_color=(245, 245, 240)) -> Image.Image:
    """Roughly the in-game paper tag: light card, dark outline, the icon in the middle, the patience bar under it."""
    W, H = 300, 360
    c = Image.new("RGBA", (W, H), (60, 45, 35, 255))
    d = ImageDraw.Draw(c)
    d.rounded_rectangle((20, 20, W - 20, 280), radius=22, fill=label_color, outline=INK, width=5)
    d.ellipse((36, 36, 52, 52), fill=INK)
    c.alpha_composite(icon.resize((200, 200), Image.LANCZOS), (50, 50))
    d.rounded_rectangle((40, 300, W - 40, 330), radius=15, fill=(40, 40, 40), outline=INK, width=3)
    d.rounded_rectangle((44, 304, W - 90, 326), radius=12, fill=(110, 220, 120))
    return c


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    opts = {"A": bubble, "B": menu, "C": hand}
    cards = [card(Image.open(os.path.join(ICONS, "act_Order.png")).convert("RGBA"))]
    for k, fn in opts.items():
        im = fn(128)
        im.save(os.path.join(OUT, f"order-{k}.png"))
        cards.append(card(im))
    sheet = Image.new("RGBA", (len(cards) * 300, 400), (30, 24, 20, 255))
    d = ImageDraw.Draw(sheet)
    for i, c in enumerate(cards):
        sheet.alpha_composite(c, (i * 300, 0))
        # tag under each card: a dot for the current one, 1-3 dots for A-C (no letters in the picture)
        for k in range(max(i, 1)):
            x = i * 300 + 150 + (k - (max(i, 1) - 1) / 2) * 24
            d.ellipse((x - 7, 368, x + 7, 382), fill=(255, 255, 255) if i else (120, 120, 120))
    sheet.convert("RGB").save(os.path.join(OUT, "order-compare.jpg"), quality=92)
    print("ok", OUT)


if __name__ == "__main__":
    main()
