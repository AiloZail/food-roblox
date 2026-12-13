# พุ่มไม้เล็กบนหิ้งหิน — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletTuft'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [B.ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), ('leaves', (0, 0, 0.5), (0, 0, 1.2), 'body')]
PREVIEW = dict(target=(0, 0, 0.3), ortho=2.4, pitch=20, shots=[])


def build(K):
    B.build_tuft(K)


CLIPS = B.J.sway_clips(['leaves'], amp=3.0)
