# หอยนางรม (Saccostrea / Crassostrea, rock oyster cluster) — ref: design/refs/sea/models/r2-1-lagoon.jpeg (row 1) · grey layered shells on a rock
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Oyster'
STUDS = 3.0  # x2 game scale (catch items): real cluster 0.25 m wide -> 6 x 0.25 / 0.5 modelled
PALETTE = dict(SH1='8a8c8a', SH2='a6a8a4', SH3='6e706e', SH4='5a5c5a', PE='e4e2da', FL='e8dcc0', FL2='d4c3a0', MN='3e3c38',
               RK='7a6e60', RK2='94887a', RK3='5c5248', BN='e6e2d6', BD='4a4640', AL='6f8a4a', AL2='8aa35c')
GLOW = set()
# (cx, cy, half-x, half-y, z0) of each oyster; z0 = top of the rock under it
OY = [(0.0, 0.02, 0.08, 0.065, 0.10), (-0.13, -0.06, 0.07, 0.06, 0.07), (0.13, -0.05, 0.075, 0.06, 0.07),
      (-0.11, 0.11, 0.065, 0.055, 0.07), (0.12, 0.11, 0.07, 0.055, 0.07)]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
for i, (cx, cy, hx, hy, z0) in enumerate(OY):
    BONES.append((f'v{i}', (cx, cy + hy, z0 + 0.035), (cx, cy + hy, z0 + 0.085), 'root'))
PREVIEW = dict(target=(0, 0, 0.1), ortho=0.9, pitch=30, shots=[('Snap', 6)], loop='Idle')


