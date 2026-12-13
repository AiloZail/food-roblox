# ชุด X เครื่องปรุงไทย (ref: design/refs/kitchen/X-condiments.jpg, prompt design/prompts/18-condiments-woks.md)
# User 2026-12-12 "X ผ่าน". No brand, no label, no text: the colour of what is inside tells the bottles apart, so every
# liquid / powder is its own bone ('liq') for the cooking minigame to lower or scale when pouring.
# Units metres at real size, Z up, front = -Y. Wrappers use HAND = 6.0 (x2 game scale for hand-held things, as ChefKnife /
# CondimentSet). Plain math only so clipscale.py can import the wrappers (GLASS, SCALES).
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tableware import disc, ring, faceted_wall, plate
from idlekit import bone, wave, drift, settle, rattle, gust

TAU = math.tau
HAND = 6.0
L = 150
E = 0.006        # liquid inset inside a glass body
PALETTE = dict(
    GA='d4eef8',
    L1='4a2412', L2='6a3820', SY='5a2e14', S9='7a4422', FS='b8662a', F2='d88a3e', OY='3a1e10', O9='553020',
    DS='1e1210', D2='3a2418', CS='e0452a', C2='f2703e', OL='f2d23a', O2='fae68a',
    YC='f2c21a', Y2='d9a514', GC='3fae3a', G2='2f8a2c', RC='d8302a', R2='b02420', BK='2a2a2e', B2='45454c',
    BC='5a3018', BD='442412', RO='e8502a',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', S4='6d747e',
    SW='fafafa', SX='e2e8ee', CW='efe8d8', CE='c9bea6',
    PP='c8b48a', P2='9a8058', PS='d5dbe2', PL='f4f6f8', PR='e6ebf0', PB='3d6fc4',
    JA='c88a4a', JB='a86a30', JC='dca468',
    CL='e8c9a0', C3='c9a074', CF='c8321e', CO='e8702a', CD='7a1a10',
    VN='cfe8a8', V2='e2f2c4', CG='4caf3a', CY='d8f0b0',
    TC='c8693a', T4='a8532c', T5='de8a58', SP='5e4048', S6='74545c',
    TM='5a3418', T6='74482a', LG='3f9e3a', LD='2f7d2c', LM='8fd06a', TW='b8e08a', TN='8e949c', GR='f0e6c8',
)
GLOW = set()
GLASS = {'GA'}
# liquids and powders are smooth: the Roblox stud texture on a part this small draws one big outline that reads as a handle
NOSTUD = {'L1', 'L2', 'SY', 'S9', 'FS', 'F2', 'OY', 'O9', 'DS', 'D2', 'CS', 'C2', 'OL', 'O2', 'PP', 'P2', 'VN', 'V2', 'SW', 'SX', 'SP', 'S6'}
ROOT = [('root', (0, 0, 0), (0, 0, 0.05), None)]


# ---------- shapes ----------
def rr(K, hw, hd, ch, z0, z1, k, b, cx=0.0, cy=0.0):
    """solid chamfered block (3 columns, no overlap): the stepped bottle / cap section of the ref"""
    if ch <= 0:
        K.span(cy - hd, cy + hd, cx - hw, cx + hw, z0, z1, k, b)
        return
    K.span(cy - hd, cy + hd, cx - hw + ch, cx + hw - ch, z0, z1, k, b)
    K.span(cy - hd + ch, cy + hd - ch, cx - hw, cx - hw + ch, z0, z1, k, b)
    K.span(cy - hd + ch, cy + hd - ch, cx + hw - ch, cx + hw, z0, z1, k, b)


def stick_spoon(K, base, top, b, k='S3', k2='ST'):
    """steel spoon standing in a jar: the bowl is buried, only the handle and its flat end show"""
    K.limb(base, top, 0.008, 0.004, k, b)
    K.box(top, (0.014, 0.006, 0.012), k2, b)


def lift(x, y, deg):
    """tilt that raises the point (x, y) from the bone head by deg"""
    r = math.hypot(x, y) or 1.0
    return (deg * y / r, -deg * x / r, 0)


