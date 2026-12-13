# ของแต่งหาด (set P) — ref: design/refs/land/P-beach-decor.jpg (approved 2026-12-12): hollow driftwood log, twisted
# driftwood branch, conch + scallop shells, a whole hairy coconut beside a split half, a heap of green fishing net with an
# orange float and rope, a sandcastle with a pink shell on the keep. Same scale as the palms (STUDS 4.5, user "A").
# Static props (one 'body' bone). No sand base plate: they sit on the beach Terrain.
# Wrappers: driftlog.py driftbranch.py shells.py coconuthalves.py netfloat.py sandcastle.py
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import landkit as L
from kitchenkit import disc, ring
from mathutils import Vector
from idlekit import part, bone, wave, wobble, gust, sway

STUDS = 4.5
PALETTE = dict(DW='dcd8cc', D2='bdb6a8', D3='a39b8c', DI='6e665a',
               CT='ecd0a2', C2='d4b080', CP='f4b8b4', SP='ec9cb0', S2='d47a92', SO='f2a46e', O2='d8844e', SC='f2e0bc', SB='dcc49a',
               NB='6e4424', N2='8a5630', N3='5a361c', FW='f6f2e4', FH='a06a3c',
               NG='44b07a', N4='2a7a56', OR='f07a2a', O3='d4601c', RP='c8a874', R2='a88a58',
               SA='e8cf94', SN='d4b878', S3='f2dfae', SD='8a6e40')
GLOW = set()
C, S = math.cos, math.sin
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None), ('body', (0, 0, 0), (0, 0, 0.3), 'root')]
STATIC = {'Idle': (60, lambda f: {})}
SCALLOPS = ((-0.35, 0.55, 0.34, 'SP', 'S2', -60), (0.55, 0.45, 0.26, 'SC', 'SB', -100), (-0.75, -0.15, 0.22, 'SO', 'O2', 20),
            (0.75, -0.35, 0.16, 'SC', 'SB', 140))
HALF = (-0.45, -0.2, 0.4)


def tube_x(K, x0, x1, cy, cz, r_out, r_in, keys, bone, step=0.075):
    """hollow cylinder lying along x (log): rows of boxes stacked in z, bark tone changes row by row"""
    n = int(round(2 * r_out / step))
    for i in range(n):
        z0 = cz - r_out + i * step
        zc = z0 + step / 2 - cz
        w = math.sqrt(max(r_out * r_out - zc * zc, 0))
        if w < step * 0.3:
            continue
        hi = math.sqrt(max(r_in * r_in - zc * zc, 0)) if abs(zc) < r_in else 0
        k = keys[i % len(keys)]
        if hi <= 0.01:
            K.span(cy - w, cy + w, x0, x1, z0, z0 + step, k, bone)
        else:
            K.span(cy - w, cy - hi, x0, x1, z0, z0 + step, k, bone)
            K.span(cy + hi, cy + w, x0, x1, z0, z0 + step, k, bone)


def build_log(K):
    r, ri = 0.4, 0.26
    tube_x(K, -1.2, 1.1, 0, r - 0.02, r, ri, ('DW', 'D2', 'DW', 'D3', 'DW', 'D2'), 'body')
    tube_x(K, -1.12, 1.1, 0, r - 0.02, ri + 0.02, ri - 0.04, ('DI',), 'body')                 # dark inside
    K.span(-ri, ri, 1.05, 1.12, 0.1, 0.62, 'D3', 'body')                                     # back end closed
    for x, seg in ((-0.7, 0.18), (0.2, 0.26), (0.75, 0.2)):                                  # bark cracks
        K.span(-0.05, 0.05, x, x + seg, 2 * r - 0.03, 2 * r + 0.005, 'D3', 'body')
    K.span(-r - 0.005, -r + 0.03, -0.35, 0.05, 0.3, 0.38, 'D3', 'body')
    # broken branch stubs: one up-and-back fork, one to the side, one small knob at the front
    L.plate(K, (0.1, 0.0, 0.74), (0.5, 0.1, 1.25), 0.13, 0.13, 'DW', 'twig')
    L.plate(K, (0.45, 0.09, 1.2), (0.42, 0.3, 1.5), 0.1, 0.1, 'D2', 'twig')
    L.plate(K, (0.42, 0.1, 1.15), (0.75, 0.05, 1.4), 0.1, 0.1, 'DW', 'twig')
    L.plate(K, (-0.4, -0.3, 0.35), (-0.3, -0.8, 0.12), 0.12, 0.12, 'D2', 'body')
    L.plate(K, (0.8, 0.3, 0.42), (0.95, 0.55, 0.2), 0.1, 0.1, 'DW', 'body')