def build(K):
    span = K.span
    # rock: three stepped layers, dark underside
    span(-0.20, 0.20, -0.25, 0.25, 0.0, 0.04, 'RK', 'root')
    span(-0.14, 0.16, -0.18, 0.18, 0.04, 0.07, 'RK2', 'root')
    span(-0.06, 0.10, -0.08, 0.08, 0.07, 0.10, 'RK', 'root')
    span(-0.19, 0.19, -0.24, 0.24, -0.006, 0.0, 'RK3', 'root')
    for i, (cx, cy, hx, hy, z0) in enumerate(OY):
        v = f'v{i}'
        # bottom valve: thick irregular cup, rim ring left open so the flesh shows
        span(cy - hy, cy + hy, cx - hx, cx + hx, z0, z0 + 0.025, 'SH3', 'root')
        span(cy - hy - 0.01, cy + hy - 0.02, cx - hx + 0.01, cx + hx - 0.005, z0 + 0.008, z0 + 0.02, 'SH4', 'root')
        span(cy - hy, cy + hy, cx - hx, cx - hx + 0.012, z0 + 0.025, z0 + 0.035, 'SH2', 'root')
        span(cy - hy, cy + hy, cx + hx - 0.012, cx + hx, z0 + 0.025, z0 + 0.035, 'SH2', 'root')
        span(cy - hy, cy - hy + 0.012, cx - hx + 0.012, cx + hx - 0.012, z0 + 0.025, z0 + 0.035, 'SH2', 'root')
        span(cy + hy - 0.012, cy + hy, cx - hx + 0.012, cx + hx - 0.012, z0 + 0.025, z0 + 0.035, 'SH2', 'root')
        # flesh: cream body, darker gill folds, black mantle fringe at the gape
        span(cy - hy + 0.012, cy + hy - 0.012, cx - hx + 0.012, cx + hx - 0.012, z0 + 0.025, z0 + 0.031, 'FL', 'root')
        span(cy - hy * 0.4, cy + hy * 0.5, cx - hx * 0.45, cx + hx * 0.45, z0 + 0.031, z0 + 0.034, 'FL2', 'root')
        span(cy - hy + 0.012, cy - hy + 0.02, cx - hx + 0.012, cx + hx - 0.012, z0 + 0.031, z0 + 0.033, 'MN', 'root')
        # top valve (bone, hinged at the back edge): pearly inside, rough stepped outside with growth rings
        span(cy - hy + 0.008, cy + hy - 0.008, cx - hx + 0.008, cx + hx - 0.008, z0 + 0.035, z0 + 0.04, 'PE', v)
        span(cy - hy - 0.006, cy + hy, cx - hx - 0.006, cx + hx + 0.006, z0 + 0.04, z0 + 0.055, 'SH1', v)
        span(cy - hy * 0.7, cy + hy * 0.85, cx - hx * 0.7, cx + hx * 0.7, z0 + 0.055, z0 + 0.067, 'SH2', v)
        span(cy - hy * 0.35, cy + hy * 0.7, cx - hx * 0.35, cx + hx * 0.35, z0 + 0.067, z0 + 0.075, 'SH1', v)
        # detail level C: growth-ring lips on the outside of the top valve (front + sides), frilly front edge, umbo knob
        span(cy - hy - 0.01, cy - hy - 0.006, cx - hx * 0.9, cx + hx * 0.9, z0 + 0.042, z0 + 0.052, 'SH4', v)
        for sx in (1, -1):
            span(cy - hy * 0.6, cy + hy * 0.6, (hx + 0.006) * sx + cx, (hx + 0.01) * sx + cx, z0 + 0.044, z0 + 0.052, 'SH4', v)
            span(cy - hy * 0.5, cy + hy * 0.5, (hx * 0.7) * sx + cx, (hx * 0.7 + 0.006) * sx + cx, z0 + 0.057, z0 + 0.064, 'SH3', v)
        for j in range(3):
            x = cx - hx * 0.6 + j * hx * 0.5
            span(cy - hy - 0.004, cy - hy + 0.006, x, x + hx * 0.25, z0 + 0.034, z0 + 0.042, 'SH2', v)
        span(cy + hy * 0.55, cy + hy * 0.8, cx - 0.012, cx + 0.012, z0 + 0.075, z0 + 0.082, 'SH3', v)
        # bottom-valve ribs (sides of the cup)
        for sx in (1, -1):
            for k in range(2):
                y = cy - hy * 0.6 + k * hy * 0.8
                span(y, y + 0.014, (hx) * sx + cx, (hx + 0.005) * sx + cx, z0 + 0.004, z0 + 0.022, 'SH4', 'root')
    # barnacles + algae over the rock, all 4 sides and on top
    for x, y, z in ((-0.22, -0.12, 0.04), (0.2, 0.15, 0.04), (0.0, -0.19, 0.04), (-0.05, 0.18, 0.04), (0.16, -0.16, 0.04),
                    (-0.16, 0.05, 0.07), (0.06, -0.12, 0.07), (0.1, 0.08, 0.10)):
        span(y - 0.014, y + 0.014, x - 0.014, x + 0.014, z, z + 0.012, 'BN', 'root')
        span(y - 0.008, y + 0.008, x - 0.008, x + 0.008, z + 0.012, z + 0.018, 'BN', 'root')
        span(y - 0.004, y + 0.004, x - 0.004, x + 0.004, z + 0.018, z + 0.02, 'BD', 'root')
    for y0, y1, x0, x1, k in ((-0.20, -0.08, -0.25, -0.1, 'AL'), (0.06, 0.2, 0.12, 0.25, 'AL2'), (-0.2, -0.12, 0.05, 0.2, 'AL2')):
        span(y0, y1, x0, x1, 0.04, 0.046, k, 'root')
    for sx in (1, -1):        # algae streaks down the rock sides
        span(-0.12, -0.02, 0.25 * sx, 0.256 * sx, 0.005, 0.03, 'AL', 'root')
        span(0.04, 0.12, 0.25 * sx, 0.256 * sx, 0.012, 0.035, 'RK3', 'root')
    for sy in (1, -1):
        span(0.2 * sy, 0.206 * sy, -0.1, 0.06, 0.008, 0.032, 'RK3', 'root')
        span(0.2 * sy, 0.206 * sy, 0.1, 0.18, 0.004, 0.026, 'AL2', 'root')
    span(-0.08, 0.05, -0.1, 0.12, -0.012, -0.006, 'RK', 'root')     # underside bumps
    span(0.06, 0.14, -0.2, -0.08, -0.012, -0.006, 'RK2', 'root')


def gape(f, L, amp):
    r = {}
    for i in range(len(OY)):
        r[f'v{i}'] = (-amp * (0.7 + 0.3 * S(TAU * f / L + i * 1.3)), 0, 0)
    return r


def idle(f):   # filter feeding: valves breathe open, slightly out of step
    return gape(f, 48, 16)


def snap(f):   # a shadow passes: all clap shut at once, then creep back open
    if f < 3: c = 1 - EASE(f / 3)
    elif f < 18: c = 0
    else: c = EASE(min((f - 18) / 30, 1))
    r = gape(f, 48, 16 * c)
    r['root_loc'] = (0, 0, 0.004 * (1 if 3 <= f < 6 else 0))
    return r


CLIPS = {'Idle': (48, idle), 'Snap': (48, snap)}
