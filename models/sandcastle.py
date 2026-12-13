# ปราสาททราย — builder in beachdecor.py (ref: design/refs/land/P-beach-decor.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beachdecor as B

NAME = 'SandCastle'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = 2.6   # knee-to-waist high on a 5-stud player: ~4.3 studs tall (was 7.5)
BONES = B.CASTLE_BONES
PREVIEW = dict(target=(0, 0, 0.6), ortho=2.4, pitch=28, shots=[])


def build(K):
    B.build_castle(K)


CLIPS = B.CASTLE_CLIPS