def build_branch(K):
    # twisted driftwood lying on the sand: a trunk running back, two forks reaching up, short twigs
    pts = [(-1.0, 0.1, 0.14), (-0.5, -0.05, 0.2), (0.0, 0.08, 0.28), (0.5, -0.05, 0.3), (0.9, 0.15, 0.32)]
    for (a, b), w in zip(zip(pts, pts[1:]), (0.24, 0.22, 0.2, 0.17)):
        L.plate(K, a, b, w, w, 'D2', 'body', extend=0.08)
    L.plate(K, (-1.1, 0.05, 0.1), (-0.95, 0.2, 0.12), 0.26, 0.2, 'D3', 'body')              # split end
    L.plate(K, (-1.12, -0.12, 0.08), (-0.9, -0.08, 0.1), 0.14, 0.14, 'DW', 'body')
    forks = [((0.0, 0.08, 0.3), (0.25, 0.25, 0.85), (0.15, 0.3, 1.25)),
             ((0.55, -0.05, 0.32), (0.8, -0.2, 0.8), (1.05, -0.15, 1.05)),
             ((0.9, 0.15, 0.32), (1.3, 0.3, 0.45), (1.5, 0.5, 0.42))]
    for i, (a, b, c) in enumerate(forks):
        L.plate(K, a, b, 0.14, 0.14, 'DW', f'fork{i + 1}', extend=0.06)
        L.plate(K, b, c, 0.11, 0.11, 'D2', f'fork{i + 1}', extend=0.05)
    L.plate(K, (0.25, 0.25, 0.85), (0.45, 0.4, 1.0), 0.08, 0.08, 'DW', 'fork1')
    L.plate(K, (-0.5, -0.05, 0.2), (-0.6, -0.45, 0.1), 0.1, 0.1, 'DW', 'body')
    for x in (-0.6, 0.15, 0.6):   # grain lines
        L.plate(K, (x, -0.02, 0.31 + 0.02 * x), (x + 0.25, 0.0, 0.33 + 0.02 * x), 0.05, 0.02, 'D3', 'body')


def scallop(K, cx, cy, r, k, k2, yaw, bone):
    """scallop: a fan of ribs radiating from a hinge, domed, ribs alternate colour, two little ears at the hinge"""
    hinge = Vector((cx, cy, 0.03))
    n = 7
    for i in range(n):
        a = math.radians(yaw - 70 + 140 * i / (n - 1))
        d = Vector((C(a), S(a), 0))
        h = 0.06 + 0.05 * S(math.pi * i / (n - 1))
        tip = hinge + d * r + Vector((0, 0, h * 0.4))
        mid = hinge + d * r * 0.55 + Vector((0, 0, h))
        kk = k if i % 2 == 0 else k2
        L.plate(K, hinge, mid, r * 0.3, 0.06, kk, bone, extend=0.02)
        L.plate(K, mid, tip, r * 0.34, 0.05, kk, bone, extend=0.02)
    for sg in (-1, 1):
        a = math.radians(yaw + 180 + sg * 50)
        e = hinge + Vector((C(a), S(a), 0)) * r * 0.16
        K.span(e.y - r * 0.08, e.y + r * 0.08, e.x - r * 0.08, e.x + r * 0.08, 0.0, 0.06, k2, bone)


