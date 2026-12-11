# ดาวทะเล (Protoreaster-like red starfish) — ref: r2-4-coral.jpeg (row 3, 2) · red, five arms, bumpy top, paler underside
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'Starfish'
STUDS = 2.4  # x2 game scale (sea life): real 0.25 m -> 6 x 0.25 / 0.64 modelled
PALETTE = dict(R1='e0402c', R2='c0301e', R3='f07a5a', RU='f0a890', RK='a02418')
GLOW = set()
ANG = [math.pi / 2 + math.tau * i / 5 for i in range(5)]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0.0), (0, 0, 0.06), 'root')]
for i, a in enumerate(ANG):
    d = (math.cos(a), math.sin(a))
    BONES += [(f'a{i}', (0.08 * d[0], 0.08 * d[1], 0.03), (0.2 * d[0], 0.2 * d[1], 0.03), 'body'),
              (f't{i}', (0.2 * d[0], 0.2 * d[1], 0.03), (0.32 * d[0], 0.32 * d[1], 0.03), f'a{i}')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.85, pitch=45, shots=[('Flip', 16)], loop='Idle')


def build(K):
    R.disc(K, 0.1, 0.0, 0.065, 'R1', 'body', 0.025)
    R.disc(K, 0.06, 0.065, 0.075, 'R2', 'body', 0.02)
    K.span(-0.012, 0.012, -0.012, 0.012, 0.075, 0.085, 'RK', 'body')     # madreporite
    for i, a in enumerate(ANG):
        d = (math.cos(a), math.sin(a))
        P = lambda r, z: (r * d[0], r * d[1], z)
        K.limb(P(0.05, 0.032), P(0.2, 0.03), 0.1, 0.06, 'R1', f'a{i}', 0.01)
        K.limb(P(0.2, 0.03), P(0.32, 0.026), 0.065, 0.045, 'R1', f't{i}', 0.0)
        K.limb(P(0.06, 0.0), P(0.31, 0.0), 0.05, 0.03, 'RU', f'a{i}', 0.0)          # pale underside groove
        for k, r in enumerate((0.11, 0.16, 0.21, 0.255, 0.285)):                            # knobs along the arm
            b = f'a{i}' if r < 0.2 else f't{i}'
            top = 0.06 if r < 0.2 else 0.05
            K.limb(P(r, top - 0.004), P(r + 0.022, top - 0.004), 0.024 if k % 2 else 0.03, 0.03, 'R2' if k % 2 else 'R3', b, 0.0)
        K.limb(P(0.315, 0.026), P(0.34, 0.03), 0.04, 0.03, 'R3', f't{i}', 0.0)          # tip


def raise_(i, deg):   # lift arm i up by deg (rotation round the horizontal axis across the arm)
    a = ANG[i]
    return (deg * math.sin(a), -deg * math.cos(a), 0)


def idle(f):   # creeps: arms lift and set down in a slow wave, the body turns a touch
    ph = R.TAU * f / 80
    r = {'body': (0, 0, 2 * R.S(ph))}
    for i in range(5):
        r[f'a{i}'] = raise_(i, 2.5 + 2.5 * R.S(ph - i * 1.26))
        r[f't{i}'] = raise_(i, 4 + 4 * R.S(ph - i * 1.26 - 0.8))
    return r


def flip(f):   # poked: arm tips curl right up, then relax
    k = R.EASE(f / 10) * (1 - R.EASE((f - 30) / 14))
    r = idle(f)
    for i in range(5):
        r[f'a{i}'] = raise_(i, 14 * k + 2)
        r[f't{i}'] = raise_(i, 30 * k + 4)
    return r


CLIPS = {'Idle': (80, idle), 'Flip': (48, flip)}
