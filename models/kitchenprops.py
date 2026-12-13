# ชุด R ของในครัว (ref: design/refs/equipment/R-kitchen-props.jpg). Units metres at real size, Z up, front = -Y.
# Wrappers pick STUDS: 4.5 = x1.5 game scale for big equipment, 6.0 = x2 for hand-held tools (user 2026-12-10 picked B).
# Plain math only (no mathutils) so clipscale.py can import the wrappers.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from foodkit import ell
from tableware import disc, ring, faceted_wall
from idlekit import part, bone, wave, drift, wobble, gust, sway, flicker

TAU = math.tau
BIG, HAND = 4.5, 6.0
PALETTE = dict(
    BU='b89a6a', B2='a08456', B3='cbb07e', CH='2a2a2e', C2='3d3d44', C3='55555e', AS='9a9a9a',
    EM='ff4a1c', EO='ffa230',
    BA='d8b878', BD='b8955a', BL='e9cf98',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', S4='7d848e', HK='3a3a40',
    CB='2f6fd0', CD='1f4f9e', CL='4f8ee6', IE='eaf7fd', I2='c9e8f6',
    FO='e8622a', FY='f4a04a', FR='c8432c', EW='f4f4f4', EK='1a1a1a',
    TG='3f9a3a', TD='2c7a2c', TL='5ab84f',
    FW='f4f4f2', F2='dcdedf', F3='c4d8e4', CH2='3d6fc4',
    W1='9a6a3e', W2='7a5230', W3='5e3e22', GB='e0a92a', G2='b8821c', G3='f6d36a',
    PL='f4f6f8', PB='3d6fc4',
    M1='5e6066', M2='73767c', M3='494b50', PW='8a5a32', P2='6e4426',
)
GLOW = {'EM', 'EO'}
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None)]
STATIC = {'Idle': (60, lambda f: {})}


# ---------- charcoal ----------
def lump(K, c, s, rng, bone='root', glow=None):
    rot = (rng.uniform(-25, 25), rng.uniform(-25, 25), rng.uniform(0, 90))
    K.box(c, (s, s * rng.uniform(0.8, 1.0), s * rng.uniform(0.7, 0.9)), rng.choice(['CH', 'C2', 'CH', 'C3']), bone, rot)
    if glow:   # glowing crack: a thin core that pokes out of two opposite faces
        K.box(c, (s * 1.06, s * 0.25, s * 0.5), glow, bone, rot)


def build_charcoal_sack(K):
    """burlap sack, rolled rim, black charcoal heaped in the mouth"""
    prof = [(0.0, 0.16, 0.13), (0.04, 0.2, 0.16), (0.1, 0.215, 0.17), (0.2, 0.22, 0.175), (0.3, 0.215, 0.17),
            (0.38, 0.205, 0.165), (0.44, 0.195, 0.155)]
    for i, (z0, ax, ay) in enumerate(prof):
        z1 = prof[i + 1][0] if i + 1 < len(prof) else 0.48
        ell(K, ax, ay, z0, z1, ('BU', 'B2', 'BU', 'B3')[i % 4], 'root', 0.025)
    ell(K, 0.215, 0.175, 0.48, 0.52, 'B3', 'root', 0.025, 0.17, 0.13)          # rolled rim
    ell(K, 0.17, 0.13, 0.46, 0.49, 'CH', 'root', 0.025)
    rng = random.Random(5)
    for i in range(16):
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.13)
        lump(K, (r * math.cos(a), r * 0.75 * math.sin(a), 0.5 + 0.06 * (1 - r / 0.13) + rng.uniform(0, 0.03)), rng.uniform(0.06, 0.08), rng, 'coal')
    for z in (0.12, 0.26):                                                     # stitched seam bands
        K.span(-0.18, -0.165, -0.12, 0.12, z, z + 0.015, 'B2', 'root')


