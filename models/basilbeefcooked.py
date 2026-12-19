# เนื้อผัดสุก (ผัดกะเพราเนื้อ ขั้นสุก): the thin slices seared over high heat, shrunk and curled, piled in a loose star.
# Ref: design/refs/food/basil-beef-items.webp item c (approved 2026-12-17): ~11 glossy brown slices, each arched in the
# middle (a dark hollow under the arch) with flat ends whose tips curl up into little lips, sauce glints and drops on top;
# no chilli, garlic or leaves. Round 2, built like the approved BasilPorkCooked: cells drawn in cm, many sauce shades
# glossy from the start (user on pork: "มันดูไม่น่ากินอะ"), a stud on every top cell.
# Slices are stacked with a height map so none cut into another (0.02-stud gap, BRIEF ข้อ 4). Bones slice1..11.
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilBeefCooked'
STUDS = 0.06   # per cm: x2 game scale
# BD (spare dark), B3 deep, B2 main, B1 warm, BC lit crown, BO amber sauce, BS studs' lit tops, BG wet white glint
PALETTE = dict(BD='4a2614', B3='5e3420', B2='7e4a2c', B1='946040', BC='aa7248', BO='b46c30', BS='ba8658', BG='e8cca4')
GLOW = set()
NOSTUD = set(PALETTE)
N = 11
SL = [f'slice{i + 1}' for i in range(N)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in SL])
PREVIEW = dict(target=(0, 0, 3), ortho=45, pitch=40, shots=[], loop='Idle')
V = 0.0075                 # cells (m), as BasilBeefPrep
NL, NW = 11, 8             # cells along / across a cooked slice (8 x 6 cm: shrunk and curled from the raw 14 x 7)
T = 0.009                  # thickness
GAP = 0.0035               # 0.02 stud between faces
G = 0.005                  # height-map cell
ARCH = 0.024               # arch height over the middle


def profile(k):
    """bottom height of cell k along the slice: an arch over the middle, flat feet, the last cell each end a raised lip"""
    u = (k + 0.5) / NL * 2 - 1
    arch = ARCH * max(0.0, math.cos(u * math.pi / 1.25)) ** 1.2
    return arch


def lip(k, j):
    """the curled-up tips (ref: little blocks standing at the slice's corners)"""
    return (k in (0, NL - 1)) and j in (0, NW - 1)


# order: the outer ring first, the centre last (on top); (x, y, heading). Ref: the slices lie radially in a low star,
# the inner ones over the inner ends of the outer ones
def _pinwheel(m=0.012):
    """four slices round a small square, each turned 90 deg from the last, so none lies on another (one layer up)"""
    L, W = NL * V, NW * V
    d = L - W
    out = []
    for k in range(4):
        a = k * math.pi / 2 + 0.35
        cx, cy = d / 2 + W / 2 + m, W / 2   # m: a clear gap to the next one
        out.append((cx * math.cos(a) - cy * math.sin(a), cx * math.sin(a) + cy * math.cos(a), a + math.pi / 2))
    return out


PLACES = [(0.1 * math.cos(a), 0.095 * math.sin(a), a) for a in (i * math.tau / 6 + 0.2 for i in range(6))] + \
         _pinwheel() + [(0.0, 0.0, 0.35 + math.pi / 4)]


def heap(K, rng, places=PLACES, bones=SL, z0=0.0, hmap=None):
    """the cooked slices at `places`, each resting on what is below (shared with BasilBeefDish); K is Cm-wrapped.
    Returns the height map {(i, j): top} on a G grid, so leaves and chilli can sit on top."""
    from mathutils import Matrix, Vector
    hmap = {} if hmap is None else hmap

    def cells(x0, y0, R):
        for k in range(NL):
            for j in range(NW):
                lx, ly = (k + 0.5) * V - NL * V / 2, (j + 0.5) * V - NW * V / 2
                yield k, j, Vector((x0, y0, 0)) + R @ Vector((lx, ly, 0))

    def under(p):   # height-map cells a box at p covers (its corners and centre)
        for dx in (-0.45 * V, 0, 0.45 * V):
            for dy in (-0.45 * V, 0, 0.45 * V):
                yield (math.floor((p.x + dx) / G), math.floor((p.y + dy) / G))

    for s, (x0, y0, a) in enumerate(places):
        b = bones[s % len(bones)]
        R = Matrix.Rotation(a, 3, 'Z')
        # rest the slice on whatever is below: lowest base so every cell clears the map by GAP
        base = z0
        for k, j, p in cells(x0, y0, R):
            top = max(hmap.get(c, -1.0) for c in under(p))
            if top >= 0:
                base = max(base, top + GAP - profile(k))
        tone = rng.choice(('B2', 'B2', 'B1'))
        for k, j, p in cells(x0, y0, R):
            z = base + profile(k)
            edge = j in (0, NW - 1) or k in (0, NL - 1)
            crown = profile(k) > ARCH * 0.66 and not edge
            key = 'BC' if crown and rng.random() < 0.6 else ('B3' if edge else tone)
            if rng.random() < 0.12:
                key = 'BO'                                  # amber sauce pooled on the meat
            h = T + (0.0075 if lip(k, j) else (0.003 if k in (0, NL - 1) else 0.0))   # tips curl up
            K.box(Vector((p.x, p.y, z + h / 2)), (V, V, h), key, b, R=R)
            g = rng.random()
            BS.pip(K, p.x, p.y, z + h, 'BG' if (crown and g < 0.22) or g < 0.03 else ('BO' if g < 0.2 else 'BS'), b)
            for c in under(p):
                hmap[c] = max(hmap.get(c, -1.0), z + h + 0.004)   # + the stud knob
    return hmap


def build(K):
    heap(BS.Cm(K), random.Random(11))


CLIPS = {'Idle': (12, lambda f: {})}
