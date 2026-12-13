# ถ้วยน้ำจิ้ม: builder in tableware.py (ref: design/refs/equipment/Q-tableware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableware as B

NAME = 'DipCup'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.DIP_BONES
PREVIEW = dict(target=(0, 0, 0.06), ortho=0.15, pitch=30, shots=[])


def build(K):
    B.build_dip_cup(K)


CLIPS = B.DIP_CLIPS
