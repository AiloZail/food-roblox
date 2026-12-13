# ต้นหูกวางใหญ่ — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'SeaAlmond'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.almond_plan(True)[2]
PREVIEW = dict(target=(0, 0, 3.2), ortho=9, pitch=16, shots=[])


def build(K):
    B.build_almond(K, True)


CLIPS = B.almond_clips(True)
