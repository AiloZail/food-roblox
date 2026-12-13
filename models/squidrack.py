# ราวตากหมึกและปลา — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'SquidRack'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.RACK_BONES
PREVIEW = dict(target=(0, 0, 1.0), ortho=3.4, pitch=20, shots=[])


def build(K):
    B.build_rack(K)


CLIPS = B.sway([('squid', 3.0), ('fish', 3.0)])
