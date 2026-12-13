# ชุด Q จานชามบนโต๊ะ (ref: design/refs/equipment/Q-tableware.jpg). Units metres at real size, Z up, front = -Y.
# Wrappers set STUDS = 6.0: x2 game scale for hand-held things (user 2026-12-10 picked B, same as Trays / RicePlate).
# Plain math only (no mathutils) so clipscale.py can import the wrappers for GLASS.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from foodkit import ell
from idlekit import part, bone, wave, drift, settle, wobble, rattle, gust


def _rows(r, cy, step, q):
    n = int(round(2 * r / step))
    for i in range(n):
        y0 = cy - r + i * step
        yc = y0 + step / 2
        w = math.sqrt(max(r * r - (yc - cy) ** 2, 0))
        if w > step * 0.3:
            yield y0, y0 + step, round(w / q) * q


def disc(span, r, z0, z1, k, bone, cx=0.0, cy=0.0, step=0.02, q=0.002):
    """stepped disc; half-widths snap to q (kitchenkit snaps to 1 cm, which eats the walls of small cups)"""
    for y0, y1, w in _rows(r, cy, step, q):
        span(y0, y1, cx - w, cx + w, z0, z1, k, bone)


def ring(span, r_in, r_out, z0, z1, k, bone, cx=0.0, cy=0.0, step=0.02, q=0.002):
    for y0, y1, w in _rows(r_out, cy, step, q):
        yc = (y0 + y1) / 2
        hi = math.sqrt(max(r_in * r_in - (yc - cy) ** 2, 0)) if abs(yc - cy) < r_in else 0
        hi = round(hi / q) * q
        if hi <= 0 or hi >= w - q / 2:
            if hi <= 0:
                span(y0, y1, cx - w, cx + w, z0, z1, k, bone)
            else:   # wall thinner than one snap: keep a thin wall rather than none
                span(y0, y1, cx - w, cx - w + q * 2, z0, z1, k, bone)
                span(y0, y1, cx + w - q * 2, cx + w, z0, z1, k, bone)
        else:
            span(y0, y1, cx - w, cx - hi, z0, z1, k, bone)
            span(y0, y1, cx + hi, cx + w, z0, z1, k, bone)

TAU = math.tau
STUDS = 6.0
PALETTE = dict(
    PL='f4f6f8', PS='d5dbe2', PR='e6ebf0', PB='3d6fc4', P2='9fb6dc',
    LG='3f9e3a', LD='2f7d2c', LM='8fd06a',
    SR='c8432c', SC='e8a23a', SG='6aa84f', SB='7a3418', FA='b0642a',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', S4='7d848e',
    GA='d4eef8', WA='a9d8ee', IE='f2fbff',
    JB='3f76c8', J2='2c5aa6',
    LJ='b5e07a', LK='d6f0a8', SW='f6f6f6',
    TP='f29bb8', T2='d97898', TW='ffffff',
    FB='efe6d2', F2='cfc2a3', SP='e8834a', SM='b98a4a',
)
GLOW = set()
GLASS = {'GA'}
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None)]
STATIC = {'Idle': (60, lambda f: {})}
CUP_TOOLS = (('s', -30, -14), ('f', -10, -6), ('s', 12, 8), ('f', 32, 15))
JARS = ((-0.04, -0.04), (0.04, -0.04), (-0.04, 0.04), (0.04, 0.04))


def plate(K, ax, ay, z, bone='root', v=0.01, rim=0.022, h=0.022, stripe=True):
    """enamel plate: foot, flat well, raised rim, blue stripe on the rim top"""
    ell(K, ax * 0.68, ay * 0.68, z, z + h * 0.3, 'PS', bone, v)
    ell(K, ax, ay, z + h * 0.3, z + h * 0.7, 'PL', bone, v)
    ell(K, ax, ay, z + h * 0.7, z + h, 'PR', bone, v, ax - rim, ay - rim)
    if stripe:
        ell(K, ax - rim * 0.25, ay - rim * 0.25, z + h, z + h + 0.004, 'PB', bone, v, ax - rim * 0.7, ay - rim * 0.7)


def build_plate(K):
    with part(K, 'plate'):
        plate(K, 0.13, 0.13, 0.0)


def build_leaf_plate(K):
    with part(K, 'plate'):
        plate(K, 0.17, 0.11, 0.0, rim=0.024, stripe=False)
    with part(K, 'leaf'):
        _leaf_liner(K)