def build_embers(K):
    """heap of glowing charcoal: black lumps with red cracks, a hot core showing between them, ash bits around"""
    rng = random.Random(8)
    K.box((0, 0, 0.05), (0.26, 0.22, 0.1), 'EM', 'core')                     # hot core seen through the gaps
    K.box((0, 0, 0.11), (0.14, 0.12, 0.06), 'EO', 'core')
    for lvl, (n, r, z) in enumerate(((9, 0.17, 0.04), (6, 0.1, 0.11), (2, 0.04, 0.17))):
        for i in range(n):
            a = TAU * i / n + lvl * 0.4
            rr = r * rng.uniform(0.7, 1.05)
            g = rng.choice([None, 'EM', 'EO', 'EM'])
            lump(K, (rr * math.cos(a), rr * math.sin(a), z), rng.uniform(0.08, 0.1), rng, 'coal', glow=g)
    for i in range(10):                                                        # ash and loose sparks on the ground
        a, r = rng.uniform(0, TAU), rng.uniform(0.2, 0.28)
        k = 'AS' if i % 3 else 'EO'
        K.box((r * math.cos(a), r * math.sin(a), 0.01), (0.025, 0.025, 0.02), k, 'root', (0, 0, rng.uniform(0, 90)))


# ---------- hand tools ----------
def build_bamboo_fan(K):
    """woven bamboo fan lying flat: round paddle in a two-tone weave, bound rim, flat handle"""
    with part(K, 'fan'):
        _fan(K)


def _fan(K):
    t, r, cx = 0.026, 0.13, 0.06
    n = int(r / t) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * t, (j + 0.5) * t
            if x * x + y * y < (r - 0.008) ** 2:
                K.span(y - t / 2, y + t / 2, cx + x - t / 2, cx + x + t / 2, 0.0, 0.008, 'BA' if (i + j) % 2 == 0 else 'BD', 'root')
    ring(K.span, r - 0.012, r + 0.006, 0.0, 0.012, 'W1', 'root', cx=cx, step=0.02)
    K.span(-0.012, 0.012, -0.24, cx - r + 0.02, 0.0, 0.012, 'BL', 'root')       # handle
    K.span(-0.016, 0.016, -0.25, -0.22, 0.0, 0.014, 'BD', 'root')
    K.span(-0.006, 0.006, cx - r, cx + r - 0.01, 0.008, 0.012, 'BL', 'root')    # spine across the paddle


def build_tongs(K):
    """steel tongs lying flat: looped hinge at the back, two arms opening forward, ridged grips"""
    for sgn in (-1, 1):
        with part(K, 'armL' if sgn > 0 else 'armR'):
            K.limb((0.12, sgn * 0.008, 0.006), (-0.13, sgn * 0.035, 0.006), 0.018, 0.006, 'ST', 'root')
            K.box((-0.14, sgn * 0.037, 0.008), (0.03, 0.022, 0.01), 'S3', 'root', (0, 0, sgn * 6))
            for k in range(3):
                K.box((-0.125 - k * 0.01, sgn * 0.037, 0.013), (0.004, 0.02, 0.003), 'S4', 'root', (0, 0, sgn * 6))
            K.limb((0.02, sgn * 0.016, 0.012), (0.1, sgn * 0.01, 0.012), 0.012, 0.003, 'S2', 'root')   # pressed rib
    K.box((0.13, 0, 0.008), (0.03, 0.03, 0.012), 'S2', 'root')
    K.box((0.145, 0, 0.008), (0.012, 0.016, 0.012), 'S4', 'root')


