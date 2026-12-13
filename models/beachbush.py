# พุ่มไม้ริมหาด — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'BeachBush'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None), ('base', (0, 0, 0), (0, 0, 0.3), 'root'), ('leaves', (0, 0, 0.3), (0, 0, 1.8), 'base')]
PREVIEW = dict(target=(0, 0, 1.0), ortho=4.5, pitch=16, shots=[])


def build(K):
    B.build_bush(K)


CLIPS = B.sway_clips(['leaves'], amp=1.5)
