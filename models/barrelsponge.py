# ฟองน้ำครก (Xestospongia, barrel sponge) — ref: r2-4-coral.jpeg (row 2, 1) · rust-orange hollow barrel, thick vertical ribs, dark inside
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'BarrelSponge'
STUDS = 6.5  # x2 game scale (sea life): real 0.9 m tall -> 6 x 0.9 / 0.83 modelled
PALETTE = dict(B1='c8582c', B2='a84420', B3='e07a44', IN='5a2010', BD='8a3418')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0), (0, 0, 0.8), 'root')]
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.2, pitch=30, shots=[('Puff', 10)], loop='Idle')


def ring(K, ro, ri, z0, z1, k, v=0.04):
    """hollow ring on a fixed v grid: one span per row outside the hole, left + right wall pieces across it"""
    n = int(math.ceil(ro / v))
    for j in range(-n, n):
        yc = (j + 0.5) * v
        if abs(yc) >= ro:
            continue
        xo = round(math.sqrt(ro * ro - yc * yc) / v) * v
        if xo <= 0:
            continue
        if abs(yc) < ri:
            xi = round(math.sqrt(ri * ri - yc * yc) / v) * v
            if 0 < xi < xo:
                K.span(j * v, (j + 1) * v, -xo, -xi, z0, z1, k, 'body')
                K.span(j * v, (j + 1) * v, xi, xo, z0, z1, k, 'body')
                continue
        K.span(j * v, (j + 1) * v, -xo, xo, z0, z1, k, 'body')


def build(K):
    # barrel bulges in the middle, flares a little at the rim
    for z0, z1, ro in ((0.0, 0.12, 0.30), (0.12, 0.30, 0.36), (0.30, 0.52, 0.38), (0.52, 0.70, 0.36), (0.70, 0.80, 0.37)):
        ring(K, ro, ro - 0.1, z0, z1, 'B1' if z0 < 0.7 else 'B3')
    R.disc(K, 0.24, 0.12, 0.16, 'IN', 'body', 0.04)                   # dark floor of the cavity
    # thick ribs: axis-aligned slabs standing proud of the wall at 8 points round the barrel
    for k in range(8):
        a = math.tau * k / 8 + 0.2
        cx, cy = 0.39 * math.cos(a), 0.39 * math.sin(a)
        K.span(cy - 0.045, cy + 0.045, cx - 0.045, cx + 0.045, 0.14, 0.66, 'B2', 'body')
        K.span(cy - 0.03, cy + 0.03, cx - 0.03, cx + 0.03, 0.66, 0.74, 'B2', 'body')
    # pores / blotches on the wall
    for k in range(10):
        a = math.tau * k / 10 + 0.55
        cx, cy = 0.385 * math.cos(a), 0.385 * math.sin(a)
        z = 0.2 + 0.07 * (k % 4)
        K.span(cy - 0.025, cy + 0.025, cx - 0.025, cx + 0.025, z, z + 0.05, 'BD', 'body')


def idle(f):   # breathes: barely-there sway, and the rim rocks as water is pumped out of the top
    ph = R.TAU * f / 72
    return {'body': (0.7 * R.S(ph), 0.5 * R.S(ph * 0.5 + 1), 0), 'root_loc': (0, 0, 0.003 * R.S(ph * 2))}


def puff(f):   # a squirt of water out of the top (burst fx), the barrel shudders
    k = 1 - R.EASE(f / 20)
    return {'body': (1.8 * k * R.S(f * 1.9), 1.8 * k * R.S(f * 1.3 + 1), 0)}


CLIPS = {'Idle': (72, idle), 'Puff': (24, puff)}