def build_mortar(K):
    """granite mortar (krok): speckled stepped bowl on a foot, dark hollow, wooden pestle leaning in it"""
    disc(K.span, 0.085, 0.0, 0.03, 'M3', 'root', step=0.02)
    faceted_wall(K, lambda d: 0.09 + d * 0.3, lambda d: 0.0, 0.03, 0.06, ['M1', 'M2'], 'root', v=0.02, layer=0.015)
    faceted_wall(K, lambda d: 0.11 + d * 0.15, lambda d: 0.06 + d * 0.5, 0.06, 0.15, ['M2', 'M1', 'M2'], 'root', v=0.02, layer=0.03)
    disc(K.span, 0.06, 0.06, 0.07, 'M3', 'root', step=0.02)
    ring(K.span, 0.105, 0.13, 0.15, 0.165, 'M1', 'root', step=0.02)
    rng = random.Random(2)
    for _ in range(10):                                                        # speckles
        a, z = rng.uniform(math.pi * 1.1, math.pi * 1.9), rng.uniform(0.05, 0.14)
        rr = 0.112 + (z - 0.06) * 0.15 + 0.004
        K.box((rr * math.cos(a), rr * math.sin(a), z), (0.012, 0.012, 0.012), rng.choice(['M3', 'C3', 'AS']), 'root', (0, 0, math.degrees(a)))
    K.limb((-0.01, 0.01, 0.08), (0.12, -0.03, 0.29), 0.045, 0.045, 'PW', 'pestle')
    K.limb((-0.015, 0.012, 0.07), (0.02, 0.0, 0.13), 0.055, 0.055, 'P2', 'pestle')


# ---------- containers ----------
def side_fish(K, cx, cy, cz, L, H, T, bone='root'):
    """fish lying on its side (head to -x): body slices, darker back, pale belly, eye on the top face, forked tail"""
    n = 10
    for i in range(n):
        u = (i + 0.5) / n
        h = H / 2 * math.sin(math.pi * (0.12 + 0.82 * u)) ** 0.7
        x0, x1 = cx - L / 2 + i * L / n * 0.82, cx - L / 2 + (i + 1) * L / n * 0.82
        K.span(cy - h, cy + h * 0.15, x0, x1, cz, cz + T, 'FO', bone)
        K.span(cy + h * 0.15, cy + h, x0, x1, cz, cz + T, 'FY', bone)
        if 2 < i < 7:
            K.span(cy - h - 0.012, cy - h, x0, x1, cz + T * 0.3, cz + T * 0.7, 'FR', bone)   # dorsal fin
    tx = cx - L / 2 + L * 0.82
    for sgn in (-1, 1):
        K.box((tx + 0.035, cy + sgn * 0.025, cz + T / 2), (0.06, 0.03, T * 0.5), 'FR', bone, (0, 0, sgn * 35))
    K.box((cx - L / 2 + 0.035, cy - H * 0.1, cz + T + 0.003), (0.024, 0.024, 0.006), 'EW', bone)
    K.box((cx - L / 2 + 0.035, cy - H * 0.1, cz + T + 0.007), (0.012, 0.012, 0.004), 'EK', bone)
    K.box((cx - L / 2 + 0.075, cy, cz + T + 0.002), (0.008, H * 0.6, 0.004), 'FR', bone)       # gill line


def build_ice_crate(K):
    """blue plastic crate with vent holes, heaped ice and a red snapper on top (replaces the blue boxes in the fridge)"""
    span = K.span
    X, Y, Z, w = 0.3, 0.2, 0.26, 0.018
    span(-Y, Y, -X, X, 0.0, 0.02, 'CD', 'root')
    span(-Y, -Y + w, -X, X, 0.02, Z, 'CB', 'root')
    span(Y - w, Y, -X, X, 0.02, Z, 'CB', 'root')
    span(-Y, Y, -X, -X + w, 0.02, Z, 'CB', 'root')
    span(-Y, Y, X - w, X, 0.02, Z, 'CB', 'root')
    for a, b, c, d in ((-Y - 0.008, -Y, -X, X), (Y, Y + 0.008, -X, X)):           # lip
        span(a, b, c, d, Z - 0.03, Z, 'CL', 'root')
    for i in range(6):                                                         # vent holes, front and back
        x = -X + 0.06 + i * 0.096
        for z in (0.06, 0.15):
            span(-Y - 0.003, -Y + 0.002, x - 0.025, x + 0.025, z, z + 0.05, 'CD', 'root')
            span(Y - 0.002, Y + 0.003, x - 0.025, x + 0.025, z, z + 0.05, 'CD', 'root')
    for sgn in (-1, 1):                                                        # end handle slots
        span(-0.07, 0.07, sgn * X - 0.003, sgn * X + 0.003, Z - 0.07, Z - 0.035, 'CD', 'root')
    span(-Y + w, Y - w, -X + w, X - w, 0.02, Z - 0.03, 'I2', 'root')            # ice bed
    rng = random.Random(6)
    for _ in range(34):
        x, y = rng.uniform(-X + 0.05, X - 0.05), rng.uniform(-Y + 0.05, Y - 0.05)
        s = rng.uniform(0.045, 0.06)
        K.box((x, y, Z - 0.02 + rng.uniform(0, 0.03)), (s, s, s), rng.choice(['IE', 'IE', 'I2']), 'root',
              (rng.uniform(-25, 25), rng.uniform(-25, 25), rng.uniform(0, 90)))
    side_fish(K, -0.02, 0.0, Z + 0.015, 0.4, 0.15, 0.05, 'fish')


