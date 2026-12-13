# ชุด U เครื่องครัวไทย (ref: design/refs/equipment/U-thai-cookware.jpg). Units metres at real size, Z up, front = -Y.
# Wrappers pick STUDS: BIG 4.5 = x1.5 for stoves, pots and steamers (same as WokStove / RiceCooker), HAND 6.0 = x2 for
# hand-held things (same as ChefKnife). Plain math at the top level so clipscale.py can import the wrappers.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tableware import disc, ring
from kitchenprops import lump
from idlekit import part, bone, wave, drift, wobble, rattle, flicker

TAU = math.tau
BIG, HAND = 4.5, 6.0
PALETTE = dict(
    K1='b8643a', K2='9a4e2c', K3='d07a48', HK='3a3a40', CH='2a2a2e', C2='3d3d44', C3='55555e', EM='ff4a1c', EO='ffa230',
    WK='2e2e33', WL='45454c',
    AL='c9ced6', A2='a7adb6', A3='e3e7ec', A4='868c96',
    BA='d8b878', BD='b8955a', BL='e9cf98',
    PC='f4ecd0', PG='6aaa5a', PO='e8913a', PY='f2d06a', FR='d8453a', FP='f08aa0', FL='4f9a3f',
    W1='a8743f', W2='8a5a30', W3='6a4222', W4='c08850',
    CS='7a4a24', CT='5e3a1c', CW='f4f0e0',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', B1='e2bd86', B2='c49a62', B3='a0703e', BB='7a5230', MS='9aa1ab',
)
GLOW = {'EM', 'EO'}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
STATIC = {'Idle': (60, lambda f: {})}


def stack(K, prof, keys, bone='root', step=0.03, cx=0.0, cy=0.0):
    """solid round body from a profile [(z0, z1, r), ...]; keys cycle per layer"""
    for i, (z0, z1, r) in enumerate(prof):
        disc(K.span, r, z0, z1, keys[i % len(keys)], bone, cx=cx, cy=cy, step=step)


def loop_handles(K, r, z, k='HK', w=0.05, h=0.04, y=0.0, bone='root'):
    for sgn in (-1, 1):
        K.span(y - w / 2, y + w / 2, sgn * r - (0 if sgn > 0 else 0.03), sgn * r + (0.03 if sgn > 0 else 0), z, z + 0.012, k, bone)
        K.span(y - w / 2, y + w / 2, sgn * (r + 0.02) - 0.008, sgn * (r + 0.02) + 0.008, z - h, z + 0.012, k, bone)


# ---------- stoves ----------
def angle_stove_body(K, rng):
    """clay bucket stove (ang-lo): flared clay body in bands, two iron hoops, side handles, a glowing fire mouth"""
    prof = [(0.0, 0.03, 0.14)] + [(0.03 + i * 0.04, 0.07 + i * 0.04, 0.15 + i * 0.004) for i in range(7)]
    stack(K, prof, ['K1', 'K3', 'K1', 'K2'], step=0.03)
    for z in (0.05, 0.25):
        ring(K.span, 0.14, 0.172, z, z + 0.025, 'HK', 'root', step=0.03)
    K.span(-0.18, -0.15, -0.06, 0.06, 0.05, 0.15, 'CH', 'root')                 # fire mouth
    K.span(-0.185, -0.17, -0.045, 0.045, 0.06, 0.1, 'EM', 'mouth')
    K.span(-0.186, -0.17, -0.025, 0.025, 0.06, 0.08, 'EO', 'mouth')
    for sgn in (-1, 1):                                                        # side handles
        K.span(-0.025, 0.025, sgn * 0.2 - 0.02, sgn * 0.2 + 0.02, 0.2, 0.23, 'HK', 'root')
    ring(K.span, 0.13, 0.16, 0.31, 0.33, 'K2', 'root', step=0.03)               # top lip
    disc(K.span, 0.13, 0.3, 0.31, 'C2', 'root', step=0.03)


def build_angle_stove(K):
    rng = random.Random(1)
    angle_stove_body(K, rng)
    for i in range(9):                                                         # charcoal heap with red cracks
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.09)
        lump(K, (r * math.cos(a), r * math.sin(a), 0.34 + (0.09 - r) * 0.4), rng.uniform(0.05, 0.065), rng, 'coal',
             glow=rng.choice(['EM', 'EO', None]))