def build_shells(K):
    # conch lying on its side: a stepped spiral cone pointing +x, a flared pink lip opening toward -x
    for i, (x0, x1, r, k) in enumerate(((-0.25, -0.05, 0.22, 'CT'), (-0.05, 0.13, 0.19, 'C2'), (0.13, 0.28, 0.15, 'CT'),
                                         (0.28, 0.4, 0.11, 'C2'), (0.4, 0.5, 0.07, 'CT'), (0.5, 0.57, 0.035, 'C2'))):
        z = 0.22 + 0.015 * i
        K.span(-r, r, x0, x1, z - r, z + r, k, 'body')
        K.span(-r * 0.75, r * 0.75, x0 + 0.01, x1 - 0.01, z - r * 1.2, z + r * 1.2, k, 'body')
        if i < 4:   # spiral knobs on top
            K.span(-0.03, 0.03, x1 - 0.06, x1 - 0.01, z + r, z + r + 0.05, 'C2', 'body')
    K.span(-0.28, 0.06, -0.33, -0.25, 0.02, 0.42, 'CP', 'body')           # lip
    K.span(-0.32, -0.2, -0.3, -0.1, 0.02, 0.3, 'CP', 'body')
    K.span(-0.14, 0.0, -0.34, -0.31, 0.1, 0.34, 'S2', 'body')             # dark opening
    for i, (x, y, r, k, k2, yaw) in enumerate(SCALLOPS):
        scallop(K, x, y, r, k, k2, yaw, f'sc{i + 1}')


def ball(K, cx, cy, cz, r, keys, bone, step=0.07):
    n = int(round(2 * r / step))
    for i in range(n):
        z0 = cz - r + i * step
        zc = z0 + step / 2 - cz
        rr = math.sqrt(max(r * r - zc * zc, 0))
        if rr > 0.03:
            disc(K.span, round(rr / 0.01) * 0.01, z0, z0 + step, keys[i % len(keys)], bone, cx=cx, cy=cy, step=step)


def build_coconuts(K):
    rng = random.Random(2)
    # whole husked coconut, hairy: a stepped ball with fibre tufts poking out
    R, cx, cy = 0.42, 0.35, 0.15
    ball(K, cx, cy, R, R, ('NB', 'N2', 'NB'), 'body', step=0.12)
    for j in range(12):
        a, b = rng.uniform(0, math.tau), rng.uniform(-0.3, 1.2)
        d = Vector((C(a) * C(b), S(a) * C(b), S(b)))
        p = Vector((cx, cy, R)) + d * (R * 0.95)
        L.plate(K, p, p + (d + Vector((rng.uniform(-.5, .5), rng.uniform(-.5, .5), -0.3))).normalized() * 0.12, 0.05, 0.05,
                'N3' if j % 2 else 'N2', 'fibre')
    # split half: a bowl of husk, white flesh lining, hollow middle
    hx, hy, hr = HALF
    with part(K, 'half'):
        _half(K, hx, hy)


def _half(K, hx, hy):
    for i, (z0, z1, r) in enumerate(((0.0, 0.07, 0.24), (0.07, 0.14, 0.33), (0.14, 0.22, 0.38), (0.22, 0.3, 0.4), (0.3, 0.38, 0.4))):
        if i < 2:
            disc(K.span, r, z0, z1, 'NB', 'body', cx=hx, cy=hy, step=0.1)
        else:
            ring(K.span, r - 0.08, r, z0, z1, 'NB' if i % 2 else 'N2', 'body', cx=hx, cy=hy, step=0.1)
            ring(K.span, r - 0.15, r - 0.07, z0, z1 - 0.02, 'FW', 'body', cx=hx, cy=hy, step=0.1)
    disc(K.span, 0.22, 0.14, 0.16, 'FH', 'body', cx=hx, cy=hy, step=0.1)       # bottom of the bowl
    ring(K.span, 0.32, 0.4, 0.38, 0.4, 'N3', 'body', cx=hx, cy=hy, step=0.1)    # rim


