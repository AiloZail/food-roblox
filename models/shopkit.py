# Shared parts for the five shop levels (refs/shop/I-shop-levels.jpeg). span order is (y0, y1, x0, x1, z0, z1);
# front of every shop is -y. Colours the helpers use must be in the caller's PALETTE: W1-W4 wood, NL nail, RD/R2 red
# plastic, LT lamp glow, BK black, ME metal, GN/G2 leaf greens, PT pot, SO soil, TR/T2 palm trunk, CL condiment.
import math
S, TAU = math.sin, math.tau


def floor(span, x0, x1, y0, y1, z, bone, board=0.18, keys=('W1', 'W2', 'W1', 'W3'), thick=0.06):
    """plank floor, boards run front to back"""
    x, i = x0, 0
    while x < x1 - 1e-6:
        x2 = min(x + board, x1)
        span(y0, y1, x, x2, z - thick, z, keys[i % len(keys)], bone)
        span(y0 + 0.06, y0 + 0.08, x + 0.05, x + 0.07, z, z + 0.005, 'NL', bone)
        span(y1 - 0.08, y1 - 0.06, x + 0.05, x + 0.07, z, z + 0.005, 'NL', bone)
        x = x2 + 0.015; i += 1


def legs(span, x0, x1, y0, y1, z0, z1, k, bone, w=0.08):
    for x in (x0, x1 - w):
        for y in (y0, y1 - w):
            span(y, y + w, x, x + w, z0, z1, k, bone)


def table(span, cx, cy, bone, w=0.8, d=0.7, h=0.74, top='W1', leg='W3', z=0.0, bottle=True):
    """wooden dining table: top with a darker rim, four legs, a stretcher, a condiment caddy"""
    legs(span, cx - w / 2 + 0.04, cx + w / 2 - 0.04, cy - d / 2 + 0.04, cy + d / 2 - 0.04, z, z + h - 0.05, leg, bone, 0.06)
    span(cy - d / 2 + 0.1, cy + d / 2 - 0.1, cx - 0.02, cx + 0.02, z + 0.2, z + 0.25, leg, bone)
    span(cy - d / 2, cy + d / 2, cx - w / 2, cx + w / 2, z + h - 0.05, z + h, top, bone)
    span(cy - d / 2 - 0.01, cy + d / 2 + 0.01, cx - w / 2 - 0.01, cx + w / 2 + 0.01, z + h - 0.07, z + h - 0.05, leg, bone)
    if bottle:
        span(cy - 0.05, cy + 0.05, cx - 0.04, cx + 0.04, z + h, z + h + 0.14, 'CL', bone)
        span(cy - 0.02, cy + 0.02, cx - 0.015, cx + 0.015, z + h + 0.14, z + h + 0.18, 'RD', bone)
        span(cy - 0.05, cy + 0.05, cx + 0.06, cx + 0.12, z + h, z + h + 0.08, 'ME', bone)        # napkin box


def chair(span, cx, cy, face, bone, z=0.0, k='W2', back='W3'):
    """wooden chair; face = +1 sits facing +y (back on -y side), -1 the other way"""
    legs(span, cx - 0.2, cx + 0.2, cy - 0.2, cy + 0.2, z, z + 0.42, back, bone, 0.05)
    span(cy - 0.21, cy + 0.21, cx - 0.21, cx + 0.21, z + 0.42, z + 0.47, k, bone)
    by = cy - face * 0.2
    span(by - 0.03, by + 0.03, cx - 0.2, cx + 0.2, z + 0.47, z + 0.9, back, bone)
    span(by - 0.035, by + 0.035, cx - 0.17, cx + 0.17, z + 0.62, z + 0.82, k, bone)


def stool(span, cx, cy, bone, z=0.0, k='RD', k2='R2'):
    """red plastic stool, round-ish top with a handle hole"""
    for dx, dy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        span(cy + dy * 0.12 - 0.03, cy + dy * 0.12 + 0.03, cx + dx * 0.12 - 0.03, cx + dx * 0.12 + 0.03, z, z + 0.4, k2, bone)
    span(cy - 0.16, cy + 0.16, cx - 0.16, cx + 0.16, z + 0.4, z + 0.45, k, bone)
    span(cy - 0.13, cy + 0.13, cx - 0.18, cx + 0.18, z + 0.4, z + 0.45, k, bone)
    span(cy - 0.02, cy + 0.02, cx - 0.06, cx + 0.06, z + 0.45, z + 0.452, k2, bone)


def lantern(span, x, y, ztop, bone, frame='BK', glow='LT', s=1.0):
    """hanging lantern below ztop: hook, cap, glowing body, four corner bars, base"""
    a = 0.07 * s
    span(y - 0.01, y + 0.01, x - 0.01, x + 0.01, ztop - 0.08 * s, ztop, 'ME', bone)
    span(y - a - 0.02, y + a + 0.02, x - a - 0.02, x + a + 0.02, ztop - 0.12 * s, ztop - 0.08 * s, frame, bone)
    span(y - a, y + a, x - a, x + a, ztop - 0.32 * s, ztop - 0.12 * s, glow, bone)
    for ox in (-a, a - 0.02):
        for oy in (-a, a - 0.02):
            span(y + oy, y + oy + 0.02, x + ox, x + ox + 0.02, ztop - 0.32 * s, ztop - 0.12 * s, frame, bone)
    span(y - a - 0.01, y + a + 0.01, x - a - 0.01, x + a + 0.01, ztop - 0.35 * s, ztop - 0.32 * s, frame, bone)


