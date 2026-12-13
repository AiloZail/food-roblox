# ชุด W ร้านริมทาง (ref: design/refs/equipment/W-street-restaurant.jpg). Units metres at real size, Z up, front = -Y.
# Wrappers pick STUDS: BIG 4.5 = x1.5 for furniture and appliances (as Stools / ShopTable), HAND 6.0 = x2 for small
# things (food cover, ice bucket, clock). Plain math at the top level so clipscale.py can import the wrappers.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tableware import disc, ring
from idlekit import part, bone, wave, drift, wobble, gust, sway, flicker

TAU = math.tau
BIG, HAND = 4.5, 6.0
PALETTE = dict(
    RD='e03a2e', R2='b82a22', R3='f06050',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', S4='7d848e', HK='3a3a40',
    CK='e03a2e', CW='f6f2ea', BC='2f6fd0', B2='1f4f9e', B3='4f8ee6',
    W1='a8743f', W2='8a5a30', W3='6a4222', W4='c08850',
    PK='f07a9a', P2='d85a7a', PW='f6f2ea',
    FB='3f76c8', F2='2c5aa6', F3='8fb8ea',
    CF='f8f8f6', CR='d8d8d8', CH='2a2a2e', CS='e03a2e',
    LS='8d939c', L2='6e737c', LB='ffe27a', LC='5a5a5a',
    GN='3f9a3a', G2='5ab84f', PT='c4703a', GA='d4eef8', JR='c8432c', JG='6aa84f', JY='f2c84a', JB='8a5a30',
    DJ='7a4422', D2='5e3218', D3='9a5a2e', DY='e0a94a',
    WA='a9d8ee', WT='f4f6f8', TB='3f76c8', TR='e03a2e',
    FR='e9edf2', FD='c9ced6', LT='fff6c8', BR='e8442c', BO='f08a2a', BG='4fae4a', BY='f2c84a', BL2='3f8ad0',
    KG='3f9a3a', KR='e03a2e', KY='f2c84a', KB='3f76c8',
    IB='3f8ad0', I2='2c6ab8', IE='eaf7fd', I3='c9e8f6',
)
GLOW = {'LB', 'LT'}
GLASS = {'GA'}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
STATIC = {'Idle': (60, lambda f: {})}
BUBBLE_Z = (0.98, 1.06, 1.14)


def legs4(span, x0, x1, y0, y1, z0, z1, k, w=0.05, bone='root'):
    for x in (x0, x1 - w):
        for y in (y0, y1 - w):
            span(y, y + w, x, x + w, z0, z1, k, bone)


# ---------- seating and tables ----------
def plastic_stool(K, z, k='RD', k2='R2'):
    """red plastic stool: splayed legs, rounded square top with a handle slot (stacks nest 7 cm apart)"""
    span = K.span
    for dx in (-1, 1):
        for dy in (-1, 1):
            K.limb((dx * 0.16, dy * 0.16, z), (dx * 0.12, dy * 0.12, z + 0.42), 0.05, 0.05, k2, 'root')
    span(-0.15, 0.15, -0.17, 0.17, z + 0.42, z + 0.46, k, 'root')
    span(-0.17, 0.17, -0.15, 0.15, z + 0.42, z + 0.46, k, 'root')
    span(-0.02, 0.02, -0.07, 0.07, z + 0.46, z + 0.462, k2, 'root')
    span(-0.165, -0.15, -0.12, 0.12, z + 0.3, z + 0.34, k, 'root')                # side rail
    span(0.15, 0.165, -0.12, 0.12, z + 0.3, z + 0.34, k, 'root')


def build_stool_stack(K):
    for i in range(4):
        with part(K, 'top' if i == 3 else 'root'):
            plastic_stool(K, i * 0.07)


def build_fold_table(K):
    """grey steel folding table: studded top with a rim, X legs at each end"""
    with part(K, 'table'):
        _fold_table(K)