def build_trash_bin(K):
    """green kitchen bin: tapered ribbed body, domed lid with a swing flap"""
    for i in range(12):
        z0 = i * 0.05
        ax, ay = 0.16 + i * 0.004, 0.14 + i * 0.004
        K.span(-ay, ay, -ax, ax, z0, z0 + 0.05, 'TG' if i % 4 else 'TD', 'root')
        for x in (-ax * 0.5, 0.0, ax * 0.5):                                     # vertical ribs on the front
            K.span(-ay - 0.006, -ay, x - 0.01, x + 0.01, z0, z0 + 0.05, 'TD', 'root')
    K.span(-0.2, 0.2, -0.22, 0.22, 0.6, 0.64, 'TD', 'root')                    # lid rim
    K.span(0.0, 0.18, -0.2, 0.2, 0.64, 0.7, 'TG', 'root')                       # back half of the dome
    K.span(0.02, 0.16, -0.17, 0.17, 0.7, 0.74, 'TL', 'root')
    K.span(-0.18, -0.005, -0.19, 0.19, 0.64, 0.69, 'TL', 'flap')                # swing flap
    K.span(-0.16, -0.03, -0.16, 0.16, 0.69, 0.72, 'TG', 'flap')
    K.span(-0.04, 0.04, -0.18, 0.18, 0.62, 0.7, 'TD', 'root')                   # hinge bar


BIN_BONES = BONES + [('flap', (0, 0, 0.665), (0, -0.1, 0.665), 'root')]


def bin_clip(f):   # something gets dropped in: flap pushed in, swings back and forth, dies down
    if f < 20:
        return {'flap': (0, 0, 0)}
    u = (f - 20) / 100
    return {'flap': (-55 * math.exp(-4 * u) * math.cos(TAU * 2.2 * u), 0, 0)}


BIN_CLIPS = {'Idle': (150, bin_clip)}


def build_basket(K):
    """round woven basket: flared wall in alternating weave rows, braided double rim"""
    with part(K, 'basket'):
        _basket(K)


def _basket(K):
    disc(K.span, 0.15, 0.0, 0.025, 'BD', 'root', step=0.025)
    for i in range(6):
        z0 = 0.025 + i * 0.025
        ro = 0.16 + i * 0.012
        ring(K.span, ro - 0.02, ro, z0, z0 + 0.025, 'BA' if i % 2 else 'BD', 'root', step=0.025)
    ring(K.span, 0.215, 0.245, 0.175, 0.2, 'BL', 'root', step=0.025)
    ring(K.span, 0.21, 0.235, 0.2, 0.215, 'BD', 'root', step=0.025)


