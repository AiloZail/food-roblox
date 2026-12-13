# ตู้กดน้ำ: builder in streetshop.py (ref: design/refs/equipment/W-street-restaurant.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import streetshop as B

NAME = 'WaterDispenser'
STUDS, PALETTE, GLOW = B.BIG, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.DISP_BONES
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.6, pitch=20, shots=[])


def build(K):
    B.build_water_dispenser(K)


CLIPS = B.DISP_CLIPS
SCALES = B.DISP_SCALES
