# สายพาน (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 7): short belt with dark rubber slats, steel
# side rails, end rollers, a control box with a red button, four legs. Rollers spin here; the slats scroll in Roblox
# (StandDemo shifts every 'SL' part along the belt by one slat pitch per cycle).
import math

NAME = 'Conveyor'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre; 1.2 m long, belt at 0.6 m
PALETTE = dict(ST='a9aeb6', SD='7a7f88', SK='5a5f68', BT='2a2a2e', SL='3c3c42', RB='e23b2e', YB='f2c531', BK='222226', LB='f4f1e8')
GLOW = {'RB'}
L, W, BZ = 0.60, 0.20, 0.60
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('rollL', (-L + 0.06, 0, BZ - 0.06), (-L + 0.06, 0.1, BZ - 0.06), 'root'),
         ('rollR', (L - 0.06, 0, BZ - 0.06), (L - 0.06, 0.1, BZ - 0.06), 'root')]
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.8, shots=[('Run', 10)], loop='Run')
PITCH = 0.08


def build(K):
    span, sym = K.span, K.sym
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.15 - 0.03, sy * 0.15 + 0.03, sx * 0.45 - 0.03, sx * 0.45 + 0.03, 0.0, BZ - 0.12, 'SK', 'root')
            span(sy * 0.15 - 0.045, sy * 0.15 + 0.045, sx * 0.45 - 0.045, sx * 0.45 + 0.045, 0.0, 0.02, 'BK', 'root')
        span(-0.12, 0.12, sx * 0.45 - 0.02, sx * 0.45 + 0.02, 0.20, 0.23, 'SD', 'root')     # cross brace
    for sy in (1, -1):
        y0, y1 = sorted((sy * W, sy * (W + 0.03)))
        span(y0, y1, -L, L, BZ - 0.14, BZ + 0.03, 'ST', 'root')                       # side rails
        span(y0 - 0.001 if sy < 0 else y0, y1 + 0.001 if sy > 0 else y1, -L + 0.1, L - 0.1, BZ - 0.10, BZ - 0.08, 'SD', 'root')
    span(-W, W, -L + 0.12, L - 0.12, BZ - 0.12, BZ - 0.01, 'BT', 'root')             # belt body (top run + return)
    for i in range(int((2 * L - 0.24) / PITCH)):
        x = -L + 0.12 + i * PITCH
        span(-W + 0.01, W - 0.01, x, x + PITCH * 0.55, BZ - 0.01, BZ + 0.01, 'SL', 'root')  # slats (scrolled in Roblox)
    for nm, cx in (('rollL', -L + 0.06), ('rollR', L - 0.06)):
        span(-W, W, cx - 0.05, cx + 0.05, BZ - 0.11, BZ - 0.01, 'BT', nm)            # roller under the belt
        for sy in (1, -1):
            y0, y1 = sorted((sy * (W + 0.03), sy * (W + 0.05)))
            span(y0, y1, cx - 0.05, cx + 0.05, BZ - 0.11, BZ - 0.01, 'SD', nm)       # end disc
            span(y0 - 0.002 if sy < 0 else y0, y1 + 0.002 if sy > 0 else y1, cx - 0.012, cx + 0.012, BZ - 0.105, BZ - 0.015, 'BK', nm)  # spoke
            span(y0 - 0.002 if sy < 0 else y0, y1 + 0.002 if sy > 0 else y1, cx - 0.045, cx + 0.045, BZ - 0.072, BZ - 0.048, 'BK', nm)
    # control box on the front rail
    span(-W - 0.10, -W - 0.03, 0.20, 0.40, BZ - 0.16, BZ - 0.02, 'SK', 'root')
    span(-W - 0.12, -W - 0.10, 0.32, 0.37, BZ - 0.11, BZ - 0.06, 'RB', 'root')
    span(-W - 0.11, -W - 0.10, 0.30, 0.39, BZ - 0.13, BZ - 0.04, 'YB', 'root')
    for z in (BZ - 0.13, BZ - 0.09, BZ - 0.05):
        span(-W - 0.11, -W - 0.10, 0.22, 0.28, z, z + 0.015, 'BK', 'root')
    # detail level C (user pick 2026-12-10): every side gets something to look at
    for cx in (-L, L - 0.10):                                                       # hazard stripes on the rail ends
        for sy in (1, -1):
            y0, y1 = sorted((sy * (W + 0.03), sy * (W + 0.036)))
            for i in range(4):
                span(y0, y1, cx + i * 0.025, cx + (i + 1) * 0.025, BZ - 0.06, BZ + 0.02, 'YB' if i % 2 == 0 else 'BK', 'root')
    span(W + 0.03, W + 0.08, -0.45, -0.35, BZ - 0.12, BZ - 0.04, 'YB', 'root')       # emergency stop (back rail)
    span(W + 0.08, W + 0.10, -0.43, -0.37, BZ - 0.11, BZ - 0.05, 'RB', 'root')
    span(-0.10, 0.10, 0.32, 0.50, BZ - 0.30, BZ - 0.16, 'SK', 'root')               # motor under the belt
    for i in range(4):
        span(-0.105, 0.105, 0.34 + i * 0.04, 0.355 + i * 0.04, BZ - 0.29, BZ - 0.17, 'SD', 'root')   # cooling fins
    span(0.08, 0.10, 0.46, 0.48, 0.0, BZ - 0.30, 'BK', 'root')                      # motor cable
    span(-W - 0.036, -W - 0.03, -0.22, 0.0, BZ - 0.07, BZ - 0.01, 'LB', 'root')      # rating plate (front rail)
    span(-W - 0.039, -W - 0.036, -0.20, -0.08, BZ - 0.045, BZ - 0.035, 'SD', 'root')


def run(f):   # rollers turn one full turn per loop (belt moves towards +X)
    return {'rollL': (0, 360 * f / 60, 0), 'rollR': (0, 360 * f / 60, 0)}


CLIPS = {'Run': (60, run)}
