# ป้ายอัปเกรดในโลก (หน้าร้าน) — ref: design/refs/equipment/C-shopfront.jpeg (item 5): wooden post on a stepped base, a blank
# plank sign nailed across the top with two nails. The plank stays blank: the game draws the upgrade text on it.
import math
TAU = math.tau

NAME = 'SignPost'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre; 1.2 m tall, plank 0.7 x 0.32 m
PALETTE = dict(W1='b07a46', W2='97633a', W3='7a4c2a', W4='5e3a20', NL='8d929b', KN='4a2c16', GR1='5fb04a', GR2='3f8a36', BO='8d929b')
GLOW = set()
PT = 1.20
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('plank', (0, 0, 0.96), (0, 0.1, 0.96), 'root')]   # turns about the nail line through the post
PREVIEW = dict(target=(0, 0, 0.6), ortho=1.6, shots=[('Sway', 20)], loop='Sway')


def build(K):
    span = K.span
    span(-0.20, 0.20, -0.20, 0.20, 0.0, 0.04, 'W3', 'root')                         # base
    span(-0.13, 0.13, -0.13, 0.13, 0.04, 0.08, 'W2', 'root')
    span(-0.08, 0.08, -0.08, 0.08, 0.08, 0.12, 'W2', 'root')
    span(-0.045, 0.045, -0.045, 0.045, 0.0, PT, 'W1', 'root')                       # post
    span(-0.05, 0.05, -0.05, 0.05, PT - 0.03, PT, 'W2', 'root')
    # plank in front of the post: two boards with a seam, rough ends, two nails
    for z0, z1, k in ((0.80, 0.95, 'W1'), (0.955, 1.12, 'W2')):
        span(-0.085, -0.05, -0.35, 0.35, z0, z1, k, 'plank')
    span(-0.09, -0.085, -0.36, -0.33, 0.84, 1.08, 'W3', 'plank')                     # rough ends
    span(-0.09, -0.085, 0.33, 0.36, 0.86, 1.10, 'W3', 'plank')
    for z in (0.86, 1.06):
        span(-0.095, -0.085, -0.015, 0.015, z, z + 0.03, 'NL', 'plank')
    span(-0.09, -0.085, -0.30, 0.30, 0.952, 0.958, 'W4', 'plank')                   # seam
    # detail level C (user pick 2026-12-10): every side gets something to look at
    for x0, x1, z in ((-0.30, -0.05, 0.84), (0.02, 0.28, 0.90), (-0.25, 0.10, 1.00), (0.05, 0.30, 1.07)):
        span(-0.088, -0.085, x0, x1, z, z + 0.006, 'W3', 'plank')                  # wood grain streaks
    span(-0.089, -0.085, 0.18, 0.21, 0.83, 0.86, 'KN', 'plank')                    # knots
    span(-0.089, -0.085, -0.22, -0.20, 1.03, 1.05, 'KN', 'plank')
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.16 - 0.012, sy * 0.16 + 0.012, sx * 0.16 - 0.012, sx * 0.16 + 0.012, 0.04, 0.05, 'BO', 'root')   # base bolts
    for x, y, h, k in ((-0.21, -0.05, 0.07, 'GR1'), (-0.23, 0.08, 0.05, 'GR2'), (0.21, 0.12, 0.06, 'GR1'), (0.06, -0.22, 0.05, 'GR2'), (-0.10, -0.21, 0.04, 'GR1')):
        span(y - 0.015, y + 0.015, x - 0.015, x + 0.015, 0.0, h, k, 'root')           # grass tufts at the base
        span(y - 0.008, y + 0.008, x + 0.01, x + 0.03, 0.0, h * 0.7, k, 'root')


def sway(f):   # loose nail: the plank rocks a little about the top nail, like a breeze catches it
    a = math.sin(TAU * f / 80) + 0.25 * math.sin(TAU * f * 3 / 80)
    return {'plank': (0, 3.0 * a, 0)}


CLIPS = {'Sway': (80, sway)}
