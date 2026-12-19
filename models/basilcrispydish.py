# จานกะเพราหมูกรอบ (the served dish): the seven glazed bites of BasilCrispyCooked (approved 2026-12-18) on the shared
# plate, in a thin brown sauce pool, holy basil leaves and red chilli slices tucked between them.
# Ref: design/refs/food/basil-crispypork-items-r2.jpg item d: 7 bites (ring of six + one in the middle, most lying with
# the skin out), ~10 leaves, ~6 chilli slices, no garlic, sauce pool to the plate's well.
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilcrispyprep as PREP
import basilcrispycooked as C

NAME = 'BasilCrispyDish'
STUDS = 0.06
PALETTE = dict(C.PALETTE, **BS.PLATE, **BS.LEAF, **BS.BITS)
GLOW = set()
NOSTUD = set(PALETTE)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'),
                     ('food', (0, 0, 0.01), (0, 0, 0.05), 'plate')])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01


class Lift:
    """sets the cube builder (which sits things on z = 0) down on the sauce instead"""

    def __init__(self, K, dz):
        self.K, self.dz = K, dz

    def box(self, c, s, k, b, rot=(0, 0, 0), R=None):
        self.K.box((c[0], c[1], c[2] + self.dz), s, k, b, rot, R)


def build(K):
    K = BS.Cm(K)
    rng = random.Random(5)
    BS.plate(K)
    z = BS.WELL_Z
    for i in range(-11, 11):   # the sauce pool: a thin glossy layer, ragged edge, lit cells here and there
        for j in range(-11, 11):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            if math.hypot(x, y / 0.9) < 0.102 + rng.uniform(-0.006, 0.006):
                c = 'SG' if rng.random() < 0.06 else ('SL' if rng.random() < 0.25 else 'SA')
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z, z + 0.003, c, 'food')
    L = Lift(K, z + 0.003)
    ring = [(110, True), (50, False), (-10, True), (-70, True), (-130, True), (170, True)]
    for a, side in ring:
        r = 0.07 + rng.uniform(-0.003, 0.003)
        x, y = r * math.cos(math.radians(a)), r * math.sin(math.radians(a))
        w, d, h = (rng.uniform(0.034, 0.04) for _ in range(3))   # bigger than in the wok, as the ref plates them
        turn = math.radians(a + 90) + rng.uniform(-0.2, 0.2) if side else rng.uniform(-0.4, 0.4)
        PREP.cube(L, 'food', (x, y), w, d, h, side, turn, rng)
    PREP.cube(L, 'food', (0.0, 0.0), 0.039, 0.038, 0.042, False, 0.12, rng)
    zt = z + 0.004
    for k in range(10):   # leaves in the gaps between the bites, tips out and up
        a = math.radians(ring[k % 6][0] + 30) + (0.25 if k >= 6 else 0)
        r = 0.058 if k < 6 else 0.036
        BS.leaf(K, 'food', (r * math.cos(a), r * math.sin(a), zt + (0.02 if k >= 6 else 0.004)),
                a + rng.uniform(-0.4, 0.4), 0.18 if k < 6 else 0.12, 1.1)
    for k in range(6):    # chilli slices laid on the sauce and across the bites' edges
        a = math.radians(ring[k][0] + 30 + rng.uniform(-12, 12))
        r = 0.05 if k % 2 else 0.1
        BS.chilli(K, 'food', (r * math.cos(a), r * math.sin(a), zt + (0.012 if k % 2 else 0)), a + rng.uniform(-0.6, 0.6), 1.0)


CLIPS = {'Idle': (48, lambda f: __import__('foodkit').simmer(f, 48, ['food'], 0.6)),
         'Serve': (40, lambda f: __import__('foodkit').serve(f, ['food'], 2.5))}
