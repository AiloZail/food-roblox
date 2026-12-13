# มะพร้าวทั้งลูกกับซีกผ่า — builder in beachdecor.py (ref: design/refs/land/P-beach-decor.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beachdecor as B

NAME = 'CoconutHalves'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = 1.9   # user 2026-12-12 "มะพร้าวใหญ่เท่าคนเลย": whole nut ~1.6 studs, same as the fallen ones (was 4.5 = 3.8 studs)
BONES = B.NUTS_BONES
PREVIEW = dict(target=(0, 0, 0.35), ortho=2.0, pitch=28, shots=[])


def build(K):
    B.build_coconuts(K)


CLIPS = B.NUTS_CLIPS