def _leaf_liner(K):
    # banana leaf liner: pointed oval, midrib along x, slanted veins in two greens
    z = 0.016
    for j in range(-6, 6):
        yc = (j + 0.5) * 0.01
        w = 0.145 * math.sqrt(max(1 - (yc / 0.064) ** 2, 0)) ** 0.8
        if w < 0.01:
            continue
        x = -w
        while x < w:
            x1 = min(x + 0.025, w)
            band = int(round((x + abs(yc) * 1.2) / 0.025))
            K.span(yc - 0.005, yc + 0.005, x, x1, z, z + 0.006, 'LG' if band % 2 == 0 else 'LD', 'root')
            x = x1
    K.span(-0.004, 0.004, -0.15, 0.13, z + 0.006, z + 0.01, 'LM', 'root')


def faceted_wall(K, r_out, r_in, z0, z1, keys, bone, v=0.01, layer=0.012):
    """stack of stepped rings: keys cycles per layer so a pattern band reads"""
    z, i = z0, 0
    while z < z1 - 1e-6:
        zz = min(z + layer, z1)
        ro = r_out(z - z0) if callable(r_out) else r_out
        ri = r_in(z - z0) if callable(r_in) else r_in
        ring(K.span, ri, ro, z, zz, keys[i % len(keys)], bone, step=v)
        z, i = zz, i + 1


def build_bowl(K):
    """white curry bowl, flared, blue pattern band near the top"""
    with part(K, 'bowl'):
        _bowl(K)


def _bowl(K):
    disc(K.span, 0.045, 0.0, 0.01, 'PS', 'root', step=0.01)
    disc(K.span, 0.06, 0.01, 0.02, 'PL', 'root', step=0.01)
    keys = ['PL', 'PL', 'PL', 'P2', 'PB', 'P2', 'PL']
    faceted_wall(K, lambda d: 0.062 + d * 0.45, lambda d: 0.05 + d * 0.45, 0.02, 0.1, keys, 'root')
    ring(K.span, 0.085, 0.1, 0.1, 0.108, 'PR', 'root', step=0.01)


def build_dip_cup(K):
    """small cup of fish sauce with chili: amber sauce sits inside the wall, chili and garlic float on top"""
    disc(K.span, 0.03, 0.0, 0.008, 'PS', 'root', step=0.008)
    faceted_wall(K, lambda d: 0.038 + d * 0.3, lambda d: 0.03 + d * 0.3, 0.008, 0.045, ['PL', 'PL', 'PB'], 'root', v=0.008, layer=0.0125)
    disc(K.span, 0.03, 0.008, 0.034, 'FA', 'root', step=0.008)          # sauce: radius kept inside the wall's inner face
    rng = random.Random(4)
    for _ in range(8):
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.02)
        x, y = r * math.cos(a), r * math.sin(a)
        with part(K, 'bits'):
            K.span(y - 0.004, y + 0.004, x - 0.004, x + 0.004, 0.034, 0.037, rng.choice(['SR', 'SR', 'SG', 'TW']), 'root')


def build_plate_stack(K):
    # hidden plates are just a solid disc each (white body + blue edge line); only the top plate has its well and rim
    for i in range(5):
        z = i * 0.024
        disc(K.span, 0.09, z, z + 0.006, 'PS', 'root', step=0.018)
        disc(K.span, 0.13, z + 0.006, z + 0.019, 'PL', 'root', step=0.018)
        disc(K.span, 0.13, z + 0.019, z + 0.024, 'PB', 'root', step=0.018)
    with part(K, 'top'):
        plate(K, 0.13, 0.13, 5 * 0.024)