def _fold_table(K):
    span = K.span
    span(-0.3, 0.3, -0.5, 0.5, 0.7, 0.73, 'S3', 'root')
    span(-0.31, 0.31, -0.51, 0.51, 0.68, 0.7, 'S2', 'root')
    for x in (-0.42, 0.42):
        K.limb((x, -0.26, 0.0), (x, 0.24, 0.68), 0.035, 0.035, 'S4', 'root')
        K.limb((x, 0.26, 0.0), (x, -0.24, 0.68), 0.035, 0.035, 'S2', 'root')
        span(-0.02, 0.02, x - 0.025, x + 0.025, 0.32, 0.36, 'HK', 'root')         # pivot
        for y in (-0.27, 0.27):
            span(y - 0.03, y + 0.03, x - 0.03, x + 0.03, 0.0, 0.02, 'HK', 'root')  # feet
    span(-0.015, 0.015, -0.42, 0.42, 0.62, 0.66, 'S4', 'root')                    # cross bar


def plastic_chair(K, cx, face, k='BC', k2='B2'):
    """blue plastic chair at x=cx; face=+1 sits facing +x (back on the -x side)"""
    span = K.span
    for dx in (-1, 1):
        for dy in (-1, 1):
            span(dy * 0.18 - 0.025, dy * 0.18 + 0.025, cx + dx * 0.18 - 0.025, cx + dx * 0.18 + 0.025, 0.0, 0.44, k2, 'root')
    span(-0.21, 0.21, cx - 0.21, cx + 0.21, 0.44, 0.48, k, 'root')
    bx = cx - face * 0.2
    span(-0.2, 0.2, bx - 0.025, bx + 0.025, 0.48, 0.9, k, 'root')
    for y in (-0.12, 0.0, 0.12):                                                 # back slots
        span(y - 0.02, y + 0.02, bx - 0.027, bx + 0.027, 0.6, 0.8, k2, 'root')
    span(-0.21, 0.21, bx - 0.03, bx + 0.03, 0.86, 0.92, 'B3', 'root')


def build_check_table(K):
    """square table under a red-and-white check cloth, two blue plastic chairs"""
    span = K.span
    legs4(span, -0.36, 0.36, -0.36, 0.36, 0.0, 0.72, 'W3', 0.05)
    t = 0.1
    for i in range(10):                                                          # top tiles
        for j in range(10):
            x, y = -0.5 + i * t, -0.5 + j * t
            span(y, y + t, x, x + t, 0.72, 0.75, 'CK' if (i + j) % 2 == 0 else 'CW', 'root')
    for i in range(10):                                                          # drape on all four sides
        k = 'CK' if i % 2 == 0 else 'CW'
        k2 = 'CW' if i % 2 == 0 else 'CK'
        a = -0.5 + i * t
        for z0, kk in ((0.65, k2), (0.58, k)):
            span(-0.52, -0.5, a, a + t, z0, z0 + 0.07, kk, 'clothF')
            span(0.5, 0.52, a, a + t, z0, z0 + 0.07, kk, 'clothB')
            span(a, a + t, -0.52, -0.5, z0, z0 + 0.07, kk, 'root')
            span(a, a + t, 0.5, 0.52, z0, z0 + 0.07, kk, 'root')
    plastic_chair(K, -0.7, 1)
    plastic_chair(K, 0.7, -1)


def build_long_bench(K):
    """long wooden bench: thick plank seat, two leg frames with a low stretcher"""
    with part(K, 'bench'):
        _long_bench(K)


def _long_bench(K):
    span = K.span
    span(-0.18, 0.18, -0.8, 0.8, 0.42, 0.48, 'W1', 'root')
    span(-0.18, -0.12, -0.8, 0.8, 0.4, 0.42, 'W2', 'root')
    for x in (-0.62, 0.62):
        for y in (-0.13, 0.08):
            span(y, y + 0.06, x - 0.035, x + 0.035, 0.0, 0.42, 'W2', 'root')
        span(-0.14, 0.15, x - 0.03, x + 0.03, 0.1, 0.15, 'W3', 'root')
    span(-0.03, 0.03, -0.62, 0.62, 0.1, 0.15, 'W3', 'root')
    for x in (-0.7, -0.2, 0.2, 0.7):
        span(-0.01, 0.01, x - 0.01, x + 0.01, 0.48, 0.483, 'HK', 'root')