def set_down(b, amp, f, r, at=0):
    """the friend's tray settle: coin-wobble round the base, rising by r * sin(tilt) so the low edge stays on the table"""
    rx, ry = settle(f - at, amp, 60)
    return {b: (rx, ry, 0), 'root_loc': (0, 0, r * math.sin(math.radians(math.hypot(rx, ry))))}


# ---------- bottles: glass body, liquid inside on 'liq', cap on 'cap' ----------
# prof: (z0, z1, half width x, half depth y, chamfer); liq: (body key, surface key, top z); cap: (key, band key, z0, z1, hw, hd, ch)
BOTTLES = {
    'SauceYellowCap': dict(prof=[(0, .13, .032, .032, .01), (.13, .15, .024, .024, .008), (.15, .175, .014, .014, .004)],
                           liq=('L1', 'L2', .171), cap=('YC', 'Y2', .175, .2, .02, .02, .006), at=10),
    'SoyGreenCap': dict(prof=[(0, .07, .04, .04, .012), (.07, .095, .032, .032, .01), (.095, .12, .02, .02, .006),
                              (.12, .135, .014, .014, .004)],
                        liq=('SY', 'S9', .1), cap=('GC', 'G2', .135, .16, .022, .022, .006), at=40),
    'FishSauce': dict(prof=[(0, .17, .032, .032, .01), (.17, .19, .024, .024, .008), (.19, .21, .016, .016, .005)],
                      liq=('FS', 'F2', .206), cap=('RC', 'R2', .21, .235, .02, .02, .006), at=70),
    'OysterSauce': dict(prof=[(0, .1, .04, .04, .012), (.1, .12, .03, .03, .01), (.12, .14, .017, .017, .005)],
                        liq=('OY', 'O9', .136), cap=('BK', 'B2', .14, .165, .022, .022, .006), at=25),
    'DarkSoy': dict(prof=[(0, .16, .034, .034, .01), (.16, .18, .026, .026, .008), (.18, .2, .016, .016, .005)],
                    liq=('DS', 'D2', .196), cap=('BC', 'BD', .2, .225, .02, .02, .006), at=95),
    'ChiliSauce': dict(prof=[(0, .15, .034, .034, .01)], liq=('CS', 'C2', .14), cap=('RO', 'R2', .15, .165, .03, .03, .01), at=55),
    'CookingOil': dict(prof=[(0, .2, .045, .035, .012), (.2, .22, .03, .025, .01), (.22, .235, .016, .016, .005)],
                       liq=('OL', 'O2', .231), cap=('YC', 'Y2', .235, .26, .02, .02, .006), at=80),
}


def build_bottle(K, name):
    s = BOTTLES[name]
    for z0, z1, hw, hd, ch in s['prof']:
        rr(K, hw, hd, ch, z0, z1, 'GA', 'body')
    k1, k2, top = s['liq']
    zb = s['prof'][0][0] + E
    for z0, z1, hw, hd, ch in s['prof']:
        a, c = max(z0, zb), min(z1, top)
        if c - a <= 0.001:
            continue
        surf = c >= top - 1e-9
        rr(K, hw - E, hd - E, 0, a, c - (0.006 if surf else 0), k1, 'liq')      # plain box: chamfered liquid read as stripes
        if surf:
            rr(K, hw - E, hd - E, 0, c - 0.006, c, k2, 'liq')
    k, kb, z0, z1, hw, hd, ch = s['cap']
    rr(K, hw, hd, ch, z0, z0 + 0.006, kb, 'cap')
    rr(K, hw, hd, ch, z0 + 0.006, z1, k, 'cap')
    if name == 'SauceYellowCap':                                               # little pouring nozzle on the cap side
        K.span(-0.005, 0.005, 0.02, 0.032, 0.184, 0.194, 'YC', 'cap')
    if name == 'ChiliSauce':                                                   # squeeze nozzle, soft: bends on its own bone
        rr(K, .02, .02, .006, .165, .18, 'RO', 'cap')
        rr(K, .011, .011, .003, .18, .196, 'RO', 'nozzle')
        rr(K, .005, .005, 0, .196, .218, 'RO', 'nozzle')
    if name == 'CookingOil':                                                   # moulded handle on the +x side
        K.span(-0.012, 0.012, 0.045, 0.07, 0.16, 0.175, 'GA', 'body')
        K.span(-0.012, 0.012, 0.058, 0.07, 0.065, 0.16, 'GA', 'body')
        K.span(-0.012, 0.012, 0.045, 0.07, 0.05, 0.065, 'GA', 'body')


