# มะนาว (limes: one whole, one cut in half showing the segments) — ref: H-ingredients.jpeg
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'Limes'
STUDS = 6.0  # x2 game scale (ingredient): real 0.12 m pair -> 6 x 0.12 / 0.12... drawn 2x real so they read: 0.24 modelled -> 3 studs wide
PALETTE = dict(LM='8ad030', L2='6aac22', LH='c0ec70', LS='4a7a20', PI='f6f8d8', SG='d8ec7a', S2='c4de58', SD='f8f8e8')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('whole', (-0.06, 0.02, 0.0), (-0.06, 0.02, 0.1), 'root'),
         ('half', (0.06, -0.02, 0.0), (0.06, -0.02, 0.08), 'root')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.4, pitch=35, shots=[('Hop', 8)], loop='Idle')


def build(K):
    # whole lime: stacked ellipses, a highlight and the stem nub
    cx, cy = -0.06, 0.02
    for z0, z1, r in ((0.0, 0.015, 0.035), (0.015, 0.03, 0.05), (0.03, 0.065, 0.058), (0.065, 0.08, 0.05), (0.08, 0.092, 0.035)):
        F.ell(K, r * 1.12, r, z0, z1, 'LM' if z0 not in (0.0, 0.08) else 'L2', 'whole', 0.01, cx=cx, cy=cy)
    K.span(cy - 0.018, cy + 0.006, cx - 0.04, cx - 0.01, 0.092, 0.097, 'LH', 'whole')
    K.span(cy - 0.006, cy + 0.006, cx + 0.05, cx + 0.07, 0.04, 0.052, 'LS', 'whole')
    # half lime, cut face up: rind ring, white pith ring, 8 segments separated by pith spokes, white centre
    cx, cy = 0.06, -0.02
    for z0, z1, r in ((0.0, 0.015, 0.035), (0.015, 0.035, 0.05), (0.035, 0.05, 0.056)):
        F.ell(K, r, r, z0, z1, 'L2' if z0 == 0 else 'LM', 'half', 0.01, cx=cx, cy=cy)
    F.ell(K, 0.056, 0.056, 0.05, 0.054, 'PI', 'half', 0.01, 0.046, 0.046, cx=cx, cy=cy)
    F.ell(K, 0.046, 0.046, 0.05, 0.056, 'SG', 'half', 0.01, cx=cx, cy=cy)
    for i in range(4):   # pith spokes across the face (4 crossing bars = 8 segments)
        a = i * math.pi / 4
        d = (math.cos(a), math.sin(a), 0)
        K.limb((cx - 0.042 * d[0], cy - 0.042 * d[1], 0.0565), (cx + 0.042 * d[0], cy + 0.042 * d[1], 0.0565), 0.006, 0.003, 'PI', 'half', 0.0)
    for i in range(8):   # darker juice cells in each segment
        a = (i + 0.5) * math.pi / 4
        x, y = cx + 0.027 * math.cos(a), cy + 0.027 * math.sin(a)
        K.span(y - 0.006, y + 0.006, x - 0.006, x + 0.006, 0.056, 0.058, 'S2', 'half')
    K.span(cy - 0.007, cy + 0.007, cx - 0.007, cx + 0.007, 0.056, 0.0595, 'SD', 'half')


def idle(f):   # the whole lime rocks on its round belly, the half wobbles
    ph = F.TAU * f / 48
    return {'whole': (3 * F.S(ph), 2 * F.S(ph + 1), 0), 'half': (1.5 * F.S(ph + 2), 1.5 * F.S(ph * 2), 0)}


def hop(f):    # tapped: the whole lime hops and spins a little; the half jiggles
    u = min(f / 12, 1)
    return {'whole': (8 * F.S(math.pi * u), 0, 90 * F.EASE(u)), 'half': (4 * F.S(f * 1.2) * (1 - u), 4 * F.S(f * 1.5) * (1 - u), 0),
            'root_loc': (0, 0, 0)}


CLIPS = {'Idle': (48, idle), 'Hop': (24, hop)}