def build_cooler(K):
    """white foam cooler box, thick walls, pale inside, lid propped open at the back, blue side handles"""
    span = K.span
    X, Y, Z, w = 0.28, 0.19, 0.32, 0.04
    span(-Y, Y, -X, X, 0.0, 0.04, 'F2', 'root')
    span(-Y, -Y + w, -X, X, 0.04, Z, 'FW', 'root')
    span(Y - w, Y, -X, X, 0.04, Z, 'FW', 'root')
    span(-Y + w, Y - w, -X, -X + w, 0.04, Z, 'FW', 'root')
    span(-Y + w, Y - w, X - w, X, 0.04, Z, 'FW', 'root')
    span(-Y + w, Y - w, -X + w, X - w, 0.04, 0.06, 'F3', 'root')               # pale inside floor
    span(-Y - 0.004, -Y, -X, X, 0.02, 0.05, 'F2', 'root')                      # foot band
    for sgn in (-1, 1):                                                        # blue handles on the ends
        span(-0.06, 0.06, sgn * X - (0.03 if sgn > 0 else -0.0), sgn * X + (0.0 if sgn > 0 else 0.03), Z - 0.06, Z - 0.04, 'CH2', 'root')
        span(-0.07, -0.05, sgn * (X + 0.015) - 0.015, sgn * (X + 0.015) + 0.015, Z - 0.1, Z - 0.04, 'CH2', 'root')
        span(0.05, 0.07, sgn * (X + 0.015) - 0.015, sgn * (X + 0.015) + 0.015, Z - 0.1, Z - 0.04, 'CH2', 'root')
    # lid propped open: each closed-lid box is turned -100 deg about the rear hinge line (x axis at y = Y + 0.01, z = Z)
    th = math.radians(-100)
    hy, hz = Y + 0.01, Z

    def lid_box(cy, cz, size, k):
        dy, dz = cy - hy, cz - hz
        y2 = dy * math.cos(th) - dz * math.sin(th)
        z2 = dy * math.sin(th) + dz * math.cos(th)
        K.box((0, hy + y2, hz + z2), size, k, 'lid', (-100, 0, 0))

    lid_box(0.0, Z + 0.025, (2 * X + 0.02, 2 * Y + 0.02, 0.05), 'FW')
    lid_box(0.0, Z - 0.01, (2 * X - 2 * w, 2 * Y - 2 * w, 0.02), 'F2')
    lid_box(-Y + 0.01, Z + 0.055, (2 * X + 0.02, 0.04, 0.01), 'F2')


# ---------- wall pieces and the sink ----------
def build_pass_shelf(K):
    """wooden dish-pass shelf on two wall brackets: four round plate spots and a brass bell at the end"""
    span = K.span
    span(-0.11, 0.11, -0.6, 0.6, 0.2, 0.245, 'W1', 'root')
    span(-0.115, -0.1, -0.6, 0.6, 0.2, 0.215, 'W2', 'root')                    # front edge
    for x in (-0.42, -0.21, 0.0, 0.21):                                        # plate spots
        disc(span, 0.075, 0.245, 0.25, 'W3', 'root', cx=x, step=0.025)
        disc(span, 0.055, 0.245, 0.252, 'W2', 'root', cx=x, step=0.025)
    for x in (-0.45, 0.45):                                                    # brackets
        span(0.07, 0.11, x - 0.02, x + 0.02, 0.0, 0.2, 'W2', 'root')
        K.limb((x, 0.08, 0.02), (x, -0.06, 0.195), 0.03, 0.03, 'W3', 'root')
    disc(span, 0.045, 0.245, 0.26, 'W3', 'root', cx=0.45, step=0.015)          # bell
    disc(span, 0.04, 0.26, 0.29, 'GB', 'bell', cx=0.45, step=0.015)
    disc(span, 0.032, 0.29, 0.31, 'G2', 'bell', cx=0.45, step=0.015)
    disc(span, 0.02, 0.31, 0.32, 'G3', 'bell', cx=0.45, step=0.015)
    span(-0.006, 0.006, 0.444, 0.456, 0.32, 0.34, 'G2', 'bell')


def plate_upright(K, cx, cy, r, bone='root'):
    """dinner plate standing on edge (in the x-z plane): blue rim disc behind a white face"""
    step = 0.02
    n = int(round(2 * r / step))
    for i in range(n):
        zc = -r + (i + 0.5) * step
        w = math.sqrt(max(r * r - zc * zc, 0))
        if w < 0.01:
            continue
        K.span(cy, cy + 0.008, cx - w, cx + w, r + zc - step / 2, r + zc + step / 2, 'PB', bone)
        wi = math.sqrt(max((r - 0.012) ** 2 - zc * zc, 0))
        if wi > 0.008:
            K.span(cy - 0.006, cy, cx - wi, cx + wi, r + zc - step / 2, r + zc + step / 2, 'PL', bone)


