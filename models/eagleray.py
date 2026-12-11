# กระเบนนก (Aetobatus ocellatus, spotted eagle ray) — ref: r2-6-bigsea.jpeg (row 6) · navy back with white spots, white belly,
# duck-bill head, pointed wings that flap, long whip tail
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'EagleRay'
STUDS = 11.0  # x2 game scale (sea life): real span 1.9 m -> 6 x 1.9 / 1.04 modelled span
PALETTE = dict(N1='3c5478', N2='2e4264', WB='eef0f2', SP='f2f4f6', BL='1c2438', EY='1c1a22', WH='f4f6f8', TL='34486a', HD='46608a')
GLOW = set()
ZC = 0.25
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0.1, ZC), (0, -0.15, ZC), 'root'),
         ('head', (0, -0.16, ZC), (0, -0.32, ZC - 0.02), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'w1.{s}', (0.09 * sx, -0.05, ZC), (0.28 * sx, 0.0, ZC), 'body'), (f'w2.{s}', (0.28 * sx, 0.0, ZC), (0.52 * sx, 0.06, ZC), f'w1.{s}')]
BONES += [('tail0', (0, 0.18, ZC), (0, 0.45, ZC), 'body'), ('tail1', (0, 0.45, ZC), (0, 0.75, ZC), 'tail0'),
          ('tail2', (0, 0.75, ZC), (0, 1.05, ZC), 'tail1')]
PREVIEW = dict(target=(0, 0.2, 0.25), ortho=1.7, pitch=40, shots=[('Flap', 10)], loop='Idle')


def wing(x):   # leading/trailing edge of the wing at distance x from the body centre line (y front, y back)
    u = (x - 0.09) / (0.52 - 0.09)
    return -0.14 + 0.20 * u, 0.20 - 0.14 * u ** 0.8


def build(K):
    span = K.span
    zc = ZC
    # body disc (thick in the middle), raised spine
    span(-0.16, 0.2, -0.09, 0.09, zc - 0.035, zc - 0.01, 'WB', 'body')
    span(-0.16, 0.2, -0.09, 0.09, zc - 0.01, zc + 0.03, 'N1', 'body')
    span(-0.12, 0.16, -0.05, 0.05, zc + 0.03, zc + 0.045, 'N2', 'body')
    span(0.2, 0.24, -0.04, 0.04, zc - 0.02, zc + 0.02, 'N1', 'body')
    # head: rounded duck-bill snout, eyes on the sides, spiracles behind
    span(-0.28, -0.16, -0.06, 0.06, zc - 0.03, zc + 0.03, 'HD', 'head')
    span(-0.33, -0.28, -0.04, 0.04, zc - 0.03, zc + 0.01, 'HD', 'head')
    span(-0.335, -0.33, -0.03, 0.03, zc - 0.025, zc + 0.0, 'N2', 'head')
    span(-0.30, -0.16, -0.05, 0.05, zc - 0.036, zc - 0.03, 'WB', 'head')
    for sx in (1, -1):
        span(-0.24, -0.215, 0.06 * sx, 0.066 * sx, zc - 0.005, zc + 0.02, 'EY', 'head')
        span(-0.236, -0.228, 0.066 * sx, 0.068 * sx, zc + 0.008, zc + 0.015, 'WH', 'head')
        span(-0.19, -0.175, 0.035 * sx, 0.05 * sx, zc + 0.03, zc + 0.034, 'BL', 'head')
    # wings in strips from body to tip; navy top, white underside, white spots, darker tip
    for s, sx in (('L', 1), ('R', -1)):
        n = 10
        for i in range(n):
            x0 = 0.09 + (0.52 - 0.09) * i / n
            x1 = 0.09 + (0.52 - 0.09) * (i + 1) / n
            yf, yb = wing((x0 + x1) / 2)
            b = f'w1.{s}' if x0 < 0.28 else f'w2.{s}'
            th = 0.02 * (1 - 0.6 * i / n)
            span(yf, yb, x0 * sx, x1 * sx, zc - th * 0.4, zc - th * 0.1, 'WB', b)
            span(yf, yb, x0 * sx, x1 * sx, zc - th * 0.1, zc + th, 'N1' if i < n - 2 else 'N2', b)
            # spots on top: rows along the chord
            L = yb - yf
            for j in range(int(L / 0.05)):
                if (i + j) % 2 == 0 and x1 - x0 > 0.03:
                    py = yf + 0.015 + j * 0.05
                    if py + 0.016 < yb:
                        span(py, py + 0.016, (x0 + 0.008) * sx, (x0 + 0.024) * sx, zc + th, zc + th + 0.004, 'SP', b)
        for py, px in ((-0.12, 0.05), (-0.04, 0.03), (0.04, 0.06), (0.12, 0.02), (0.0, 0.0), (0.08, 0.04)):
            if px > 0.03:
                span(py, py + 0.016, px * sx, (px + 0.016) * sx, zc + 0.03, zc + 0.034, 'SP', 'body')
    # pelvic fins + long whip tail with a darker tip
    for sx in (1, -1):
        span(0.18, 0.24, 0.04 * sx, 0.075 * sx, zc - 0.012, zc + 0.006, 'N2', 'body')
    for i, (b, y0, y1, w) in enumerate((('tail0', 0.24, 0.45, 0.012), ('tail1', 0.45, 0.75, 0.009), ('tail2', 0.75, 1.05, 0.006))):
        span(y0, y1, -w, w, zc - w, zc + w, 'TL' if i < 2 else 'BL', b)
    span(0.26, 0.3, -0.004, 0.004, zc + 0.012, zc + 0.03, 'N2', 'tail0')     # small dorsal fin at the tail base


def flap(f, L, amp):   # wings beat like a bird: down-stroke, tips follow late; tail trails behind
    ph = TAU * f / L
    r = {}
    for s, sg in (('L', 1), ('R', -1)):
        r[f'w1.{s}'] = (0, -sg * 18 * amp * S(ph), 0)
        r[f'w2.{s}'] = (0, -sg * 22 * amp * S(ph - 0.9), 0)
    r['body'] = (3 * amp * S(ph + 1.5), 0, 0)
    r['head'] = (-2 * amp * S(ph + 1.5), 0, 0)
    for i in range(3):
        r[f'tail{i}'] = (2 * amp * S(ph - 1.2 - i * 0.7), 0, 4 * S(TAU * f / 96 - i))
    r['root_loc'] = (0, 0, 0.04 * amp * S(ph + 1.5))
    return r


def idle(f):   # two lazy beats, then a long glide with the wings held out
    g = 1 - EASE((f - 24) / 8) + EASE((f - 88) / 8)
    r = flap(f, 24, 0.9 * min(1.0, g))
    return r


CLIPS = {'Idle': (96, idle), 'Flap': (48, lambda f: flap(f, 16, 1.4))}
