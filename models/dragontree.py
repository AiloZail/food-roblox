# จันทน์ผา — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'DragonTree'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.dragon_bones()
PREVIEW = dict(target=(0, 0, 1.4), ortho=4.2, pitch=20, shots=[])


def build(K):
    B.build_dragon(K)


CLIPS = B.J.sway_clips(['headA', 'headB', 'headC'], amp=2.5)
