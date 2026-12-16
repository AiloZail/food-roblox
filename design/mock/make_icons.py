"""Icon images for the look-A prompt cards (GDD 4, owner picked A, no letters anywhere).
Writes assets/icons/*.png (committed) and copies them into the newest Studio's content/textures/KruaIcons/ so
rbxasset://textures/KruaIcons/<name>.png works in Studio without uploading (owner: preview locally first).
Re-run after every Studio update (a new version folder has no KruaIcons).

usage: python design/mock/make_icons.py
"""
import glob
import os
import shutil

from PIL import Image, ImageDraw

from icon_options import INK, R, burst, glyph, model_icon, outline

KIT = R("design", "stud-ui", "stud-ui", "assets", "icons_ink")
OUT = R("assets", "icons")

# game key (Names.luau / prompt attribute Item) -> stud model in models/out
ITEMS = {
    "Shrimp": "Prawn", "SeaBass": "Snapper", "Squid": "Squid",
    "HolyBasil": "BasilBunch", "Chili": "ChiliPile", "Lime": "Limes", "Rice": "RiceSack", "Salt": "SaltJar",
    "GrilledShrimp": "GrilledPrawns", "SaltCrustedSeaBass": "SaltFish", "BasilSquid": "BasilDish", "SteamedRice": "RicePlate", "RiceCooker": "RiceCooker",
    "CharcoalGrill": "Grill", "Wok": "WokStove", "WokBurner": "WokStove", "CharcoalGrillExtra": "LongGrill",
    "RiceCookerBig": "BigRiceCooker", "Tray": "Trays", "PlateSet": "PlateStack", "DoorBell": "CounterBell", "SharpKnife": "ChefKnife",
    "FridgeByStove": "SideFridge", "OxygenTank": "ScubaTank", "Bag": "CatchBag", "BoatHold": "LongtailBoat",
    "Fins": "Fins", "ShopLevel": "Shop5FullK",
    "Garlic": "GarlicPile", "Lemongrass": "IconLemongrass", "Mushroom": "IconMushroom", "Milk": "IconMilk", "Paste": "IconPaste",
    "Pot": "AluPot", "TomYumGoong": "TomYumDish",
    "Table": "ShopTable", "Boat": "LongtailBoat", "Buoy": "Buoy", "Guest": "CustTourist",
}


def kit(name: str, size: int) -> Image.Image:
    return Image.open(os.path.join(KIT, f"{name}_ink.png")).convert("RGBA").resize((size, size), Image.LANCZOS)


def arrows(size: int, down: bool = False) -> Image.Image:
    g = glyph("take", size)
    return g.rotate(180) if down else g


def move(size: int) -> Image.Image:
    """Arrange: four arrows out from the middle."""
    S = size * 4
    g = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(g)
    c, a, w, lw = S / 2, S * 0.42, S * 0.09, S // 22
    for k in range(4):
        pts = [(c - w, c), (c - w, c - a + S * 0.16), (c - w * 2.2, c - a + S * 0.16), (c, c - a),
               (c + w * 2.2, c - a + S * 0.16), (c + w, c - a + S * 0.16), (c + w, c)]
        layer = Image.new("RGBA", (S, S))
        ImageDraw.Draw(layer).polygon(pts, fill=(170, 110, 240), outline=INK, width=lw)
        g.alpha_composite(layer.rotate(90 * k))
    d.ellipse((c - w * 1.6, c - w * 1.6, c + w * 1.6, c + w * 1.6), fill=(170, 110, 240), outline=INK, width=lw)
    return g.resize((size, size), Image.LANCZOS)


def trash(size: int) -> Image.Image:
    S = size * 4
    g = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(g)
    lw = S // 22
    d.rounded_rectangle((S * 0.22, S * 0.3, S * 0.78, S * 0.92), radius=S * 0.06, fill=(150, 160, 170), outline=INK, width=lw)
    d.rounded_rectangle((S * 0.14, S * 0.18, S * 0.86, S * 0.3), radius=S * 0.04, fill=(120, 130, 140), outline=INK, width=lw)
    d.rounded_rectangle((S * 0.4, S * 0.08, S * 0.6, S * 0.2), radius=S * 0.04, outline=INK, width=lw)
    for x in (0.37, 0.5, 0.63):
        d.line((S * x, S * 0.42, S * x, S * 0.8), fill=INK, width=lw)
    return g.resize((size, size), Image.LANCZOS)


