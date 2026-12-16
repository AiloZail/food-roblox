"""fresh market stall, part FRAME: posts, beams, braces, the corrugated tin roof, the wire of bulbs and the bars of hanging bags"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fm_common import *

YP, YQ = -0.54, 0.5                   # front and back post lines
LOW = 1.3                             # nothing hangs below this


def build(K, rng):
    span, box, u = K.span, K.box, rng.uniform
    zf, zb, yf, yb = ROOF
    a = math.atan2(zb - zf, yb - yf)
    ang, ca, sa = math.degrees(a), math.cos(a), math.sin(a)
    ln = math.hypot(yb - yf, zb - zf)

    def P(s, h=0.0):
        """point on the roof: s metres up the slope from the front edge, h along the roof's up normal"""
        return yf + s * ca - h * sa, zf + s * sa + h * ca

    # ---- posts: chunky honey wood, four of them, uneven bays (5, 5, 3 slots), each leaning its own way ----
    xs = (-X - 0.06, -X + 5 * SLOT, SEA, X + 0.06)
    zbf, zbb = z_at(YP - 0.06) - 0.006, z_at(YQ - 0.06) - 0.006          # beam tops, just under the tin
    for i, x in enumerate(xs):
        for y, ztop in ((YP, zbf - 0.13), (YQ, zbb - 0.13)):
            wx, wy = u(0.13, 0.15), u(0.13, 0.15)
            box((x, y, ztop / 2), (wx, wy, ztop + 0.01), rng.choice(('W4', 'W4', 'W1')), 'root', (u(-0.8, 0.8), u(-1.2, 1.2), 0))
            span(y - wy / 2 - 0.015, y + wy / 2 + 0.015, x - wx / 2 - 0.015, x + wx / 2 + 0.015, 0.0, u(0.1, 0.16), 'W2', 'root')   # foot
            span(y - 0.09, y + 0.09, x - 0.09, x + 0.09, ztop - 0.05, ztop + 0.006, 'W2', 'root')    # cap under the beam
            for sx in (-1, 1):                                              # knee braces up to the beam, odd lengths
                r = u(0.28, 0.38)
                if abs(x + sx * r) < X + 0.1:
                    K.limb((x + sx * 0.05, y, ztop - r), (x + sx * r, y, ztop + 0.02), 0.06, 0.055, 'W1', 'root')
        # rafter along the slope over each post pair, a brace from the back post up to it
        yr, zr = P(ln / 2, -0.06)
        box((x + u(-0.02, 0.02), yr, zr), (0.09, ln - 0.05, 0.1), 'W2', 'root', (ang, 0, 0))
        y1 = YQ - u(0.28, 0.36)
        K.limb((x, YQ - 0.05, zbb - 0.13 - 0.32), (x, y1, z_at(y1) - 0.1), 0.055, 0.06, 'W1', 'root')
    for x in (-X + 2.3 * SLOT + u(-0.2, 0.2), -X + 7.6 * SLOT + u(-0.2, 0.2), SEA + 1.6 * SLOT):   # rafters between posts
        yr, zr = P(ln / 2, -0.05)
        box((x, yr, zr), (0.07, ln - 0.1, 0.08), 'W3', 'root', (ang, 0, u(-1, 1)))
    # front and back beams: two lengths each, joined over a post with a scarf, so no line runs dead straight
    for y, zt, j in ((YP, zbf, xs[1]), (YQ, zbb, xs[2])):
        span(y - 0.065, y + 0.065, -X - 0.25, j + 0.12, zt - 0.13, zt, 'W1', 'root')
        span(y - 0.06, y + 0.06, j - 0.12, X + 0.25, zt - 0.135, zt - 0.007, 'W4', 'root')
        for e in (-X - 0.25, X + 0.25):                                    # cut ends a shade darker
            span(y - 0.07, y + 0.07, e - 0.02, e + 0.02, zt - 0.14, zt - 0.01, 'W2', 'root')

    # ---- corrugated tin: sheets of odd widths laid by hand, raised ridges, front edge bent down, rust in a few valleys ----
    x0, x1, x, j, n_sheets = -X - 0.32, X + 0.32, -X - 0.32, 0, 0
    while x1 - x > 0.05 and n_sheets < 40:                                  # guard: the count cap ends it whatever happens
        n_sheets += 1
        w = u(0.62, 1.05)
        if x1 - x < w + 0.35:
            w = x1 - x
        yaw = u(-0.7, 0.7)
        base, rid = rng.choice((('S2', 'ST'), ('S2', 'ST'), ('S2', 'ST'), ('S2', 'S3')))
        over, back = u(0.03, 0.12), u(0.0, 0.03)
        L = ln + over + back
        h0 = 0.012 + j * 0.008
        cy, cz = P((ln + back - over) / 2, h0)
        cx = x + w / 2
        box((cx, cy, cz), (w, L, 0.025), base, 'root', (ang, 0, yaw))
        n = max(3, round(w / 0.125))
        p = w / n
        for c in range(n):                                                  # ridges stand 2 cm proud of the sheet
            ry, rz = P((ln + back - over) / 2 - 0.01, h0 + 0.022)
            box((x + (c + 0.5) * p, ry, rz), (0.05, L + 0.02, 0.03), rid, 'root', (ang, 0, yaw))
        ey, ez = P(-over - 0.01, h0)                                        # bent front edge, a lip turned down
        b = math.radians(u(50, 62))
        box((cx, ey - 0.045 * math.cos(b), ez - 0.045 * math.sin(b)), (w, 0.09, 0.026), rid, 'root', (math.degrees(b), 0, yaw))
        if rng.random() < 0.35:                                             # rust stain down one valley
            c = rng.randrange(n - 1)
            s0 = u(-over, ln * 0.5)
            ry, rz = P(s0 + 0.15, h0 + 0.013)
            box((x + (c + 1) * p, ry, rz), (p - 0.06, u(0.2, 0.45), 0.012), rng.choice(('PT', 'P2')), 'root', (ang, 0, yaw))
        x += w - (0.05 if x1 - x - w > 0.05 else 0)
        j = 1 - j
    for k, (a0, a1) in enumerate(((x0 - 0.02, -1.4), (-1.55, 2.1), (1.95, x1 + 0.02))):   # ridge cap over the top edge, three pieces
        cy, cz = P(ln - 0.02, 0.05 + 0.008 * k)
        box(((a0 + a1) / 2, cy, cz), (a1 - a0, 0.13, 0.03), 'S3', 'root', (ang, 0, 0))
        box(((a0 + a1) / 2, cy + 0.075, cz - 0.04), (a1 - a0, 0.03, 0.09), 'S2' if k % 2 else 'ST', 'root', (-25, 0, 0))
    for xn in [x0 + 0.2 + i * 0.9 + u(-0.12, 0.12) for i in range(int((x1 - x0 - 0.4) / 0.9))]:   # nail heads over the front beam
        ny, nz = P(0.17, 0.06)
        span(ny - 0.02, ny + 0.02, xn - 0.02, xn + 0.02, nz - 0.015, nz + 0.015, 'HK', 'root')

    # ---- wire of bare bulbs along the front: clipped to the beam at odd spacings, drooping between clips, a bulb
    #      hanging from each low point; no bulb over the seafood end's scale ----
    sx_scale = SEA + 1.5 * SLOT
    yw = YP - 0.1
    zc0 = zbf - 0.13 - 0.03                                                 # clip height, just under the beam
    low = []
    xa, guard = -X - 0.1, 0
    while xa < X - 0.1 and guard < 30:
        guard += 1
        xb = min(xa + u(0.8, 1.4), X + 0.1)
        za, zb_, sag = zc0 + u(-0.015, 0.015), zc0 + u(-0.015, 0.015), u(0.09, 0.16)
        wz = lambda t: za + (zb_ - za) * t - sag * 4 * t * (1 - t)
        m = 5
        for q in range(m):
            t0, t1 = q / m, (q + 1) / m
            K.limb((xa + (xb - xa) * t0, yw, wz(t0)), (xa + (xb - xa) * t1, yw, wz(t1)), 0.018, 0.018, 'BK', 'root')
        span(yw - 0.02, yw + 0.07, xb - 0.02, xb + 0.02, zb_ - 0.02, zbf - 0.13 + 0.005, 'HK', 'root')   # clip up to the beam
        t = u(0.4, 0.6)
        bx, z = xa + (xb - xa) * t, wz(t)
        if abs(bx - sx_scale) > 0.45:
            d = u(0.0, 0.03)
            span(yw - 0.007, yw + 0.007, bx - 0.007, bx + 0.007, z - d - 0.02, z, 'BK', 'root')
            span(yw - 0.024, yw + 0.024, bx - 0.024, bx + 0.024, z - d - 0.05, z - d - 0.01, 'HK', 'root')     # socket
            span(yw - 0.04, yw + 0.04, bx - 0.04, bx + 0.04, z - d - 0.115, z - d - 0.045, 'PY', 'root')   # bulb
            span(yw - 0.027, yw + 0.027, bx - 0.027, bx + 0.027, z - d - 0.14, z - d - 0.11, 'LY', 'root')
            low.append(z - d - 0.14)
        xa = xb

    # ---- bamboo bars between the front posts, clear bags of chilies and limes bunched on them ----
    yb_ = YP + 0.09
    for i in range(2):
        xa, xb = xs[i] + 0.04, xs[i + 1] - 0.04
        za, zc = 1.65 + u(-0.02, 0.02), 1.65 + u(-0.02, 0.02)
        K.limb((xa, yb_, za), (xb, yb_, zc), 0.045, 0.045, 'BA', 'root')
        for e, ze in ((xa + 0.03, za), (xb - 0.03, zc)):                       # rope lashing at the post
            span(yb_ - 0.035, yb_ + 0.035, e - 0.03, e + 0.03, ze - 0.035, ze + 0.035, 'CW', 'root')
        for e in [xa + (xb - xa) * f for f in (0.33, 0.71)]:              # bamboo nodes
            ze = za + (zc - za) * (e - xa) / (xb - xa)
            span(yb_ - 0.027, yb_ + 0.027, e - 0.012, e + 0.012, ze - 0.027, ze + 0.027, 'BD', 'root')
        bx, guard = xa + u(0.15, 0.35), 0
        while bx < xb - 0.15 and guard < 40:                                  # bunches of 2 to 4 bags, gaps between
            guard += 1
            for _ in range(rng.randint(2, 3)):
                if bx > xb - 0.15:
                    break
                low.append(_bag(K, rng, bx, yb_, za + (zc - za) * (bx - xa) / (xb - xa) - 0.022))
                bx += u(0.19, 0.26)
            bx += u(0.35, 0.8)
    assert min(low) >= LOW, min(low)


