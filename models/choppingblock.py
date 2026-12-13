# เขียงไม้กลม: builder in thaicookware.py (ref: design/refs/equipment/U-thai-cookware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicookware as B

NAME = 'ChoppingBlock'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
BONES = B.BLOCK_BONES
PREVIEW = dict(target=(0, 0, 0.12), ortho=0.8, pitch=25, shots=[])


def build(K):
    B.build_chopping_block(K)


CLIPS = B.BLOCK_CLIPS
