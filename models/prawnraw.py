# กุ้งกุลาดำวัตถุดิบ (raw, on the cutting board / skewer / grill): the same tiger prawn as prawn.py, made into an ingredient.
# Ref: design/refs/kitchen/K1-prep-hands.jpg row 3 (approved 2026-12-14 "ชอบนะ"). User 2026-12-14 on the live prawn laid
# on the board: "อันนี้มันกุ้งมังกรเลยนะ" -> keep the tiger prawn ("เก็บกุลาดำ") but as an ingredient:
#   - no long sweeping antennae (their dark bands along both sides read as a lobster / ladder from above): short stubs only
#   - a little smaller than the catch (a ~23 cm grilling prawn, x2 game scale)
#   - rests curled (Idle holds the curl), meant to lie on its side: place with CFrame.Angles(0, 0, math.rad(90))
# Cooked state later = same model, recoloured by palette code (design/ingredient-states.md, ข้อ ก).
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prawn as P

S, TAU = math.sin, math.tau
NAME = 'PrawnRaw'
STUDS = 1.8
GLOW, ZC = P.GLOW, P.ZC
# Every box is split at the body's mid-plane and tagged by side (<code>P = +x flank, <code>N = -x flank) so each flank can
# cook on its own: user 2026-12-14 "ด้านที่โดนไฟจะเริ่มสุกไม่ใช่อย่างละครึ่งหัวท้าย". Lying on its side, one flank faces the
# coals. The game recolours by part name: strip the last letter to get the base code (raw / cooked / burnt sets).
PALETTE = {c + s: v for c, v in P.PALETTE.items() for s in ('P', 'N')}
BONES = [b for b in P.BONES if not b[0].startswith('ant')]
PREVIEW = dict(target=(0, -0.05, 0.12), ortho=1.1, shots=[], loop='Idle')


class _Prep:
    """drops the long antennae and splits every box at x = 0 into a +x half (code + 'P') and a -x half (code + 'N')"""

    def __init__(self, K):
        self.K = K

    def span(self, y0, y1, x0, x1, z0, z1, col, bone):
        if str(bone).startswith('ant'):
            return
        lo, hi = min(x0, x1), max(x0, x1)
        if lo < 0 < hi:
            self.K.span(y0, y1, lo, 0, z0, z1, col + 'N', bone)
            self.K.span(y0, y1, 0, hi, z0, z1, col + 'P', bone)
        else:
            self.K.span(y0, y1, lo, hi, z0, z1, col + ('P' if hi > 0 else 'N'), bone)

    def sym(self, y0, y1, x0, x1, z0, z1, col, bone):   # mirrored pair at +x and -x
        self.span(y0, y1, x0, x1, z0, z1, col, bone)
        self.span(y0, y1, -x0, -x1, z0, z1, col, bone)


def build(K):
    Q = _Prep(K)
    P.build(Q)
    for sx in (1, -1):   # short antenna stubs: out past the rostrum and bent back a little, nothing along the body
        Q.span(-0.47, -0.38, 0.03 * sx, 0.04 * sx, ZC + 0.035, ZC + 0.05, 'AN', 'body')
        Q.span(-0.52, -0.47, 0.04 * sx, 0.055 * sx, ZC + 0.04, ZC + 0.055, 'AN', 'body')
        Q.span(-0.53, -0.515, 0.05 * sx, 0.075 * sx, ZC + 0.045, ZC + 0.06, 'AD', 'body')


CURL = {'abd1': -16, 'abd2': -22, 'abd3': -26, 'fan': -14}   # degrees; negative curls the tail under the belly (C shape) in this rig
L = 150


def _idle(f):   # resting curled; once a loop a fresh-prawn twitch runs down the tail and settles
    t = f - 40
    tw = 6 * math.exp(-t / 6) * S(t * 1.3) if 0 <= t < 30 else 0.0
    return {b: (a + tw * (0.6 + 0.2 * i), 0, 0) for i, (b, a) in enumerate(CURL.items())}


CLIPS = {'Idle': (L, _idle)}
