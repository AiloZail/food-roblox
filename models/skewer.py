# ไม้เสียบไม้ไผ่ (ref: design/refs/kitchen/K1-prep-hands.jpg row 3, user 2026-12-14 "ใช้ได้เลย")
# Real skewer ~30 cm x 4 mm. Hand-held tool at x2 game scale (STUDS 6.0), drawn thicker than real (14 mm) so it reads
# from the first-person camera. Units metres, Z up, the stick lies along X, point at +X.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from idlekit import bone, wobble

NAME = 'Skewer'
STUDS = 6.0
PALETTE = dict(BA='d8b878', BD='b8955a', BL='e9cf98', BN='a07a44')
GLOW = set()
LEN = 0.45          # 2.7 studs: three prawns (0.43 studs thick each) with gaps, plus a handle end
T = 0.014           # square section
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), bone('stick', (0, 0, T / 2))]
PREVIEW = dict(target=(0, 0, 0.02), ortho=0.7, pitch=35, shots=[])


def build(K):
    x0, x1 = -LEN / 2, LEN / 2 - 0.05                     # shaft, the last 5 cm is the point
    n = 6                                                   # long strips in two tones so it reads as split bamboo
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
        K.box(((a + b) / 2, 0, T / 2), (b - a, T, T), 'BA' if i % 2 == 0 else 'BL', 'stick')
    for xn in (x0 + 0.11, x0 + 0.26):                       # two node rings, a hair proud of the shaft
        K.box((xn, 0, T / 2), (0.008, T * 1.25, T * 1.25), 'BN', 'stick')
    cx = x1
    for w, l in ((0.8, 0.018), (0.55, 0.016), (0.3, 0.016)):   # stepped point, 5 cm
        K.box((cx + l / 2, 0, T / 2), (l, T * w, T * w), 'BD', 'stick')
        cx += l
    K.box((x0 - 0.004, 0, T / 2), (0.008, T * 1.05, T * 1.05), 'BD', 'stick')   # cut end, darker


L = 120


def _idle(f):   # lying on the board: once a loop it gets nudged, rolls a little on its square edge and settles
    r = wobble(f - 20, 9, 10, 14, 70)
    return {'stick': (r, 0, 0)}


CLIPS = {'Idle': (L, _idle)}
