# เรือหางยาว (คลังเรือ) — ref: design/refs/equipment/D-diving.jpeg (item 5) + design/refs/pier/J-pier-boat (approved
# 2026-12-10): blue hull with white + red stripe, raised bow post with ribbon garland, canvas sunshade, engine on a
# long shaft with a propeller. Hollow hull with a floor you can stand on; the storage chest opens (boat = storage).
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import ring
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'LongtailBoat'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre; hull 4.8 m, 1.2 m beam, 6.3 m incl. shaft (a small long-tail)
PALETTE = dict(BL='2f6fb5', B2='255a94', WH='f4f1e8', RD='d8413a', R2='a8302b', WD='b07a46', W2='97633a', W3='7a4c2a',
               CV='efe4c8', C2='d8c9a4', EN='8d929b', E2='5f646c', BK='24262b', GR='c9ced6', YL='f4cf2e', GN='4caf50',
               PK='e46aa0', OR='f08a2c', TN='c9a46a', FS='e8683f', F2='bcd6cf')
GLOW = set()
Y0, Y1, T = -2.4, 2.4, 0.05
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('hull', (0, 0, 0.0), (0, 0, 0.5), 'root'),
         ('shaft', (0, 2.45, 0.9), (0, 3.2, 0.7), 'hull'),
         ('prop', (0, 3.85, 0.2), (0, 4.0, 0.2), 'shaft'),
         ('lid', (0, 1.85, 0.62), (0, 1.85, 0.75), 'hull'),
         ('ribbon', (0, -2.55, 1.25), (0, -2.55, 0.95), 'hull')]
PREVIEW = dict(target=(0, 0.6, 0.6), ortho=7.5, shots=[('Open', 20)], loop='Bob')


def half(y):    # half-beam: pointed bow (-y), squared-off stern
    if y < 0.5: return 0.6 * math.sqrt(max(0.0, 1 - ((y - 0.5) / 2.95) ** 2))
    return 0.6 - 0.18 * ((y - 0.5) / 1.9) ** 2


def top(y):     # sheer line: rises to the bow
    return 0.7 + 0.35 * max(0.0, (-y - 1.0) / 1.4) ** 2


