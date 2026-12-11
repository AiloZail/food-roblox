# กระดิ่งหน้าร้าน (หน้าร้าน) — ref: design/refs/equipment/E-bell.jpeg (approved 2026-12-09): grey stepped dome on a black stepped
# round base, plunger with a round cap on top. Real hotel-desk bell size (0.12 m across) at ~3 studs per metre.
import math, sys
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc, ring

NAME = 'CounterBell'
STUDS = 12.0  # 4x real size so players can see and press it (user: "ขยายกระดิ่ง", 2026-12-10); ~1.5 studs across
PALETTE = dict(BK='222226', BD='34343a', G1='c3c7ce', G2='aab0b8', G3='dde1e6', PL='eef0f2', PS='9aa0a8', GD='d9b44a')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None),
         ('dome', (0, 0, 0.02), (0, 0, 0.08), 'root'),
         ('plunger', (0, 0.012, 0.085), (0, 0.012, 0.11), 'dome')]   # pivot at the back of the cap: pressing tips it down
PREVIEW = dict(target=(0, 0, 0.05), ortho=0.3, shots=[('Ding', 3)], loop='Ding')


def build(K):
    span = K.span
    s = 0.006
    disc(span, 0.062, 0.0, 0.012, 'BK', 'root', step=s)
    disc(span, 0.054, 0.012, 0.02, 'BD', 'root', step=s)
    for r, z0, z1, k in ((0.052, 0.02, 0.035, 'G2'), (0.048, 0.035, 0.05, 'G1'), (0.040, 0.05, 0.063, 'G1'),
                         (0.030, 0.063, 0.074, 'G3'), (0.018, 0.074, 0.082, 'G3')):
        disc(span, r, z0, z1, k, 'dome', step=s)
    span(-0.004, 0.004, -0.004, 0.004, 0.082, 0.098, 'PS', 'plunger')                 # stem
    disc(span, 0.012, 0.098, 0.104, 'PL', 'plunger', step=0.004)                       # cap
    # detail level C (user pick 2026-12-10): every side gets something to look at
    ring(span, 0.046, 0.053, 0.03, 0.034, 'GD', 'dome', step=s)                   # brass band round the dome
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.035 - 0.006, sy * 0.035 + 0.006, sx * 0.035 - 0.006, sx * 0.035 + 0.006, -0.003, 0.0, 'BD', 'root')  # rubber feet


def ding(f):   # press: cap tips down fast, springs back; dome rings (fast decaying shiver)
    if f < 3: p = f / 3
    elif f < 7: p = 1 - (f - 3) / 4
    else: p = 0
    sh = 2.5 * math.exp(-(f - 3) / 6) * math.sin(f * 2.4) if f >= 3 else 0
    return {'plunger': (14 * p, 0, 0), 'dome': (sh, sh * 0.6, 0)}


CLIPS = {'Ding': (45, ding)}
