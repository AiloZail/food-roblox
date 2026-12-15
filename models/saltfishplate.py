# จานปลาเผาเกลือ (the served dish, recipe SaltCrustedSeaBass). Layout from design/refs/food/G-dishes.jpeg col 2 (approved):
# rectangular white plate, a banana leaf sheet lying a little askew and wider than the fish, the fish on its side with its
# tail over the rim; plus the green seafood dip of the prawn plate (kitchen-steps ✅ จัดจาน "จานใบตอง + ถ้วยน้ำจิ้มซีฟู้ด").
# The fish is SaltSnapper's own salt coat in COOK['cooked'], so the plate always matches the fish taken off the grill.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F
import saltsnapper as SS

NAME = 'SaltFishPlate'
STUDS = SS.STUDS
SIZE = 0.85   # the fish a little smaller than in the hand, so the dish fits a table for four
PALETTE = dict(SS.PALETTE)
PALETTE.update({k + s: v for k, v in SS.COOK['cooked'].items() for s in 'PN'})
PALETTE.update(PL='e6ecf2', PS='c8d0d8', PR='f4f6f8', BL='45ab42', B2='379437', BV='6cc054', BW='f0f0ea', SG='7ac040',
               SR='e03a2a', SH='4a8a2a')
GLOW = set()
NOSTUD = {k + s for k in ('EY', 'WH', 'RM') for s in 'PN'}
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('plate', (0, 0, 0), (0, 0, 0.05), 'root'),
         ('fish', (0, -0.2, 0.1), (0, 0.2, 0.1), 'plate'), ('cup', (0.25, 0.33, 0.04), (0.25, 0.33, 0.1), 'plate')]
PREVIEW = dict(target=(0, 0, 0.06), ortho=1.25, pitch=42, shots=[('Serve', 10)], loop='Idle')
LEAF_TOP = 0.046
FX, FY = -0.045, -0.01   # where the fish lies on the plate
SINK = 0.06              # the round underside settles this deep, so the fish does not stand on its belly's point


class Lay:
    """lays the standing fish on its side, +x flank up; whatever would be under the leaf is cut or left out"""

    def __init__(self, K):
        self.K = K
        self.lift = LEAF_TOP - SINK + SIZE * max(SS.SALTED.values()) * SS.LV

    def at(self, x, y, z):
        return FX - (z - SS.ZC) * SIZE, FY + y * SIZE, self.lift + x * SIZE

    def span(self, y0, y1, x0, x1, z0, z1, col, _bone):
        if not col.startswith(('SC', 'SD', 'SB', 'CH', 'CS', 'CK', 'FS', 'EY', 'WH', 'RM')) and y0 > -0.36:
            return   # raw skin under the salt: never seen on the plate (the mouth and lips stay)
        a, b = self.at(x0, y0, z0), self.at(x1, y1, z1)
        lo, hi = sorted((a[2], b[2]))
        if hi > LEAF_TOP + 0.004:
            self.K.span(a[1], b[1], a[0], b[0], max(lo, LEAF_TOP - 0.002), hi, col, 'fish')

    def limb(self, a, c, w, d, col, _bone):
        self.K.limb(self.at(*a), self.at(*c), w * SIZE, d * SIZE, col, 'fish')


def leaf(K):
    """banana leaf sheet, turned 5 degrees: two greens in long strips along the veins, pale midrib"""
    from mathutils import Matrix
    R = Matrix.Rotation(0.087, 3, 'Z')

    def put(x, y, z, sx, sy, sz, k):
        v = R @ __import__('mathutils').Vector((x, y, 0))
        K.box((v.x, v.y, z), (sx, sy, sz), k, 'plate', R=R)

    n = 14
    for i in range(n):
        y = -0.42 + (i + 0.5) * 0.06
        w = 0.27 - (0.02 if i % 5 == 0 else 0)   # torn, uneven edge
        put(0, y, 0.039, 2 * w, 0.06, 0.008, 'BL' if i % 2 else 'B2')
    put(0, 0, 0.0442, 0.018, 0.84, 0.0034, 'BV')


def build(K):
    s = K.span
    s(-0.40, 0.40, -0.25, 0.25, 0.0, 0.012, 'PS', 'plate')
    s(-0.46, 0.46, -0.28, 0.28, 0.012, 0.03, 'PL', 'plate')   # body, corners stepped
    s(-0.43, 0.43, -0.31, 0.31, 0.013, 0.029, 'PL', 'plate')
    for y0, y1, x0, x1 in ((-0.46, -0.43, -0.28, 0.28), (0.43, 0.46, -0.28, 0.28), (-0.43, 0.43, -0.31, -0.28), (-0.43, 0.43, 0.28, 0.31)):
        s(y0, y1, x0, x1, 0.029, 0.05, 'PR', 'plate')
    leaf(K)
    # seafood dip: the prawn plate's square cup, at the tail corner
    cx, cy, r, z = 0.235, 0.34, 0.07, LEAF_TOP + 0.002
    s(cy - r, cy + r, cx - r, cx + r, z, z + 0.014, 'BW', 'cup')
    t = 0.016
    for y0, y1, x0, x1 in ((cy - r, cy - r + t, cx - r, cx + r), (cy + r - t, cy + r, cx - r, cx + r),
                           (cy - r + t, cy + r - t, cx - r, cx - r + t), (cy - r + t, cy + r - t, cx + r - t, cx + r)):
        s(y0, y1, x0, x1, z + 0.014, z + 0.07, 'BW', 'cup')
    s(cy - r + t, cy + r - t, cx - r + t, cx + r - t, z + 0.014, z + 0.056, 'SG', 'cup')
    for dx, dy, k in ((-0.026, -0.016, 'SR'), (0.022, 0.026, 'SR'), (0.028, -0.026, 'SH'), (-0.02, 0.028, 'SH'), (0.002, 0.0, 'SR'),
                      (0.006, -0.036, 'SH')):
        s(cy + dy - 0.008, cy + dy + 0.008, cx + dx - 0.008, cx + dx + 0.008, z + 0.056, z + 0.063, k, 'cup')
    SS.fish(Lay(K), (1, -1), ('raw', 'salt', 'herb'))   # last: studlib's preview swells later boxes


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['fish', 'cup'], 0.5)), 'Serve': (40, lambda f: F.serve(f, ['fish', 'cup']))}
