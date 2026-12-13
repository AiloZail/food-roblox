# ต้นมะพร้าวสูงตรง — builder in palms.py (ref: design/refs/land/M-palms.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import palms as B

NAME = 'PalmTall'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
PALMS = [('tall', 'a')]
BONES = B.bones_for(PALMS)
PREVIEW = dict(target=(0.3, 0, 4.2), ortho=10.5, pitch=12, shots=[('Gust', 22)])


def build(K):
    for key, pre in PALMS:
        B.build_palm(K, key, pre)


CLIPS = B.clips_for(PALMS)
