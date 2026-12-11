# หอยเม่น (Diadema, long-spined sea urchin) — ref: r2-4-coral.jpeg (row 3, 3) · black ball, long black spines all round
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'Urchin'
STUDS = 2.2  # x2 game scale (sea life): real 0.25 m incl. spines -> 6 x 0.25 / 0.68 modelled
PALETTE = dict(U1='22202a', U2='34303e', U3='4a4458', SP='18161e', SB='2a2834', EY='e86a3a', RG='5a5470')
GLOW = set()
ZC = 0.13
SPINES = []
n = 46
for k in range(n):   # fibonacci sphere, skip the bottom (it sits on the rock)
    z = 1 - 2 * (k + 0.5) / n
    if z < -0.35:
        continue
    r = math.sqrt(1 - z * z)
    a = k * math.pi * (3 - math.sqrt(5))
    SPINES.append(((r * math.cos(a), r * math.sin(a), z), int(((a % math.tau) / math.tau) * 4) % 4))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0), (0, 0, ZC), 'root')]
for g in range(4):
    a = math.tau * (g + 0.5) / 4
    BONES.append((f's{g}', (0, 0, ZC), (0.2 * math.cos(a), 0.2 * math.sin(a), ZC + 0.1), 'body'))
PREVIEW = dict(target=(0, 0, 0.13), ortho=0.9, pitch=25, shots=[('Bristle', 8)], loop='Idle')


def build(K):
    for z0, z1, r, k in ((0.0, 0.03, 0.08, 'U2'), (0.03, 0.07, 0.12, 'U1'), (0.07, 0.19, 0.135, 'U1'), (0.19, 0.23, 0.12, 'U1'),
                         (0.23, 0.255, 0.085, 'U2'), (0.255, 0.27, 0.04, 'RG')):
        R.disc(K, r, z0, z1, k, 'body', 0.025)
    K.span(-0.012, 0.012, -0.012, 0.012, 0.27, 0.285, 'EY', 'body')     # orange anal cone on top
    for (dx, dy, dz), g in SPINES:
        b = (0.12 * dx, 0.12 * dy, ZC + 0.12 * dz)
        m = (0.24 * dx, 0.24 * dy, ZC + 0.24 * dz)
        t = (0.34 * dx, 0.34 * dy, ZC + 0.34 * dz)
        K.limb(b, m, 0.024, 0.024, 'SB', f's{g}', 0.0)
        K.limb(m, t, 0.014, 0.014, 'SP', f's{g}', 0.0)


def idle(f):   # spines sweep slowly in waves (they really do track shadows)
    ph = R.TAU * f / 40
    r = {f's{g}': (3 * R.S(ph - g * 1.6), 3 * R.S(ph * 0.5 + g), 2 * R.S(ph + g)) for g in range(4)}
    r['body'] = (0.8 * R.S(ph), 0.8 * R.S(ph + 1.5), 2 * R.S(ph * 0.5))   # creeps and turns on its tube feet
    return r


def bristle(f):   # a shadow: every spine jabs about fast, then settles
    k = 1 - R.EASE(f / 30)
    r = {f's{g}': (9 * k * R.S(f * 2.1 + g), 9 * k * R.S(f * 1.7 + g * 2), 6 * k * R.S(f * 2.5 + g)) for g in range(4)}
    r['body'] = (1.5 * k * R.S(f * 1.3), 0, 0)
    return r


CLIPS = {'Idle': (40, idle), 'Bristle': (32, bristle)}