# ---------- small things ----------
def build_food_cover(K):
    """fa chi: pink mesh dome food cover with a knob, on a white tray"""
    disc(K.span, 0.22, 0.0, 0.02, 'PW', 'root', step=0.03)
    with part(K, 'cover'):
        _cover(K)


def _cover(K):
    for i, r in enumerate((0.2, 0.195, 0.185, 0.17, 0.15, 0.125, 0.095, 0.06)):
        z = 0.02 + i * 0.025
        ring(K.span, max(r - 0.02, 0.0), r, z, z + 0.025, ('PK', 'P2')[i % 2], 'root', step=0.03)
    disc(K.span, 0.06, 0.2, 0.22, 'PK', 'root', step=0.03)
    for a in range(0, 360, 45):                                                  # ribs
        ar = math.radians(a)
        K.limb((0.2 * math.cos(ar), 0.2 * math.sin(ar), 0.02), (0.06 * math.cos(ar), 0.06 * math.sin(ar), 0.21), 0.012, 0.012, 'P2', 'root')
    disc(K.span, 0.025, 0.22, 0.25, 'P2', 'root', step=0.015)
    disc(K.span, 0.035, 0.25, 0.27, 'PK', 'root', step=0.015)


def build_ice_bucket(K):
    """blue plastic bucket heaped with ice, a steel scoop stuck in, wire handle"""
    for i in range(8):
        z = i * 0.03
        r = 0.12 + i * 0.005
        ring(K.span, r - 0.018, r, z, z + 0.03, ('IB', 'I2')[i % 4 == 3], 'root', step=0.03)
    disc(K.span, 0.12, 0.0, 0.02, 'I2', 'root', step=0.03)
    ring(K.span, 0.15, 0.17, 0.24, 0.26, 'IB', 'root', step=0.03)
    disc(K.span, 0.1, 0.02, 0.22, 'I3', 'root', step=0.03)   # inside the wall at every height
    rng = random.Random(9)
    for _ in range(18):
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.11)
        s = rng.uniform(0.04, 0.05)
        K.box((r * math.cos(a), r * math.sin(a), 0.23 + (0.11 - r) * 0.3), (s, s, s), rng.choice(['IE', 'IE', 'I3']), 'root',
              (rng.uniform(-20, 20), rng.uniform(-20, 20), rng.uniform(0, 90)))
    K.limb((0.02, 0.02, 0.22), (0.1, 0.05, 0.36), 0.03, 0.03, 'S3', 'scoop')        # scoop
    K.box((0.0, 0.01, 0.24), (0.08, 0.06, 0.05), 'S3', 'scoop', (20, 0, 0))
    for sgn in (-1, 1):                                                          # wire handle (lying back)
        K.limb((sgn * 0.17, 0.0, 0.24), (sgn * 0.12, 0.14, 0.3), 0.012, 0.012, 'S4', 'handle')
    K.limb((-0.12, 0.14, 0.3), (0.12, 0.14, 0.3), 0.012, 0.012, 'S4', 'handle')


def build_wall_clock(K):
    """round wall clock facing -y: white face, grey rim, twelve hour ticks, black hands, a red second hand that sweeps"""
    def face_disc(r, y0, y1, k, bone='root'):
        n = int(round(2 * r / 0.02))
        for i in range(n):
            zc = -r + (i + 0.5) * 0.02
            w = math.sqrt(max(r * r - zc * zc, 0))
            if w > 0.006:
                K.span(y0, y1, -w, w, 0.17 + zc - 0.01, 0.17 + zc + 0.01, k, bone)
    face_disc(0.16, 0.0, 0.03, 'CR')
    face_disc(0.145, -0.005, 0.0, 'CF')
    for h in range(12):
        a = TAU * h / 12
        x, z = 0.125 * math.sin(a), 0.17 + 0.125 * math.cos(a)
        big = h % 3 == 0
        K.box((x, -0.008, z), (0.012 if big else 0.008, 0.006, 0.028 if big else 0.016), 'CH', 'root', (0, math.degrees(a), 0))
    K.box((0.03, -0.012, 0.17 + 0.03), (0.016, 0.006, 0.09), 'CH', 'root', (0, 45, 0))       # hour hand (about 1:30)
    K.box((-0.045, -0.016, 0.17 + 0.03), (0.012, 0.006, 0.12), 'CH', 'root', (0, -55, 0))   # minute hand (about 50)
    K.span(-0.024, -0.012, -0.01, 0.01, 0.16, 0.18, 'CH', 'root')
    K.box((0.0, -0.022, 0.17 + 0.05), (0.005, 0.004, 0.11), 'CS', 'sec')