def build_stove_wok(K):
    """iron wok sitting on the clay stove, fire glowing underneath"""
    rng = random.Random(2)
    angle_stove_body(K, rng)
    for i in range(6):
        a = TAU * i / 6
        lump(K, (0.08 * math.cos(a), 0.08 * math.sin(a), 0.34), 0.05, rng, 'coal', glow=('EM', 'EO')[i % 2])
    K.span(-0.05, 0.05, -0.05, 0.05, 0.31, 0.37, 'EO', 'coal')
    with part(K, 'wok'):
        _wok(K)


def _wok(K):
    z0 = 0.33
    for i, (r_out, r_in) in enumerate(((0.08, 0.0), (0.13, 0.0), (0.17, 0.12), (0.2, 0.16), (0.225, 0.195), (0.245, 0.22))):
        if r_in == 0:
            disc(K.span, r_out, z0 + i * 0.025, z0 + (i + 1) * 0.025, 'WK', 'root', step=0.03)
        else:
            ring(K.span, r_in, r_out, z0 + i * 0.025, z0 + (i + 1) * 0.025, ('WK', 'WL')[i % 2], 'root', step=0.03)
    disc(K.span, 0.12, z0 + 0.05, z0 + 0.055, 'WL', 'root', step=0.03)
    for sgn in (-1, 1):                                                        # loop handles
        K.span(-0.035, 0.035, sgn * 0.26 - 0.02, sgn * 0.26 + 0.02, z0 + 0.13, z0 + 0.15, 'WK', 'root')
        K.span(-0.035, -0.02, sgn * 0.245 - 0.01, sgn * 0.28, z0 + 0.12, z0 + 0.15, 'WK', 'root')
        K.span(0.02, 0.035, sgn * 0.245 - 0.01, sgn * 0.28, z0 + 0.12, z0 + 0.15, 'WK', 'root')


# ---------- pots and steamers ----------
def build_clay_pot(K):
    """round clay pot (mor din): bellied body in two clay tones, rolled rim, domed lid with a knob"""
    prof = [(0.0, 0.02, 0.09), (0.02, 0.05, 0.13), (0.05, 0.09, 0.16), (0.09, 0.14, 0.175), (0.14, 0.18, 0.17),
            (0.18, 0.21, 0.155)]
    stack(K, prof, ['K2', 'K1', 'K1', 'K3', 'K1', 'K2'])
    ring(K.span, 0.13, 0.17, 0.21, 0.235, 'K3', 'root', step=0.03)
    stack(K, [(0.235, 0.255, 0.15), (0.255, 0.27, 0.12), (0.27, 0.28, 0.08)], ['K1', 'K3', 'K1'], 'lid')
    stack(K, [(0.28, 0.3, 0.035), (0.3, 0.315, 0.045)], ['K2', 'K3'], 'lid', step=0.015)
    for a in (0.3, 1.2, 2.2, 3.4, 4.5, 5.5):                                    # little studs round the shoulder
        K.box((0.172 * math.cos(a), 0.172 * math.sin(a), 0.165), (0.02, 0.02, 0.02), 'K3', 'root', (0, 0, math.degrees(a)))


def build_alu_pot(K):
    """dented aluminium pot with lid, loop handles"""
    stack(K, [(0.0, 0.02, 0.15)] + [(0.02 + i * 0.04, 0.06 + i * 0.04, 0.16) for i in range(4)], ['A2', 'AL', 'A3', 'AL', 'AL'])
    ring(K.span, 0.15, 0.172, 0.17, 0.185, 'A3', 'root', step=0.03)
    stack(K, [(0.185, 0.2, 0.165), (0.2, 0.215, 0.13), (0.215, 0.22, 0.09)], ['AL', 'A3', 'AL'], 'lid')
    K.span(-0.015, 0.015, -0.05, 0.05, 0.22, 0.25, 'A4', 'lid')                # lid handle
    K.span(-0.015, 0.015, -0.05, -0.035, 0.215, 0.25, 'A4', 'lid')
    K.span(-0.015, 0.015, 0.035, 0.05, 0.215, 0.25, 'A4', 'lid')
    loop_handles(K, 0.16, 0.15, 'A4')
    for x, z in ((-0.07, 0.08), (0.05, 0.12), (0.1, 0.05)):                     # dents
        K.span(-0.163, -0.158, x - 0.02, x + 0.02, z - 0.015, z + 0.015, 'A2', 'root')