def spoon(K, cx, cy, yaw, z, bone='root', k='ST', k2='S2'):
    """Thai soup spoon: thin handle with a rounded end, narrow neck, oval bowl stepped from boxes with a darker hollow"""
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    P = lambda u, w=0.0, zz=0.0: (cx + u * c - w * s, cy + u * s + w * c, z + zz)
    R = (0, 0, yaw)
    K.limb(P(-0.09), P(0.028), 0.011, 0.005, k, bone)                      # handle
    K.box(P(-0.095, 0, 0.0), (0.022, 0.016, 0.005), k, bone, R)             # rounded end
    K.box(P(-0.095, 0, 0.0), (0.014, 0.022, 0.005), k, bone, R)
    K.box(P(0.031, 0, 0.002), (0.01, 0.009, 0.006), k, bone, R)             # neck
    for u0, u1, w in ((0.035, 0.043, 0.022), (0.043, 0.054, 0.034), (0.054, 0.077, 0.04), (0.077, 0.088, 0.034), (0.088, 0.095, 0.022)):
        K.box(P((u0 + u1) / 2, 0, 0.004), (u1 - u0, w, 0.008), k, bone, R)    # oval bowl
    for u0, u1, w in ((0.046, 0.056, 0.022), (0.056, 0.075, 0.028), (0.075, 0.084, 0.02)):
        K.box(P((u0 + u1) / 2, 0, 0.0085), (u1 - u0, w, 0.002), k2, bone, R)  # hollow


def fork(K, cx, cy, yaw, z, bone='root', k='ST', k2='S2'):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    P = lambda u, w=0.0, zz=0.0: (cx + u * c - w * s, cy + u * s + w * c, z + zz)
    K.limb(P(-0.1), P(0.03), 0.014, 0.006, k, bone)
    K.box(P(-0.1, 0, 0.003), (0.02, 0.018, 0.006), k2, bone, (0, 0, yaw))
    K.box(P(0.045, 0, 0.003), (0.03, 0.036, 0.006), k, bone, (0, 0, yaw))
    for w in (-0.014, -0.005, 0.005, 0.014):
        K.box(P(0.08, w, 0.003), (0.042, 0.006, 0.006), k, bone, (0, 0, yaw))


def build_cutlery(K):
    spoon(K, 0.0, 0.0, 35, 0.004, bone='spoon')
    fork(K, 0.0, 0.0, 145, 0.012, bone='fork')


def build_cutlery_cup(K):
    faceted_wall(K, 0.05, 0.042, 0.0, 0.11, ['ST', 'S3', 'ST', 'S2'], 'root', v=0.01, layer=0.0275)
    disc(K.span, 0.045, 0.0, 0.008, 'S4', 'root', step=0.01)
    ring(K.span, 0.046, 0.054, 0.104, 0.112, 'S3', 'root', step=0.01)
    # spoons and forks standing, fanned out
    for i, (kind, ang, tilt) in enumerate(CUP_TOOLS):
        with part(K, f'u{i + 1}'):
            a = math.radians(ang)
            bx, by = 0.018 * math.sin(a), 0.012 * math.cos(a) - 0.004
            top = (bx + 0.11 * math.sin(math.radians(tilt)), by - 0.01, 0.2)
            K.limb((bx, by, 0.03), top, 0.012, 0.006, 'ST', 'root')
            if kind == 's':
                for dz, hh, ww in ((0.012, 0.014, 0.024), (0.03, 0.024, 0.036), (0.05, 0.016, 0.026)):
                    K.box((top[0] + math.sin(math.radians(tilt)) * dz, top[1], top[2] + dz), (ww, 0.01, hh), 'S3', 'root', (0, tilt, 0))
            else:
                K.box((top[0], top[1], top[2] + 0.01), (0.03, 0.008, 0.02), 'S3', 'root', (0, tilt, 0))
                for w in (-0.011, -0.004, 0.004, 0.011):
                    K.box((top[0] + w, top[1], top[2] + 0.035), (0.005, 0.006, 0.035), 'S3', 'root', (0, tilt, 0))


def ice(K, cx, cy, z, s, rng, bone='root'):
    K.box((cx, cy, z), (s, s, s), 'IE', bone, (rng.uniform(-20, 20), rng.uniform(-20, 20), rng.uniform(0, 90)))


def build_glass(K):
    """faceted water glass with ice cubes; the water and the glass are see-through"""
    rng = random.Random(7)
    disc(K.span, 0.034, 0.0, 0.012, 'GA', 'root', step=0.008)
    faceted_wall(K, lambda d: 0.036 + d * 0.12, lambda d: 0.03 + d * 0.12, 0.012, 0.14, ['GA'], 'root', v=0.008, layer=0.032)
    disc(K.span, 0.034, 0.012, 0.11, 'WA', 'water', step=0.008)
    for x, y, z in ((-0.01, -0.008, 0.105), (0.012, 0.006, 0.1), (0.0, 0.012, 0.08), (-0.012, 0.01, 0.06)):
        ice(K, x, y, z, 0.022, rng, 'ice')


