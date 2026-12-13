# CookingOil: builder in thaicondiments.py (ref: design/refs/kitchen/X-condiments.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicondiments as B

NAME = 'CookingOil'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
GLASS = B.GLASS
NOSTUD = B.NOSTUD
_build, BONES, CLIPS, _scales = B.entry(NAME)

PREVIEW = dict(target=(0, 0, 0.15), ortho=0.48, pitch=25, shots=[])


def build(K):
    _build(K)