def bottle_bones(name):
    s = BOTTLES[name]
    b = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, E), 'body'), bone('cap', (0, 0, s['cap'][2]), 'body')]
    if name == 'ChiliSauce':
        b.append(bone('nozzle', (0, 0, .18), 'cap'))
    return b


def bottle_clip(name):
    s = BOTTLES[name]
    hw, at = s['prof'][0][2], s['at']

    def fn(f):
        p = set_down('body', 5, f, hw, at)                                     # just put back on the shelf: rocks and settles
        p['liq'] = drift(f, L, 1.2, at * 0.1)                                  # the liquid keeps sloshing a hair
        p['cap'] = (0, 0, rattle(f - at - 50, 9, n=2, gap=7))                  # cap clicks a little on its thread
        if name == 'ChiliSauce':
            p['nozzle'] = (wave(f, L, 7), wave(f, L, 5, 2, 1.0), 0)           # soft tip wags
        return p
    return {'Idle': (L, fn)}


# ---------- oil tin (pip) ----------
def build_oil_tin(K):
    """square cooking-oil tin (pip): one plain steel body, crimped top seam, screw spout in one corner"""
    rr(K, .07, .055, .008, 0, .01, 'S4', 'body')
    rr(K, .07, .055, .008, .01, .2, 'TN', 'body')
    K.span(-.056, -.054, -.05, .05, .05, .16, 'S2', 'body')                    # pressed panel on the front
    rr(K, .072, .057, .008, .2, .212, 'S4', 'body')                            # crimped top seam
    rr(K, .064, .049, .008, .212, .216, 'ST', 'body')
    disc(K.span, .016, .216, .226, 'S4', 'cap', cx=-.038, step=.008)
    disc(K.span, .013, .226, .24, 'S3', 'cap', cx=-.038, step=.0065)


TIN_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('cap', (-.038, 0, .216), 'body')]
TIN_CLIPS = {'Idle': (L, lambda f: {**set_down('body', 3, f, .055, 20), 'cap': (0, 0, rattle(f - 90, 14, n=3, gap=6))})}


# ---------- open jars and bowls ----------
def build_sugar_jar(K):
    disc(K.span, .05, 0, .008, 'GA', 'body', step=.01)
    ring(K.span, .05, .058, .008, .13, 'GA', 'body', step=.01)
    ring(K.span, .05, .062, .12, .132, 'GA', 'body', step=.01)                # thick rim
    disc(K.span, .048, .008, .085, 'SW', 'liq', step=.01)
    rng = random.Random(5)
    for _ in range(10):                                                        # crystal sparkle on top
        a, r = rng.uniform(0, TAU), rng.uniform(0, .04)
        x, y = r * math.cos(a), r * math.sin(a)
        K.span(y - .004, y + .004, x - .004, x + .004, .085, .089, 'SX', 'liq')
    stick_spoon(K, (-.01, 0, .07), (.045, -.01, .19), 'spoon')


SUGAR_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, .008), 'body'), bone('spoon', (-.01, 0, .07), 'body')]
SUGAR_CLIPS = {'Idle': (L, lambda f: {'spoon': (wave(f, L, 4), rattle(f - 30, 10, n=3, gap=8), 0)})}   # spoon taps the rim


def build_salt_pot(K):
    disc(K.span, .05, 0, .012, 'CE', 'body', step=.012)
    faceted_wall(K, lambda d: .06 + d * .2, lambda d: .048 + d * .2, .012, .085, ['CW', 'CW', 'CE', 'CW'], 'body', v=.012, layer=.018)
    ring(K.span, .062, .078, .085, .097, 'CW', 'body', step=.012)
    disc(K.span, .055, .012, .085, 'SW', 'liq', step=.012)
    rng = random.Random(9)
    for _ in range(8):
        a, r = rng.uniform(0, TAU), rng.uniform(0, .035)
        K.box((r * math.cos(a), r * math.sin(a), .089), (.008, .008, .008), rng.choice(['SW', 'SX']), 'liq', (0, 0, rng.uniform(0, 90)))


