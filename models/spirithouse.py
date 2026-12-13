# ศาลพระภูมิ — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'SpiritHouse'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = 2.8   # a spirit house stands ~1.7x the player (2026-12-12 size check; 3.5 made it 11 studs)
BONES = B.SPIRIT_BONES
PREVIEW = dict(target=(0, 0, 1.4), ortho=3.2, pitch=20, shots=[])


def build(K):
    B.build_spirit(K)


CLIPS = B.SPIRIT_CLIPS
