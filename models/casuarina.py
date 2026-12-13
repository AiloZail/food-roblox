# สนทะเล — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'Casuarina'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = 4.5
BONES = B.cas_bones()
PREVIEW = dict(target=(0, 0, 4.0), ortho=9.5, pitch=20, shots=[])


def build(K):
    B.build_casuarina(K)


CLIPS = B.cas_clips()