CLOCK_BONES = BONES + [('sec', (0, -0.02, 0.17), (0, -0.02, 0.3), 'root')]
CLOCK_CLIPS = {'Idle': (60, lambda f: {'sec': (0, 6 * (f % 60), 0)})}   # one tick per frame, a full turn per loop


# ---------- appliances ----------
def build_stand_fan(K):
    """blue stand fan: round base, telescoping pole, motor, wire guard; the blades spin on their own bone"""
    disc(K.span, 0.17, 0.0, 0.04, 'F2', 'root', step=0.03)
    disc(K.span, 0.12, 0.04, 0.06, 'FB', 'root', step=0.03)
    K.span(-0.025, 0.025, -0.025, 0.025, 0.06, 0.75, 'FB', 'root')
    K.span(-0.035, 0.035, -0.035, 0.035, 0.4, 0.45, 'F2', 'root')
    K.span(-0.04, 0.1, -0.06, 0.06, 0.75, 0.87, 'FB', 'root')                     # motor housing
    K.span(-0.02, 0.02, -0.02, 0.02, 0.87, 0.9, 'F2', 'root')
    cz = 0.82

    def guard_ring(r, y, k):
        n = int(round(2 * r / 0.03))
        for i in range(n):
            zc = -r + (i + 0.5) * 0.03
            w = math.sqrt(max(r * r - zc * zc, 0))
            wi = math.sqrt(max((r - 0.018) ** 2 - zc * zc, 0))
            if wi < 0.004:
                K.span(y - 0.008, y + 0.008, -w, w, cz + zc - 0.015, cz + zc + 0.015, k, 'root')
            else:
                K.span(y - 0.008, y + 0.008, -w, -wi, cz + zc - 0.015, cz + zc + 0.015, k, 'root')
                K.span(y - 0.008, y + 0.008, wi, w, cz + zc - 0.015, cz + zc + 0.015, k, 'root')
    guard_ring(0.21, -0.12, 'F3')
    guard_ring(0.21, -0.02, 'F3')
    for a in range(0, 180, 30):                                                  # front guard wires
        K.box((0, -0.125, cz), (0.008, 0.006, 0.4), 'F3', 'root', (0, a, 0))
    K.span(-0.13, -0.11, -0.03, 0.03, cz - 0.03, cz + 0.03, 'FB', 'root')         # badge hub on the guard
    for i in range(3):                                                           # blades
        a = 120 * i
        ar = math.radians(a)
        K.box((0.1 * math.sin(ar), -0.07, cz + 0.1 * math.cos(ar)), (0.1, 0.01, 0.15), 'F3', 'blades', (0, a, 0))
    K.span(-0.085, -0.055, -0.03, 0.03, cz - 0.03, cz + 0.03, 'FB', 'blades')


FAN_BONES = BONES + [('blades', (0, -0.07, 0.82), (0, -0.2, 0.82), 'root')]
FAN_CLIPS = {'Idle': (12, lambda f: {'blades': (0, 10 * f, 0)})}   # 3 blades: 120 deg per loop looks like a full spin


def build_hanging_lamp(K):
    """pendant lamp: chain, stepped grey shade, glowing bulb; it sways a little"""
    for i in range(6):
        z = 0.85 - i * 0.06
        if i % 2:
            K.span(-0.006, 0.006, -0.02, 0.02, z - 0.05, z, 'LC', 'lamp')
        else:
            K.span(-0.02, 0.02, -0.006, 0.006, z - 0.05, z, 'LC', 'lamp')
    disc(K.span, 0.04, 0.47, 0.5, 'L2', 'lamp', step=0.02)
    for i, (r, k) in enumerate(((0.07, 'LS'), (0.11, 'L2'), (0.15, 'LS'), (0.19, 'L2'))):
        disc(K.span, r, 0.47 - (i + 1) * 0.03, 0.47 - i * 0.03, k, 'lamp', step=0.03)
    disc(K.span, 0.17, 0.34, 0.35, 'LT', 'lamp', step=0.03)
    disc(K.span, 0.05, 0.27, 0.34, 'LB', 'lamp', step=0.02)
    disc(K.span, 0.035, 0.25, 0.27, 'LB', 'lamp', step=0.02)


