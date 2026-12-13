# แมวกวักประจำร้าน (รับแขก ขั้น 2) — ref: design/refs/greet/luckycat-A.jpg (approved 2026-12-13 "เอานี่แหละ"):
# white stud cat sitting on a small four-legged wooden stand, orange + black patches, viewer-right ear orange with a black
# stripe, red collar with a brass bell, raised left paw (+X) beckoning, right paw holding a plain gold coin, tail curling up
# on the left (-X) with an orange band and black tip. It waves slowly all evening; when guests ring the desk bell at the
# entrance it waves fast with a hop (clip Wave) so the cook sees it from the grill.
import math

S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'LuckyCat'
STUDS = 5.0  # ~3.4 studs tall with its stand (cat ~2.7); the lab scales it to the kitchen
# whites kept under the bloom line: pure white blew out under the shop lamps (lab 2026-12-13)
PALETTE = dict(W1='e6e1d6', W2='efebe3', W3='cfc9bc', W4='aea798', OR='ec9a3c', O2='c97a26', BK='2c2826',
               PK='f2a6b2', PI='f7c4cc', NS='ee8494', RD='d6382e', R2='a8281f', GD='e8b83c', G2='bf8f22', G3='f6d870',
               WD='a8703c', WT='c08850', WK='7a4e28', EY='1e1a20', IR='e0a630', I2='b97c1c', WH='ffffff', SP='fff4c0')
# SP = sparkle stars over the eyes, neon; hidden until guests ring (game code shows them during Wave, ref panel 2)
GLOW = {'SP'}
NOSTUD = {'EY', 'IR', 'I2', 'WH', 'NS', 'PK', 'PI', 'BK', 'GD', 'G2', 'G3', 'SP'}

NECK = (0, -0.01, 0.40)
SHOULDER = (0.14, -0.04, 0.37)
WRIST = (0.245, -0.07, 0.52)
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('cat', (0, 0, 0.12), (0, 0, 0.3), 'root'),
         ('head', NECK, (0, -0.01, 0.66), 'cat'),
         ('ear.L', (0.12, -0.02, 0.66), (0.12, -0.02, 0.76), 'head'),
         ('ear.R', (-0.12, -0.02, 0.66), (-0.12, -0.02, 0.76), 'head'),
         ('arm.L', SHOULDER, WRIST, 'cat'),
         ('paw.L', WRIST, (0.245, -0.07, 0.63), 'arm.L'),
         ('bell', (0, -0.12, 0.39), (0, -0.14, 0.33), 'cat'),
         ('tail1', (-0.1, 0.12, 0.16), (-0.2, 0.15, 0.3), 'cat'),
         ('tail2', (-0.2, 0.15, 0.3), (-0.19, 0.12, 0.46), 'tail1')]