def _bag(K, rng, x, y, z):
    """one clear plastic bag tied on a string: chilies or limes show through, the knot and an ear stick up; returns its bottom"""
    span, u = K.span, rng.uniform
    lime = rng.random() < 0.4
    k, k2 = ('LM', 'L2') if lime else ('CR', 'LD')
    d = u(0.02, 0.05)
    bw, bh = u(0.065, 0.08), u(0.12, 0.155)
    yaw = u(-6, 6)
    span(y - 0.005, y + 0.005, x - 0.005, x + 0.005, z - d - 0.01, z, 'CW', 'root')                        # string
    span(y - 0.018, y + 0.018, x - 0.018, x + 0.018, z - d - 0.035, z - d, 'QH', 'root')               # knot
    K.box((x + 0.02, y, z - d - 0.005), (0.022, 0.016, 0.05), 'QH', 'root', (0, rng.choice((-30, 30)), 0))   # bag ear
    zt = z - d - 0.035
    K.box((x, y, zt - 0.02), (bw * 1.3, 0.07, 0.045), 'QH', 'root', (0, 0, yaw))                    # gathered shoulder
    K.box((x, y, zt - 0.038 - bh / 2), (bw * 2, 0.095, bh), k, 'root', (0, 0, yaw))                # the goods inside
    for _ in range(2):                                                                              # a chili or lime pressed on the plastic
        bz = zt - 0.06 - u(0, bh - 0.05)
        bxx = x + u(-bw * 0.7, bw * 0.7)
        if lime:
            span(y - 0.06, y - 0.03, bxx - 0.024, bxx + 0.024, bz - 0.024, bz + 0.024, k2, 'root')
        else:
            K.box((bxx, y - 0.045, bz), (0.022, 0.02, 0.07), k2, 'root', (0, u(-50, 50), 0))
    for e in (-1, 1):                                                                              # clear plastic edges
        span(y - 0.05, y + 0.04, x + e * bw * 1.08 - 0.01, x + e * bw * 1.08 + 0.01, zt - 0.03 - bh, zt - 0.03, 'QH', 'root')
    span(y - 0.051, y + 0.051, x - bw * 0.85, x + bw * 0.85, zt - 0.045 - bh, zt - 0.03 - bh, 'QH', 'root')   # bag bottom
    return zt - 0.045 - bh
