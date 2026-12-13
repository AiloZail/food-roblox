# ถังน้ำกับปู — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'CrabBucket'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.CRAB_BONES
PREVIEW = dict(target=(0, 0, 0.3), ortho=0.9, pitch=20, shots=[])


def build(K):
    B.build_bucket(K)


CLIPS = B.crab_clips()
