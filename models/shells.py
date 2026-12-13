# เปลือกหอยสังข์และหอยพัด — builder in beachdecor.py (ref: design/refs/land/P-beach-decor.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beachdecor as B

NAME = 'Shells'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = 1.9   # shells at a believable size next to a 5-stud player: conch ~1.6 studs long (was 3.7)
BONES = B.SHELL_BONES
PREVIEW = dict(target=(0, 0.1, 0.2), ortho=2.4, pitch=28, shots=[])


def build(K):
    B.build_shells(K)


CLIPS = B.SHELL_CLIPS
