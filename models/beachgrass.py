# หญ้าริมหาด — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'BeachGrass'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None)] + [(b, (0, 0, 0), (0, 0, 0.8), 'root') for b in B.GRASS_BONES]
PREVIEW = dict(target=(0, 0, 0.6), ortho=2.6, pitch=16, shots=[])


def build(K):
    B.build_grass(K)


CLIPS = B.sway_clips(B.GRASS_BONES, amp=5.0)