def build_rice_steamer(K):
    """sticky-rice steamer: aluminium pot with a narrow collar and a conical woven basket (huad) sitting in it"""
    stack(K, [(0.0, 0.02, 0.12), (0.02, 0.08, 0.14), (0.08, 0.16, 0.15), (0.16, 0.2, 0.14), (0.2, 0.23, 0.11)], ['A2', 'AL', 'A3', 'AL', 'A2'])
    ring(K.span, 0.08, 0.11, 0.23, 0.26, 'A3', 'root', step=0.03)
    loop_handles(K, 0.15, 0.17, 'A4')
    z = 0.22
    for i in range(8):                                                         # woven cone, widening upward
        r = 0.09 + i * 0.016
        ring(K.span, r - 0.035, r, z, z + 0.03, ('BA', 'BD')[i % 2], 'huad', step=0.03)
        z += 0.03
    ring(K.span, 0.19, 0.225, z, z + 0.025, 'BL', 'huad', step=0.03)            # bound rim
    disc(K.span, 0.08, 0.23, 0.25, 'BD', 'huad', step=0.03)


def build_steamer_stack(K):
    """three-tier aluminium steamer (sueng): base pot, two steamer tiers with bands and handles, domed lid"""
    z = 0.0
    for i, h in enumerate((0.13, 0.1, 0.1)):
        stack(K, [(z, z + h - 0.02, 0.17), (z + h - 0.02, z + h, 0.175)], [('AL', 'A3', 'AL')[i], 'A2'])
        ring(K.span, 0.17, 0.182, z + h * 0.45, z + h * 0.45 + 0.015, 'A4', 'root', step=0.03)
        loop_handles(K, 0.175, z + h - 0.03, 'A4')
        z += h
    stack(K, [(z, z + 0.02, 0.17), (z + 0.02, z + 0.045, 0.14), (z + 0.045, z + 0.06, 0.09)], ['A3', 'AL', 'A3'], 'lid')
    stack(K, [(z + 0.06, z + 0.08, 0.025), (z + 0.08, z + 0.095, 0.035)], ['A4', 'HK'], 'lid', step=0.012)


# ---------- hand-held ----------
def build_sticky_basket(K):
    """kratip: woven bamboo sticky-rice basket with a deep lid and a foot ring"""
    disc(K.span, 0.07, 0.0, 0.015, 'BD', 'root', step=0.02)
    for i in range(6):
        ring(K.span, 0.066, 0.08, 0.015 + i * 0.022, 0.037 + i * 0.022, ('BA', 'BL')[i % 2], 'root', step=0.02)
    disc(K.span, 0.066, 0.12, 0.13, 'BD', 'root', step=0.02)
    for i in range(3):                                                         # lid overlaps the top
        ring(K.span, 0.074, 0.088, 0.11 + i * 0.025, 0.135 + i * 0.025, ('BD', 'BA', 'BD')[i], 'lid', step=0.02)
    disc(K.span, 0.088, 0.185, 0.2, 'BA', 'lid', step=0.02)
    disc(K.span, 0.05, 0.2, 0.208, 'BD', 'lid', step=0.02)
    K.span(-0.005, 0.005, -0.03, 0.03, 0.2, 0.235, 'BD', 'cord')                # cord loop


