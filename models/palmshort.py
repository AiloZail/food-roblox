# ต้นมะพร้าวเตี้ย — builder in palms.py (ref: design/refs/land/M-palms.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import palms as B

NAME = 'PalmShort'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
PALMS = [('short', 'a')]
BONES = B.bones_for(PALMS)
PREVIEW = dict(target=(0, 0, 2.0), ortho=6.5, pitch=12, shots=[('Gust', 22)])


def build(K):
    for key, pre in PALMS:
        B.build_palm(K, key, pre)


CLIPS = B.clips_for(PALMS)
