# Bubble + marine-snow particle textures for the sea mock. Usage: python make_particles.py <outdir>
import sys
from PIL import Image, ImageDraw, ImageFilter
out = sys.argv[1]
S = 128
b = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(b)
d.ellipse((8, 8, S - 8, S - 8), outline=(255, 255, 255, 230), width=7)
d.ellipse((30, 26, 54, 44), fill=(255, 255, 255, 200))  # highlight
b.filter(ImageFilter.GaussianBlur(1)).save(f"{out}/sea_bubble.png")
m = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); ImageDraw.Draw(m).ellipse((20, 20, 44, 44), fill=(255, 255, 255, 255))
m.filter(ImageFilter.GaussianBlur(6)).save(f"{out}/sea_mote.png")
print("ok")