LAMP_BONES = BONES + [('lamp', (0, 0, 0.88), (0, 0, 0.5), 'root')]
LAMP_CLIPS = {'Idle': (150, lambda f: {'lamp': (3 * math.sin(TAU * f / 150), 0, 2 * math.sin(TAU * f / 75))})}


def build_wall_shelf(K):
    """wall shelf on two brackets: three small pot plants and four glass spice jars"""
    span = K.span
    span(0.0, 0.2, -0.5, 0.5, 0.2, 0.24, 'W1', 'root')
    span(-0.005, 0.0, -0.5, 0.5, 0.2, 0.24, 'W2', 'root')
    for x in (-0.38, 0.38):
        span(0.16, 0.2, x - 0.02, x + 0.02, 0.0, 0.2, 'W2', 'root')
        K.limb((x, 0.18, 0.02), (x, 0.03, 0.2), 0.03, 0.03, 'W3', 'root')
    for i, x in enumerate((-0.4, -0.27, -0.14)):
        disc(span, 0.045, 0.24, 0.31, 'PT', 'root', cx=x, cy=0.1, step=0.02)
        for j in range(3):
            a = TAU * j / 3 + i
            K.limb((x, 0.1, 0.3), (x + 0.05 * math.cos(a), 0.1 + 0.05 * math.sin(a), 0.4 + 0.02 * j), 0.035, 0.012,
                   ('GN', 'G2')[(i + j) % 2], f'p{i + 1}')
    for x, k in ((0.04, 'JR'), (0.15, 'JG'), (0.26, 'JY'), (0.37, 'JB')):
        disc(span, 0.04, 0.24, 0.33, k, 'root', cx=x, cy=0.1, step=0.02)
        ring(span, 0.04, 0.05, 0.24, 0.36, 'GA', 'root', cx=x, cy=0.1, step=0.02)
        disc(span, 0.045, 0.36, 0.38, 'S3', 'root', cx=x, cy=0.1, step=0.02)


def build_dragon_jar(K):
    """dragon water jar (ong mangkon): brown glazed belly with a gold dragon winding round, wooden lid and a dipper"""
    prof = [(0.0, 0.04, 0.16), (0.04, 0.1, 0.21), (0.1, 0.2, 0.25), (0.2, 0.32, 0.27), (0.32, 0.42, 0.26),
            (0.42, 0.5, 0.23), (0.5, 0.56, 0.18), (0.56, 0.6, 0.15)]
    for i, (z0, z1, r) in enumerate(prof):
        disc(K.span, r, z0, z1, ('D2', 'DJ', 'DJ', 'D3', 'DJ', 'DJ', 'D2', 'DJ')[i], 'root', step=0.04)
    ring(K.span, 0.13, 0.17, 0.6, 0.63, 'D3', 'root', step=0.04)
    # the dragon: a wavy band of gold blocks on the belly, two turns round the jar
    for i in range(36):
        a = TAU * i / 36
        z = 0.3 + 0.08 * math.sin(2 * a)
        r = 0.27 + 0.006
        K.box((r * math.cos(a), r * math.sin(a), z), (0.05, 0.02, 0.05), 'DY', 'root', (0, 0, math.degrees(a) + 90))
        if i % 3 == 0:   # scales / spines
            K.box(((r + 0.01) * math.cos(a), (r + 0.01) * math.sin(a), z + 0.035), (0.02, 0.02, 0.025), 'D3', 'root', (0, 0, math.degrees(a)))
    disc(K.span, 0.17, 0.63, 0.66, 'W1', 'root', step=0.04)                        # lid
    K.span(-0.02, 0.02, -0.08, 0.08, 0.66, 0.69, 'W3', 'root')
    disc(K.span, 0.05, 0.66, 0.7, 'W2', 'dipper', cx=0.05, cy=0.05, step=0.02)     # dipper bowl on the lid
    K.limb((0.08, 0.06, 0.69), (0.28, 0.12, 0.76), 0.025, 0.025, 'W2', 'dipper')


