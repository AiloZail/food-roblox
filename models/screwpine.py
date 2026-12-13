# เตยทะเล — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'ScrewPine'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.pine_bones()
PREVIEW = dict(target=(0, 0, 2.2), ortho=6, pitch=16, shots=[])


def build(K):
    B.build_pine(K)


CLIPS = B.pine_clips()
