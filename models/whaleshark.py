# ฉลามวาฬ (Rhincodon typus, whale shark) — ref: r2-6-bigsea.jpeg (row 7) · dark blue-grey, checkerboard of white spots + pale stripes,
# wide flat head with a straight mouth at the very front, ridges along the flanks; swims slowly, gulps with the mouth open
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import sharkkit as SK
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'WhaleShark'
STUDS = 34.0  # x2 game scale (sea life): real 6 m -> 6 x 6 / 1.06 modelled
PALETTE = dict(W1='4a5e7a', W2='3a4c66', WB='e8eaec', FN='42566e', SP='eef0f2', ST='8ea0b8', GS='2a3850', EY='1c1a22', WH='f4f6f8',
               MO='1a1e28', RD='566c8a')
GLOW = set()
PROF = [(-0.50, 0.06), (-0.44, 0.08), (-0.34, 0.10), (-0.20, 0.11), (-0.06, 0.105), (0.08, 0.09), (0.18, 0.07), (0.28, 0.045),
        (0.34, 0.032)]
P = dict(zc=0.3, prof=PROF, wk=1.35, back='W2', side='W1', belly='WB', fin='FN', tip=None, t1=0.06, t2=0.2,
         pec=(-0.26, 0.26, 0.15), pecx=0.11, eye=(-0.43, 0.0), gills=[-0.36, -0.34, -0.32, -0.30, -0.28],
         dorsals=[((-0.10, 0.06), 0.14, 6), ((0.20, 0.25), 0.04, 2)], lows=[((0.08, 0.13), 0.04, 2), ((0.22, 0.26), 0.03, 2)],
         caudal=(0.22, 0.22, 0.13))
P['wk_at'] = lambda y: 1.35 if y < -0.1 else 1.0 if y < 0.18 else 0.8
BONES = SK.bones(P) + [('jaw', (0, -0.42, P['zc'] - 0.03), (0, -0.52, P['zc'] - 0.03), 'body')]
PREVIEW = dict(target=(0, 0, 0.3), ortho=1.4, shots=[('Gulp', 14)], loop='Idle')


def build(K):
    SK.build(K, P)
    span, zc = K.span, P['zc']
    # wide flat lower jaw (own bone), dark mouth slot, upper lip
    span(-0.515, -0.44, -0.085, 0.085, zc - 0.075, zc - 0.035, 'WB', 'jaw')
    span(-0.51, -0.45, -0.07, 0.07, zc - 0.035, zc - 0.028, 'MO', 'jaw')
    span(-0.512, -0.50, -0.08, 0.08, zc - 0.03, zc + 0.03, 'W1', 'body')
    # spots + stripes: checkerboard of white spots on back and flanks, pale vertical stripes between spot columns
    for ya, yb, h, w, b in SK.sections(P):
        L = yb - ya
        cols = max(1, int(L / 0.03))
        for c in range(cols):
            y = ya + (c + 0.3) * L / cols
            for sx in (1, -1):
                for j, f in enumerate((-0.1, 0.15, 0.35)):
                    if (c + j) % 2 == 0:
                        span(y, y + 0.012, w * sx, (w + 0.004) * sx, zc + f * h - 0.006, zc + f * h + 0.006, 'SP', b)
                for f in (0.6, 0.85):
                    if (c + int(f * 10)) % 2 == 0:
                        span(y, y + 0.012, 0.75 * w * sx, (0.75 * w + 0.004) * sx, zc + f * h - 0.006, zc + f * h + 0.006, 'SP', b)
            for x in (-0.4, 0.0, 0.4):
                if c % 2 == 1:
                    span(y, y + 0.012, x * w - 0.006, x * w + 0.006, zc + h, zc + h + 0.004, 'SP', b)
        if ya > -0.36 and yb < 0.2:
            for sx in (1, -1):
                span(ya + L * 0.55, ya + L * 0.55 + 0.008, (w + 0.004) * sx, (w + 0.006) * sx, zc - 0.2 * h, zc + 0.45 * h, 'ST', b)
                span(ya, yb, (w + 0.0) * sx, (w + 0.003) * sx, zc + 0.47 * h, zc + 0.5 * h, 'RD', b)        # flank ridge


def idle(f):   # slow, heavy sweep of the tail; mouth hangs a little open
    r = SK.cruise(f, L=96, amp=0.7)
    r['jaw'] = (6 + 4 * S(TAU * f / 96 * 2), 0, 0)
    return r


def gulp(f):   # opens wide, sucks in a cloud of plankton, closes slowly
    r = SK.cruise(f, L=96, amp=0.7)
    k = EASE(f / 10) * (1 - EASE((f - 26) / 16))
    r['jaw'] = (6 + 26 * k, 0, 0)
    r['body'] = (-4 * k, 0, r['body'][2])
    r['root_loc'] = (0, -0.03 * k, r['root_loc'][2])
    return r


CLIPS = {'Idle': (96, idle), 'Gulp': (48, gulp)}
