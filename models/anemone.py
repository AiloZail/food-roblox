# ดอกไม้ทะเล (Heteractis, sea anemone — home of the clownfish) — ref: r2-4-coral.jpeg (row 2, 2) · pink column, many tentacles with cyan tips
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'Anemone'
STUDS = 5.0  # x2 game scale (sea life): real 0.6 m across -> 6 x 0.6 / 0.72 modelled
PALETTE = dict(A1='e08ad0', A2='c870b8', A3='f0b0e4', TP='70e0e8', CL='b05aa0', OR='f4c0e8')
GLOW = set()
GROUPS = 6
TENT = []   # (base, mid, tip, group)
for ring_i, (rr, n, lean, ln) in enumerate(((0.22, 14, 0.9, 0.2), (0.15, 10, 0.55, 0.24), (0.07, 6, 0.25, 0.26))):
    for k in range(n):
        a = math.tau * k / n + ring_i * 0.3
        b = (rr * math.cos(a), rr * math.sin(a), 0.22)
        d = (lean * math.cos(a), lean * math.sin(a), 1.0)
        m = math.sqrt(sum(v * v for v in d)); d = tuple(v / m for v in d)
        mid = tuple(b[i] + d[i] * ln * 0.5 for i in range(3))
        d2 = (d[0] * 1.3, d[1] * 1.3, d[2] * 0.8); m = math.sqrt(sum(v * v for v in d2)); d2 = tuple(v / m for v in d2)
        tip = tuple(mid[i] + d2[i] * ln * 0.5 for i in range(3))
        TENT.append((b, mid, tip, int(((a % math.tau) / math.tau) * GROUPS) % GROUPS))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0), (0, 0, 0.22), 'root')]
for g in range(GROUPS):
    a = math.tau * (g + 0.5) / GROUPS
    BONES.append((f'g{g}', (0.1 * math.cos(a), 0.1 * math.sin(a), 0.22), (0.25 * math.cos(a), 0.25 * math.sin(a), 0.4), 'body'))
PREVIEW = dict(target=(0, 0, 0.3), ortho=1.0, pitch=28, shots=[('Close', 14)], loop='Idle')


def build(K):
    R.disc(K, 0.2, 0.0, 0.04, 'CL', 'body', 0.04)
    R.disc(K, 0.24, 0.04, 0.2, 'A2', 'body', 0.04)
    R.disc(K, 0.25, 0.2, 0.23, 'A1', 'body', 0.04)
    R.disc(K, 0.06, 0.23, 0.245, 'OR', 'body', 0.03)                     # oral disc
    for k in range(8):                                                     # stripes down the column
        a = math.tau * k / 8
        cx, cy = 0.245 * math.cos(a), 0.245 * math.sin(a)
        K.span(cy - 0.02, cy + 0.02, cx - 0.02, cx + 0.02, 0.06, 0.18, 'A3', 'body')
    for b, mid, tip, g in TENT:
        K.limb(b, mid, 0.04, 0.04, 'A1', f'g{g}', 0.02)
        K.limb(mid, tip, 0.034, 0.034, 'A3', f'g{g}', 0.01)
        d = tuple(tip[i] - mid[i] for i in range(3)); m = math.sqrt(sum(v * v for v in d))
        K.limb(tip, tuple(tip[i] + d[i] / m * 0.035 for i in range(3)), 0.04, 0.04, 'TP', f'g{g}', 0.0)


def lean(g, deg):   # rotate tentacle group g inward (+) / outward (-) round the axis tangent to the ring
    a = math.tau * (g + 0.5) / GROUPS
    return (deg * math.sin(a), -deg * math.cos(a), 0)


def idle(f):   # tentacles wave in the current, groups out of step
    ph = R.TAU * f / 48
    r = {'body': (0.5 * R.S(ph), 0, 0)}
    for g in range(GROUPS):
        x, y, z = lean(g, 5 * R.S(ph - g * 1.1))
        r[f'g{g}'] = (x + 3 * R.S(ph), y + 2 * R.S(ph * 0.5 + g), 0)
    return r


def close(f):   # touched: every tentacle snaps inward and the column shrinks down, then slowly reopens
    k = R.EASE(f / 5) * (1 - R.EASE((f - 24) / 20))
    r = idle(f)
    for g in range(GROUPS):
        x, y, z = lean(g, 38 * k)
        r[f'g{g}'] = (r[f'g{g}'][0] * (1 - k) + x, r[f'g{g}'][1] * (1 - k) + y, 0)
    r['root_loc'] = (0, 0, -0.03 * k)
    return r


CLIPS = {'Idle': (48, idle), 'Close': (48, close)}
