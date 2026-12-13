# ร่มชายหาดกับเตียงผ้าใบ — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'BeachUmbrella'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.UMB_BONES
PREVIEW = dict(target=(0, 0, 1.1), ortho=3.4, pitch=20, shots=[])


def build(K):
    B.build_umbrella(K)


CLIPS = B.sway([('pole', 0.8)])
