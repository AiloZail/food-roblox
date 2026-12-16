"""Draws the losing scene's pictures: btn_again, btn_skip, purse_empty -> assets/icons and the local Studio's KruaIcons.

usage: python design/mock/lose_icons.py
"""
import glob
import math
import os
import shutil

from PIL import Image, ImageDraw

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))

S = 1024
INK, CREAM = (52, 32, 22, 255), (255, 252, 240, 255)


def disc(r, fill, dy=0):
    d.ellipse((S / 2 - r, S / 2 - r + dy, S / 2 + r, S / 2 + r + dy), fill=fill)


def arrow(col, w, grow):
    """Most of a circle, its head turning back to the start."""
    r, cy = 185, S / 2 + 8
    d.arc((S / 2 - r - w / 2, cy - r - w / 2, S / 2 + r + w / 2, cy + r + w / 2), -55, 215, fill=col, width=w)
    a = math.radians(-55)
    x, y = S / 2 + r * math.cos(a), cy + r * math.sin(a)
    n, t = (math.cos(a), math.sin(a)), (math.sin(a), -math.cos(a))
    h, k, b = 150 + grow * 1.4, 120 + grow, 10 + grow * 0.6
    d.polygon([(x + t[0] * h, y + t[1] * h),
               (x + n[0] * k - t[0] * b, y + n[1] * k - t[1] * b),
               (x - n[0] * k - t[0] * b, y - n[1] * k - t[1] * b)], fill=col)


def base():
    """The round green wooden button."""
    global im, d
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    disc(490, INK)
    disc(462, (206, 154, 100, 255))
    disc(400, INK)
    disc(376, (52, 120, 52, 255))
    disc(366, (96, 178, 80, 255), -10)


def save(name):
    path = f"assets/icons/{name}.png"
    im.resize((512, 512), Image.LANCZOS).save(path)
    for v in glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\textures\KruaIcons")):
        shutil.copy(path, v)


base()
arrow(INK, 132, 30)
arrow(CREAM, 80, 0)
save("btn_again")

base()
for fill, w in ((INK, 56), (CREAM, 0)):  # two triangles: go on
    for x in (330, 540):
        tri = [(x, 340), (x + 190, 512), (x, 684)]
        d.polygon(tri, fill=fill)
        if w:
            d.line(tri + tri[:2], fill=fill, width=w, joint="curve")
save("btn_skip")

# a purse hanging open with nothing in it: the same ink as face_angry on the red token
im = Image.new("RGBA", (S, S))
d = ImageDraw.Draw(im)
W = 56
d.rounded_rectangle((190, 390, 834, 850), radius=190, fill=(150, 96, 60, 255), outline=INK, width=W)
d.ellipse((190, 270, 834, 520), fill=(70, 40, 30, 255), outline=INK, width=W)  # the empty inside
d.arc((190, 270, 834, 520), 0, 360, fill=(240, 196, 70, 255), width=26)
for x in (470, 554):
    d.ellipse((x - 52, 170, x + 52, 274), fill=(240, 196, 70, 255), outline=INK, width=22)
d.line((440, 640, 584, 784), fill=INK, width=W)
d.line((584, 640, 440, 784), fill=INK, width=W)
im = im.crop((132, 130, 892, 890))  # fills the token
save("purse_empty")
