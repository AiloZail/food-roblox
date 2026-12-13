# กระต่ายขูดมะพร้าว: builder in thaicookware.py (ref: design/refs/equipment/U-thai-cookware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicookware as B

NAME = 'CoconutGrater'
STUDS, PALETTE, GLOW = B.BIG, B.PALETTE, B.GLOW
BONES = B.GRATER_BONES
PREVIEW = dict(target=(0, 0, 0.12), ortho=0.8, pitch=25, shots=[])


def build(K):
    B.build_coconut_grater(K)


CLIPS = B.GRATER_CLIPS
