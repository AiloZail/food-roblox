# แผงตลาดสดตอนเช้า (Market_*): prompt 61 รอบ 2, ผู้ใช้ 2026-12-17 "เอาแบบ A+B ผสมๆกัน" (refs/ui/market-stall-123.webp)
# From 2: wooden posts under a tin roof, stepped wooden crate shelves, a bar of hanging bags, steel seafood table with
# blue trays of ice, ice bucket. From 1: one long counter, blue sheet over the front, string of bulbs, hanging scale,
# plastic crates under the counter. The goods and price cards are NOT in the model: the game stands each ingredient's
# own stud model (Icons.ItemModel) on the counter, one slot every SLOT. Units metres, Z up, front = -Y, slot 1 at -X.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B
from tableware import disc, ring

NAME = 'FreshMarket'
STUDS, PALETTE, GLOW, GLASS = B.STUDS, B.PALETTE, B.GLOW, B.GLASS
BONES = B.BONES
PREVIEW = dict(target=(0, 0, 1.0), ortho=7.5, pitch=20, shots=[])
CLIPS = B.STATIC
from fm_common import *


def build(K):
    """one long stall in three parts, each its own file and its own random seed so one part's change never moves another"""
    import fm_veg, fm_sea, fm_frame
    for i, m in enumerate((fm_veg, fm_sea, fm_frame)):
        m.build(K, random.Random(61 + i))
