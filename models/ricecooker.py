# หม้อหุงข้าว (ครัวเริ่มต้น) — refs: design/refs/equipment/A-kitchen-starter.jpeg (row 3, colours/handles/panel)
# + user's photo of an open cooker (2026-12-09): round inner pot with side grips, dark gasket ring, lid underside = round plate + steam valve.
# Modelled in REAL metres (0.30 x 0.34 x 0.26 m); STUDS = 4 is the game-wide real scale (user: "ต้องขนาดให้สมจริงๆด้วยนะ").
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))   # idlekit
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'RiceCooker'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult (user: "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(G1='c3c7ce', G2='e0e3e8', G3='9da2ab', G4='6c717a', BK='222226', GK='3a3d44', PN='2e2e33', LO='ff7a2a',
               LG='5fd16a', LR='ff4a3a', PT='aeb3bb', PI='8b9099', PW='eef0f2', RC='fbfaf4', RS='ebe6d8', PL='d4d8de', VK='55595f')
GLOW = {'LO'}
HY, HZ = 0.17, 0.205                       # hinge: back edge of the top
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('lid', (0, HY, HZ), (0, HY, HZ + 0.1), 'root')]
PREVIEW = dict(target=(0, 0, 0.16), ortho=0.75, shots=[('Open', 22)], loop='Open')
R_HOLE, R_POT, R_GASK = 0.12, 0.105, 0.135
YC = 0.0


def rows(r, step=0.02):
    """stepped circle: (y0, y1, half-width) rows, centre (0, YC)"""
    n = int(round(2 * r / step))
    for i in range(n):
        y0 = YC - r + i * step; yc = y0 + step / 2
        w = math.sqrt(max(r * r - (yc - YC) ** 2, 0))
        if w > step * 0.3: yield y0, y0 + step, round(w / 0.01) * 0.01


def ring(span, r_in, r_out, z0, z1, k, bone):
    for y0, y1, w in rows(r_out):
        yc = (y0 + y1) / 2
        hi = math.sqrt(max(r_in * r_in - (yc - YC) ** 2, 0)) if abs(yc - YC) < r_in else 0
        hi = round(hi / 0.01) * 0.01
        if hi <= 0: span(y0, y1, -w, w, z0, z1, k, bone)
        else:
            span(y0, y1, -w, -hi, z0, z1, k, bone)
            span(y0, y1, hi, w, z0, z1, k, bone)


def disc(span, r, z0, z1, k, bone):
    for y0, y1, w in rows(r):
        span(y0, y1, -w, w, z0, z1, k, bone)


