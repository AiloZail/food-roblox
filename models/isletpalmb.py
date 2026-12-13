# มะพร้าวต้นเดียวกับพืชใบใหญ่ — builder in islands.py (ref: design/refs/land/O2-C.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletPalmB'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.islet_bones(B.ISL_B, B.LEAF_B)
PREVIEW = dict(target=(0, 0, 3.2), ortho=9.5, pitch=20, shots=[])


def build(K):
    B.build_islet_b(K)


CLIPS = B.islet_clips(B.ISL_B, B.LEAF_B)