def build_jug(K):
    """water jug: clear body with water, blue lid, handle and spout"""
    disc(K.span, 0.06, 0.0, 0.01, 'GA', 'root', step=0.01)
    faceted_wall(K, 0.065, 0.057, 0.01, 0.2, ['GA'], 'root', v=0.01, layer=0.0475)
    disc(K.span, 0.057, 0.01, 0.16, 'WA', 'water', step=0.01)
    disc(K.span, 0.068, 0.2, 0.225, 'JB', 'lid', step=0.01)
    disc(K.span, 0.05, 0.225, 0.235, 'J2', 'lid', step=0.01)
    K.span(-0.012, 0.012, -0.03, 0.03, 0.235, 0.245, 'JB', 'lid')          # lid grip
    K.span(-0.02, 0.02, -0.095, -0.06, 0.18, 0.205, 'GA', 'root')            # spout (-x side)
    K.span(-0.014, 0.014, 0.065, 0.1, 0.175, 0.195, 'JB', 'root')            # handle (+x side)
    K.span(-0.014, 0.014, 0.085, 0.1, 0.05, 0.195, 'JB', 'root')
    K.span(-0.014, 0.014, 0.065, 0.1, 0.04, 0.06, 'JB', 'root')


def build_lime_juice(K):
    """iced lime juice: tall glass, pale green drink, ice, white straw"""
    rng = random.Random(3)
    disc(K.span, 0.036, 0.0, 0.012, 'GA', 'root', step=0.008)
    faceted_wall(K, 0.04, 0.034, 0.012, 0.16, ['GA'], 'root', v=0.008, layer=0.037)
    disc(K.span, 0.034, 0.012, 0.13, 'LJ', 'water', step=0.008)
    for x, y, z in ((-0.01, -0.01, 0.125), (0.012, 0.004, 0.12), (0.0, 0.014, 0.1)):
        ice(K, x, y, z, 0.022, rng, 'ice')
    K.limb((0.005, 0.0, 0.03), (0.045, 0.01, 0.22), 0.009, 0.009, 'SW', 'straw')
    K.box((-0.02, -0.03, 0.15), (0.03, 0.006, 0.02), 'LK', 'root', (0, 0, -20))   # lime slice on the rim


def build_condiments(K):
    """steel wire caddy with four glass jars: chili flakes, fish sauce with chili, pickled chili, sugar; small spoons"""
    span = K.span
    span(-0.08, 0.08, -0.08, 0.08, 0.0, 0.008, 'S2', 'root')                     # base tray
    for x in (-0.08, 0.072):
        for y in (-0.08, 0.072):
            span(y, y + 0.008, x, x + 0.008, 0.0, 0.09, 'ST', 'root')            # corner posts
    for z in (0.05, 0.085):
        span(-0.08, -0.072, -0.08, 0.08, z, z + 0.006, 'ST', 'root')
        span(0.072, 0.08, -0.08, 0.08, z, z + 0.006, 'ST', 'root')
        span(-0.08, 0.08, -0.08, -0.072, z, z + 0.006, 'ST', 'root')
        span(-0.08, 0.08, 0.072, 0.08, z, z + 0.006, 'ST', 'root')
    span(-0.004, 0.004, -0.004, 0.004, 0.008, 0.2, 'S3', 'root')                  # centre handle
    span(-0.004, 0.004, -0.035, 0.035, 0.19, 0.2, 'S3', 'root')
    span(-0.004, 0.004, -0.035, -0.027, 0.15, 0.2, 'S3', 'root')
    span(-0.004, 0.004, 0.027, 0.035, 0.15, 0.2, 'S3', 'root')
    fills = (('SR', 'SC'), ('SB', 'SR'), ('SG', 'LM'), ('TW', 'PS'))
    for i, ((cx, cy), (k1, k2)) in enumerate(zip(JARS, fills)):
        sb = f'sp{i + 1}'
        disc(span, 0.03, 0.008, 0.075, k1, 'root', cx=cx, cy=cy, step=0.01)
        disc(span, 0.022, 0.075, 0.08, k2, 'root', cx=cx, cy=cy, step=0.01)
        ring(span, 0.03, 0.036, 0.008, 0.12, 'GA', 'root', cx=cx, cy=cy, step=0.012)
        K.limb((cx, cy, 0.07), (cx + 0.02, cy - 0.01, 0.17), 0.008, 0.005, 'S3', sb)   # spoon handle
        K.box((cx + 0.022, cy - 0.011, 0.175), (0.016, 0.006, 0.018), 'S3', sb)