def build_net(K):
    # heap of fishing net: a lumpy mound covered in a square mesh of thin cord with knots at the crossings
    def h(x, y):
        r = math.hypot(x / 0.95, y / 0.75)
        return max(0.0, 0.55 * (1 - r * r)) + 0.05 * S(x * 7) * C(y * 6)
    K.span(-0.5, 0.5, -0.62, 0.62, 0.0, 0.24, 'N4', 'body')                        # dark core so the mesh reads
    K.span(-0.36, 0.36, -0.45, 0.45, 0.24, 0.4, 'N4', 'body')
    g = 0.17
    xs = [i * g for i in range(-6, 7)]
    ys = [j * g for j in range(-5, 6)]
    def pt(x, y):
        return Vector((x, y, h(x, y) + 0.03))
    for x in xs:
        for (y0, y1) in zip(ys, ys[1:]):
            if h(x, y0) > 0.01 or h(x, y1) > 0.01:
                L.plate(K, pt(x, y0), pt(x, y1), 0.035, 0.035, 'NG', 'body', extend=0.02)
    for y in ys:
        for (x0, x1) in zip(xs, xs[1:]):
            if h(x0, y) > 0.01 or h(x1, y) > 0.01:
                L.plate(K, pt(x0, y), pt(x1, y), 0.035, 0.035, 'NG', 'body', extend=0.02)
    for x in xs:
        for y in ys:
            if h(x, y) > 0.02:
                p = pt(x, y)
                K.span(p.y - 0.03, p.y + 0.03, p.x - 0.03, p.x + 0.03, p.z - 0.03, p.z + 0.03, 'N4', 'body')
    # trailing net edge on the sand
    for i in range(5):
        x = 0.9 + 0.14 * i
        L.plate(K, (x, -0.5 + 0.1 * i, 0.02), (x, 0.2 + 0.05 * i, 0.02), 0.03, 0.03, 'NG', 'body')
    # rope from the net to the orange float, then the float (rounded box with a dark band)
    rope = [(0.5, 0.45, 0.25), (0.6, 0.75, 0.06), (0.85, 0.95, 0.05), (1.1, 0.85, 0.06), (1.25, 0.7, 0.12)]
    for a, b in zip(rope, rope[1:]):
        L.plate(K, a, b, 0.06, 0.06, 'RP', 'float', extend=0.03)
    fx, fy = 1.45, 0.6
    K.span(fy - 0.2, fy + 0.2, fx - 0.2, fx + 0.2, 0.02, 0.4, 'OR', 'float')
    K.span(fy - 0.16, fy + 0.16, fx - 0.23, fx + 0.23, 0.06, 0.36, 'OR', 'float')
    K.span(fy - 0.23, fy + 0.23, fx - 0.16, fx + 0.16, 0.06, 0.36, 'OR', 'float')
    K.span(fy - 0.21, fy + 0.21, fx - 0.21, fx + 0.21, 0.18, 0.23, 'O3', 'float')
    K.span(fy - 0.05, fy + 0.05, fx - 0.05, fx + 0.05, 0.4, 0.46, 'O3', 'float')


NET_BONES = BONES + [('float', (1.45, 0.6, 0.0), (1.45, 0.6, 0.4), 'root')]


def crenels(K, x0, x1, y0, y1, z, k, bone, s=0.12):
    """battlement teeth along the rim of a box top"""
    for (a0, a1, fixed, along_x) in ((x0, x1, y0, True), (x0, x1, y1 - s, True), (y0, y1, x0, False), (y0, y1, x1 - s, False)):
        n = max(2, int((a1 - a0) / (2 * s)))
        for i in range(n):
            if i % 2:
                continue
            c0 = a0 + (a1 - a0) * i / n
            c1 = c0 + (a1 - a0) / n
            if along_x:
                K.span(fixed, fixed + s, c0, c1, z, z + s, k, bone)
            else:
                K.span(c0, c1, fixed, fixed + s, z, z + s, k, bone)


def tower(K, cx, cy, w, h, bone):
    K.span(cy - w / 2, cy + w / 2, cx - w / 2, cx + w / 2, 0, h, 'SA', bone)
    K.span(cy - w / 2 - 0.03, cy + w / 2 + 0.03, cx - w / 2 - 0.03, cx + w / 2 + 0.03, h - 0.08, h, 'S3', bone)
    crenels(K, cx - w / 2 - 0.03, cx + w / 2 + 0.03, cy - w / 2 - 0.03, cy + w / 2 + 0.03, h, 'SA', bone, s=0.1)
    K.span(cy - w / 2 - 0.01, cy - w / 2, cx - 0.04, cx + 0.04, h * 0.55, h * 0.72, 'SD', bone)          # window slit
    for z in (h * 0.3, h * 0.62):   # pail-ridge lines in the sand
        K.span(cy - w / 2 - 0.005, cy + w / 2 + 0.005, cx - w / 2 - 0.005, cx + w / 2 + 0.005, z, z + 0.025, 'SN', bone)