def build_water_dispenser(K):
    """water dispenser: blue and white cabinet, two taps (blue cold, red hot), drip tray, a big clear bottle upside down"""
    span = K.span
    span(-0.16, 0.16, -0.16, 0.16, 0.0, 0.85, 'WT', 'root')
    span(-0.165, 0.165, -0.165, 0.165, 0.0, 0.08, 'TB', 'root')
    span(-0.165, -0.16, -0.16, 0.16, 0.08, 0.55, 'TB', 'root')                   # blue lower front
    span(-0.17, -0.16, -0.12, 0.12, 0.55, 0.72, 'WT', 'root')                    # tap recess
    span(-0.16, -0.12, -0.12, 0.12, 0.55, 0.57, 'HK', 'root')                    # drip tray
    for x, k in ((-0.06, 'TB'), (0.06, 'TR')):
        span(-0.2, -0.16, x - 0.02, x + 0.02, 0.62, 0.66, k, 'root')
        span(-0.2, -0.18, x - 0.012, x + 0.012, 0.6, 0.62, 'S2', 'root')
    span(-0.17, 0.17, -0.17, 0.17, 0.85, 0.88, 'TB', 'root')
    disc(span, 0.04, 0.88, 0.92, 'TB', 'root', step=0.02)                         # bottle neck
    disc(span, 0.11, 0.92, 1.2, 'WA', 'water', step=0.04)                           # water
    for i, z in enumerate(BUBBLE_Z):                                               # air bubbles rising (glug)
        K.box((0.0, -0.118, z), (0.026, 0.02, 0.026), 'WT', f'b{i + 1}')
    for z0, z1, r in ((0.92, 0.95, 0.09), (0.95, 1.22, 0.135), (1.22, 1.26, 0.1)):
        ring(span, r - 0.02, r, z0, z1, 'GA', 'root', step=0.04)
    disc(span, 0.1, 1.24, 1.26, 'GA', 'root', step=0.04)
    for z in (1.0, 1.12):
        ring(span, 0.13, 0.14, z, z + 0.015, 'F3', 'root', step=0.04)


def build_drink_fridge(K):
    """glass-door drinks fridge: white cabinet shell, lit header, pale inside, rows of bottles behind a glass door"""
    span = K.span
    X, Y = 0.32, 0.3
    span(0.25, Y, -X, X, 0.0, 1.8, 'FR', 'root')                                  # back
    span(-Y, Y, -X, -X + 0.04, 0.0, 1.8, 'FR', 'root')                             # sides
    span(-Y, Y, X - 0.04, X, 0.0, 1.8, 'FR', 'root')
    span(-Y, Y, -X, X, 0.0, 0.12, 'FD', 'root')                                    # plinth
    span(-Y, Y, -X, X, 1.58, 1.8, 'FR', 'root')                                    # top block
    span(-Y - 0.01, -Y, -0.28, 0.28, 1.62, 1.76, 'LT', 'root')                     # lit header
    span(0.24, 0.25, -X + 0.04, X - 0.04, 0.12, 1.58, 'FD', 'root')                # pale inside back
    span(-Y, 0.24, -X + 0.04, X - 0.04, 1.54, 1.58, 'LT', 'root')                  # inside light strip
    keys = ('BR', 'BO', 'BG', 'BY', 'BL2')
    for k, z in enumerate((0.12, 0.47, 0.82, 1.17)):                               # shelves and bottles
        span(-0.24, 0.24, -X + 0.04, X - 0.04, z, z + 0.02, 'S2', 'root')
        for row, y in enumerate((-0.17, 0.05)):
            for i in range(6):
                x = -0.22 + i * 0.088
                kk = keys[(i + k + row) % len(keys)]
                rb = ('root', 'root', 'rowMid', 'rowTop')[k]
                span(y, y + 0.07, x - 0.032, x + 0.032, z + 0.02, z + 0.24, kk, rb)
                span(y + 0.02, y + 0.05, x - 0.014, x + 0.014, z + 0.24, z + 0.3, kk, rb)
                if row == 0:
                    span(y - 0.005, y, x - 0.032, x + 0.032, z + 0.08, z + 0.16, 'CF', rb)   # label
    span(-Y - 0.02, -Y, -X + 0.04, X - 0.04, 0.12, 1.58, 'GA', 'root')             # glass door
    span(-Y - 0.03, -Y, -X, -X + 0.04, 0.12, 1.58, 'FD', 'root')
    span(-Y - 0.03, -Y, X - 0.04, X, 0.12, 1.58, 'FD', 'root')
    span(-Y - 0.07, -Y - 0.03, X - 0.08, X - 0.05, 0.6, 1.1, 'S3', 'root')         # handle


