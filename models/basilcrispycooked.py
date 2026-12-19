# หมูกรอบผัดสุกในกระทะ (ผัดกะเพราหมูกรอบ ขั้นสุก): the seven bites from BasilCrispyPrep, now browned and glazed, sitting
# close in a glossy brown sauce pool with a few drops round it. Ref: design/refs/food/basil-crispypork-items-r2.jpg
# item c (approved 2026-12-17): no chilli or garlic, cut faces tan and cream marbled with sauce, skin deep gold.
# Built with BasilCrispyPrep's own cube (approved) and a cooked palette under the same keys, so the board's bites and
# the wok's bites are the same shapes. Bones: meat1..6 (centre bite on meat1), sauce (the pool and drops).
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilcrispyprep as PREP

NAME = 'BasilCrispyCooked'
STUDS = 0.06   # per cm: x2 game scale, as the raw and the cut
# same keys as the raw slab, cooked: skin a deeper gold, meat stripes browned, fat gone cream-tan, sauce brown in them
PALETTE = dict(KM='d8962e', KL='e8ae44', KD='b07020', KB='9a5a1c', KR='cc8628', KH='eab04a', KJ='f2c460', KS='a86a22',
               MD='a06a3a', MP='c89458', ML='dcb684', MK='b07a44', FW='f0dcb8', FC='e8c898',
               SA='c88a3e', SD='a86c32', SL='d8984c', SG='eec080')   # sauce: main, deep edge, lit, gloss glint
GLOW = set()
NOSTUD = set(PALETTE)
MEAT = PREP.MEAT
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in MEAT + ['sauce']])
PREVIEW = dict(target=(0, 0, 2), ortho=28, pitch=40, shots=[], loop='Idle')
V = 0.01


def pool(K, rng):
    """the sauce: an uneven flat puddle round the bites, thin at the rim, a few glints, drops beside it"""
    p1, p2 = rng.uniform(0, math.tau), rng.uniform(0, math.tau)
    R = lambda a: 0.078 + 0.006 * math.sin(3 * a + p1) + 0.005 * math.sin(5 * a + p2)
    for i in range(-10, 10):
        for j in range(-10, 10):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            d, rr = math.hypot(x, y), R(math.atan2(y, x))
            if d > rr:
                continue
            c = 'SD' if d > rr - 0.01 else ('SG' if rng.random() < 0.08 else ('SL' if rng.random() < 0.3 else 'SA'))
            K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, 0.003 if d > rr - 0.01 else 0.0045, c, 'sauce')
    for a, r, s in ((3.6, 0.094, 0.008), (5.2, 0.098, 0.006), (0.4, 0.096, 0.008), (2.3, 0.09, 0.005)):
        x, y = r * math.cos(a), r * math.sin(a)
        K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, 0, 0.003, 'SA', 'sauce')
        K.span(y - s / 4, y + s / 6, x - s / 4, x + s / 6, 0.003, 0.0038, 'SG', 'sauce')


def build(K):
    K = BS.Cm(K)
    rng = random.Random(11)
    pool(K, rng)
    # the ref's ring, tighter than on the board: (angle deg, on its side with the skin out?)
    ring = [(115, True), (45, False), (-15, True), (-70, True), (-125, True), (175, True)]
    for n, (a, side) in enumerate(ring):
        r = 0.057 + rng.uniform(-0.002, 0.002)
        x, y = r * math.cos(math.radians(a)), r * math.sin(math.radians(a))
        w, d, h = (rng.uniform(0.027, 0.033) for _ in range(3))
        turn = math.radians(a + 90) + rng.uniform(-0.2, 0.2) if side else rng.uniform(-0.4, 0.4)
        PREP.cube(K, MEAT[n], (x, y), w, d, h, side, turn, rng)
    PREP.cube(K, 'meat1', (0.0, 0.0), 0.031, 0.03, 0.034, False, 0.1, rng)


CLIPS = {'Idle': (12, lambda f: {})}
