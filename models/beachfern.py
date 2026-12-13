# เฟิร์น — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'BeachFern'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.fern_bones()
PREVIEW = dict(target=(0, 0, 0.5), ortho=3.2, pitch=16, shots=[])


def build(K):
    B.build_fern(K)


CLIPS = B.sway_clips(['fern%d' % i for i in range(len(B.FERN))], amp=4.0, fronds=[y for y, _ in B.FERN])
