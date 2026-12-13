# ชุดเครื่องปรุง 4 ถ้วย: builder in tableware.py (ref: design/refs/equipment/Q-tableware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableware as B

NAME = 'CondimentSet'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.COND_BONES
PREVIEW = dict(target=(0, 0, 0.06), ortho=0.35, pitch=30, shots=[])


def build(K):
    B.build_condiments(K)


CLIPS = B.COND_CLIPS