def build_tissue(K):
    """pink tissue box with a white tissue sticking up"""
    span = K.span
    span(-0.06, 0.06, -0.09, 0.09, 0.0, 0.09, 'TP', 'root')
    span(-0.062, 0.062, -0.092, 0.092, 0.0, 0.015, 'T2', 'root')
    span(-0.062, 0.062, -0.092, 0.092, 0.09, 0.1, 'T2', 'root')
    span(-0.02, 0.02, -0.06, 0.06, 0.1, 0.104, 'TW', 'root')                    # slot
    K.box((0.0, 0.0, 0.13), (0.07, 0.01, 0.06), 'TW', 'tissue', (8, 0, 10))
    K.box((0.015, 0.005, 0.165), (0.05, 0.01, 0.03), 'TW', 'tissue', (-12, 0, -15))


TISSUE_BONES = BONES + [('tissue', (0, 0, 0.1), (0, 0, 0.18), 'root')]
TISSUE_CLIPS = {'Idle': (90, lambda f: {'tissue': (5 * math.sin(TAU * f / 90), 3 * math.sin(TAU * f / 45), 0)})}


def build_dirty_plate(K):
    """after the meal: fish skeleton, prawn shells, sauce smears, spoon and fork left on the plate"""
    with part(K, 'plate'):
        _dirty(K)


def _dirty(K):
    plate(K, 0.14, 0.14, 0.0)
    z = 0.016
    rng = random.Random(11)
    for _ in range(9):                                                         # sauce smears
        a, r = rng.uniform(0, TAU), rng.uniform(0.02, 0.1)
        x, y = r * math.cos(a), r * math.sin(a)
        K.span(y - 0.008, y + 0.008, x - 0.012, x + 0.012, z, z + 0.003, rng.choice(['SM', 'SR', 'SM']), 'root')
    # fish skeleton along x on a brown sauce bed so the cream bones read on the white plate
    ell(K, 0.1, 0.045, z, z + 0.003, 'SM', 'root', 0.01, cx=-0.01)
    z += 0.003
    K.span(-0.02, 0.02, -0.1, -0.06, z, z + 0.02, 'FB', 'root')
    K.span(-0.006, 0.006, -0.098, -0.09, z + 0.012, z + 0.02, 'SB', 'root')     # eye
    K.span(-0.006, 0.006, -0.06, 0.05, z + 0.003, z + 0.012, 'FB', 'root')
    for i in range(6):
        x = -0.05 + i * 0.017
        for sgn in (-1, 1):
            K.box((x + 0.004, sgn * 0.02, z + 0.006), (0.006, 0.04, 0.006), 'FB', 'root', (0, 0, sgn * 18))
    for sgn in (-1, 1):
        K.box((0.065, sgn * 0.012, z + 0.006), (0.03, 0.012, 0.005), 'FB', 'root', (0, 0, sgn * 30))
    # prawn shells and heads
    for x, y, yaw in ((0.0, -0.07, 20), (0.04, -0.06, -40)):
        K.box((x, y, z + 0.008), (0.035, 0.016, 0.014), 'SP', 'root', (0, 0, yaw))
        K.box((x + 0.02, y + 0.004, z + 0.01), (0.012, 0.012, 0.012), 'SC', 'root', (0, 0, yaw))
    spoon(K, 0.02, 0.06, -15, z + 0.006, bone='spoon')
    fork(K, 0.03, 0.035, -25, z + 0.01)


# ---------- idle clips (user 2026-12-12: every model moves; motion in the friend's style, see idlekit.py) ----------
L = 120


def lift(x, y, deg):
    """tilt that raises the point (x, y) from the bone head by deg (small-angle, world axes)"""
    r = math.hypot(x, y) or 1.0
    return (deg * y / r, -deg * x / r, 0)


def _settle(b, amp, f, r=0.13):
    """coin-wobble; the model rises by r * sin(tilt) so the low rim stays on the table"""
    rx, ry = settle(f, amp, 60)
    return {b: (rx, ry, 0), 'root_loc': (0, 0, r * math.sin(math.radians(math.hypot(rx, ry))))}


