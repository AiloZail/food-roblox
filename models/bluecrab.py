# ปูม้า (Portunus pelagicus) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 1) · blue, white spots, long claws with purple tips, paddle legs
# v2 (user 2026-12-10 "ปูมันแปลกๆไปหน่อยมันดูแข็งๆไปไหม"): legs are 3 angled segments on 2 bones each (knee arches up,
# tip down to the sand), claws have elbow + wrist + curved fingers, carapace is a stepped dome with lateral spines,
# idle is an alternating sideways-walk gait instead of a small leg wiggle.
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'BlueCrab'
STUDS = 3.0  # x2 game scale (catch items): real 0.4 m claw tip to claw tip -> 6 x 0.4 / 0.8 modelled
PALETTE = dict(B1='4f7fc8', B2='6a96d8', B3='3a62a8', WT='eef0f2', SP='e8f0fa', PU='6a4aa8', PT='e0d8f0', EY='141418',
               WH='f8f8f8', LG='5a88cc', JT='34548e', MO='c8ccd4', UB='d6dbe2')
GLOW = set()
LEGS = [(-0.035, -0.06), (0.0, -0.01), (0.035, 0.04)]          # (base y, splay: front legs reach forward, back legs back)


def legpts(sx, yb, s):
    return [(0.16 * sx, yb, 0.085), (0.27 * sx, yb + s * 0.5, 0.155), (0.35 * sx, yb + s, 0.065), (0.38 * sx, yb + s * 1.2, 0.0)]


CLAW = [(0.12, -0.08, 0.09), (0.24, -0.13, 0.125), (0.275, -0.20, 0.115), (0.245, -0.33, 0.10), (0.21, -0.41, 0.085)]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, 0, 0.09), (0, -0.1, 0.09), 'root')]
for sx, s in ((1, 'L'), (-1, 'R')):
    c = [(x * sx, y, z) for x, y, z in CLAW]
    BONES += [(f'claw.{s}', c[0], c[1], 'body'), (f'hand.{s}', c[2], c[3], f'claw.{s}'),
              (f'pinch.{s}', (c[3][0], c[3][1], 0.125), (c[4][0], c[4][1], 0.105), f'hand.{s}')]
    for i, (yb, sp) in enumerate(LEGS):
        p = legpts(sx, yb, sp)
        BONES += [(f'leg.{s}{i}', p[0], p[1], 'body'), (f'leg.{s}{i}b', p[1], p[2], f'leg.{s}{i}')]
    BONES.append((f'pad.{s}', (0.13 * sx, 0.07, 0.085), (0.22 * sx, 0.13, 0.11), 'body'))
PREVIEW = dict(target=(0, -0.08, 0.08), ortho=1.1, pitch=30, shots=[('Threat', 12)], loop='Idle')


