# เกาะหญ้าและพุ่มเตี้ย — builder in islands.py (ref: design/refs/land/O2-C.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletGrass'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.islet_bones([], B.GRASS_C)
PREVIEW = dict(target=(0, 0, 0.4), ortho=6.5, pitch=20, shots=[])


def build(K):
    B.build_islet_c(K)


CLIPS = B.islet_clips([], B.GRASS_C)
