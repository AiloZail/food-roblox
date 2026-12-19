# หมูกรอบหั่นบนเขียง (ผัดกะเพราหมูกรอบ ขั้นเตรียม): seven bite cubes cut from BasilCrispyRaw, each showing the three
# layers (bubbled golden skin, white fat, pink meat in stripes), with crumbs of crackling knocked off round them.
# Ref: design/refs/food/basil-crispypork-items-r2.jpg item b (approved 2026-12-17). Round 2, built like the approved
# BasilCrispyRaw: 1 cm cells in cm units (basilset.Cm), its palette, a stud knob on every skin cell. Cubes are uneven
# (2.6-3.4 cm), some skin-up, some lying on their side with the skin facing out, as the ref lays them.
# Six bones (meat1..6) so the board can add them a chop at a time; the centre cube rides on meat1.
import math, os, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilcrispyraw as RAW

NAME = 'BasilCrispyPrep'
STUDS = 0.06   # per cm: x2 game scale, the same as the raw slab
PALETTE = dict(RAW.PALETTE, MK='d29a8a', MP='e2ae9c')   # cut faces a touch lighter: fresh cut, as the ref
GLOW = set()
NOSTUD = set(PALETTE)
MEAT = [f'meat{i + 1}' for i in range(6)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in MEAT])
PREVIEW = dict(target=(0, 0, 2), ortho=30, pitch=40, shots=[], loop='Idle')
V = 0.01


def cube(K, b, at, w, d, h, side, turn, rng):
    """one bite: columns of 1 cm-ish cells (w x d), the stripe stack up local z, the skin on top with a knob per cell.
    side: lie it over so the skin faces out (local +z -> world -y, then turned)"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(turn, 3, 'Z') @ (Matrix.Rotation(math.pi / 2, 3, 'X') if side else Matrix.Identity(3))
    o = Vector((at[0], at[1], (d if side else h) / 2))
    nx, ny = max(2, round(w / V)), max(2, round(d / V))
    cw, cd = w / nx, d / ny
    sk = 0.008 + rng.uniform(0, 0.002)
    for i in range(nx):
        for j in range(ny):
            x, y = -w / 2 + (i + 0.5) * cw, -d / 2 + (j + 0.5) * cd
            t = rng.uniform(-0.0015, 0.0015)
            top = h - (0.0015 if (i in (0, nx - 1) and j in (0, ny - 1)) else 0.0)   # the skin rounds off at the corners
            u = rng.uniform(-0.001, 0.001)   # the ref's cut faces: thin soft stripes, pink and white by turns
            stack = [(0.0, 'MK'), (0.004 + t, 'MP'), (0.0075 + u, 'FC'), (0.0105 + t, 'ML'), (0.0135 + u, 'FW'),
                     (0.0165 + t, 'MP'), (0.0205 + u, 'FC'), (0.0235 + t, 'ML'), (top - sk - 0.003, 'FW')]
            for n, (z0, c) in enumerate(stack):
                z1 = stack[n + 1][0] if n + 1 < len(stack) else top - sk
                if z1 - z0 > 0.0005:
                    if c == 'MP' and rng.random() < 0.25:
                        c = 'MK'
                    K.box(o + R @ Vector((x, y, (z0 + z1) / 2 - h / 2)), (cw, cd, z1 - z0), c, b, R=R)
            c = rng.choice(('KM', 'KM', 'KM', 'KR', 'KL'))   # an even golden skin, as the ref's cubes
            K.box(o + R @ Vector((x, y, top - sk * 0.75 - h / 2)), (cw, cd, sk * 0.5), 'KD', b, R=R)
            K.box(o + R @ Vector((x, y, top - sk * 0.25 - h / 2)), (cw, cd, sk * 0.5), c, b, R=R)
            k = {'KL': 'KJ', 'KB': 'KS'}.get(c, 'KH')
            K.box(o + R @ Vector((x, y, top - h / 2 + 0.002)), (0.0064, 0.0064, 0.004), k, b, R=R)


def crumb(K, b, x, y, s, rng):
    """a crackling crumb: a flat orange chip, sometimes two cells, a knob on the bigger ones"""
    c = rng.choice(('KL', 'KL', 'KM', 'KJ'))
    K.span(y - s / 2, y + s / 2, x - s / 2, x + s * 0.7, 0, s * 0.6, c, b)
    if s > 0.007:
        K.span(y, y + s / 2, x + s * 0.7, x + s, 0, s * 0.4, c, b)   # a ragged two-step chip
        BS.pip(K, x, y, s * 0.6, 'KJ', b, 0.7)


def build(K):
    K = BS.Cm(K)
    rng = random.Random(7)
    # (angle deg, skin out on its side?) for the ring of six, the ref's layout read clockwise from the back
    ring = [(100, False), (35, False), (-25, True), (-95, True), (-150, True), (160, True)]
    for n, (a, side) in enumerate(ring):
        r = 0.064 + rng.uniform(-0.003, 0.003)
        x, y = r * math.cos(math.radians(a)), r * math.sin(math.radians(a))
        w, d, h = (rng.uniform(0.027, 0.034) for _ in range(3))
        turn = math.radians(a + 90) + rng.uniform(-0.25, 0.25) if side else rng.uniform(-0.4, 0.4)
        cube(K, MEAT[n], (x, y), w, d, h, side, turn, rng)
    cube(K, 'meat1', (0.002, -0.004), 0.031, 0.03, 0.034, False, 0.15, rng)
    for i in range(9):   # crumbs scattered round the ring (ref: eight or so small light chips)
        a, r = math.tau * (i + rng.uniform(0, 0.6)) / 9, rng.uniform(0.09, 0.11)
        x, y = r * math.cos(a), r * math.sin(a)
        crumb(K, MEAT[int((a % math.tau) / math.tau * 6) % 6], x, y, rng.choice((0.004, 0.006, 0.008)), rng)


CLIPS = {'Idle': (12, lambda f: {})}