def build_sink(K):
    """stainless counter sink: recessed basin, swan-neck tap, ribbed drainboard with a wire rack of plates"""
    span = K.span
    X, Y, Z = 0.42, 0.26, 0.14
    bx0, bx1, by0, by1 = -0.38, 0.02, -0.2, 0.14
    span(-Y, Y, -X, X, 0.0, Z - 0.03, 'S2', 'root')                            # cabinet top block (hidden mostly)
    span(-Y, by0, -X, X, Z - 0.03, Z, 'ST', 'root')                            # rim around the basin
    span(by1, Y, -X, X, Z - 0.03, Z, 'ST', 'root')
    span(by0, by1, -X, bx0, Z - 0.03, Z, 'ST', 'root')
    span(by0, by1, bx1, X, Z - 0.03, Z, 'ST', 'root')
    span(by0, by1, bx0, bx1, 0.025, 0.03, 'S4', 'root')                         # basin floor (dark = deep)
    span(by0, by1, bx0, bx1, 0.03, Z - 0.03, 'HK', 'root')
    span(by0 + 0.01, by1 - 0.01, bx0 + 0.01, bx1 - 0.01, Z - 0.032, Z - 0.03, 'S4', 'root')
    disc(span, 0.025, Z - 0.03, Z - 0.029, 'S3', 'root', cx=-0.18, cy=-0.03, step=0.01)   # drain
    span(-Y - 0.004, -Y, -X, X, 0.0, Z, 'S3', 'root')                           # front face
    for i in range(7):                                                         # drainboard ribs
        y = by0 + 0.02 + i * 0.045
        span(y, y + 0.012, 0.06, 0.4, Z, Z + 0.006, 'S3', 'root')
    span(0.17, 0.22, -0.2, -0.15, Z, Z + 0.03, 'S3', 'root')                   # tap base
    K.limb((-0.175, 0.195, Z + 0.02), (-0.175, 0.195, Z + 0.24), 0.026, 0.026, 'S3', 'root')
    K.limb((-0.175, 0.195, Z + 0.24), (-0.175, 0.07, Z + 0.25), 0.024, 0.024, 'S3', 'root')
    K.limb((-0.175, 0.07, Z + 0.25), (-0.175, 0.06, Z + 0.19), 0.022, 0.022, 'S3', 'root')
    K.box((-0.13, 0.195, Z + 0.17), (0.06, 0.02, 0.016), 'S2', 'root')          # tap handle
    # wire dish rack on the drainboard with three plates on edge
    rx0, rx1, ry0, ry1, rz = 0.08, 0.38, -0.12, 0.16, Z + 0.006
    for x in (rx0, rx1):
        span(ry0, ry1, x - 0.006, x + 0.006, rz, rz + 0.012, 'S3', 'root')
        span(ry0, ry1, x - 0.006, x + 0.006, rz + 0.09, rz + 0.1, 'S3', 'root')
    for y in (ry0, ry1):
        span(y - 0.006, y + 0.006, rx0, rx1, rz, rz + 0.012, 'S3', 'root')
        span(y - 0.006, y + 0.006, rx0, rx1, rz + 0.09, rz + 0.1, 'S3', 'root')
    for x in (rx0, rx1):
        for y in (ry0, ry1):
            span(y - 0.006, y + 0.006, x - 0.006, x + 0.006, rz, rz + 0.1, 'S3', 'root')
    for i, y in enumerate((-0.06, 0.0, 0.06)):
        plate_upright(K, 0.2 + i * 0.03, y, 0.11, f'plate{i + 1}')
    K.box((-0.175, 0.06, Z + 0.172), (0.014, 0.014, 0.02), 'F3', 'drip')            # drop gathering on the tap
    disc(span, 0.035, rz, rz + 0.07, 'F3', 'root', cx=0.33, cy=0.1, step=0.014)  # cup


