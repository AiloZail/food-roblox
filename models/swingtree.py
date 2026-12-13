# ชิงช้าใต้ต้นไม้ — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'SwingTree'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.SWING_BONES
PREVIEW = dict(target=(-0.3, 0, 2.2), ortho=5.6, pitch=20, shots=[])


def build(K):
    B.build_swing(K)


CLIPS = B.swing_clips()
