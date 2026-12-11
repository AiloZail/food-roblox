# หอยมือเสือ (Tridacna, giant clam) — ref: r2-4-coral.jpeg (row 2, 3) · ribbed beige shell, wavy lips, glowing blue-green mantle
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'GiantClam'
STUDS = 5.2  # x2 game scale (sea life): real 0.6 m -> 6 x 0.6 / 0.7 modelled
PALETTE = dict(S1='e4d6b4', S2='cbb894', S3='b09a74', M1='2a8ac8', M2='34b0a8', M3='1e5ea0', MS='9ae8e0', MB='3ac8e0')
GLOW = set()
AX, AY = 0.35, 0.22
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('shell', (0, 0, 0), (0, 0, 0.2), 'root'),
         ('mantle', (0, 0, 0.12), (0, 0, 0.18), 'shell'), ('lid', (0, AY, 0.2), (0, -AY, 0.2), 'shell')]
PREVIEW = dict(target=(0, 0, 0.2), ortho=1.0, pitch=30, shots=[('Close', 6)], loop='Idle')


def cells(v=0.04):
    for i in range(int(-AX / v) - 1, int(AX / v) + 1):
        for j in range(int(-AY / v) - 1, int(AY / v) + 1):
            xc, yc = (i + 0.5) * v, (j + 0.5) * v
            e = math.hypot(xc / AX, yc / AY)
            if e <= 1.0:
                yield i, j, xc, yc, e, (j * v, (j + 1) * v, i * v, (i + 1) * v)


def build(K):
    for i, j, xc, yc, e, (y0, y1, x0, x1) in cells():
        rib = int(abs(xc) / 0.08) % 2
        if e > 0.74:   # lower valve wall with a wavy lip
            wave = int((math.atan2(yc, xc) % math.tau) / (math.tau / 14)) % 2
            K.span(y0, y1, x0, x1, 0.0, 0.17 if wave else 0.2, 'S2' if rib else 'S1', 'shell')
        else:          # cavity floor + the mantle on top of it (mottled blue/green, bright edge)
            K.span(y0, y1, x0, x1, 0.0, 0.12, 'S3', 'shell')
            k = 'MB' if e > 0.62 else ('MS' if (i * 7 + j * 3) % 11 == 0 else ('M1', 'M2', 'M3')[(i + 2 * j) % 3])
            K.span(y0, y1, x0, x1, 0.12, 0.17 if e > 0.62 else 0.15, k, 'mantle')
        # upper valve: ribbed dome with a wavy lower edge
        h = 0.2 + 0.13 * math.sqrt(max(0.0, 1 - e * e))
        h = round(h / 0.02) * 0.02
        wave = int((math.atan2(yc, xc) % math.tau) / (math.tau / 14)) % 2
        z0 = 0.2 if (e < 0.74 or wave) else 0.215
        if h - z0 > 0.012:
            K.span(y0, y1, x0, x1, z0, h, 'S1' if rib else 'S2', 'lid')
    for k in range(5):   # bands of growth lines across the lid
        x = -0.24 + k * 0.12
        K.span(-0.06, 0.06, x - 0.008, x + 0.008, 0.32, 0.335, 'S3', 'lid')


def idle(f):   # lid open, breathing a little; the mantle ripples
    ph = R.TAU * f / 64
    return {'lid': (-30 + 3 * R.S(ph), 0, 0), 'mantle': (1.2 * R.S(ph * 2), 1.2 * R.S(ph * 2 + 1), 0),
            'shell': (0.6 * R.S(ph + 0.5), 0.4 * R.S(ph * 0.5), 0)}


def close(f):   # a shadow passes: snaps shut, holds, then creeps open again
    if f < 4:
        a = -30 + 30 * R.EASE(f / 4)
    elif f < 28:
        a = 0.0
    else:
        a = -30 * R.EASE((f - 28) / 36)
    return {'lid': (a, 0, 0), 'mantle': (0, 0, 0), 'shell': (1.5 * R.S(f * 1.5) * (1 - R.EASE(f / 12)) + 0.6 * R.S(R.TAU * f / 64 + 0.5), 0, 0)}


CLIPS = {'Idle': (64, idle), 'Close': (64, close)}
