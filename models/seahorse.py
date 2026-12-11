# ม้าน้ำ (Hippocampus kuda) — ref: r2-6-bigsea.jpeg (row 2) · golden yellow, bony rings, coronet, tube snout, curled gripping tail
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'Seahorse'
STUDS = 3.6  # x4 like the conch (tiny animal, unreadable at x2): real 0.15 m -> 12 x 0.15 / 0.5 modelled
PALETTE = dict(Y1='f0b830', Y2='d89a20', Y3='f8d870', RG='c08418', FN='f8e090', EY='1c1a22', WH='f4efe6', MO='8a5a10')
GLOW = set()
# torso rows: (z0, y-centre, half depth in y, half width in x) — belly bulges forward (-Y), back is ridged
ROWS = [(0.19, 0.005, 0.042, 0.034), (0.22, -0.005, 0.052, 0.04), (0.25, -0.015, 0.062, 0.045), (0.28, -0.02, 0.068, 0.048),
        (0.31, -0.02, 0.066, 0.047), (0.34, -0.015, 0.058, 0.043), (0.37, -0.008, 0.048, 0.038), (0.40, 0.0, 0.04, 0.034)]
TAIL = [(0.0, 0.012, 0.19), (0.0, 0.026, 0.14), (0.0, 0.026, 0.095), (0.0, 0.008, 0.055), (0.0, -0.022, 0.035),
        (0.0, -0.052, 0.045), (0.0, -0.062, 0.072), (0.0, -0.046, 0.088)]
TW = [0.058, 0.05, 0.042, 0.035, 0.03, 0.025, 0.02]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0.19), (0, 0, 0.42), 'root'),
         ('head', (0, 0.0, 0.42), (0, -0.16, 0.45), 'body'), ('fin', (0, 0.06, 0.26), (0, 0.1, 0.32), 'body'),
         ('pec.L', (0.03, 0.02, 0.38), (0.05, 0.04, 0.38), 'body'), ('pec.R', (-0.03, 0.02, 0.38), (-0.05, 0.04, 0.38), 'body')]
for i in range(len(TW)):
    BONES.append((f't{i}', TAIL[i], TAIL[i + 1], 'body' if i == 0 else f't{i - 1}'))
PREVIEW = dict(target=(0, 0, 0.27), ortho=0.75, shots=[('Grip', 18)], loop='Idle')


def build(K):
    span, limb = K.span, K.limb
    for i, (z, yc, d, w) in enumerate(ROWS):
        span(yc - d, yc + d, -w, w, z, z + 0.03, 'Y1', 'body')
        span(yc - d - 0.006, yc - d, -0.7 * w, 0.7 * w, z + 0.004, z + 0.026, 'Y3', 'body')          # belly plate
        span(yc - d + 0.004, yc + d - 0.004, -w - 0.004, w + 0.004, z + 0.026, z + 0.03, 'RG', 'body')  # bony ring
        span(yc + d, yc + d + 0.01, -0.012, 0.012, z + 0.008, z + 0.022, 'Y2', 'body')             # back knob
        for sx in (1, -1):
            span(yc - 0.01, yc + 0.01, (w + 0.004) * sx, (w + 0.011) * sx, z + 0.01, z + 0.02, 'Y2', 'body')  # side bumps
    # neck + head + tube snout + coronet + eye + cheek spine
    span(-0.035, 0.035, -0.032, 0.032, 0.43, 0.48, 'Y1', 'head')
    span(-0.03, 0.03, -0.028, 0.028, 0.48, 0.495, 'Y2', 'head')
    span(-0.14, -0.035, -0.014, 0.014, 0.425, 0.452, 'Y1', 'head')
    span(-0.155, -0.14, -0.019, 0.019, 0.42, 0.457, 'Y2', 'head')
    span(-0.158, -0.155, -0.01, 0.01, 0.43, 0.447, 'MO', 'head')
    for j, (cy, ch) in enumerate(((-0.01, 0.03), (0.012, 0.022), (-0.02, 0.016))):
        span(cy - 0.008, cy + 0.008, -0.008 + j * 0.004, 0.008 + j * 0.004, 0.495, 0.495 + ch, 'RG' if j else 'Y2', 'head')
    for sx in (1, -1):
        span(-0.022, -0.004, 0.032 * sx, 0.038 * sx, 0.452, 0.47, 'EY', 'head')
        span(-0.02, -0.014, 0.038 * sx, 0.04 * sx, 0.462, 0.468, 'WH', 'head')
        span(0.0, 0.012, 0.032 * sx, 0.038 * sx, 0.436, 0.445, 'RG', 'head')
    span(0.035, 0.05, -0.012, 0.012, 0.44, 0.47, 'Y2', 'head')      # back of the head
    # dorsal fin (fans side to side), little pectoral fins behind the head
    for j in range(5):
        span(0.06 + 0.006 * j, 0.07 + 0.012 * j, -0.004, 0.004, 0.25 + 0.016 * j, 0.266 + 0.016 * j, 'FN', 'fin')
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(0.015, 0.04, 0.036 * sx, 0.042 * sx, 0.372, 0.392, 'FN', f'pec.{s}')
    # tail: jointed boxes along a spiral that grips around a stalk; a darker ring on every joint
    for i in range(len(TW)):
        limb(TAIL[i], TAIL[i + 1], TW[i], TW[i], 'Y1' if i % 2 == 0 else 'Y2', f't{i}', 0.012)
        limb(TAIL[i], TAIL[i + 1], TW[i] * 0.7, TW[i] * 1.12, 'RG', f't{i}', -0.03 if i < 4 else -0.012)


def idle(f):   # hangs upright, the dorsal fin buzzes, head nods, tail loosens and grips
    ph = TAU * f / 48
    r = {'fin': (0, 0, 22 * S(ph * 8)), 'pec.L': (0, 0, 20 * S(ph * 8 + 1)), 'pec.R': (0, 0, -20 * S(ph * 8 + 1)),
         'head': (4 * S(ph), 0, 3 * S(ph * 0.5)), 'body': (3 * S(ph + 0.6), 0, 0), 'root_loc': (0, 0, 0.008 * S(ph))}
    for i in range(len(TW)):
        r[f't{i}'] = (-3 * (0.5 + 0.5 * S(ph - 0.4 * i)), 0, 0)
    return r


def grip(f):   # curls the tail tight round a seagrass blade and tips forward to suck up a shrimp
    k = EASE(f / 10) * (1 - EASE((f - 30) / 14))
    r = idle(f)
    for i in range(len(TW)):
        r[f't{i}'] = (r[f't{i}'][0] - 9 * k, 0, 0)
    r['body'] = (r['body'][0] + 12 * k, 0, 0)
    sn = EASE((f - 16) / 3) * (1 - EASE((f - 20) / 3))
    r['head'] = (r['head'][0] + 14 * k + 6 * sn, 0, 0)
    return r


CLIPS = {'Idle': (48, idle), 'Grip': (48, grip)}