SALT_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, .012), 'body')]
SALT_CLIPS = {'Idle': (L, lambda f: set_down('body', 4, f, .06, 30))}


def build_pepper(K):
    rr(K, .028, .028, .008, 0, .085, 'GA', 'body')
    rr(K, .028 - E, .028 - E, .005, E, .065, 'PP', 'liq')
    rr(K, .028 - E, .028 - E, .005, .065, .07, 'P2', 'liq')
    rr(K, .03, .03, .008, .085, .092, 'S2', 'cap')
    rr(K, .03, .03, .008, .092, .108, 'S3', 'cap')
    for x in (-.012, 0, .012):                                                 # shaker holes
        for y in (-.012, 0, .012):
            K.span(y - .003, y + .003, x - .003, x + .003, .108, .11, 'S4', 'cap')


PEPPER_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, E), 'body'), bone('cap', (0, 0, .085), 'body')]
PEPPER_CLIPS = {'Idle': (L, lambda f: {**set_down('body', 5, f, .028, 60), 'cap': (0, 0, wave(f, L, 4, 1, .5))})}


def build_palm_sugar(K):
    plate(K, .1, .1, 0, bone='body', stripe=False)
    for x, y in ((-.035, -.03), (.035, -.03), (-.035, .035), (.035, .035)):
        disc(K.span, .03, .02, .036, 'JA', 'body', cx=x, cy=y, step=.01)
        disc(K.span, .026, .036, .04, 'JC', 'body', cx=x, cy=y, step=.01)
    disc(K.span, .03, .04, .056, 'JB', 'top', step=.01)                       # the one on top, darker
    disc(K.span, .026, .056, .06, 'JA', 'top', step=.01)


PALM_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('top', (0, 0, .04), 'body')]
PALM_CLIPS = {'Idle': (L, lambda f: {'top': settle(f - 20, 9, 60) + (0,)})}   # top cake just put on: wobbles and rests


def bowl(K, keys, k_in, z_in, b='body'):
    disc(K.span, .04, 0, .01, keys[0], b, step=.01)
    faceted_wall(K, lambda d: .052 + d * .35, lambda d: .042 + d * .35, .01, .055, keys, b, v=.01, layer=.015)
    disc(K.span, .046, .01, z_in, k_in, 'liq', step=.01)


def build_chili_flakes(K):
    bowl(K, ['C3', 'CL', 'C3'], 'CF', .045)
    rng = random.Random(3)
    for _ in range(16):
        a, r = rng.uniform(0, TAU), rng.uniform(0, .045)
        x, y = r * math.cos(a), r * math.sin(a)
        K.box((x, y, .047), (.009, .007, .006), rng.choice(['CF', 'CO', 'CD', 'CF']), 'bits', (0, 0, rng.uniform(0, 90)))
    stick_spoon(K, (-.01, 0, .04), (.06, -.01, .12), 'spoon')


def build_prik_nam_som(K):
    bowl(K, ['GA'], 'VN', .042)
    disc(K.span, .044, .042, .045, 'V2', 'liq', step=.01)
    rng = random.Random(6)
    for _ in range(7):                                                         # sliced green chilli floating
        a, r = rng.uniform(0, TAU), rng.uniform(0, .035)
        x, y = r * math.cos(a), r * math.sin(a)
        ring(K.span, .004, .011, .045, .05, 'CG', 'bits', cx=x, cy=y, step=.005)
        K.span(y - .003, y + .003, x - .003, x + .003, .045, .049, 'CY', 'bits')
    stick_spoon(K, (-.01, 0, .035), (.06, -.01, .12), 'spoon')


BOWL_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, .01), 'body'), bone('bits', (0, 0, .045), 'liq'),
                     bone('spoon', (-.01, 0, .04), 'body')]