PLATE_BONES = BONES + [bone('plate', (0, 0, 0))]
PLATE_CLIPS = {'Idle': (L, lambda f: _settle('plate', 12, f))}   # set down: coin-wobble round the rim, then rests

LEAF_BONES = PLATE_BONES + [bone('leaf', (-0.15, 0, 0.016), 'plate')]
LEAF_CLIPS = {'Idle': (L, lambda f: {**_settle('plate', 8, f, 0.17), 'leaf': (0, -gust(f, L, 10, at=0.6, width=0.3), 0)})}   # breeze lifts the leaf tip

BOWL_BONES = BONES + [bone('bowl', (0, 0, 0))]
BOWL_CLIPS = {'Idle': (L, lambda f: _settle('bowl', 12, f, 0.1))}

DIP_BONES = BONES + [bone('bits', (0, 0, 0.034))]
DIP_CLIPS = {'Idle': (L, lambda f: {'bits': (wave(f, L, 8, 2), wave(f, L, 8, 2, 1.6), wave(f, L, 70))})}   # chili and garlic drift round the sauce

STACK_BONES = BONES + [bone('top', (0, 0, 0.12))]
STACK_CLIPS = {'Idle': (L, lambda f: _settle('top', 12, f))}   # the top plate was just put on: it wobbles and settles

_SPOON = ((0.053, 0.037, 0.004), (-0.131, -0.092))
CUTLERY_BONES = BONES + [bone('spoon', _SPOON[0]), bone('fork', (-0.08, 0.06, 0.012))]
CUTLERY_CLIPS = {'Idle': (L, lambda f: {'spoon': lift(*_SPOON[1], rattle(f - 20, 14, n=3, gap=10)),
                                        'fork': (0, 0, wave(f, L, 3))})}   # spoon teeters on its round bowl, taps down

CUP_BONES = BONES + [bone(f'u{i + 1}', (0.018 * math.sin(math.radians(a)), 0.012 * math.cos(math.radians(a)) - 0.004, 0.03))
                     for i, (_, a, _) in enumerate(CUP_TOOLS)]
CUP_CLIPS = {'Idle': (L, lambda f: {f'u{i + 1}': (wave(f, L, 6, 1, i * 1.3), wave(f, L, 4, 2, i * 0.8), 0) for i in range(4)})}

GLASS_BONES = BONES + [bone('water', (0, 0, 0.11)), bone('ice', (0, 0, 0.1), 'water')]
GLASS_CLIPS = {'Idle': (L, lambda f: {'water': drift(f, L, 3), 'ice': (wave(f, L, 10, 2), wave(f, L, 8, 2, 1.2), wave(f, L, 45))})}

JUG_BONES = BONES + [bone('water', (0, 0, 0.16)), bone('lid', (0.068, 0, 0.2))]
JUG_CLIPS = {'Idle': (L, lambda f: {'water': drift(f, L, 3), 'lid': (0, rattle(f - 40, 14, n=2, gap=8), 0)})}   # lid clicks on its catch

LIME_BONES = BONES + [bone('water', (0, 0, 0.13)), bone('ice', (0, 0, 0.12), 'water'), bone('straw', (0.005, 0, 0.03))]
LIME_CLIPS = {'Idle': (L, lambda f: {'water': drift(f, L, 3), 'ice': (wave(f, L, 10, 2), wave(f, L, 8, 2, 1.2), wave(f, L, 45)),
                                     'straw': (wave(f, L, 9), wave(f, L, 9, 1, math.pi / 2), 0)})}   # straw circles the glass

COND_BONES = BONES + [bone(f'sp{i + 1}', (x, y, 0.07)) for i, (x, y) in enumerate(JARS)]
COND_CLIPS = {'Idle': (L, lambda f: {f'sp{i + 1}': (wave(f, L, 9, 1, i * 1.3), wave(f, L, 5, 2, i), 0) for i in range(4)})}

_DSPOON = ((0.0828, 0.0432, 0.025), (-0.1545, 0.0414))
DIRTY_BONES = PLATE_BONES + [bone('spoon', _DSPOON[0], 'plate')]
DIRTY_CLIPS = {'Idle': (L, lambda f: {**_settle('plate', 8, f, 0.14), 'spoon': lift(*_DSPOON[1], rattle(f - 70, 14, n=3, gap=9))})}