def lights(K, pts, sag, bone, every=0.45):
    """string of bulbs through pts (list of xyz), sagging between them"""
    span = K.span
    for (a, b) in zip(pts, pts[1:]):
        n = max(2, int(math.dist(a, b) / every))
        prev = a
        for i in range(1, n + 1):
            u = i / n
            p = tuple(a[j] + (b[j] - a[j]) * u for j in range(3))
            p = (p[0], p[1], p[2] - sag * 4 * u * (1 - u))
            K.limb(prev, p, 0.012, 0.012, 'BK', bone)
            if i < n:
                span(p[1] - 0.025, p[1] + 0.025, p[0] - 0.025, p[0] + 0.025, p[2] - 0.07, p[2] - 0.01, 'LT', bone)
            prev = p


def plant(span, cx, cy, z, bone_pot, bone_leaf, h=0.5):
    """potted plant: square pot with rim + soil, a fan of upright leaves on their own bone"""
    span(cy - 0.14, cy + 0.14, cx - 0.14, cx + 0.14, z, z + 0.28, 'PT', bone_pot)
    span(cy - 0.16, cy + 0.16, cx - 0.16, cx + 0.16, z + 0.24, z + 0.3, 'PT', bone_pot)
    span(cy - 0.12, cy + 0.12, cx - 0.12, cx + 0.12, z + 0.28, z + 0.3, 'SO', bone_pot)
    for i, (dx, dy, k) in enumerate(((-0.06, -0.03, 'GN'), (0.06, 0.02, 'G2'), (0.0, 0.07, 'GN'), (-0.03, -0.08, 'G2'), (0.08, -0.06, 'GN'))):
        hh = h * (0.7 + 0.1 * (i % 3))
        span(cy + dy - 0.03, cy + dy + 0.03, cx + dx - 0.05, cx + dx + 0.05, z + 0.3, z + 0.3 + hh, k, bone_leaf)
        span(cy + dy - 0.02, cy + dy + 0.02, cx + dx - 0.08 + 0.03 * (i % 2), cx + dx + 0.02 + 0.03 * (i % 2), z + 0.3 + hh * 0.5, z + 0.3 + hh * 0.85, k, bone_leaf)


def palm(K, cx, cy, z, bone_trunk, bone_top, h=2.2):
    """palm in a square planter: segmented trunk, a crown of drooping fronds (bone_top), two coconuts"""
    span = K.span
    span(cy - 0.25, cy + 0.25, cx - 0.25, cx + 0.25, z, z + 0.4, 'PT', bone_trunk)
    span(cy - 0.27, cy + 0.27, cx - 0.27, cx + 0.27, z + 0.36, z + 0.42, 'PT', bone_trunk)
    span(cy - 0.21, cy + 0.21, cx - 0.21, cx + 0.21, z + 0.4, z + 0.42, 'SO', bone_trunk)
    n = 9
    for i in range(n):
        z0 = z + 0.42 + i * (h - 0.42) / n
        w = 0.1 - 0.02 * (i / n)
        span(cy - w, cy + w, cx - w, cx + w, z0, z0 + (h - 0.42) / n - 0.015, 'TR' if i % 2 else 'T2', bone_trunk)
        span(cy - w - 0.012, cy + w + 0.012, cx - w - 0.012, cx + w + 0.012, z0 + (h - 0.42) / n - 0.03, z0 + (h - 0.42) / n - 0.015, 'T2', bone_trunk)
    top = (cx, cy, z + h)
    for i in range(7):
        a = TAU * i / 7 + 0.3
        mid = (cx + math.cos(a) * 0.45, cy + math.sin(a) * 0.45, z + h + 0.12)
        tip = (cx + math.cos(a) * 0.85, cy + math.sin(a) * 0.85, z + h - 0.25)
        K.limb(top, mid, 0.16, 0.03, 'GN' if i % 2 else 'G2', bone_top)
        K.limb(mid, tip, 0.12, 0.025, 'G2' if i % 2 else 'GN', bone_top)
    for dx, dy in ((0.07, 0.0), (-0.04, 0.07)):
        span(cy + dy - 0.06, cy + dy + 0.06, cx + dx - 0.06, cx + dx + 0.06, z + h - 0.16, z + h - 0.04, 'T2', bone_top)


def rail(span, axis, a0, a1, c, z0, z1, bone, k='W2', kp='W3', gap=0.16):
    """railing along x (axis='x', c = y) or y (axis='y', c = x): top + mid rail, square balusters"""
    def bx(p0, p1, q0, q1, zz0, zz1, kk):
        if axis == 'x': span(q0, q1, p0, p1, zz0, zz1, kk, bone)
        else: span(p0, p1, q0, q1, zz0, zz1, kk, bone)
    bx(a0, a1, c - 0.04, c + 0.04, z1 - 0.06, z1, k)
    bx(a0, a1, c - 0.025, c + 0.025, z0 + 0.12, z0 + 0.16, k)
    p = a0
    while p < a1 - 0.03:
        bx(p, p + 0.04, c - 0.025, c + 0.025, z0, z1 - 0.06, kp)
        p += gap
    bx(a1 - 0.07, a1, c - 0.045, c + 0.045, z0, z1 + 0.04, kp)


def roof(span, x0, x1, y0, y1, z, rise, steps, k, k2, bone, over=0.0):
    """stepped gable roof, ridge along x: each course is narrower in y and one step higher; studs on top read as tiles"""
    h = rise / steps
    for i in range(steps):
        inset = (y1 - y0) / 2 * i / steps
        span(y0 + inset, y1 - inset, x0 - over, x1 + over, z + i * h, z + (i + 1) * h, k if i % 2 == 0 else k2, bone)
