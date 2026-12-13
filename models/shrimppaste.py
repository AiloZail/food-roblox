# ShrimpPaste: builder in thaicondiments.py (ref: design/refs/kitchen/X-condiments.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicondiments as B

NAME = 'ShrimpPaste'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
GLASS = B.GLASS
NOSTUD = B.NOSTUD
_build, BONES, CLIPS, _scales = B.entry(NAME)
SCALES = _scales
PREVIEW = dict(target=(0, 0, 0.10), ortho=0.32, pitch=25, shots=[])


def build(K):
    _build(K)