def build_basket_stack(K):
    """four open plastic market baskets nested in a stack (blue, yellow, red, green from the bottom):
    flared sides made of three bands and posts with square holes, a lip on the rim, the floor of the top one seen inside"""
    T = 0.018                                   # wall thickness

    def span(*a):
        K.span(*a)

    def band(z0, z1, hw, hd, k):
        span(-hd, hd, -hw, -hw + T, z0, z1, k, 'root')
        span(-hd, hd, hw - T, hw, z0, z1, k, 'root')
        span(-hd, -hd + T, -hw + T, hw - T, z0, z1, k, 'root')
        span(hd - T, hd, -hw + T, hw - T, z0, z1, k, 'root')

    for i, (k, kd) in enumerate((('KB', 'B2'), ('KY', 'DY'), ('KR', 'R2'), ('KG', 'GN'))):
        with part(K, 'top' if i == 3 else 'root'):
            z = i * 0.09                                                            # nests 9 cm into the one below
            span(-0.24, 0.24, -0.16, 0.16, z, z + 0.015, kd, 'root')                # floor
            band(z, z + 0.035, 0.17, 0.25, k)                                       # bottom band
            band(z + 0.085, z + 0.105, 0.185, 0.27, k)                              # middle band
            band(z + 0.15, z + 0.175, 0.2, 0.285, k)                                # rim band
            span(-0.3, 0.3, -0.215, -0.2, z + 0.165, z + 0.18, kd, 'root')          # lip, darker
            span(-0.3, 0.3, 0.2, 0.215, z + 0.165, z + 0.18, kd, 'root')
            span(-0.3, -0.285, -0.2, 0.2, z + 0.165, z + 0.18, kd, 'root')
            span(0.285, 0.3, -0.2, 0.2, z + 0.165, z + 0.18, kd, 'root')
            for lo, hi, hw, hd in ((z + 0.035, z + 0.085, 0.178, 0.26), (z + 0.105, z + 0.15, 0.193, 0.278)):
                for j in range(7):                                                  # posts on the long sides
                    y = -hd + 0.02 + j * (2 * hd - 0.04) / 6
                    span(y - 0.012, y + 0.012, -hw, -hw + T, lo, hi, k, 'root')
                    span(y - 0.012, y + 0.012, hw - T, hw, lo, hi, k, 'root')
                for j in range(5):                                                  # posts on the short sides
                    x = -hw + 0.02 + j * (2 * hw - 0.04) / 4
                    span(-hd, -hd + T, x - 0.012, x + 0.012, lo, hi, k, 'root')
                    span(hd - T, hd, x - 0.012, x + 0.012, lo, hi, k, 'root')
            for sgn in (-1, 1):                                                     # hand holes: dark slot in the rim on the short ends
                span(sgn * 0.285 - 0.004, sgn * 0.285 + 0.004, -0.06, 0.06, z + 0.152, z + 0.168, kd, 'root')


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
L = 120


def lift(x, y, deg):
    """tilt that raises the point (x, y) from the bone head by deg (small-angle, world axes)"""
    r = math.hypot(x, y) or 1.0
    return (deg * y / r, -deg * x / r, 0)


STOOLS_BONES = BONES + [bone('top', (0, 0, 0.21))]
STOOLS_CLIPS = {'Idle': (L, lambda f: {'top': (0, wobble(f - 10, 9) + wobble(f - 70, 5), 0)})}   # top stool rocks in the stack