def build(K):
    span, limb, box, frame = K.span, K.limb, K.box, K.frame
    # carapace: stepped dome, widest at the spine line, narrower front and back
    span(-0.09, 0.075, -0.17, 0.17, 0.06, 0.085, 'B1', 'body')
    span(-0.105, -0.09, -0.12, 0.12, 0.065, 0.085, 'B1', 'body')
    span(0.075, 0.09, -0.10, 0.10, 0.065, 0.085, 'B1', 'body')
    span(-0.085, 0.07, -0.19, 0.19, 0.085, 0.105, 'B1', 'body')
    span(-0.075, 0.06, -0.15, 0.15, 0.105, 0.125, 'B2', 'body')
    span(-0.055, 0.04, -0.09, 0.09, 0.125, 0.14, 'B2', 'body')
    span(-0.035, 0.02, -0.04, 0.04, 0.14, 0.148, 'B2', 'body')
    span(-0.08, 0.065, -0.14, 0.14, 0.05, 0.06, 'WT', 'body')
    for sx in (1, -1):
        limb((0.18 * sx, -0.03, 0.095), (0.25 * sx, -0.045, 0.098), 0.03, 0.02, 'B1', 'body')      # lateral spine
        limb((0.25 * sx, -0.045, 0.098), (0.30 * sx, -0.055, 0.10), 0.016, 0.012, 'PU', 'body')
        for j in range(4):                                                                      # side teeth
            t = j / 3
            span(-0.098 + 0.05 * t, -0.088 + 0.05 * t, (0.11 + 0.07 * t) * sx, (0.124 + 0.07 * t) * sx, 0.088, 0.103, 'B3', 'body')
        span(-0.11, -0.095, 0.035 * sx, 0.055 * sx, 0.095, 0.115, 'B3', 'body')                 # eye stalk
        span(-0.125, -0.105, 0.035 * sx, 0.058 * sx, 0.112, 0.135, 'EY', 'body')
        span(-0.127, -0.123, 0.04 * sx, 0.048 * sx, 0.125, 0.132, 'WH', 'body')
    for j in range(3):                                                                          # front teeth
        x = -0.03 + j * 0.03
        span(-0.11, -0.104, x - 0.007, x + 0.007, 0.08, 0.095, 'B3', 'body')
    span(-0.105, -0.085, -0.03, 0.03, 0.05, 0.068, 'MO', 'body')                                 # mouthparts
    span(-0.06, 0.05, -0.045, 0.045, 0.044, 0.05, 'UB', 'body')                                  # apron
    # claws: merus + carpus on claw.%, palm + fixed finger on hand.%, movable finger on pinch.%
    for sx, s in ((1, 'L'), (-1, 'R')):
        c = [(x * sx, y, z) for x, y, z in CLAW]
        limb(c[0], c[1], 0.04, 0.032, 'B1', f'claw.{s}', 0.01)
        limb(c[1], c[2], 0.038, 0.03, 'B2', f'claw.{s}', 0.01)
        box(c[1], (0.04, 0.04, 0.04), 'PU', f'claw.{s}')                                        # elbow
        limb(c[2], c[3], 0.06, 0.05, 'B2', f'hand.{s}', 0.01)
        box(c[2], (0.045, 0.045, 0.045), 'JT', f'hand.{s}')                                      # wrist
        limb(c[3], c[4], 0.024, 0.02, 'PU', f'hand.{s}', 0.006)
        limb(c[4], (c[4][0] - 0.012 * sx, c[4][1] - 0.02, c[4][2] + 0.008), 0.016, 0.014, 'PT', f'hand.{s}')
        p0, p1 = (c[3][0], c[3][1], 0.125), (c[4][0], c[4][1], 0.105)
        limb(p0, p1, 0.022, 0.018, 'PU', f'pinch.{s}', 0.006)
        limb(p1, (p1[0] - 0.012 * sx, p1[1] - 0.018, p1[2] - 0.012), 0.015, 0.013, 'PT', f'pinch.{s}')
        R = frame(c[2], c[3])
        for k in range(3):                                                                       # palm spots + teeth
            t = (k + 0.5) / 3
            q = tuple(a + (b - a) * t for a, b in zip(c[2], c[3]))
            box((q[0], q[1], q[2] + 0.026), (0.014, 0.014, 0.006), 'SP', f'hand.{s}', R=R)
            box((q[0] + 0.031 * sx, q[1], q[2]), (0.006, 0.014, 0.014), 'SP', f'hand.{s}', R=R)
        for k in range(3):
            t = (k + 0.5) / 3
            q = tuple(a + (b - a) * t for a, b in zip(c[0], c[1]))
            box((q[0], q[1], q[2] + 0.02), (0.01, 0.01, 0.012), 'B3', f'claw.{s}', R=frame(c[0], c[1]))    # merus spines
        # walking legs: up to the knee, down to the sand, pointed purple-tipped dactyl
        for i, (yb, sp) in enumerate(LEGS):
            p = legpts(sx, yb, sp)
            a, b = f'leg.{s}{i}', f'leg.{s}{i}b'
            limb(p[0], p[1], 0.026, 0.018, 'LG', a, 0.01)
            box(p[1], (0.026, 0.026, 0.026), 'JT', b)
            limb(p[1], p[2], 0.022, 0.016, 'LG', b, 0.008)
            limb(p[2], p[3], 0.014, 0.012, 'B3', b, 0.004)
            box(p[3], (0.012, 0.012, 0.012), 'PU', b)
            m = tuple((u + v) / 2 for u, v in zip(p[0], p[1]))
            box((m[0], m[1], m[2] + 0.011), (0.012, 0.012, 0.005), 'SP', a, R=frame(p[0], p[1]))
        # swimming paddle: thin stalk then a flat oval blade, purple rim
        q0, q1, q2 = (0.13 * sx, 0.07, 0.085), (0.22 * sx, 0.13, 0.11), (0.31 * sx, 0.21, 0.10)
        limb(q0, q1, 0.024, 0.018, 'LG', f'pad.{s}', 0.01)
        limb(q1, q2, 0.06, 0.01, 'B1', f'pad.{s}', 0.01)
        limb((q2[0] - 0.01 * sx, q2[1] - 0.01, q2[2]), (q2[0] + 0.012 * sx, q2[1] + 0.016, q2[2]), 0.05, 0.011, 'PU', f'pad.{s}')
    # detail level C: white spots over the dome (all tiers + sides), grooves, back rim
    for y, x, z in ((-0.07, 0.1, 0.125), (-0.06, -0.12, 0.125), (-0.03, 0.06, 0.14), (0.0, -0.06, 0.14), (0.02, 0.12, 0.125),
                    (0.03, -0.11, 0.125), (-0.04, -0.03, 0.148), (0.04, 0.03, 0.14), (-0.06, 0.16, 0.105), (0.04, -0.17, 0.105),
                    (0.05, 0.17, 0.105), (-0.07, -0.17, 0.105)):
        span(y, y + 0.014, x, x + 0.014, z, z + 0.004, 'SP', 'body')
    for sx in (1, -1):
        for y, z in ((-0.06, 0.088), (0.0, 0.09), (0.04, 0.066)):
            span(y, y + 0.014, 0.19 * sx if z > 0.085 else 0.17 * sx, (0.194 if z > 0.085 else 0.174) * sx, z, z + 0.012, 'SP', 'body')
        span(-0.05, 0.03, 0.09 * sx, 0.094 * sx, 0.125, 0.138, 'B3', 'body')
    span(0.06, 0.064, -0.15, 0.15, 0.105, 0.123, 'B3', 'body')
    span(0.09, 0.094, -0.10, 0.10, 0.066, 0.083, 'B3', 'body')


