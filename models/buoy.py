# ทุ่นส่งของ — ref: design/refs/equipment/D-diving.jpeg (item 6): round orange buoy, black eye on top and bottom, short rope
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc
S, TAU = math.sin, math.tau

NAME = 'Buoy'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre; buoy 0.4 m across, 1.0 m tall with rope + sinker
PALETTE = dict(O1='f07a2a', O2='d9601c', O3='ff9a4a', BK='24262b', B2='3a3d44', TN='c9a46a', T2='a9844c', WH='e8ecef',
               GR='8d929b', SC='b85418')
GLOW = set()
ZC, R = 0.66, 0.2
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('rope', (0, 0, 0.08), (0, 0, 0.44), 'root'),
         ('buoy', (0, 0, 0.44), (0, 0, ZC), 'rope')]
PREVIEW = dict(target=(0, 0, 0.5), ortho=1.2, shots=[('Bob', 10)], loop='Bob')


def build(K):
    span = K.span
    # stepped sphere: discs every 4 cm, 4 cm rows
    for i in range(10):
        z0 = ZC - R + i * 0.04; zc = z0 + 0.02 - ZC
        r = math.sqrt(max(R * R - zc * zc, 0))
        disc(span, round(r / 0.01) * 0.01, z0, z0 + 0.04, 'O1', 'buoy', step=0.04)
    for z0, sg in ((ZC + R, 1), (ZC - R, -1)):                     # black eyes top + bottom
        zb = z0 if sg > 0 else z0 - 0.07
        span(-0.03, 0.03, -0.03, 0.03, z0 - 0.01 * sg if sg > 0 else z0 - 0.01, z0 + 0.012 if sg > 0 else z0 + 0.01, 'BK', 'buoy')
        span(-0.012, 0.012, -0.045, -0.025, zb, zb + 0.07, 'BK', 'buoy')
        span(-0.012, 0.012, 0.025, 0.045, zb, zb + 0.07, 'BK', 'buoy')
        span(-0.012, 0.012, -0.045, 0.045, zb + (0.055 if sg > 0 else 0.0), zb + (0.07 if sg > 0 else 0.015), 'BK', 'buoy')
    # rope: two-tone twist down to a sinker on the floor
    for i in range(16):
        z = 0.06 + i * 0.024
        span(-0.012, 0.012, -0.012, 0.012, z, z + 0.012, 'TN', 'rope')
        span(-0.013, 0.013, -0.013, 0.013, z + 0.012, z + 0.024, 'T2', 'rope')
    span(-0.06, 0.06, -0.06, 0.06, 0.0, 0.06, 'GR', 'root')           # sinker block
    span(-0.045, 0.045, -0.045, 0.045, 0.06, 0.075, 'B2', 'root')
    # detail level C (user picked C for every model): equator seam band, reflective tape bands, raised square
    # patches on 4 diagonals, rope knots, sinker bolts + rust; all 4 sides + underside
    disc(span, 0.21, ZC - 0.012, ZC + 0.012, 'O2', 'buoy', step=0.04)
    disc(span, 0.185, ZC + 0.09, ZC + 0.11, 'WH', 'buoy', step=0.04)
    disc(span, 0.185, ZC - 0.11, ZC - 0.09, 'WH', 'buoy', step=0.04)
    for a in range(4):
        cx, cy = math.cos(a * TAU / 4 + TAU / 8), math.sin(a * TAU / 4 + TAU / 8)
        # raised square patch on the diagonal faces, sits proud of the stepped sphere
        px, py = cx * 0.19, cy * 0.19
        span(py - 0.028, py + 0.028, px - 0.028, px + 0.028, ZC + 0.025, ZC + 0.07, 'O2', 'buoy')
    span(-0.022, 0.022, -0.022, 0.022, 0.42, 0.45, 'T2', 'rope')     # knot under the buoy
    span(-0.016, 0.016, -0.016, 0.016, 0.075, 0.09, 'T2', 'rope')    # knot on the sinker
    for x in (-0.04, 0.04):
        for y in (-0.04, 0.04):
            span(y - 0.008, y + 0.008, x - 0.008, x + 0.008, 0.075, 0.082, 'BK', 'root')
    span(-0.061, -0.06, -0.03, 0.01, 0.01, 0.04, 'SC', 'root')        # rust streaks
    span(0.02, 0.05, 0.06, 0.061, 0.015, 0.05, 'SC', 'root')


def bob(f):   # bobs on the swell: buoy rises and turns a little, rope leans with it
    ph = TAU * f / 60
    return {'buoy': (6 * S(ph), 4 * S(ph + 1), 10 * S(ph * 0.5)), 'rope': (3 * S(ph + 0.5), 2 * S(ph + 1.5), 0)}


CLIPS = {'Bob': (60, bob)}
