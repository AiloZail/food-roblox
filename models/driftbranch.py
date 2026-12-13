# กิ่งไม้ลอยน้ำ — builder in beachdecor.py (ref: design/refs/land/P-beach-decor.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beachdecor as B

NAME = 'DriftBranch'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.BRANCH_BONES
PREVIEW = dict(target=(0.2, 0, 0.5), ortho=3.4, pitch=28, shots=[])


def build(K):
    B.build_branch(K)


CLIPS = B.BRANCH_CLIPS