def build_pinto(K):
    """pinto food carrier: four enamel tiers in four colours with little flowers, steel side bars and a top handle"""
    z = 0.0
    for i, k in enumerate(('PO', 'PG', 'PY', 'PC')):
        disc(K.span, 0.072, z, z + 0.06, k, 'root', step=0.018)
        ring(K.span, 0.068, 0.076, z + 0.06, z + 0.068, 'S3', 'root', step=0.018)
        for dx in (-0.03, 0.02):                                               # flower decal on the front
            y = -0.074
            K.span(y - 0.004, y, dx - 0.008, dx + 0.008, z + 0.024, z + 0.036, ('FR', 'FP')[i % 2], 'root')
            K.span(y - 0.004, y, dx - 0.003, dx + 0.003, z + 0.018, z + 0.042, ('FR', 'FP')[i % 2], 'root')
            K.span(y - 0.006, y - 0.004, dx - 0.002, dx + 0.002, z + 0.028, z + 0.032, 'PY', 'root')
            K.span(y - 0.004, y, dx + 0.008, dx + 0.016, z + 0.016, z + 0.022, 'FL', 'root')
        z += 0.068
    disc(K.span, 0.07, z, z + 0.02, 'PC', 'root', step=0.018)                    # lid
    disc(K.span, 0.04, z + 0.02, z + 0.03, 'S3', 'root', step=0.018)
    for sgn in (-1, 1):                                                        # side bars and the carry handle
        K.span(-0.01, 0.01, sgn * 0.086 - 0.006, sgn * 0.086 + 0.006, 0.02, z + 0.07, 'ST', 'root')
        K.span(-0.012, 0.012, sgn * 0.086 - 0.01, sgn * 0.086 + 0.01, z + 0.01, z + 0.03, 'S2', 'root')
    K.span(-0.01, 0.01, -0.092, 0.092, z + 0.07, z + 0.082, 'ST', 'root')
    K.span(-0.014, 0.014, -0.04, 0.04, z + 0.082, z + 0.1, 'HK', 'grip')


def build_coconut_grater(K):
    """kratai khut maprao: low wooden stool with a toothed steel blade at the front, half a coconut and grated flesh"""
    span = K.span
    span(-0.07, 0.07, -0.18, 0.2, 0.17, 0.2, 'W1', 'root')
    span(-0.072, 0.072, -0.18, 0.2, 0.165, 0.175, 'W2', 'root')
    for x in (-0.14, 0.15):
        for sgn in (-1, 1):
            K.limb((x, sgn * 0.075, 0.0), (x, sgn * 0.05, 0.17), 0.035, 0.035, 'W3', 'root')
        span(-0.06, 0.06, x - 0.015, x + 0.015, 0.06, 0.085, 'W2', 'root')
    span(-0.02, 0.02, -0.26, -0.17, 0.19, 0.2, 'S2', 'root')                    # blade arm
    for i in range(7):                                                         # toothed fan
        a = math.radians(-60 + i * 20)
        K.box((-0.27 - 0.012 * math.cos(a), 0.03 * math.sin(a), 0.2), (0.025, 0.012, 0.012), 'S3', 'root', (0, 0, math.degrees(a)))
    # half coconut on the floor in front, white flesh up, and a heap of grated coconut under the blade
    cx, cy = -0.22, -0.16
    for i, (z0, z1, r) in enumerate(((0.0, 0.02, 0.05), (0.02, 0.045, 0.07), (0.045, 0.06, 0.075))):
        disc(span, r, z0, z1, ('CT', 'CS', 'CS')[i], 'nut', cx=cx, cy=cy, step=0.02)
    disc(span, 0.06, 0.055, 0.062, 'CW', 'nut', cx=cx, cy=cy, step=0.02)
    rng = random.Random(4)
    for _ in range(14):
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.06)
        K.box((-0.3 + r * math.cos(a), 0.02 + r * math.sin(a), 0.01 + (0.06 - r) * 0.3), (0.018, 0.008, 0.008), 'CW', 'root',
              (0, 0, rng.uniform(0, 180)))


def build_cleaver(K):
    """Chinese cleaver lying flat: wide steel blade with a bright edge and a dark spine, a hang hole, wooden handle"""
    with part(K, 'knife'):
        _cleaver(K)


def _cleaver(K):
    span = K.span
    span(-0.05, 0.045, -0.2, 0.0, 0.0, 0.006, 'ST', 'root')
    span(-0.05, -0.04, -0.2, 0.0, 0.0, 0.007, 'S3', 'root')                     # cutting edge (front)
    span(0.04, 0.05, -0.2, 0.01, 0.0, 0.008, 'S2', 'root')                      # spine
    span(0.015, 0.03, -0.185, -0.17, 0.006, 0.007, 'HK', 'root')                # hang hole
    span(0.012, 0.042, 0.0, 0.03, 0.0, 0.012, 'S2', 'root')                     # bolster
    span(0.01, 0.044, 0.03, 0.14, -0.002, 0.016, 'W2', 'root')
    for x in (0.06, 0.1):
        span(0.022, 0.032, x - 0.005, x + 0.005, 0.016, 0.019, 'S3', 'root')     # rivets