def build(K):
    span, sym = K.span, K.sym
    W, D = 0.15, 0.17
    # feet + solid lower body (rounded corners by a step), dark base band
    for sx in (1, -1):
        for sy in (1, -1):
            span(0.12 * sy - 0.02, 0.12 * sy + 0.02, 0.10 * sx - 0.02, 0.10 * sx + 0.02, 0.0, 0.012, 'BK', 'root')
    span(-D + 0.02, D - 0.02, -W, W, 0.012, 0.10, 'G1', 'root')
    span(-D, D, -W + 0.02, W - 0.02, 0.012, 0.10, 'G1', 'root')
    span(-D + 0.02, D - 0.02, -W - 0.003, W + 0.003, 0.012, 0.03, 'G4', 'root')
    # upper body = shell round the round pot opening
    for y0, y1, w in ((-D, -D + 0.02, W - 0.02), (D - 0.02, D, W - 0.02)):
        span(y0, y1, -w, w, 0.10, HZ, 'G1', 'root')
    yy = -D + 0.02
    while yy < D - 0.02 - 1e-6:
        y1 = yy + 0.02; yc = yy + 0.01
        hx = math.sqrt(max(R_GASK ** 2 - (yc - YC) ** 2, 0)); hx = round(hx / 0.01) * 0.01
        if hx <= 0: span(yy, y1, -W, W, 0.10, HZ, 'G1', 'root')
        else:
            span(yy, y1, -W, -hx, 0.10, HZ, 'G1', 'root'); span(yy, y1, hx, W, 0.10, HZ, 'G1', 'root')
        yy = y1
    ring(span, R_HOLE, R_GASK, HZ - 0.012, HZ, 'GK', 'root')                             # dark gasket ring
    disc(span, R_GASK, 0.10, 0.11, 'GK', 'root')                                          # well floor (heater plate)
    # inner pot: silver wall, darker inside face, white grips, rice
    ring(span, R_POT, R_HOLE, 0.11, HZ - 0.004, 'PT', 'root')
    ring(span, R_POT - 0.01, R_POT, 0.12, HZ - 0.008, 'PI', 'root')
    disc(span, R_POT, 0.11, 0.12, 'PI', 'root')
    for sx in (1, -1):
        span(-0.03, 0.03, (R_HOLE - 0.01) * sx, (R_HOLE + 0.02) * sx, HZ - 0.01, HZ + 0.004, 'PW', 'root')
    disc(span, R_POT - 0.01, 0.12, 0.165, 'RS', 'root')
    disc(span, 0.075, 0.165, 0.175, 'RC', 'root')
    disc(span, 0.045, 0.175, 0.182, 'RC', 'root')
    # front panel + side handles
    span(-D - 0.006, -D, -0.06, 0.06, 0.03, 0.17, 'PN', 'root')
    span(-D - 0.009, -D - 0.006, -0.04, 0.04, 0.12, 0.155, 'LO', 'root')
    span(-D - 0.009, -D - 0.006, -0.04, -0.015, 0.085, 0.105, 'LG', 'root')
    span(-D - 0.009, -D - 0.006, 0.015, 0.04, 0.085, 0.105, 'LR', 'root')
    span(-D - 0.009, -D - 0.006, -0.03, 0.03, 0.045, 0.065, 'LO', 'root')
    for sx in (1, -1):
        span(-0.04, 0.04, W * sx, (W + 0.03) * sx, 0.15, 0.17, 'BK', 'root')
        span(-0.04, 0.04, (W + 0.02) * sx, (W + 0.03) * sx, 0.12, 0.17, 'BK', 'root')
    # lid (bone 'lid', hinged at the back edge): stepped top, black carry handle, front latch,
    # underside = round inner plate with the steam valve in the middle
    L = 'lid'
    span(-D, D, -W, W, HZ, HZ + 0.03, 'G2', L)
    span(-D + 0.02, D - 0.02, -W + 0.02, W - 0.02, HZ + 0.03, HZ + 0.05, 'G2', L)
    span(-D + 0.05, D - 0.05, -W + 0.05, W - 0.05, HZ + 0.05, HZ + 0.06, 'G1', L)
    span(-0.015, 0.015, -0.07, 0.07, HZ + 0.06, HZ + 0.085, 'BK', L)
    for sx in (1, -1):
        span(-0.015, 0.015, 0.05 * sx, 0.07 * sx, HZ + 0.06, HZ + 0.085, 'BK', L)
    span(-0.02, 0.02, 0.06, 0.10, HZ + 0.06, HZ + 0.075, 'VK', L)                       # steam vent cap (top)
    span(-D - 0.012, -D, -0.035, 0.035, HZ - 0.02, HZ + 0.03, 'G3', L)                   # latch button
    disc(span, R_GASK - 0.005, HZ - 0.006, HZ, 'PL', L)                                   # inner plate
    ring(span, 0.06, 0.08, HZ - 0.008, HZ - 0.006, 'G3', L)                               # pressed circle
    span(-0.015, 0.015, -0.015, 0.015, HZ - 0.016, HZ - 0.006, 'VK', L)                   # valve

    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(D, D + 0.006, 0.06, 0.10, 0.04, 0.08, 'BK', 'root')                       # power socket
    span(D + 0.006, D + 0.02, 0.07, 0.09, 0.0, 0.06, 'BK', 'root')                  # cord
    span(D + 0.02, D + 0.20, 0.07, 0.09, 0.0, 0.012, 'BK', 'root')
    span(D + 0.20, D + 0.24, 0.06, 0.10, 0.0, 0.03, 'BK', 'root')                   # plug
    span(D, D + 0.003, -0.11, -0.02, 0.05, 0.09, 'PW', 'root')                      # rating label
    for i in range(3):
        span(D + 0.003, D + 0.005, -0.10, -0.04 - i * 0.01, 0.078 - i * 0.012, 0.083 - i * 0.012, 'G4', 'root')
    span(0.06, 0.12, -W - 0.015, -W, 0.04, 0.11, 'G3', 'root')                       # paddle holder (-X side)
    span(0.07, 0.11, -W - 0.022, -W - 0.015, 0.02, 0.09, 'PW', 'root')               # rice paddle
    span(0.08, 0.10, -W - 0.022, -W - 0.015, 0.09, 0.20, 'PW', 'root')
    span(-D - 0.012, -D - 0.009, -0.035, 0.035, 0.012, 0.022, 'G3', 'root')          # brand strip
    for sx in (1, -1):
        span(-D + 0.02, D - 0.02, (W + 0.003) * sx, (W + 0.006) * sx, 0.10, 0.104, 'G3', 'root')  # body seam
    # sides too (user: "ด้านข้างด้วยสิ")
    for i in range(3):
        span(-0.13, -0.07, W, W + 0.004, 0.035 + i * 0.02, 0.045 + i * 0.02, 'G4', 'root')   # side vents (+X)
    span(0.06, 0.14, W, W + 0.003, 0.12, 0.16, 'PW', 'root')                       # side sticker
    span(0.07, 0.13, W + 0.003, W + 0.005, 0.135, 0.145, 'LR', 'root')


def idle(f):   # user 2026-12-12 "every model moves": steam lifts the lid a hair in two short bursts
    from idlekit import rattle
    return {'lid': (-(rattle(f - 20, 3, n=4, gap=5) + rattle(f - 80, 2, n=3, gap=5)), 0, 0)}


def open_(f):   # latch pops: lid springs up past open, wobbles, holds, closes with a clap
    if f < 6: a = 0.05 * EASE(f / 6)
    elif f < 14: a = 0.05 + 1.1 * EASE((f - 6) / 8)
    elif f < 26: a = 1 + 0.15 * math.cos(math.pi * (f - 14) / 6) * math.exp(-(f - 14) / 6)
    elif f < 60: a = 1
    elif f < 72: a = 1 - EASE((f - 60) / 12)
    else: a = 0
    return {'lid': (-100 * a, 0, 0)}


CLIPS = {'Idle': (120, idle), 'Open': (90, open_)}
