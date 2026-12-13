# ช้อนส้อมไขว้: builder in tableware.py (ref: design/refs/equipment/Q-tableware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableware as B

NAME = 'Cutlery'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.CUTLERY_BONES
PREVIEW = dict(target=(0, 0, 0.06), ortho=0.3, pitch=30, shots=[])


def build(K):
    B.build_cutlery(K)


CLIPS = B.CUTLERY_CLIPS