def notepad(size: int) -> Image.Image:
    """Take an order: a small order pad with scribble lines (lines, no letters) and a pencil."""
    S = size * 4
    g = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(g)
    lw = S // 22
    d.rounded_rectangle((S * 0.16, S * 0.12, S * 0.7, S * 0.9), radius=S * 0.05, fill=(255, 252, 235), outline=INK, width=lw)
    d.rectangle((S * 0.16, S * 0.12, S * 0.7, S * 0.24), fill=(235, 80, 70), outline=INK, width=lw)
    for y in (0.38, 0.52, 0.66, 0.8):
        d.line((S * 0.26, S * y, S * (0.6 if y < 0.8 else 0.45), S * y), fill=(120, 140, 170), width=lw)
    pencil = Image.new("RGBA", (S, S))
    p = ImageDraw.Draw(pencil)
    p.rectangle((S * 0.47, S * 0.1, S * 0.6, S * 0.62), fill=(255, 200, 50), outline=INK, width=lw)
    p.polygon([(S * 0.47, S * 0.62), (S * 0.6, S * 0.62), (S * 0.535, S * 0.78)], fill=(240, 200, 150), outline=INK)
    g.alpha_composite(pencil.rotate(-30, center=(S * 0.53, S * 0.45), translate=(S * 0.18, 0)))
    return g.resize((size, size), Image.LANCZOS)


def order(size: int) -> Image.Image:
    """The spoon-and-fork the owner picked (prompt 31, cut by order_icon_cut.py); the notepad until then."""
    # shortcut: if several options were cut the last letter wins, delete the unpicked cuts
    cut = sorted(glob.glob(R("design", "refs", "ui", "order-icon", "31-icon-?-cut.png")))
    return Image.open(cut[-1]).convert("RGBA").resize((size, size), Image.LANCZOS) if cut else notepad(size)


ACTIONS = {
    "Buy": lambda s: glyph("buy", s),
    "Take": lambda s: arrows(s),
    "Put": lambda s: arrows(s, down=True),
    "No": lambda s: glyph("no", s),
    "Seat": lambda s: outline(model_icon("CustTourist", s), 3, INK),
    "Order": order,
    "Ready": lambda s: kit("check", s),
    "Wait": lambda s: kit("stopwatch", s),
    "Harvest": lambda s: kit("basket", s),
    "Water": lambda s: outline(model_icon("WateringCan", s), 3, INK),
    "Plant": lambda s: outline(model_icon("Basil1", s), 3, INK),
    "Arrange": move,
    "Trash": trash,
}


def studs_tile(size: int = 64) -> Image.Image:
    """One white stud with shading; the card tints it with ImageColor3 and tiles it."""
    S = size * 4
    t = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(t)
    r = S * 0.28
    c = S / 2
    d.ellipse((c - r, c - r + S * 0.05, c + r, c + r + S * 0.05), fill=(0, 0, 0, 70))
    d.ellipse((c - r, c - r, c + r, c + r), fill=(255, 255, 255, 120))
    d.ellipse((c - r * 0.75, c - r * 0.85, c + r * 0.55, c + r * 0.3), fill=(255, 255, 255, 90))
    return t.resize((size, size), Image.LANCZOS)


def newest_studio_content() -> str | None:
    vers = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe"))
    if not vers:
        return None
    return os.path.join(os.path.dirname(max(vers, key=os.path.getmtime)), "content")


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    made = []

    def save(im: Image.Image, name: str) -> None:
        im.save(os.path.join(OUT, f"{name}.png"))
        made.append(name)

    for key, model in ITEMS.items():
        save(outline(model_icon(model, 240), 8, INK), f"item_{key}")
    save(kit("trophy", 240), "item_Critic")  # the day-15 critic
    save(glyph("buy", 240), "item_Coin")  # money, for "not enough money"
    for key, fn in ACTIONS.items():
        save(fn(128), f"act_{key}")
    save(burst(256), "burst")
    save(studs_tile(), "studs")
    assert len(made) == len(set(made)) and all(os.path.getsize(os.path.join(OUT, f"{n}.png")) > 0 for n in made)

    content = newest_studio_content()
    if content:
        dst = os.path.join(content, "textures", "KruaIcons")
        shutil.rmtree(dst, ignore_errors=True)
        shutil.copytree(OUT, dst)
        print(f"{len(made)} icons -> {OUT} and {dst}")
    else:
        print(f"{len(made)} icons -> {OUT} (no Studio found, not copied)")


if __name__ == "__main__":
    main()
