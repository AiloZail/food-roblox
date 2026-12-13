# ลอบไม้ไผ่ — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'FishTraps'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.TRAP_BONES
PREVIEW = dict(target=(0, 0.3, 0.3), ortho=2.4, pitch=20, shots=[])


def build(K):
    B.build_traps(K)


CLIPS = B.TRAP_CLIPS
