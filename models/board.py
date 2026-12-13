# เขียง + มีดอีโต้ (ครัวเริ่มต้น) — ref: design/refs/equipment/A-kitchen-starter.jpeg (row 2)
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))   # idlekit
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Board'
STUDS = 3.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 1.5:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.40 m tamarind block (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(WL='f0c88a', WM='deac6c', WD='b98447', WR='cf9a5a', ST='c9ced6', SL='eef1f5', SD='8d929b', HD='7a4a2a', HN='4f2f1a', GN='5fb04a', GL='a8e07a', FP='f2a08a', FW='fbefe6')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.2), None),
         ('knife', (0.44, 0.0, 0.44), (0.54, 0.0, 0.44), 'root')]   # pivot = the cook's wrist, beyond the handle
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.3, shots=[('Chop', 5), ('Chop', 8)], loop='Chop')


def build(K):
    span = K.span
    # round slab: stacked rings of spans (stepped disc), side planks alternate tone for the bark/end-grain look
    R = 0.40
    for i in range(16):
        y0 = -R + i * 0.05; y1 = y0 + 0.05; yc = (y0 + y1) / 2
        w = math.sqrt(max(R * R - yc * yc, 0))
        if w < 0.05: continue
        span(y0, y1, -w, w, 0.0, 0.18, 'WR' if i % 2 else 'WD', 'root')            # side (grain)
        span(y0, y1, -w + 0.02, w - 0.02, 0.18, 0.20, 'WM', 'root')                # top
    for r, k in ((0.26, 'WL'), (0.14, 'WM')):                                       # growth rings on top
        for i in range(int(2 * r / 0.05)):
            y0 = -r + i * 0.05; yc = y0 + 0.025; w = math.sqrt(max(r * r - yc * yc, 0))
            if w > 0.03: span(y0, y0 + 0.05, -w, w, 0.20, 0.205, k, 'root')
    # cleaver standing on its edge (blade in the XZ plane, edge down on the board), handle towards +X.
    # Own bone pivots at the wrist end of the handle so the chop is a swing, like a real cleaver.
    T = 0.205                                                                      # board top
    span(-0.012, 0.012, -0.24, 0.08, T, T + 0.16, 'ST', 'knife')                   # blade
    span(-0.013, 0.013, -0.24, 0.08, T, T + 0.02, 'SL', 'knife')                   # bright edge
    span(-0.013, 0.013, -0.24, 0.08, T + 0.15, T + 0.16, 'SD', 'knife')            # spine
    span(-0.013, 0.013, -0.21, -0.17, T + 0.11, T + 0.14, 'SD', 'knife')           # hanging hole
    span(-0.02, 0.02, 0.08, 0.30, T + 0.11, T + 0.15, 'HD', 'knife')               # handle
    span(-0.021, 0.021, 0.08, 0.10, T + 0.105, T + 0.155, 'SD', 'knife')           # bolster
    for x in (0.16, 0.24):
        span(-0.021, 0.021, x, x + 0.015, T + 0.125, T + 0.135, 'SD', 'knife')     # rivets

    # detail level C (user pick 2026-12-10): every side gets something to look at
    for x0, x1, y0, y1 in ((-0.30, -0.14, 0.12, 0.125), (-0.10, 0.05, -0.20, -0.195), (0.10, 0.22, 0.16, 0.165), (-0.25, -0.18, -0.10, -0.095)):
        span(y0, y1, x0, x1, 0.205, 0.207, 'WD', 'root')                            # knife marks
    for i, (x, y) in enumerate(((-0.30, -0.16), (-0.26, -0.12), (-0.21, -0.17), (-0.17, -0.12))):
        span(y, y + 0.03, x, x + 0.025, T, T + 0.02, 'GN' if i % 2 else 'GL', 'root')  # sliced scallion
    for i, x in enumerate((-0.20, -0.12, -0.04)):
        span(0.08, 0.16, x, x + 0.06, T, T + 0.035, 'FP', 'root')                    # fish chunks
        span(0.08, 0.16, x + 0.02, x + 0.03, T + 0.035, T + 0.037, 'FW', 'root')


def idle(f):   # user 2026-12-12 "every model moves": the cleaver left standing in the board twangs and settles
    from idlekit import wobble
    return {'knife': (wobble(f - 10, 7, 10, 6) + wobble(f - 70, 4, 8, 6), 0, 0)}


def chop(f):   # 3 chops: lift the whole cleaver high (wrist pivot), hold, slam DOWN onto the board, tiny rebound
    u = (f % 12) / 12
    if u < 0.40: a = EASE(u / 0.40)
    elif u < 0.55: a = 1
    elif u < 0.72: a = 1 - ((u - 0.55) / 0.17) ** 2          # accelerates into the board
    elif u < 0.86: a = 0.06 * math.sin(math.pi * (u - 0.72) / 0.14)
    else: a = 0
    return {'knife': (0, 50 * a, 0)}


CLIPS = {'Idle': (120, idle), 'Chop': (36, chop)}