def build(K):
    span, limb = K.span, K.limb
    # stand: plank top on four square legs (wood studs on top, like the ref)
    span(-0.21, 0.21, -0.24, 0.24, 0.085, 0.12, 'WD', 'root')
    span(-0.2, 0.2, -0.23, 0.23, 0.118, 0.122, 'WT', 'root')
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.17 - 0.035, sy * 0.17 + 0.035, sx * 0.2 - 0.035, sx * 0.2 + 0.035, 0.0, 0.085, 'WK', 'root')
    span(-0.215, -0.205, -0.245, 0.245, 0.085, 0.1, 'WK', 'root')  # front edge shadow
    # body: seated, wide haunches, narrower chest
    span(-0.13, 0.13, -0.16, 0.16, 0.12, 0.28, 'W1', 'cat')
    span(-0.11, 0.11, -0.13, 0.13, 0.28, 0.4, 'W1', 'cat')
    span(-0.135, -0.13, -0.12, 0.12, 0.14, 0.27, 'W2', 'cat')     # belly front
    span(0.13, 0.135, -0.14, 0.14, 0.13, 0.27, 'W3', 'cat')       # back step
    for sx in (1, -1):
        span(-0.1, 0.11, 0.16 * sx, 0.175 * sx, 0.13, 0.25, 'W3', 'cat')   # haunch sides
        span(-0.19, -0.06, 0.05 * sx, 0.15 * sx, 0.12, 0.17, 'W1', 'cat')  # hind feet
        span(-0.195, -0.19, 0.07 * sx, 0.13 * sx, 0.12, 0.15, 'W3', 'cat')
        for dx in (0.09, 0.11):
            span(-0.198, -0.194, (dx - 0.004) * sx, (dx + 0.004) * sx, 0.12, 0.15, 'W4', 'cat')  # toe grooves
    span(-0.12, 0.12, -0.15, 0.15, 0.12, 0.13, 'W4', 'cat')       # underside
    # patches: orange + black on the left haunch (-X), orange on the right shoulder
    span(-0.06, 0.1, -0.178, -0.172, 0.16, 0.25, 'OR', 'cat')
    span(0.0, 0.08, -0.179, -0.177, 0.15, 0.2, 'BK', 'cat')
    span(-0.04, 0.06, 0.13, 0.135, 0.31, 0.39, 'OR', 'cat')
    # collar + bell
    span(-0.12, 0.115, -0.14, 0.14, 0.375, 0.415, 'RD', 'cat')
    span(-0.123, -0.12, -0.13, 0.13, 0.38, 0.41, 'R2', 'cat')
    span(-0.155, -0.12, -0.03, 0.03, 0.33, 0.375, 'GD', 'bell')
    span(-0.15, -0.125, -0.035, 0.035, 0.34, 0.365, 'G2', 'bell')
    span(-0.158, -0.155, -0.012, 0.012, 0.335, 0.35, 'BK', 'bell')   # slit
    span(-0.158, -0.155, 0.006, 0.02, 0.36, 0.37, 'G3', 'bell')       # shine
    # right paw (-X) down in front holding the coin
    span(-0.17, -0.08, -0.13, -0.05, 0.2, 0.33, 'W1', 'cat')
    span(-0.2, -0.12, -0.14, -0.04, 0.17, 0.23, 'W2', 'cat')
    # coin: plain gold oval standing in front, a little to the right paw side
    for z0, z1, w in ((0.125, 0.145, 0.05), (0.145, 0.17, 0.075), (0.17, 0.27, 0.085), (0.27, 0.295, 0.075),
                      (0.295, 0.315, 0.05)):
        span(-0.225, -0.2, -0.05 - w, -0.05 + w, z0, z1, 'GD', 'cat')
    span(-0.228, -0.225, -0.115, 0.015, 0.175, 0.265, 'G3', 'cat')
    span(-0.229, -0.228, -0.1, -0.08, 0.19, 0.25, 'WH', 'cat')       # glint
    span(-0.2, -0.195, -0.13, 0.03, 0.15, 0.29, 'G2', 'cat')          # rim behind
    # raised left paw (+X): upper arm, forearm up, paw with pink pad facing front
    # (outside the head's silhouette, beside the cheek, as in the ref)
    span(-0.09, 0.01, 0.12, 0.23, 0.31, 0.42, 'W1', 'arm.L')
    span(-0.11, -0.02, 0.2, 0.29, 0.42, 0.53, 'W1', 'arm.L')
    span(-0.1, -0.03, 0.29, 0.295, 0.43, 0.52, 'W3', 'arm.L')
    span(-0.13, -0.01, 0.19, 0.3, 0.52, 0.62, 'W2', 'paw.L')
    span(-0.135, -0.13, 0.215, 0.275, 0.545, 0.595, 'PK', 'paw.L')
    for dx in (0.21, 0.245, 0.28):
        span(-0.135, -0.13, dx - 0.009, dx + 0.009, 0.6, 0.612, 'PI', 'paw.L')
    # head: big box, cheeks, crown, orange patch top-right
    span(-0.13, 0.1, -0.17, 0.17, 0.41, 0.65, 'W1', 'head')
    span(-0.12, 0.09, -0.14, 0.14, 0.65, 0.68, 'W2', 'head')
    for sx in (1, -1):
        span(-0.12, 0.08, 0.17 * sx, 0.19 * sx, 0.44, 0.58, 'W3', 'head')   # cheeks
    span(0.1, 0.105, -0.15, 0.15, 0.43, 0.63, 'W3', 'head')
    span(-0.08, 0.06, 0.04, 0.15, 0.675, 0.685, 'OR', 'head')
    span(-0.135, -0.13, 0.12, 0.17, 0.58, 0.64, 'OR', 'head')
    span(-0.132, -0.13, 0.15, 0.175, 0.46, 0.52, 'OR', 'head')
    # face (front y -0.13): eyes, nose, mouth, blush, whiskers
    F = -0.13
    for sx in (1, -1):
        # round eye as in the ref: dark stepped rim, amber iris (darker top), tall black pupil, shines on the viewer's left
        c = 0.08 * sx
        span(F - 0.01, F, c - 0.03, c + 0.03, 0.493, 0.602, 'EY', 'head')
        span(F - 0.01, F, c - 0.045, c + 0.045, 0.505, 0.59, 'EY', 'head')
        span(F - 0.014, F - 0.01, c - 0.022, c + 0.022, 0.502, 0.593, 'IR', 'head')
        span(F - 0.014, F - 0.01, c - 0.036, c + 0.036, 0.514, 0.581, 'IR', 'head')
        span(F - 0.015, F - 0.014, c - 0.03, c + 0.03, 0.565, 0.588, 'I2', 'head')
        # every same-facing depth face >= 0.02 studs (4 mm) from the layers it overlaps (iris, I2 band): ModelBuild's
        # anti z-fight push otherwise slid the pupil behind the iris on one eye (user: "ตาอีกข้างสีดำมันไม่มีอะ")
        span(F - 0.026, F - 0.019, c - 0.014, c + 0.014, 0.515, 0.58, 'EY', 'head')
        span(F - 0.036, F - 0.028, c - 0.026, c - 0.008, 0.556, 0.576, 'WH', 'head')
        span(F - 0.036, F - 0.028, c + 0.01, c + 0.02, 0.52, 0.53, 'WH', 'head')
        # sparkle star (hidden at rest): plus shape with a small diamond centre, proud of the eye
        span(F - 0.046, F - 0.038, c - 0.008, c + 0.008, 0.5, 0.596, 'SP', 'head')
        span(F - 0.046, F - 0.038, c - 0.044, c + 0.044, 0.54, 0.556, 'SP', 'head')
        span(F - 0.048, F - 0.038, c - 0.018, c + 0.018, 0.53, 0.566, 'SP', 'head')
        span(F - 0.006, F, 0.12 * sx, 0.165 * sx, 0.465, 0.495, 'PK', 'head')
        for dz, tz in ((0.0, 0.012), (0.022, 0.04)):
            limb((0.12 * sx, F - 0.008, 0.47 + dz), (0.26 * sx, F + 0.01, 0.47 + tz), 0.006, 0.006, 'BK', 'head', 0.0)
    span(F - 0.022, F, -0.022, 0.022, 0.47, 0.495, 'W2', 'head')     # muzzle
    span(F - 0.026, F - 0.022, -0.014, 0.014, 0.48, 0.494, 'NS', 'head')
    span(F - 0.024, F - 0.022, -0.003, 0.003, 0.455, 0.48, 'BK', 'head')
    span(F - 0.024, F - 0.022, -0.03, 0.03, 0.45, 0.458, 'BK', 'head')
    # ears: right of the viewer (+X, cat's left) orange with a black stripe, the other white; pink inside
    for s, sx in (('L', 1), ('R', -1)):
        b = f'ear.{s}'
        main = 'OR' if s == 'L' else 'W1'
        span(-0.08, 0.02, 0.07 * sx, 0.17 * sx, 0.66, 0.71, main, b)
        span(-0.07, 0.01, 0.09 * sx, 0.16 * sx, 0.71, 0.75, main, b)
        span(-0.06, 0.0, 0.11 * sx, 0.15 * sx, 0.75, 0.78, main, b)
        span(-0.085, -0.08, 0.1 * sx, 0.14 * sx, 0.67, 0.74, 'PI', b)
        if s == 'L':
            span(-0.071, 0.011, 0.075 * sx, 0.095 * sx, 0.67, 0.74, 'BK', b)
    # tail on the left (-X): white root, orange band, black tip, curling up beside the body
    limb((-0.12, 0.12, 0.16), (-0.2, 0.15, 0.3), 0.075, 0.065, 'W1', 'tail1', 0.02)
    limb((-0.2, 0.15, 0.3), (-0.2, 0.135, 0.38), 0.065, 0.06, 'OR', 'tail2', 0.01)
    limb((-0.2, 0.135, 0.38), (-0.18, 0.115, 0.46), 0.06, 0.05, 'BK', 'tail2', 0.01)