def build_chopping_block(K):
    """round tamarind-wood chopping block: dark bark side, pale top with darker growth rings"""
    with part(K, 'block'):
        _block(K)


def _block(K):
    disc(K.span, 0.19, 0.0, 0.07, 'BB', 'root', step=0.02)
    disc(K.span, 0.178, 0.0, 0.074, 'B2', 'root', step=0.02)
    for i, r in enumerate((0.17, 0.145, 0.12, 0.095, 0.07, 0.045, 0.02)):
        disc(K.span, r, 0.074, 0.078 + i * 0.004, ('B1', 'B3')[i % 2], 'root', step=0.02)   # 4 mm steps: clear of ModelBuild's face push


def build_strainer(K):
    """wire-mesh strainer (kra chon) with a wooden handle: mesh bowl in two greys, steel rim, ferrule"""
    with part(K, 'tool'):
        _strainer(K)


def _strainer(K):
    for i, r in enumerate((0.035, 0.055, 0.068, 0.076, 0.08)):
        ring(K.span, max(r - 0.012, 0.0), r, i * 0.016, (i + 1) * 0.016, ('MS', 'S3')[i % 2], 'root', step=0.016)
    disc(K.span, 0.03, 0.0, 0.016, 'MS', 'root', step=0.016)
    ring(K.span, 0.074, 0.088, 0.08, 0.09, 'S3', 'root', step=0.016)
    K.limb((0.085, 0.0, 0.085), (0.15, 0.0, 0.06), 0.014, 0.014, 'ST', 'root')
    K.limb((0.15, 0.0, 0.06), (0.3, 0.0, 0.02), 0.024, 0.024, 'W4', 'root')


def build_coconut_ladle(K):
    """kra buay: half coconut shell bowl, wooden handle pinned through the rim"""
    with part(K, 'tool'):
        _ladle(K)


def _ladle(K):
    for i, (z0, z1, r) in enumerate(((0.0, 0.015, 0.03), (0.015, 0.035, 0.05), (0.035, 0.06, 0.06))):
        disc(K.span, r, z0, z1, ('CT', 'CS', 'CS')[i], 'root', step=0.015)
    ring(K.span, 0.05, 0.064, 0.06, 0.068, 'CT', 'root', step=0.015)
    disc(K.span, 0.05, 0.055, 0.06, 'CT', 'root', step=0.015)
    K.limb((0.04, 0.0, 0.06), (0.3, 0.0, 0.11), 0.022, 0.018, 'W1', 'root')
    K.span(-0.012, 0.012, 0.05, 0.07, 0.055, 0.075, 'W3', 'root')               # peg


def build_kettle(K):
    """aluminium kettle: round body, short lid with a black knob, curved spout, black arched handle"""
    stack(K, [(0.0, 0.015, 0.09), (0.015, 0.05, 0.105), (0.05, 0.09, 0.11), (0.09, 0.12, 0.1), (0.12, 0.14, 0.08),
              (0.14, 0.155, 0.06)], ['A2', 'AL', 'A3', 'AL', 'A3', 'AL'], step=0.02)
    stack(K, [(0.155, 0.165, 0.055), (0.165, 0.18, 0.02), (0.18, 0.195, 0.026)], ['A2', 'HK', 'HK'], 'lid', step=0.012)
    K.limb((-0.09, 0.0, 0.05), (-0.15, 0.0, 0.12), 0.03, 0.03, 'AL', 'root')     # spout
    K.limb((-0.15, 0.0, 0.12), (-0.18, 0.0, 0.17), 0.024, 0.024, 'A3', 'root')
    K.limb((-0.07, 0.0, 0.15), (-0.05, 0.0, 0.25), 0.02, 0.02, 'HK', 'handle')     # handle
    K.limb((-0.05, 0.0, 0.25), (0.05, 0.0, 0.25), 0.02, 0.02, 'HK', 'handle')
    K.limb((0.05, 0.0, 0.25), (0.07, 0.0, 0.15), 0.02, 0.02, 'HK', 'handle')


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
L = 120


def lid_rattle(f, amp=10.0, at=(20, 80)):
    """steam lifts the lid on its far edge in two bursts per loop"""
    return sum(rattle(f - a, amp, n=4, gap=5) for a in at)


