# shared sizes of the fresh market stall (freshmarket.py, prompt 61). Owned by the lead: part files read, never change.
# Units metres, Z up, front = -Y, slot 1 at -X. The game reads Top/SeaTop/GoodsAt in Layout.Market: keep them in step.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B
from tableware import disc, ring

TAU = math.tau
STUDS = B.STUDS
SLOT = 4 / STUDS            # one ingredient every 4 studs (Layout.Market.dz)
SLOTS, VEG = 13, 10         # slots 1-10 greens and dry goods, 11-13 seafood
X = SLOTS * SLOT / 2        # half length of the counter
H = 0.72                    # counter top
YF, YB = -0.36, 0.36        # counter front and back
SEA = -X + VEG * SLOT       # where the seafood table starts
BASKET_Y = -0.13            # each veg slot's woven basket: centre y; its floor top H + 0.03 = Layout.Market.Top
GOODS_DX = -0.6 / STUDS     # the goods sit this far along x from the slot middle (Layout.Market.GoodsAt z, mirrored)
SEA_TOP = H + 0.115         # ice surface in the trays = Layout.Market.SeaTop
CARD_DX = 1.2 / STUDS       # price card stands this far +x of the slot middle, at y -0.27: keep it clear
ROOF = (1.8, 2.08, -0.7, 0.62)   # zf, zb, yf, yb: roof front and back edge


def z_at(y):
    zf, zb, yf, yb = ROOF
    return zf + (y - yf) * (zb - zf) / (yb - yf)


def slot_x(i):
    """middle of slot i (0-based) along x"""
    return -X + (i + 0.5) * SLOT


def crate(span, x, y, z, k, k2, w=0.42, d=0.3, h=0.24):
    """plastic market crate: coloured box with darker slats on the long faces"""
    span(y - d / 2, y + d / 2, x - w / 2, x + w / 2, z, z + h, k, 'root')
    for i in range(3):
        zz = z + 0.05 + i * 0.065
        span(y - d / 2 - 0.012, y + d / 2 + 0.012, x - w / 2 + 0.04, x + w / 2 - 0.04, zz, zz + 0.03, k2, 'root')

