# ต้นหูกวางเล็ก — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'SeaAlmondSmall'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.almond_plan(False)[2]
PREVIEW = dict(target=(0, 0, 2.6), ortho=7, pitch=16, shots=[])


def build(K):
    B.build_almond(K, False)


CLIPS = B.almond_clips(False)
