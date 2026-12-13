# ไทรรากรัดหิน — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'BanyanRock'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.BANYAN_BONES
PREVIEW = dict(target=(0, 0, 0.6), ortho=6.5, pitch=20, shots=[])


def build(K):
    B.build_banyan(K)


CLIPS = B.J.sway_clips(['crown'], amp=1.2)
