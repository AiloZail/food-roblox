# มีดปังตอ: builder in thaicookware.py (ref: design/refs/equipment/U-thai-cookware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicookware as B

NAME = 'Cleaver'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
BONES = B.CLEAVER_BONES
PREVIEW = dict(target=(0, 0, 0.12), ortho=0.8, pitch=25, shots=[])


def build(K):
    B.build_cleaver(K)


CLIPS = B.CLEAVER_CLIPS
