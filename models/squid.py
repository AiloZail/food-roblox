# หมึกหอม (Sepioteuthis lessoniana) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 2) · fins along the whole mantle
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Squid'
STUDS = 2.756  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 1.378:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.45 m incl. tentacles (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(C1='efe2c8', C2='f8f0de', C3='d8c6a4', SP='c08a58', FN='f6ecd6', AR='ead8b8', EY='141418', WH='f8f8f4', SI='b9c7c9',
               SD='7a4a2c', SL='e0c9a0', IR='bfe3dc', FR='e2d0ae', SK='f2d6c6')
GLOW = set()
ZC = 0.30
FINS = 4
MANT = ((-0.06, 0.06, 0.07, 0.085), (0.06, 0.20, 0.075, 0.09), (0.20, 0.32, 0.065, 0.08), (0.32, 0.40, 0.05, 0.06), (0.40, 0.46, 0.03, 0.035))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, 0.0, ZC), (0, 0.4, ZC), 'root'),
         ('head', (0, -0.05, ZC), (0, -0.14, ZC), 'body')]
for i in range(FINS):
    y = 0.02 + i * 0.105
    BONES += [(f'fin.L{i}', (0.08, y, ZC), (0.16, y, ZC), 'body'), (f'fin.R{i}', (-0.08, y, ZC), (-0.16, y, ZC), 'body')]
ARMS = [('arm.TL', 0.03, 0.03), ('arm.TR', -0.03, 0.03), ('arm.BL', 0.03, -0.03), ('arm.BR', -0.03, -0.03)]
for n, x, z in ARMS:
    BONES.append((n, (x, -0.15, ZC + z), (x, -0.4, ZC + z), 'head'))
PREVIEW = dict(target=(0, 0.0, 0.3), ortho=1.6, shots=[('Jet', 10)], loop='Idle')