FOLD_BONES = BONES + [bone('table', (0.45, 0.27, 0.0))]
FOLD_CLIPS = {'Idle': (L, lambda f: {'table': lift(-0.9, -0.54, abs(wobble(f - 20, 2.5)))})}   # leant on: rocks on one foot

CHECK_BONES = BONES + [bone('clothF', (0, -0.51, 0.72)), bone('clothB', (0, 0.51, 0.72))]


def _flutter(f):   # the friend's ShopTable flutter: breeze lifts the cloth, back lags the front
    a = 0.5 + 0.5 * math.sin(TAU * 2 * f / L)
    b = 0.5 + 0.5 * math.sin(TAU * 2 * (f - 12) / L)
    g = 0.3 * math.sin(TAU * 6 * f / L)
    return {'clothF': (-(14 * a + 3 * g), 0, 0), 'clothB': (10 * b + 2 * g, 0, 0)}


CHECK_CLIPS = {'Idle': (L, _flutter)}

LONG_BONES = BONES + [bone('bench', (0, 0.14, 0.0))]
LONG_CLIPS = {'Idle': (L, lambda f: {'bench': lift(0, -0.3, abs(wobble(f - 20, 3.5)))})}   # sat on: tips forward a hair and settles

COVER_BONES = BONES + [bone('cover', (0, 0.2, 0.02))]
COVER_CLIPS = {'Idle': (L, lambda f: {'cover': (-gust(f, L, 8, at=0.3, width=0.35) - gust(f, L, 4, at=0.75, width=0.2), 0, 0)})}

ICE_BONES = BONES + [bone('scoop', (0.02, 0.02, 0.22)), bone('handle', (0, 0, 0.24))]
ICE_CLIPS = {'Idle': (L, lambda f: {'scoop': (wave(f, L, 4, 2), 0, wave(f, L, 8)), 'handle': (gust(f, L, 12, at=0.5, width=0.4), 0, 0)})}

SHELF_BONES = BONES + [bone(f'p{i + 1}', (x, 0.1, 0.3)) for i, x in enumerate((-0.4, -0.27, -0.14))]
SHELF_CLIPS = {'Idle': (L, lambda f: {f'p{i + 1}': (wave(f, L, 9, 1, i * 1.2), wave(f, L, 7, 2, i), 0) for i in range(3)})}

JAR_BONES = BONES + [bone('dipper', (0.05, 0.05, 0.66))]
JAR_CLIPS = {'Idle': (L, lambda f: {'dipper': lift(0.23, 0.07, abs(wobble(f - 30, 10)))})}   # the dipper teeters on the lid

DISP_BONES = BONES + [bone('water', (0, 0, 1.2))] + [bone(f'b{i + 1}', (0, -0.118, z), 'water') for i, z in enumerate(BUBBLE_Z)]
DISP_CLIPS = {'Idle': (L, lambda f: {'water': drift(f, L, 1.5), **{f'b{i + 1}': (0, 0, wave(f, L, 20, 2, i)) for i in range(3)}})}


def _glug(f):   # a bubble swells at the bottom, then the next one up, then the top one: reads as air rising
    out = {}
    for i in range(3):
        u = ((f / 40) - i * 0.3) % 1.0
        out[f'b{i + 1}'] = max(0.05, math.sin(math.pi * u / 0.45)) if u < 0.45 else 0.05
    return out


DISP_SCALES = {'Idle': _glug}

FRIDGE_BONES = BONES + [bone('rowMid', (0, -0.06, 0.84)), bone('rowTop', (0, -0.06, 1.19))]
FRIDGE_CLIPS = {'Idle': (L, lambda f: {'rowMid': (wobble(f - 40, 4, 8, 6), 0, 0), 'rowTop': (wobble(f - 43, 5, 8, 6), 0, wave(f, L, 0.5))})}   # compressor kicks: bottles clink

BSTACK_BONES = BONES + [bone('top', (0, 0, 0.27))]
BSTACK_CLIPS = {'Idle': (L, lambda f: {'top': (wobble(f - 15, 6), wobble(f - 15, 3, 12, 20), 0)})}   # top basket just dropped on