FLAKES_CLIPS = {'Idle': (L, lambda f: {'spoon': lift(.07, -.01, rattle(f - 20, 8, n=3, gap=9)), 'bits': (0, 0, wave(f, L, 4))})}
NAMSOM_CLIPS = {'Idle': (L, lambda f: {'liq': drift(f, L, 1.2), 'bits': (wave(f, L, 2, 2), wave(f, L, 2, 2, 1.4), wave(f, L, 40)),
                                       'spoon': (wave(f, L, 5), wave(f, L, 3, 2), 0)})}   # chilli slices drift round the bowl


def build_shrimp_paste(K):
    prof = [(0, .01, .04), (.01, .03, .05), (.03, .06, .056), (.06, .08, .052), (.08, .09, .046)]
    for i, (z0, z1, r) in enumerate(prof):
        disc(K.span, r, z0, z1, ['T4', 'TC', 'T5', 'TC', 'T4'][i], 'body', step=.01)
    ring(K.span, .038, .05, .09, .1, 'TC', 'body', step=.01)
    disc(K.span, .038, .09, .096, 'SP', 'liq', step=.01)
    K.box((.012, -.008, .099), (.016, .016, .008), 'S6', 'bubble')           # a soft lump that swells like a slow bubble


PASTE_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('liq', (0, 0, .09), 'body'), bone('bubble', (.012, -.008, .096), 'liq')]
PASTE_CLIPS = {'Idle': (L, lambda f: set_down('body', 3, f, .05, 90))}
PASTE_SCALES = {'Idle': lambda f: {'bubble': 0.4 + 0.6 * max(0.0, math.sin(TAU * f / L)) ** 2}}


def build_tamarind(K):
    K.span(-.04, .04, -.06, .06, 0, .05, 'TM', 'body')                         # pressed tamarind block
    K.span(-.035, .035, -.055, .055, .05, .056, 'T6', 'body')
    K.span(-.042, .042, -.02, .02, -.002, .058, 'LG', 'body')                  # banana leaf band round the middle (y)
    K.span(-.012, .012, -.062, .062, -.002, .058, 'LD', 'body')                # band the other way (x)
    K.span(-.044, .044, -.004, .004, .056, .06, 'TW', 'body')                  # twine
    K.span(-.004, .004, -.064, .064, .056, .06, 'TW', 'body')
    K.box((.02, -.006, .07), (.04, .022, .004), 'LM', 'leaf1', (0, -20, 25))   # loose leaf ends on the knot
    K.box((-.018, .008, .07), (.036, .02, .004), 'LG', 'leaf2', (0, 18, -30))


TAM_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('leaf1', (0, 0, .066), 'body'), bone('leaf2', (0, 0, .066), 'body')]
TAM_CLIPS = {'Idle': (L, lambda f: {'leaf1': (0, -gust(f, L, 18, at=.3), wave(f, L, 3)),
                                    'leaf2': (0, gust(f, L, 14, at=.36), wave(f, L, 3, 1, 1.2))})}   # breeze lifts the leaf ends


# ---------- 8-cell steel seasoning tray ----------
TRAY_W, TRAY_D, TRAY_H = .15, .075, .045
CELLS = ['SW', 'SX', 'CF', 'GR', 'CG', 'CS', 'OL', 'DS']                     # salt, sugar, chilli flakes, garlic / green chilli,
TRAY_SPOONS = (0, 1, 2, 3)                                                    # chilli in fish sauce, oil, dark soy


def _cell(i):
    col, row = i % 4, i // 4
    cw, cd = 2 * TRAY_W / 4, 2 * TRAY_D / 2
    return -TRAY_W + (col + .5) * cw, TRAY_D - (row + .5) * cd, cw / 2 - .006, cd / 2 - .006