def build_utensil_rail(K):
    """wall rail with S-hooks: spatula, ladle, skimmer and a small pot hanging, each on its own bone to sway"""
    span = K.span
    span(0.03, 0.05, -0.38, 0.38, 0.6, 0.62, 'S3', 'root')
    for x in (-0.38, 0.38):
        span(0.03, 0.08, x - 0.015, x + 0.015, 0.59, 0.63, 'S2', 'root')
        span(0.06, 0.08, x - 0.03, x + 0.03, 0.56, 0.66, 'S4', 'root')
    xs = (-0.24, -0.08, 0.08, 0.24)
    for i, x in enumerate(xs):
        b = f'tool{i + 1}'
        span(0.035, 0.045, x - 0.005, x + 0.005, 0.56, 0.61, 'S4', b)          # S-hook
        span(0.035, 0.045, x - 0.012, x + 0.005, 0.555, 0.565, 'S4', b)
    x = xs[0]                                                                  # spatula: black handle, steel blade
    span(0.03, 0.05, x - 0.012, x + 0.012, 0.38, 0.56, 'HK', 'tool1')
    span(0.035, 0.045, x - 0.006, x + 0.006, 0.3, 0.38, 'ST', 'tool1')
    span(0.034, 0.046, x - 0.045, x + 0.045, 0.2, 0.3, 'S3', 'tool1')
    for k in range(3):
        span(0.033, 0.035, x - 0.03 + k * 0.03 - 0.004, x - 0.03 + k * 0.03 + 0.004, 0.22, 0.28, 'S4', 'tool1')
    x = xs[1]                                                                  # ladle
    span(0.035, 0.045, x - 0.008, x + 0.008, 0.28, 0.56, 'S3', 'tool2')
    span(0.03, 0.05, x - 0.012, x + 0.012, 0.48, 0.56, 'HK', 'tool2')
    disc(span, 0.05, 0.2, 0.28, 'ST', 'tool2', cx=x, cy=0.04, step=0.02)
    disc(span, 0.035, 0.16, 0.2, 'S2', 'tool2', cx=x, cy=0.04, step=0.02)
    x = xs[2]                                                                  # skimmer: mesh disc on edge
    span(0.035, 0.045, x - 0.008, x + 0.008, 0.3, 0.56, 'S3', 'tool3')
    span(0.03, 0.05, x - 0.012, x + 0.012, 0.48, 0.56, 'HK', 'tool3')
    r, cz = 0.065, 0.235
    n = 7
    for i in range(n):
        zc = -r + (i + 0.5) * 2 * r / n
        w = math.sqrt(max(r * r - zc * zc, 0))
        span(0.036, 0.044, x - w, x + w, cz + zc - 0.004, cz + zc + 0.004, 'S2', 'tool3')
    for i in range(-3, 4):
        w = math.sqrt(max(r * r - (i * 0.018) ** 2, 0))
        span(0.035, 0.045, x + i * 0.018 - 0.003, x + i * 0.018 + 0.003, cz - w, cz + w, 'S3', 'tool3')
    x = xs[3]                                                                  # small pot hanging by its handle
    span(0.035, 0.045, x - 0.008, x + 0.008, 0.36, 0.56, 'HK', 'tool4')
    ring(span, 0.06, 0.075, 0.22, 0.36, 'ST', 'tool4', cx=x, cy=0.04, step=0.025)
    disc(span, 0.075, 0.2, 0.22, 'S2', 'tool4', cx=x, cy=0.04, step=0.025)
    ring(span, 0.07, 0.08, 0.34, 0.36, 'S3', 'tool4', cx=x, cy=0.04, step=0.025)


