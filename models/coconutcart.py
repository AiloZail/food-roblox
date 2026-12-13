# รถเข็นมะพร้าว — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'CoconutCart'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.CART_BONES
PREVIEW = dict(target=(0.3, 0, 0.7), ortho=2.8, pitch=20, shots=[])


def build(K):
    B.build_cart(K)


CLIPS = B.CART_CLIPS
