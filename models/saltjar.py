# โหลเกลือ (glass jar of sea salt with a cork) — ref: H-ingredients.jpeg · clear glass (see-through in Studio), white salt,
# cork stopper, string label
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'SaltJar'
STUDS = 6.0  # x2 game scale (ingredient): real 0.18 m -> 6 x 0.18 / 0.18 modelled
PALETTE = dict(GL='cfe8f0', SA='f8f8f4', S2='e4e6ea', CK='c89a62', C2='a87a48', LB='f2e6c8', LT='7a5a3a', TW='d8b070')
GLOW = set()
GLASS = {'GL'}
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('jar', (0, 0, 0), (0, 0, 0.16), 'root'), ('cork', (0, 0, 0.16), (0, 0, 0.2), 'jar')]
PREVIEW = dict(target=(0, 0, 0.09), ortho=0.4, pitch=18, yaw=-25, shots=[('Shake', 8)], loop='Idle')


def build(K):
    # glass: base, four walls (thin shells, so the salt shows through), shoulder, neck
    K.span(-0.06, 0.06, -0.06, 0.06, 0.0, 0.01, 'GL', 'jar')
    for (y0, y1, x0, x1) in ((-0.06, -0.052, -0.06, 0.06), (0.052, 0.06, -0.06, 0.06), (-0.052, 0.052, -0.06, -0.052), (-0.052, 0.052, 0.052, 0.06)):
        K.span(y0, y1, x0, x1, 0.01, 0.13, 'GL', 'jar')
    K.span(-0.052, 0.052, -0.052, 0.052, 0.01, 0.1, 'SA', 'jar')   # salt fill
    rng = random.Random(6)
    for i in range(8):   # lumpy salt surface
        x, y = rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04)
        K.span(y - 0.01, y + 0.01, x - 0.012, x + 0.012, 0.1, 0.106 + 0.004 * (i % 2), 'S2' if i % 3 == 0 else 'SA', 'jar')
    for (y0, y1, x0, x1) in ((-0.052, -0.035, -0.052, 0.052), (0.035, 0.052, -0.052, 0.052), (-0.035, 0.035, -0.052, -0.035), (-0.035, 0.035, 0.035, 0.052)):
        K.span(y0, y1, x0, x1, 0.13, 0.142, 'GL', 'jar')   # shoulder ring
    for (y0, y1, x0, x1) in ((-0.04, -0.034, -0.04, 0.04), (0.034, 0.04, -0.04, 0.04), (-0.034, 0.034, -0.04, -0.034), (-0.034, 0.034, 0.034, 0.04)):
        K.span(y0, y1, x0, x1, 0.142, 0.16, 'GL', 'jar')   # neck
    # paper label tied with twine on the front
    K.span(-0.066, -0.06, -0.035, 0.035, 0.04, 0.085, 'LB', 'jar')
    for x0, x1 in ((-0.022, -0.012), (-0.006, 0.004), (0.01, 0.024)):
        K.span(-0.068, -0.066, x0, x1, 0.058, 0.066, 'LT', 'jar')
    K.span(-0.067, 0.067, -0.067, 0.067, 0.145, 0.151, 'TW', 'jar')
    # cork stopper (own bone: pops on shake)
    K.span(-0.034, 0.034, -0.034, 0.034, 0.15, 0.17, 'C2', 'cork')
    K.span(-0.044, 0.044, -0.044, 0.044, 0.17, 0.192, 'CK', 'cork')
    for x, y in ((-0.02, -0.015), (0.015, 0.02), (0.02, -0.02)):
        K.span(y - 0.005, y + 0.005, x - 0.005, x + 0.005, 0.192, 0.195, 'C2', 'cork')


def idle(f):   # jar sits still-ish: a slow glint-tilt, cork turns a touch
    ph = F.TAU * f / 64
    return {'jar': (0.8 * F.S(ph), 0.8 * F.S(ph + 1.5), 0), 'cork': (0, 0, 6 * F.S(ph))}


def shake(f):  # picked up and shaken; the cork jiggles loose and pops back down
    k = F.EASE(f / 4) * (1 - F.EASE((f - 22) / 6))
    pop = F.S(math.pi * min(max((f - 8) / 10, 0), 1))
    return {'root_loc': (0, 0, 0.05 * k), 'jar': (12 * k * F.S(f * 1.6), 0, 0), 'cork': (0, 0, 40 * pop),
            'cork_loc': None}


CLIPS = {'Idle': (64, idle), 'Shake': (30, lambda f: {k: v for k, v in shake(f).items() if v is not None})}
