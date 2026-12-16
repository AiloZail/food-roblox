"""fresh market stall, part SEA: the seafood end (slots 11-13, x from SEA to X): steel table, blue trays of heaped crushed
ice, plastic crates stacked under it, a steel ice bucket and a plastic basin past +X, the dial scale hanging from the roof.
Hand-built look: every tray, crate and chunk sits a few degrees off, sizes wobble, nothing repeats exactly."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fm_common import *

ICE = ('SW', 'SW', 'BW', 'S3')


def build(K, rng):
    span, box, u = K.span, K.box, rng.uniform

    def rb(cx, cy, yaw, lx, ly, z0, z1, sx, sy, k):
        """box in a frame turned yaw degrees about z at (cx, cy); lx, ly = centre in that frame"""
        a = math.radians(yaw)
        box((cx + lx * math.cos(a) - ly * math.sin(a), cy + lx * math.sin(a) + ly * math.cos(a), (z0 + z1) / 2),
            (sx, sy, z1 - z0), k, 'root', (0, 0, yaw))

    def chunk(x, y, z, s, k=None):
        box((x, y, z), (s * u(0.85, 1.1), s * u(0.85, 1.1), s * u(0.75, 1.0)), k or rng.choice(ICE), 'root',
            (u(-10, 10), u(-10, 10), u(0, 90)))

    # ---- steel table: sheet top with a rolled lip, square legs leaning a hair, low rails the crates hide behind ----
    x0, x1 = SEA + 0.04, X - 0.02
    span(YF, YB, x0, x1, H - 0.035, H, 'S2', 'root')
    span(YF - 0.02, YF + 0.01, x0 - 0.01, x1 + 0.01, H - 0.06, H - 0.009, 'ST', 'root')                  # front lip
    span(YB - 0.01, YB + 0.02, x0 - 0.01, x1 + 0.01, H - 0.055, H - 0.01, 'ST', 'root')                  # back lip
    legs = (x0 + 0.04, (x0 + x1) / 2 + u(-0.1, 0.1), x1 - 0.04)
    for x in legs:
        for y in (YF + 0.05, YB - 0.05):
            K.limb((x + u(-0.02, 0.02), y + u(-0.015, 0.015), 0.0), (x, y, H - 0.035), 0.045, 0.045, 'ST', 'root')
            span(y - 0.035, y + 0.035, x - 0.035, x + 0.035, 0.0, 0.025, 'HK', 'root')                    # rubber foot
        K.limb((x, YF + 0.05, 0.16), (x, YB - 0.05, 0.16), 0.03, 0.03, 'S2', 'root')                     # side rail
    K.limb((x0 + 0.04, YB - 0.05, 0.2), (x1 - 0.04, YB - 0.05, 0.2), 0.03, 0.03, 'S2', 'root')           # back rail

    # ---- one blue tray of crushed ice per slot: walls a little proud of the ice, heaps only where no goods stand ----
    for i in range(VEG, SLOTS):
        sx = slot_x(i)
        cx, cy, yaw = sx + u(-0.02, 0.02), u(-0.02, 0.01), u(-2.5, 2.5)
        hw, hd = SLOT / 2 - u(0.05, 0.08), u(0.31, 0.33)
        zt = SEA_TOP + u(0.02, 0.03)                                                                     # rim top
        rb(cx, cy, yaw, 0, 0, H + 0.008, H + 0.025, hw * 2 - 0.02, hd * 2 - 0.02, 'AB')                 # floor
        for s in (-1, 1):
            rb(cx, cy, yaw, 0, s * (hd - 0.012), H + 0.005, zt, hw * 2, 0.024, 'PB')                    # long walls
            rb(cx, cy, yaw, s * (hw - 0.012), 0, H + 0.005, zt - 0.006, 0.024, hd * 2 - 0.03, 'PB')      # short walls
            rb(cx, cy, yaw, s * (hw + 0.008), 0, zt - 0.04, zt - 0.015, 0.02, hd * 0.6, 'AB')            # hand grips
        rb(cx, cy, yaw, 0, -hd + 0.003, H + 0.03, H + 0.06, hw * 2 - 0.08, 0.012, 'AB')                 # moulded band
        rb(cx, cy, yaw, 0, 0, H + 0.02, SEA_TOP, hw * 2 - 0.03, hd * 2 - 0.03, rng.choice(('SW', 'BW')))  # ice bed
        gx, cxd = sx + GOODS_DX, sx + CARD_DX

        def clear(x, y, r):
            return math.hypot(x - gx, y - BASKET_Y) > 0.21 + r and math.hypot(x - cxd, y + 0.27) > 0.1 + r

        for lx, k in ((u(-hw + 0.15, -0.05), 'GN'), (u(0.05, hw - 0.15), 'G2')):                        # banana leaves lining the back
            a = math.radians(yaw)
            box((cx + lx * math.cos(a) - (hd - 0.045) * math.sin(a), cy + lx * math.sin(a) + (hd - 0.045) * math.cos(a),
                 SEA_TOP + 0.055), (u(0.26, 0.32), 0.15, 0.012), k, 'root', (u(55, 65), 0, yaw + u(-8, 8)))
        mx = u(-0.06, 0.06)                                                                              # ice heaped up at the back
        rb(cx, cy, yaw, 0, hd * 0.62, SEA_TOP - 0.01, SEA_TOP + 0.03, hw * 2 - 0.06, hd * 0.66, 'SW')
        rb(cx, cy, yaw, mx, hd * 0.7, SEA_TOP + 0.03, SEA_TOP + 0.06, hw * 1.45, hd * 0.46, 'S3')
        rb(cx, cy, yaw, mx + u(-0.06, 0.06), hd * 0.76, SEA_TOP + 0.06, SEA_TOP + 0.085, hw * 0.75, hd * 0.28, 'SW')
        n, tries, want = 0, 0, rng.randint(12, 14)
        while n < want and tries < 300:                                                   # crushed ice heaps
            tries += 1
            x, y = cx + u(-hw + 0.05, hw - 0.05), cy + u(-hd + 0.05, hd - 0.05)
            s = u(0.04, 0.065)
            if not clear(x, y, s):
                continue
            chunk(x, y, SEA_TOP + s * 0.2 + (0.05 if y - cy > hd * 0.4 else 0.0), s)
            n += 1
        if i == VEG + 1:                                                                                 # lime halves
            for _ in range(2):
                box((cx + u(0.1, 0.2), cy + u(0.15, 0.22), SEA_TOP + 0.08), (0.05, 0.05, 0.04), 'LM', 'root',
                    (u(-20, 20), u(-20, 20), u(0, 90)))

    # ---- plastic crates under the table, red / blue / green, stacked crooked, a couple full of ice ----
    def crate(cx, cy, z, yaw, k, k2, w=0.42, d=0.3, h=0.22, ice=False):
        rb(cx, cy, yaw, 0, 0, z + 0.005, z + 0.02, w - 0.02, d - 0.02, k2)
        for s in (-1, 1):
            rb(cx, cy, yaw, 0, s * (d / 2 - 0.012), z, z + h, w, 0.024, k)
            rb(cx, cy, yaw, s * (w / 2 - 0.012), 0, z, z + h - 0.008, 0.024, d - 0.03, k)
            for j in range(2):                                                                           # slats
                zz = z + 0.05 + j * 0.07
                rb(cx, cy, yaw, 0, s * (d / 2 - 0.002), zz, zz + 0.035, w - 0.09, 0.012, k2)
            rb(cx, cy, yaw, s * (w / 2 - 0.002), 0, z + h - 0.06, z + h - 0.03, 0.012, 0.1, k2)          # handle hole
        if ice:
            rb(cx, cy, yaw, 0, 0, z + 0.025, z + h - 0.04, w - 0.03, d - 0.03, 'SW')
            for _ in range(4):
                chunk(cx + u(-w / 3, w / 3), cy + u(-d / 4, d / 4), z + h - 0.03, u(0.04, 0.06))
        return z + h

    z = crate(SEA + 0.36, 0.05, 0.0, u(-4, 4), 'CR', 'SR')
    crate(SEA + 0.38, 0.06, z + 0.005, u(5, 9), 'PB', 'AB', 0.4, ice=True)
    crate(SEA + 0.95, -0.08, 0.0, u(-12, -7), 'LM', 'L2', 0.44, 0.32, 0.24, ice=True)
    z = crate(SEA + 1.75, 0.08, 0.0, u(-3, 3), 'PB', 'AB', 0.44)
    crate(SEA + 1.72, 0.1, z + 0.005, u(-8, -4), 'CR', 'SR', 0.42, 0.3, 0.2)
    crate(X - 0.42, -0.02, 0.0, u(6, 11), 'CR', 'SR', 0.4, 0.3, 0.24, ice=True)
    crate(X - 0.3, 0.38, 0.0, u(-5, 0), 'LM', 'L2', 0.36, 0.26, 0.17)                                     # tucked half out the back
    for _ in range(4):                                                                                   # melt puddles
        span(*(lambda y, x, a, b: (y - a, y + a, x - b, x + b))(u(-0.25, 0.25), u(SEA + 0.3, X - 0.2), u(0.05, 0.12),
                                                                  u(0.08, 0.2)), 0.0, 0.004, 'BW', 'root')

    # ---- steel bucket of ice past +X: tapered wall in bands, rim, crooked wire handle, a scoop stuck in ----
    bx, by = X + 0.42, -0.26
    for j in range(4):
        r = 0.14 + j * 0.01
        ring(span, r - 0.018, r, j * 0.07, j * 0.07 + 0.07, 'S2' if j == 1 else 'ST', 'root', cx=bx, cy=by, step=0.04)
    disc(span, 0.127, 0.005, 0.02, 'S2', 'root', cx=bx, cy=by, step=0.035)
    ring(span, 0.16, 0.185, 0.282, 0.302, 'S3', 'root', cx=bx, cy=by, step=0.03)
    disc(span, 0.15, 0.215, 0.27, 'SW', 'root', cx=bx, cy=by, step=0.035)                              # ice top (radius clears the wall's faces)
    for _ in range(9):
        a, r = u(0, TAU), u(0, 0.13)
        chunk(bx + r * math.cos(a), by + r * math.sin(a), 0.29 + (0.13 - r) * 0.4, u(0.04, 0.055))
    for s in (-1, 1):
        span(by - 0.02, by + 0.02, bx + s * 0.19 - 0.012, bx + s * 0.19 + 0.012, 0.22, 0.26, 'S2', 'root')  # lugs
        K.limb((bx + s * 0.19, by, 0.25), (bx + s * 0.13, by + 0.13, 0.33), 0.012, 0.012, 'HK', 'root')
    K.limb((bx - 0.13, by + 0.13, 0.33), (bx + 0.13, by + 0.13, 0.33), 0.012, 0.012, 'HK', 'root')
    K.limb((bx + 0.03, by - 0.02, 0.3), (bx + 0.13, by - 0.1, 0.42), 0.03, 0.02, 'S3', 'root')            # scoop
    box((bx + 0.0, by + 0.01, 0.32), (0.09, 0.07, 0.05), 'S3', 'root', (25, 0, 35))

    # ---- red plastic basin of water behind it, a pink dipper bowl floating ----
    px, py = X + 0.5, 0.25
    for j in range(2):
        r = 0.18 + j * 0.025
        ring(span, r - 0.02, r, j * 0.06, j * 0.06 + 0.06, 'AR', 'root', cx=px, cy=py, step=0.04)
    ring(span, 0.2, 0.23, 0.12, 0.14, 'RD', 'root', cx=px, cy=py, step=0.04)
    disc(span, 0.186, 0.065, 0.1, 'BW', 'root', cx=px, cy=py, step=0.035)                             # water
    disc(span, 0.07, 0.095, 0.13, 'PB', 'root', cx=px - 0.05, cy=py + 0.04, step=0.02)
    K.limb((px - 0.05, py + 0.04, 0.12), (px - 0.2, py - 0.02, 0.17), 0.025, 0.02, 'PB', 'root')

    # ---- dial scale on a hook from the roof, round face to the front, pan on three chains ----
    sx, sy = slot_x(VEG + 1) - 0.42, -0.42
    zc = 1.5                                                                                            # dial centre
    K.limb((sx, sy + 0.02, z_at(sy) + 0.02), (sx, sy + 0.02, zc + 0.14), 0.016, 0.016, 'HK', 'root')      # rod from roof
    span(sy, sy + 0.04, sx - 0.03, sx + 0.03, zc + 0.09, zc + 0.14, 'S2', 'root')                          # top housing

    def face(r, y0, y1, k):                                                                              # disc in x-z plane
        disc(lambda a0, a1, b0, b1, c0, c1, kk, bb: span(y0, y1, b0 + sx, b1 + sx, a0, a1, kk, bb),
             r, 0, 0, k, 'root', cy=zc, step=0.022)
    face(0.095, sy - 0.005, sy + 0.05, 'ST')
    face(0.08, sy - 0.015, sy - 0.005, 'CL')
    for h in range(9):                                                                                   # ticks on the top arc
        a = math.radians(-120 + h * 30)
        box((sx + 0.066 * math.sin(a), sy - 0.018, zc + 0.066 * math.cos(a)), (0.008, 0.006, 0.02), 'BK', 'root',
            (0, math.degrees(a), 0))
    nd = math.radians(u(20, 50))
    K.limb((sx, sy - 0.02, zc), (sx + 0.062 * math.sin(nd), sy - 0.02, zc + 0.062 * math.cos(nd)), 0.008, 0.005, 'CR', 'root')
    span(sy - 0.025, sy - 0.017, sx - 0.012, sx + 0.012, zc - 0.012, zc + 0.012, 'BK', 'root')
    span(sy + 0.005, sy + 0.035, sx - 0.012, sx + 0.012, zc - 0.13, zc - 0.09, 'S2', 'root')              # hook under
    zp = 1.31
    for a in (90, 210, 330):
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        K.limb((sx, sy + 0.02, zc - 0.13), (sx + 0.13 * ca, sy + 0.02 + 0.13 * sa, zp + 0.03), 0.008, 0.008, 'HK', 'root')
    disc(span, 0.11, zp, zp + 0.02, 'S2', 'root', cx=sx, cy=sy + 0.02, step=0.03)                         # pan
    ring(span, 0.11, 0.14, zp + 0.01, zp + 0.035, 'ST', 'root', cx=sx, cy=sy + 0.02, step=0.03)