FIRE_SCALES = lambda f: {'mouth': flicker(f, 0.3), 'coal': 1.0}

ANGLE_BONES = BONES + [bone('coal', (0, 0, 0.34)), bone('mouth', (-0.18, 0, 0.07))]
ANGLE_CLIPS = {'Idle': (L, lambda f: {'coal': drift(f, L, 1.5), 'mouth': (0, 0, wave(f, L, 2, 3))})}   # coals shift as they burn
ANGLE_SCALES = {'Idle': FIRE_SCALES}

WOK_BONES = ANGLE_BONES + [bone('wok', (0, 0, 0.33))]
WOK_CLIPS = {'Idle': (L, lambda f: {'coal': drift(f, L, 1.5), 'mouth': (0, 0, wave(f, L, 2, 3)),
                                    'wok': (wave(f, L, 1.2, 2), wave(f, L, 1.2, 2, 1.6), 0)})}   # wok ticks on the heat
WOK_SCALES = {'Idle': lambda f: {'mouth': flicker(f, 0.3), 'coal': flicker(f, 2.1, 0.92, 1.06)}}

CLAY_BONES = BONES + [bone('lid', (0.15, 0, 0.235))]
CLAY_CLIPS = {'Idle': (L, lambda f: {'lid': (0, lid_rattle(f), 0)})}

ALU_BONES = BONES + [bone('lid', (0.165, 0, 0.185))]
ALU_CLIPS = {'Idle': (L, lambda f: {'lid': (0, lid_rattle(f), 0)})}

STEAMER_BONES = BONES + [bone('lid', (0.17, 0, 0.33))]
STEAMER_CLIPS = {'Idle': (L, lambda f: {'lid': (0, lid_rattle(f, 9), 0)})}

HUAD_BONES = BONES + [bone('huad', (0, 0, 0.22))]
HUAD_CLIPS = {'Idle': (L, lambda f: {'huad': (wave(f, L, 3.5, 2) + lid_rattle(f, 3, (50,)), wave(f, L, 3.5, 2, 1.6), 0)})}   # basket jiggles on the steam

STICKY_BONES = BONES + [bone('lid', (0.088, 0, 0.11)), bone('cord', (0, 0, 0.2), 'lid')]
STICKY_CLIPS = {'Idle': (L, lambda f: {'lid': (0, lid_rattle(f, 7, (30,)), 0), 'cord': (wave(f, L, 30) + wave(f, L, 8, 3), 0, 0)})}

PINTO_BONES = BONES + [bone('grip', (0, 0, 0.348))]
PINTO_CLIPS = {'Idle': (L, lambda f: {'grip': (wave(f, L, 55) * (1 + 0.2 * wave(f, L, 1, 4)), 0, 0)})}   # carry grip swings on its bar

GRATER_BONES = BONES + [bone('nut', (-0.22, -0.16, 0.075))]   # pivot = centre of the round back: it rolls
GRATER_CLIPS = {'Idle': (L, lambda f: {'nut': drift(f, L, 14)})}   # the half coconut rocks on its round back

CLEAVER_BONES = BONES + [bone('knife', (0.14, 0.027, 0.0))]   # pivot = the handle end resting on the table
CLEAVER_CLIPS = {'Idle': (L, lambda f: {'knife': (0, abs(wobble(f - 30, 6)), 0)})}   # tapped: the blade tip bounces and settles

BLOCK_BONES = BONES + [bone('block', (0.19, 0, 0.0))]
BLOCK_CLIPS = {'Idle': (L, lambda f: {'block': (0, abs(wobble(f - 20, 6)), 0)})}   # uneven floor: rocks on one edge, settles

TOOL_BONES = BONES + [bone('tool', (0, 0, 0.07))]   # pivot = centre of the round bowl: it rolls
TOOL_CLIPS = {'Idle': (L, lambda f: {'tool': (wave(f, L, 12) + wave(f, L, 3, 3), 0, 0)})}   # round bowl rocks about the handle

KETTLE_BONES = BONES + [bone('lid', (0.055, 0, 0.155)), bone('handle', (0, 0, 0.15))]
KETTLE_CLIPS = {'Idle': (L, lambda f: {'lid': (0, lid_rattle(f, 12), 0), 'handle': (wave(f, L, 15), 0, 0)})}
