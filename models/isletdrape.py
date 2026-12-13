# พุ่มไม้ห้อยขอบหน้าผา — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletDrape'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [B.ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), ('hangA', (0, -0.7, 0), (0, -0.7, -1.5), 'body'), ('hangB', (0.2, -0.7, 0), (0.2, -0.7, -1.5), 'body')]
PREVIEW = dict(target=(0, 0, -0.8), ortho=5, pitch=20, shots=[])


def build(K):
    B.build_drape(K)


CLIPS = B.J.sway_clips(['hangA', 'hangB'], amp=1.5)
