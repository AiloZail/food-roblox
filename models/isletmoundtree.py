# พุ่มไม้กับต้นไม้ใบใหญ่ — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletMoundTree'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.TREE_BONES
PREVIEW = dict(target=(0, 0, 1.3), ortho=5, pitch=20, shots=[])


def build(K):
    B.build_mound_tree(K)


CLIPS = B.J.sway_clips(['tree'], amp=1.5)
