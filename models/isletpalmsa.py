# กอมะพร้าวคู่บนเกาะทราย — builder in islands.py (ref: design/refs/land/O2-C.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletPalmsA'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.islet_bones(B.ISL_A, B.FERN_A)
PREVIEW = dict(target=(0, 0, 2.8), ortho=9, pitch=20, shots=[])


def build(K):
    B.build_islet_a(K)


CLIPS = B.islet_clips(B.ISL_A, B.FERN_A)
