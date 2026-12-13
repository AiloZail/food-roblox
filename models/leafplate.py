# จานวงรีรองใบตอง: builder in tableware.py (ref: design/refs/equipment/Q-tableware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableware as B

NAME = 'LeafPlate'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.LEAF_BONES
PREVIEW = dict(target=(0, 0, 0.06), ortho=0.4, pitch=30, shots=[])


def build(K):
    B.build_leaf_plate(K)


CLIPS = B.LEAF_CLIPS