RAIL_BONES = BONES + [(f'tool{i + 1}', (x, 0.04, 0.6), (x, 0.04, 0.5), 'root') for i, x in enumerate((-0.24, -0.08, 0.08, 0.24))]
RAIL_CLIPS = {'Idle': (120, lambda f: {f'tool{i + 1}': (4 * math.sin(TAU * f / 120 + i * 1.3), 0, 2 * math.sin(TAU * f / 60 + i)) for i in range(4)})}


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
L = 120

FAN_PROP_BONES = BONES + [bone('fan', (-0.25, 0, 0.0))]
FAN_PROP_CLIPS = {'Idle': (L, lambda f: {'fan': (0, -gust(f, L, 6, at=0.3, width=0.4), 0)})}   # breeze lifts the paddle off the table

SACK_BONES = BONES + [bone('coal', (0, 0, 0.5))]
SACK_CLIPS = {'Idle': (L, lambda f: {'coal': (wave(f, L, 9) + wobble(f - 60, 7), wave(f, L, 7, 1, 1.6), 0)})}   # heap shifts, a lump settles

EMBER_BONES = BONES + [bone('core', (0, 0, 0.0)), bone('coal', (0, 0, 0.15))]
EMBER_CLIPS = {'Idle': (L, lambda f: {'coal': drift(f, L, 4), 'core': (0, 0, wave(f, L, 1, 2))})}
EMBER_SCALES = {'Idle': lambda f: {'core': flicker(f, 0.7, 0.85, 1.1), 'coal': 1.0}}   # the hot core breathes between the lumps


def _tongs(f):   # spring tongs: the arms ease open and snap back
    a = 4 * (0.5 - 0.5 * math.cos(TAU * f / L)) + abs(wobble(f - 60, 1.5, 6, 8))
    return {'armL': (0, 0, -a), 'armR': (0, 0, a)}


TONGS_BONES = BONES + [bone('armL', (0.13, 0.008, 0.006)), bone('armR', (0.13, -0.008, 0.006))]
TONGS_CLIPS = {'Idle': (L, _tongs)}

MORTAR_BONES = BONES + [bone('pestle', (-0.01, 0.01, 0.08))]
MORTAR_CLIPS = {'Idle': (L, lambda f: {'pestle': (0, 0, wave(f, L, 18) + wave(f, L, 4, 3))})}   # pestle rolls round the rim

CRATE_BONES = BONES + [bone('fish', (-0.02, 0.0, 0.275))]
CRATE_CLIPS = {'Idle': (L, lambda f: {'fish': (wobble(f - 30, 8, 6, 8), 0, wobble(f - 30, 14, 6, 8) + wobble(f - 80, 8, 5, 6))})}   # the fish flips on the ice

BASKET_BONES = BONES + [bone('basket', (0.15, 0, 0.0))]
BASKET_CLIPS = {'Idle': (L, lambda f: {'basket': (0, abs(wobble(f - 20, 4)), 0)})}

COOLER_BONES = BONES + [bone('lid', (0, 0.2, 0.32))]
COOLER_CLIPS = {'Idle': (L, lambda f: {'lid': sway(f, L, 5)})}   # propped lid nods in the breeze

PASS_BONES = BONES + [bone('bell', (0.45, 0, 0.26))]
PASS_CLIPS = {'Idle': (L, lambda f: {'bell': (wobble(f - 40, 18, 8, 6), wobble(f - 42, 12, 8, 6), 0)})}   # the bell rings itself a little

SINK_BONES = BONES + [bone(f'plate{i + 1}', (0.2 + i * 0.03, -0.06 + i * 0.06, 0.146)) for i in range(3)] + \
    [bone('drip', (-0.175, 0.06, 0.33))]
SINK_CLIPS = {'Idle': (L, lambda f: {**{f'plate{i + 1}': (wave(f, L, 8, 1, i * 1.1), 0, 0) for i in range(3)}, 'drip': (0, 0, 0)})}


def _drip(f):   # a drop swells on the tap mouth, falls (snaps away), twice per loop
    u = (f % 60) / 60
    return {'drip': max(0.05, u ** 1.5 * 1.3) if u < 0.92 else 0.05}


SINK_SCALES = {'Idle': _drip}