def build(K):
    span, sym = K.span, K.sym
    # mantle: stepped torpedo tapering to the rear
    for y0, y1, h, w in MANT:
        span(y0, y1, -w, w, ZC - h, ZC + h * 0.6, 'C1', 'body')
        span(y0, y1, -w * 0.75, w * 0.75, ZC + h * 0.6, ZC + h, 'C2', 'body')
        span(y0, y1, -w * 0.8, w * 0.8, ZC - h - 0.008, ZC - h, 'C3', 'body')
    # fins: thin horizontal plates down both sides, each segment its own bone (wave)
    for i in range(FINS):
        y = 0.02 + i * 0.105
        out = 0.07 if i in (1, 2) else 0.05
        for sx, s in ((1, 'L'), (-1, 'R')):
            span(y - 0.055, y + 0.055, 0.075 * sx, (0.085 + out) * sx, ZC - 0.008, ZC + 0.008, 'FN', f'fin.{s}{i}')
            span(y - 0.05, y + 0.05, (0.085 + out - 0.012) * sx, (0.085 + out) * sx, ZC - 0.009, ZC + 0.009, 'C3', f'fin.{s}{i}')
    # head + big eyes
    span(-0.15, -0.05, -0.065, 0.065, ZC - 0.05, ZC + 0.05, 'C1', 'head')
    for sx in (1, -1):
        span(-0.13, -0.07, 0.065 * sx, 0.075 * sx, ZC - 0.03, ZC + 0.03, 'SI', 'head')
        span(-0.12, -0.08, 0.075 * sx, 0.083 * sx, ZC - 0.02, ZC + 0.02, 'EY', 'head')
        span(-0.115, -0.10, 0.083 * sx, 0.086 * sx, ZC + 0.005, ZC + 0.015, 'WH', 'head')
    # arms: 2 per bone + the two long tentacles on the lower bones
    for n, x, z in ARMS:
        for dx in (-0.012, 0.012):
            span(-0.34, -0.15, x + dx - 0.009, x + dx + 0.009, ZC + z - 0.009, ZC + z + 0.009, 'AR', n)
        span(-0.36, -0.33, x - 0.012, x + 0.012, ZC + z - 0.007, ZC + z + 0.007, 'C3', n)
        if z < 0:
            span(-0.52, -0.15, x - 0.006, x + 0.006, ZC + z - 0.02, ZC + z - 0.008, 'AR', n)
            span(-0.56, -0.50, x - 0.012, x + 0.012, ZC + z - 0.024, ZC + z - 0.006, 'C3', n)
    # detail level C (user picked C for every model): chromatophore spots (top, sides, underside), iridescent back
    # stripe, mantle collar, funnel, brow + second eye shine, fin rays + spots, arm and club suckers, mantle tip
    rnd = lambda i: (math.sin(i * 12.9898) * 43758.5453) % 1
    for si, (y0, y1, h, w) in enumerate(MANT):
        span(y0, y1, -0.005, 0.005, ZC + h, ZC + h + 0.003, 'IR', 'body')
        for j in range(int((y1 - y0 - 0.03) / 0.03) + 1):
            for q, sg in enumerate((1, -1)):
                r = rnd(si * 31 + j * 7 + q)
                sz = 0.012 if r < 0.5 else 0.018
                room = 0.75 * w - 0.018 - sz
                yy = y0 + 0.004 + j * 0.03 + rnd(si * 17 + j * 5 + q) * 0.008
                if room >= 0:
                    x = (0.018 + r * room) * sg
                    span(yy, yy + sz, x, x + sz * sg, ZC + h, ZC + h + 0.005, 'SP', 'body')
                    if sz > 0.015:
                        span(yy + 0.005, yy + sz - 0.005, x + 0.005 * sg, x + (sz - 0.005) * sg, ZC + h + 0.005, ZC + h + 0.008, 'SD', 'body')
                if h >= 0.05:
                    top = (j + q) % 2 == 0
                    rz = rnd(si * 13 + j * 3 + q) * (0.6 * h - 0.015 - 0.012)
                    z0 = ZC + 0.015 + rz if top else ZC - 0.6 * h + rz
                    span(yy, yy + 0.012, w * sg, (w + 0.005) * sg, z0, z0 + 0.012, 'SP', 'body')
                if j % 2 == 0 and 0.8 * w >= 0.045:
                    x = 0.03 * (sg if j % 4 == 0 else -sg)
                    span(yy, yy + 0.012, x, x + 0.012 * sg, ZC - h - 0.012, ZC - h - 0.008, 'SL', 'body')
    span(-0.066, -0.054, -0.089, 0.089, ZC - 0.074, ZC + 0.046, 'C3', 'body')
    span(-0.066, -0.054, -0.068, 0.068, ZC + 0.046, ZC + 0.074, 'C3', 'body')
    span(0.46, 0.466, -0.012, 0.012, ZC - 0.01, ZC + 0.014, 'SP', 'body')
    span(-0.10, -0.045, -0.018, 0.018, ZC - 0.075, ZC - 0.05, 'C3', 'head')
    span(-0.106, -0.10, -0.01, 0.01, ZC - 0.07, ZC - 0.058, 'SD', 'head')
    for sx in (1, -1):
        span(-0.135, -0.065, 0.065 * sx, 0.071 * sx, ZC + 0.031, ZC + 0.04, 'C3', 'head')
        span(-0.09, -0.085, 0.083 * sx, 0.086 * sx, ZC - 0.012, ZC - 0.007, 'WH', 'head')
    span(-0.13, -0.116, 0.02, 0.034, ZC + 0.05, ZC + 0.054, 'SP', 'head')
    span(-0.10, -0.086, -0.034, -0.02, ZC + 0.05, ZC + 0.054, 'SP', 'head')
    for i in range(FINS):
        y = 0.02 + i * 0.105
        out = 0.07 if i in (1, 2) else 0.05
        for sx, s in ((1, 'L'), (-1, 'R')):
            for dy in (-0.03, 0.0, 0.03):
                span(y + dy - 0.002, y + dy + 0.002, 0.09 * sx, (0.085 + out - 0.014) * sx, ZC + 0.008, ZC + 0.0105, 'FR', f'fin.{s}{i}')
            span(y + 0.012, y + 0.024, 0.095 * sx, 0.107 * sx, ZC + 0.008, ZC + 0.011, 'SP', f'fin.{s}{i}')
            span(y - 0.024, y - 0.012, 0.1 * sx, 0.112 * sx, ZC - 0.011, ZC - 0.008, 'SP', f'fin.{s}{i}')
    for n, x, z in ARMS:
        zi = ZC + z - 0.009 if z > 0 else ZC + z + 0.009
        for dx in (-0.012, 0.012):
            for j in range(4):
                y = -0.32 + j * 0.04
                span(y, y + 0.01, x + dx - 0.004, x + dx + 0.004, zi - 0.004 if z > 0 else zi, zi if z > 0 else zi + 0.004, 'SK', n)
        if z < 0:
            for k in range(3):
                yy = -0.55 + k * 0.016
                for ox in (-0.008, 0.002):
                    span(yy, yy + 0.008, x + ox, x + ox + 0.006, ZC + z - 0.006, ZC + z - 0.003, 'SK', n)


def fins(ph, amp):
    r = {}
    for i in range(FINS):
        a = amp * S(ph - i * 1.1)
        r[f'fin.L{i}'] = (0, -a, 0); r[f'fin.R{i}'] = (0, a, 0)
    return r


def idle(f):   # hover: fin wave runs head -> tail, arms sway, gentle bob
    ph = TAU * f / 40
    r = fins(ph, 22)
    for k, (n, x, z) in enumerate(ARMS):
        r[n] = (5 * S(ph + k) * (1 if z > 0 else -1), 0, 4 * S(ph + k * 0.7) * (1 if x > 0 else -1))
    r['body'] = (1.5 * S(ph), 0, 0); r['root_loc'] = (0, 0, 0.015 * S(ph))
    return r


def jet(f):   # startle: arms bundle tight, shoots backward (+Y, mantle first), fins tuck, glides to a stop
    if f < 5: c = EASE(f / 5)
    elif f < 30: c = 1
    else: c = 1 - EASE(min((f - 30) / 14, 1))
    back = 0.9 * (1 - math.exp(-max(f - 4, 0) / 6)) * (1 - EASE(max(0, (f - 34) / 14)))
    r = fins(TAU * f / 8, 10 * (1 - c) + 6)
    for n, x, z in ARMS:
        r[n] = (-10 * c * (1 if z > 0 else -1), 0, -12 * c * (1 if x > 0 else -1))
    for i in range(FINS):
        r[f'fin.L{i}'] = (0, r[f'fin.L{i}'][1] - 25 * c, 0); r[f'fin.R{i}'] = (0, r[f'fin.R{i}'][1] + 25 * c, 0)
    r['root_loc'] = (0, back, 0)
    return r


CLIPS = {'Idle': (40, idle), 'Jet': (48, jet)}