GROUP = {('L', 0): 0, ('L', 2): 0, ('R', 1): 0, ('L', 1): 1, ('R', 0): 1, ('R', 2): 1}   # alternating tripods


def gait(ph, amp=1.0):
    r = {}
    for sx, s in ((1, 'L'), (-1, 'R')):
        for i in range(3):
            lift = max(0.0, S(ph + math.pi * GROUP[(s, i)]))
            r[f'leg.{s}{i}'] = (0, -22 * amp * lift * sx, 0)
            r[f'leg.{s}{i}b'] = (0, 14 * amp * lift * sx, 0)
        r[f'pad.{s}'] = (0, -10 * S(ph * 2) * sx, 18 * S(ph * 2) * sx)
    return r


def idle(f):   # sideways shuffle on the spot: tripod gait, body sways over the planted legs, claws held up and twitching
    ph = TAU * f / 40 * 2
    r = gait(ph)
    for sx, s in ((1, 'L'), (-1, 'R')):
        r[f'claw.{s}'] = (-6 - 5 * S(ph * 0.5), 0, 5 * S(ph * 0.5 + 1) * sx)
        r[f'hand.{s}'] = (0, 0, -8 * S(ph * 0.5 + 2) * sx)
        r[f'pinch.{s}'] = (-14 * max(0, S(ph * 0.75 + (0 if sx > 0 else 2))), 0, 0)
    r['body'] = (0, 3 * S(ph), 0)
    r['root_loc'] = (0.012 * S(ph * 0.5), 0, 0.004 * abs(S(ph)))
    return r


def threat(f):   # rears up on its legs, claws flung wide and open, snaps twice, then scuttles sideways and settles
    up = EASE(f / 6) * (1 - EASE((f - 26) / 10))
    side = 0.18 * EASE((f - 14) / 18) * (1 - EASE((f - 36) / 12))
    run = 1 if 14 <= f < 36 else 0
    r = gait(TAU * f / 8, run)
    for sx, s in ((1, 'L'), (-1, 'R')):
        r[f'claw.{s}'] = (-40 * up, 0, 22 * up * sx)
        r[f'hand.{s}'] = (-15 * up, 0, -10 * up * sx)
        snap = 0.5 + 0.5 * S(TAU * f / 6)
        r[f'pinch.{s}'] = (-30 * up * snap, 0, 0)
        for i in range(3):
            a = r[f'leg.{s}{i}']; b = r[f'leg.{s}{i}b']
            r[f'leg.{s}{i}'] = (0, a[1] + 8 * up * sx, 0)          # straighten = stand tall
            r[f'leg.{s}{i}b'] = (0, b[1] - 10 * up * sx, 0)
    r['body'] = (-8 * up, 0, 0)
    r['root_loc'] = (side, 0, 0.025 * up)
    return r


CLIPS = {'Idle': (40, idle), 'Threat': (48, threat)}