def build_tray(K):
    K.span(-TRAY_D, TRAY_D, -TRAY_W, TRAY_W, 0, .008, 'S4', 'body')
    for y0, y1, x0, x1 in ((-TRAY_D, -TRAY_D + .006, -TRAY_W, TRAY_W), (TRAY_D - .006, TRAY_D, -TRAY_W, TRAY_W),
                           (-TRAY_D, TRAY_D, -TRAY_W, -TRAY_W + .006), (-TRAY_D, TRAY_D, TRAY_W - .006, TRAY_W),
                           (-.003, .003, -TRAY_W, TRAY_W)):
        K.span(y0, y1, x0, x1, .008, TRAY_H, 'ST', 'body')
    for x in (-TRAY_W / 2, 0, TRAY_W / 2):
        K.span(-TRAY_D, TRAY_D, x - .003, x + .003, .008, TRAY_H, 'ST', 'body')
    W, D, z = TRAY_W + .008, TRAY_D + .008, TRAY_H                                  # rolled lip: a rim, not a lid
    for y0, y1, x0, x1 in ((-D, -TRAY_D + .006, -W, W), (TRAY_D - .006, D, -W, W), (-TRAY_D + .006, TRAY_D - .006, -W, -TRAY_W + .006),
                           (-TRAY_D + .006, TRAY_D - .006, TRAY_W - .006, W)):
        K.span(y0, y1, x0, x1, z, z + .005, 'S3', 'body')
    rng = random.Random(2)
    for i, k in enumerate(CELLS):
        cx, cy, hw, hd = _cell(i)
        b = 'oil' if k in ('OL', 'DS') else 'body'
        K.span(cy - hd, cy + hd, cx - hw, cx + hw, .008, .03, k, b)
        if k in ('CG', 'CS', 'CF', 'GR'):                                     # bits on top of the solid ones
            for _ in range(5):
                x, y = cx + rng.uniform(-hw, hw) * .7, cy + rng.uniform(-hd, hd) * .7
                kk = {'CG': 'LM', 'CS': 'CG', 'CF': 'CD', 'GR': 'CW'}[k]
                K.box((x, y, .032), (.008, .008, .005), kk, 'body', (0, 0, rng.uniform(0, 90)))
    for j, i in enumerate(TRAY_SPOONS):
        cx, cy, _, _ = _cell(i)
        stick_spoon(K, (cx, cy, .025), (cx + .03, cy - .012, .1), f's{j + 1}')


TRAY_BONES = ROOT + [bone('body', (0, 0, 0), 'root'), bone('oil', (TRAY_W / 2, -TRAY_D / 2, .008), 'body')] + \
    [bone(f's{j + 1}', (_cell(i)[0], _cell(i)[1], .025), 'body') for j, i in enumerate(TRAY_SPOONS)]
TRAY_CLIPS = {'Idle': (L, lambda f: {**{f's{j + 1}': (wave(f, L, 6, 1, j * 1.3), wave(f, L, 4, 2, j), 0) for j in range(4)},
                                     'oil': drift(f, L, .6)})}


# ---------- registry for the wrappers ----------
def entry(name):
    if name in BOTTLES:
        return (lambda K: build_bottle(K, name)), bottle_bones(name), bottle_clip(name), None
    return {
        'OilTin': (build_oil_tin, TIN_BONES, TIN_CLIPS, None),
        'SugarJar': (build_sugar_jar, SUGAR_BONES, SUGAR_CLIPS, None),
        'SaltPot': (build_salt_pot, SALT_BONES, SALT_CLIPS, None),
        'PepperShaker': (build_pepper, PEPPER_BONES, PEPPER_CLIPS, None),
        'PalmSugar': (build_palm_sugar, PALM_BONES, PALM_CLIPS, None),
        'ChiliFlakes': (build_chili_flakes, BOWL_BONES, FLAKES_CLIPS, None),
        'PrikNamSom': (build_prik_nam_som, BOWL_BONES, NAMSOM_CLIPS, None),
        'ShrimpPaste': (build_shrimp_paste, PASTE_BONES, PASTE_CLIPS, PASTE_SCALES),
        'Tamarind': (build_tamarind, TAM_BONES, TAM_CLIPS, None),
        'SeasoningTray': (build_tray, TRAY_BONES, TRAY_CLIPS, None),
    }[name]


NAMES = list(BOTTLES) + ['OilTin', 'SugarJar', 'SaltPot', 'PepperShaker', 'PalmSugar', 'ChiliFlakes', 'PrikNamSom',
                         'ShrimpPaste', 'Tamarind', 'SeasoningTray']
