# ปรง — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'Cycad'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.cycad_bones()
PREVIEW = dict(target=(0, 0, 1.2), ortho=4.2, pitch=20, shots=[])


def build(K):
    B.build_cycad(K)


CLIPS = B.J.sway_clips(['fr%d' % i for i in range(len(B.CYCAD_FR))], amp=3.0, fronds=[y for y, _ in B.CYCAD_FR])