def idle(f):   # slow beckon all evening: paw folds forward and back, tail and bell sway a little
    ph = TAU * f / 60
    k = 0.5 - 0.5 * math.cos(ph)
    return {'paw.L': (55 * k, 0, 0), 'arm.L': (6 * k, 0, 0), 'head': (0, 0, 3 * S(ph / 2)),
            'bell': (6 * S(ph + 0.8), 0, 0), 'tail1': (0, 0, 6 * S(ph / 2)), 'tail2': (0, 0, 10 * S(ph / 2 - 0.7))}


def wave(f):   # guests rang the bell: a hop, then fast hard beckoning that settles back
    hop = S(math.pi * min(f / 10, 1)) if f < 10 else 0
    sq = S(math.pi * (f - 10) / 5) * 0.6 if 10 <= f < 15 else 0
    k = math.exp(-max(f - 30, 0) / 10)
    beat = 0.5 - 0.5 * math.cos(TAU * f / 8)  # 8 frames: clips are keyed every 2 frames
    return {'root_loc': (0, 0, 0.0), 'cat': (-4 * hop + 3 * sq, 0, 4 * S(TAU * f / 12) * k),
            # side-to-side swing (ry, about the front axis) reads from the cook's front view; the forward fold barely does
            'paw.L': (40 * beat * k, 0, 0), 'arm.L': (-12 * hop, 38 * beat * k, 8 * k),  # outward only: inward hits the head
            'head': (-6 * hop + 3 * sq, 6 * S(TAU * f / 12) * k, 0),
            'ear.L': (-10 * hop, 8 * k * S(TAU * f / 8), 0), 'ear.R': (-10 * hop, -8 * k * S(TAU * f / 8), 0),
            'bell': (30 * k * S(TAU * f / 5), 0, 0), 'tail1': (0, 0, 18 * k * S(TAU * f / 10)),
            'tail2': (0, 0, 24 * k * S(TAU * f / 10 - 0.8))}


CLIPS = {'Idle': (60, idle), 'Wave': (60, wave)}
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.1, shots=[('Wave', 4), ('Idle', 30)], loop='Wave')