def build_castle(K):
    # base mound
    K.span(-0.75, 0.75, -0.85, 0.85, 0, 0.12, 'SN', 'body')
    K.span(-0.62, 0.62, -0.72, 0.72, 0.12, 0.42, 'SA', 'body')
    crenels(K, -0.72, 0.72, -0.62, 0.62, 0.42, 'SA', 'body', s=0.12)
    K.span(-0.63, -0.62, -0.18, 0.18, 0.05, 0.36, 'SD', 'body')                                  # gate
    K.span(-0.64, -0.62, -0.22, 0.22, 0.36, 0.4, 'S3', 'body')
    for sx in (-1, 1):
        for sy in (-1, 1):
            tower(K, sx * 0.66, sy * 0.56, 0.32, 0.78 if sy < 0 else 0.7, 'body')
    # keep: a tall block in the middle with its own crenels and a pink scallop on top
    K.span(-0.3, 0.3, -0.3, 0.3, 0.42, 1.12, 'SA', 'body')
    K.span(-0.33, 0.33, -0.33, 0.33, 1.04, 1.12, 'S3', 'body')
    crenels(K, -0.33, 0.33, -0.33, 0.33, 1.12, 'SA', 'body', s=0.11)
    K.span(-0.31, -0.3, -0.07, 0.07, 0.72, 0.92, 'SD', 'body')
    K.span(-0.31, -0.3, -0.09, 0.09, 0.92, 0.95, 'S3', 'body')
    for i in range(6):   # pink scallop standing up on the keep
        a = math.radians(-60 + 24 * i)
        hz = 1.25
        L.plate(K, (0, 0.05, hz), (0.28 * S(a), 0.05, hz + 0.28 * C(a)), 0.1, 0.06, 'SP' if i % 2 else 'S2', 'shell', extend=0.03)
    for x in (-0.4, 0.1, 0.45):   # sand crumbs
        K.span(-0.85, -0.77, x, x + 0.08, 0, 0.06, 'SN', 'body')


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
CL = 120

LOG_BONES = BONES + [bone('twig', (0.1, 0.0, 0.74), 'body')]
LOG_CLIPS = {'Idle': (CL, lambda f: {'twig': (wave(f, CL, 2) + gust(f, CL, 3, at=0.4), wave(f, CL, 2, 2, 1), 0)})}   # dry stubs shiver in the wind

_FORKS = ((0.0, 0.08, 0.3), (0.55, -0.05, 0.32), (0.9, 0.15, 0.32))
BRANCH_BONES = BONES + [bone(f'fork{i + 1}', p, 'body') for i, p in enumerate(_FORKS)]
BRANCH_CLIPS = {'Idle': (CL, lambda f: {f'fork{i + 1}': (wave(f, CL, 2.5, 1, i * 1.4) + gust(f - i * 6, CL, 3, at=0.4, width=0.25), wave(f, CL, 2, 2, i), 0)
                                       for i in range(3)})}

SHELL_BONES = BONES + [bone(f'sc{i + 1}', (x, y, 0.03), 'body') for i, (x, y, *_) in enumerate(SCALLOPS)]
SHELL_CLIPS = {'Idle': (CL, lambda f: {f'sc{i + 1}': (wobble(f - 10 - i * 22, 12, 10, 14), wobble(f - 14 - i * 22, 9, 10, 18), 0)
                                      for i in range(4)})}   # the last wash drains away: each shell rocks and settles in turn

NUTS_BONES = BONES + [bone('half', (HALF[0], HALF[1], 0.3), 'body'), bone('fibre', (0.35, 0.15, 0.42), 'body')]
NUTS_CLIPS = {'Idle': (CL, lambda f: {'half': (wobble(f - 20, 9, 14, 24), wobble(f - 26, 7, 14, 30), 0),
                                     'fibre': (wave(f, CL, 3), wave(f, CL, 3, 2, 1), 0)})}   # the split half rocks on its round back

NETF_CLIPS = {'Idle': (CL, lambda f: {'float': (wave(f, CL, 5) + gust(f, CL, 4, at=0.6), wave(f, CL, 3, 2), 0)})}   # float rolls in the breeze

CASTLE_BONES = BONES + [bone('shell', (0, 0.05, 1.25), 'body')]
CASTLE_CLIPS = {'Idle': (CL, lambda f: {'shell': (0, wave(f, CL, 10) + gust(f, CL, 10, at=0.3), 0)})}   # shell on the keep wiggles in the wind