def build(K):
    span = K.span
    n = 24
    st = (Y1 - Y0) / n
    for i in range(n):
        y0 = Y0 + i * st; y1 = y0 + st; ym = (y0 + y1) / 2
        w = round(half(ym) / 0.01) * 0.01; z1 = round(top(ym) / 0.01) * 0.01
        if w < 2.5 * T:                                                     # bow tip: solid stem
            span(y0, y1, -max(w, 0.04), max(w, 0.04), 0.06, z1, 'BL', 'hull')
            span(y0, y1, -max(w, 0.04) - 0.004, max(w, 0.04) + 0.004, 0.46, 0.52, 'WH', 'hull')
            span(y0, y1, -max(w, 0.04) - 0.004, max(w, 0.04) + 0.004, 0.52, 0.55, 'RD', 'hull')
            continue
        span(y0, y1, -0.45 * w, 0.45 * w, 0.0, 0.08, 'RD', 'hull')         # bottom (antifouling red)
        span(y0, y1, -0.75 * w, 0.75 * w, 0.08, 0.18, 'RD', 'hull')
        for sx in (1, -1):
            span(y0, y1, (w - T) * sx, w * sx, 0.18, 0.46, 'BL', 'hull')    # walls: blue / white / red / blue
            span(y0, y1, (w - T) * sx, w * sx, 0.46, 0.52, 'WH', 'hull')
            span(y0, y1, (w - T) * sx, w * sx, 0.52, 0.55, 'RD', 'hull')
            span(y0, y1, (w - T) * sx, w * sx, 0.55, z1 - 0.04, 'BL', 'hull')
            span(y0, y1, (w - T - 0.015) * sx, (w + 0.012) * sx, z1 - 0.04, z1, 'WD', 'hull')   # gunwale cap
        span(y0, y1, -(w - T), w - T, 0.18, 0.22, 'WD', 'hull')            # floor
    span(Y1 - 0.06, Y1, -0.44, 0.44, 0.08, 0.72, 'B2', 'hull')               # transom
    # bow post: leans forward, ribbon garland hangs from it
    for i in range(7):
        z = 0.95 + i * 0.1; y = -2.42 - i * 0.035
        span(y - 0.06, y + 0.06, -0.045, 0.045, z, z + 0.1, 'W2', 'hull')
    span(-2.73, -2.58, -0.055, 0.055, 1.65, 1.7, 'W3', 'hull')
    ring(span, 0.06, 0.09, 1.18, 1.26, 'YL', 'hull', cy=-2.52)               # marigold garland on the post
    for k, (dx, c) in enumerate(((-0.06, 'RD'), (-0.03, 'YL'), (0.0, 'GN'), (0.03, 'PK'), (0.06, 'BL'))):
        span(-2.56, -2.54, dx - 0.012, dx + 0.012, 0.9 - 0.05 * (k % 2), 1.18, c, 'ribbon')
    # benches, ribs, canopy, engine, chest
    for yb in (-1.3, -0.1):
        w = half(yb) - T
        span(yb - 0.12, yb + 0.12, -w, w, 0.44, 0.49, 'W2', 'hull')
        span(yb - 0.03, yb + 0.03, -0.04, 0.04, 0.22, 0.44, 'W3', 'hull')
    for yr in (-1.6, -0.7, 0.3, 1.2):
        w = half(yr) - T
        for sx in (1, -1):
            span(yr, yr + 0.05, (w - 0.035) * sx, w * sx, 0.22, top(yr) - 0.05, 'W3', 'hull')
    for yp in (-0.55, 1.15):
        for sx in (1, -1):
            span(yp - 0.025, yp + 0.025, 0.5 * sx - 0.025, 0.5 * sx + 0.025, 0.22, 1.9, 'W3', 'hull')   # canopy poles
    span(-0.7, 1.3, -0.62, 0.62, 1.9, 1.95, 'CV', 'hull')                    # canvas
    span(-0.6, 1.2, -0.5, 0.5, 1.95, 1.99, 'C2', 'hull')
    # engine + long shaft (tilts as one, on 'shaft')
    span(2.3, 2.6, -0.06, 0.06, 0.72, 0.88, 'E2', 'hull')                    # pivot mount on the transom
    span(2.35, 2.75, -0.16, 0.16, 0.88, 1.18, 'EN', 'shaft')                 # engine block
    span(2.4, 2.7, -0.12, 0.12, 1.18, 1.26, 'RD', 'shaft')                   # fuel tank
    span(2.5, 2.56, -0.03, 0.03, 1.26, 1.3, 'BK', 'shaft')                   # tank cap
    for z in (0.93, 0.97, 1.01, 1.05):
        span(2.38, 2.72, -0.172, 0.172, z, z + 0.015, 'E2', 'shaft')         # cooling fins
    span(2.45, 2.62, 0.16, 0.2, 0.92, 1.1, 'BK', 'shaft')                    # pull starter (+x)
    span(2.52, 2.56, 0.2, 0.24, 1.0, 1.02, 'GR', 'shaft')
    span(2.4, 2.48, -0.22, -0.16, 1.05, 1.15, 'BK', 'shaft')                 # exhaust (-x)
    span(2.42, 2.46, -0.21, -0.17, 1.15, 1.3, 'BK', 'shaft')
    span(2.0, 2.35, -0.025, 0.025, 1.0, 1.04, 'GR', 'shaft')                 # tiller handle forward
    span(1.88, 2.0, -0.035, 0.035, 0.99, 1.05, 'BK', 'shaft')
    zs = 0.86
    for i in range(10):                                                      # shaft, stepping down to the prop
        ya = 2.75 + i * 0.11; z = max(0.2, 0.86 - i * 0.075)
        span(ya, ya + 0.11, -0.025, 0.025, z - 0.025, z + 0.025, 'GR', 'shaft')
    span(3.85, 3.9, -0.045, 0.045, 0.155, 0.245, 'E2', 'prop')               # hub + 3 blades
    for a in range(3):
        c, s_ = math.cos(a * TAU / 3), math.sin(a * TAU / 3)
        x, z = 0.09 * c, 0.2 + 0.09 * s_
        span(3.86, 3.89, x - 0.035, x + 0.035, z - 0.035, z + 0.035, 'GR', 'prop')
    # storage chest (คลังเรือ): hollow box with the day's catch inside, lid on its own bone
    cy0, cy1, cx, cz0, cz1 = 1.45, 1.85, 0.32, 0.22, 0.62
    span(cy0, cy1, -cx, cx, cz0, cz0 + 0.04, 'W3', 'hull')
    for sx in (1, -1):
        span(cy0, cy1, (cx - 0.04) * sx, cx * sx, cz0, cz1, 'WD', 'hull')
    span(cy0, cy0 + 0.04, -cx + 0.04, cx - 0.04, cz0, cz1, 'WD', 'hull')
    span(cy1 - 0.04, cy1, -cx + 0.04, cx - 0.04, cz0, cz1, 'WD', 'hull')
    span(cy0 + 0.06, cy0 + 0.3, -0.2, 0.05, cz0 + 0.04, cz0 + 0.14, 'FS', 'hull')   # fish inside
    span(cy0 + 0.1, cy0 + 0.34, 0.06, 0.24, cz0 + 0.04, cz0 + 0.12, 'F2', 'hull')
    span(cy0 + 0.05, cy0 + 0.2, 0.1, 0.25, cz0 + 0.12, cz0 + 0.18, 'TN', 'hull')    # prawns / shells heap
    span(cy0 - 0.01, cy1 + 0.01, -cx - 0.01, cx + 0.01, cz1, cz1 + 0.05, 'W2', 'lid')
    span(cy0 - 0.02, cy0 + 0.02, -0.05, 0.05, cz1 - 0.06, cz1 + 0.02, 'GR', 'lid')  # hasp
    # detail level C (user picked C for every model): plank seams, eye on the bow, blank name board, keel strip,
    # canopy fringe, rope coil + anchor at the bow, fuel can, fish crate, tyre fender, chest bands, floor seams;
    # all 4 sides + underside
    for i in range(n):
        y0 = Y0 + i * st; ym = y0 + st / 2
        w = round(half(ym) / 0.01) * 0.01
        if w < 2.5 * T: continue
        for sx in (1, -1):
            span(y0, y0 + st, (w + 0.004) * sx, w * sx, 0.31, 0.315, 'B2', 'hull')     # plank seams
            span(y0, y0 + st, (w + 0.004) * sx, w * sx, 0.6, 0.605, 'B2', 'hull') if top(ym) > 0.72 else None
        for xs in (-0.25, 0.0, 0.25):
            if abs(xs) < w - T - 0.02:
                span(y0, y0 + st, xs - 0.006, xs + 0.006, 0.22, 0.224, 'W3', 'hull')    # floor seams
    span(-2.2, 2.35, -0.03, 0.03, -0.03, 0.0, 'BK', 'hull')                  # keel strip (underside)
    for sx in (1, -1):
        y, z = -1.75, 0.62
        w = round(half(y) / 0.01) * 0.01
        span(y - 0.06, y + 0.06, (w + 0.004) * sx, (w + 0.012) * sx, z - 0.05, z + 0.05, 'WH', 'hull')   # bow eye
        span(y - 0.03, y + 0.03, (w + 0.012) * sx, (w + 0.018) * sx, z - 0.03, z + 0.03, 'BK', 'hull')
        y = -1.1; w = round(half(y) / 0.01) * 0.01
        span(y - 0.3, y + 0.3, (w + 0.004) * sx, (w + 0.01) * sx, 0.58, 0.68, 'WH', 'hull')           # name board
        span(y - 0.31, y + 0.31, (w + 0.003) * sx, (w + 0.008) * sx, 0.57, 0.69, 'W3', 'hull')
    for yf in (-0.55, 1.15):                                                  # canopy fringe (front + back edges)
        for k in range(8):
            x = -0.6 + k * 0.16
            span(yf - 0.15 - 0.005 if yf < 0 else yf + 0.145, yf - 0.145 if yf < 0 else yf + 0.155, x, x + 0.08, 1.84, 1.9, 'RD' if k % 2 else 'CV', 'hull')
    ring(span, 0.08, 0.15, 0.22, 0.26, 'TN', 'hull', cy=-1.75)               # rope coil at the bow
    ring(span, 0.05, 0.11, 0.26, 0.3, 'TN', 'hull', cy=-1.75)
    span(-2.05, -1.95, -0.12, 0.12, 0.22, 0.26, 'E2', 'hull')                # anchor
    span(-2.0, -1.98, -0.015, 0.015, 0.26, 0.42, 'E2', 'hull')
    span(0.95, 1.2, 0.2, 0.42, 0.22, 0.48, 'RD', 'hull')                     # fuel can
    span(1.02, 1.07, 0.27, 0.35, 0.48, 0.53, 'BK', 'hull')
    span(0.4, 0.8, -0.45, -0.1, 0.22, 0.42, 'BL', 'hull')                    # fish crate (open)
    span(0.44, 0.76, -0.41, -0.14, 0.42, 0.425, 'F2', 'hull')
    for yt in (-0.4, 0.9):                                                    # tyre fenders on both sides
        w = round(half(yt) / 0.01) * 0.01
        for sx in (1, -1):
            span(yt - 0.12, yt + 0.12, (w + 0.012) * sx, (w + 0.07) * sx, 0.3, 0.54, 'BK', 'hull')
            span(yt - 0.05, yt + 0.05, (w + 0.07) * sx, (w + 0.075) * sx, 0.37, 0.47, 'E2', 'hull')
            span(yt - 0.015, yt + 0.015, (w + 0.012) * sx, (w + 0.03) * sx, 0.54, top(yt), 'TN', 'hull')
    for yb in (cy0 + 0.08, cy1 - 0.12):
        for sx in (1, -1):
            span(yb, yb + 0.04, cx * sx, (cx + 0.008) * sx, cz0 + 0.04, cz1 - 0.02, 'E2', 'hull')    # chest bands
    span(cy1 + 0.0, cy1 + 0.008, -0.25, 0.25, cz0 + 0.06, cz0 + 0.1, 'E2', 'hull')
    span(cy0 + 0.05, cy1 - 0.05, -cx + 0.04, -cx + 0.08, cz1 + 0.05, cz1 + 0.06, 'W3', 'lid')        # lid battens
    span(cy0 + 0.05, cy1 - 0.05, cx - 0.08, cx - 0.04, cz1 + 0.05, cz1 + 0.06, 'W3', 'lid')
    span(Y1, Y1 + 0.008, -0.3, 0.3, 0.3, 0.36, 'WH', 'hull')                  # transom stripe (back)


def bob(f):   # moored: gentle bob and roll, idle prop turns, ribbons flutter
    ph = TAU * f / 60
    return {'hull': (1.2 * S(ph), 1.8 * S(ph + 1.3), 0), 'root_loc': (0, 0, 0.02 * S(ph)),
            'prop': (0, 12 * f, 0), 'ribbon': (14 * S(ph * 2), 0, 8 * S(ph * 2 + 1)), 'shaft': (0, 0, 2 * S(ph + 0.5))}


def open_(f):   # stash: the chest lid swings open to show the catch, the engine dips its prop and spins up
    if f < 10: c = EASE(f / 10)
    elif f < 44: c = 1
    else: c = 1 - EASE(min((f - 44) / 16, 1))
    r = bob(f)
    r['lid'] = (-100 * c, 0, 0)
    r['shaft'] = (-6 * c, 0, 2 * S(TAU * f / 60 + 0.5))
    r['prop'] = (0, 12 * f + 600 * c * min(f / 30, 1), 0)
    return r


CLIPS = {'Bob': (60, bob), 'Open': (60, open_)}
