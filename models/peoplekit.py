# Shared biped rig for the customer NPCs (refs: design/refs/customers/B-stud-people.jpeg, C-animals.jpeg).
# Units metres, Z up, front = -Y. ~0.95 m tall chunky figure with a big head; STUDS 5.5 makes it ~5.2 studs (= R15 avatar).
# Faces: four expression sets (N neutral, H happy, B bored, A angry) on their own bones; the clips hide the unused sets
# with per-bone scale 0.01 (SCALES, written by models/clipscale.py). Each set sits at its own depth and size so the
# sets never share a face plane when all are shown at rest (Edit mode / z-fight scan).
import math
S, C, TAU = math.sin, math.cos, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

SH = (0.2, 0.0, 0.565)       # left shoulder (L = +X); right is mirrored
HEAD_Z = 0.6
FACE_Y = -0.16               # front face of the head box
SETS = ('N', 'H', 'B', 'A')
HIDE = 0.01


def bones(extra=()):
    b = [('root', (0, 0, 0), (0, 0, 0.1), None), ('hips', (0, 0, 0.3), (0, 0, 0.45), 'root'),
         ('head', (0, 0, HEAD_Z), (0, 0, 0.92), 'hips')]
    for s, sx in (('L', 1), ('R', -1)):
        b += [(f'arm.{s}', (SH[0] * sx, 0, SH[2]), (SH[0] * sx, 0, 0.42), 'hips'),
              (f'fore.{s}', (SH[0] * sx, 0, 0.42), (SH[0] * sx, 0, 0.27), f'arm.{s}'),
              (f'leg.{s}', (0.075 * sx, 0, 0.3), (0.075 * sx, 0, 0.0), 'root')]
    for k in SETS:
        b.append((f'face{k}', (0, FACE_Y - 0.005, 0.73), (0, FACE_Y - 0.08, 0.73), 'head'))
    return b + list(extra)


def body(K, P):
    """legs + shoes, shorts/skirt base, torso, arms with sleeves, neck, head box. P = palette roles:
    skin, skin2 (shade), shirt, shirt2, pants, shoe, strap (sandal strap or None), sleeve_z (sleeve bottom), pants_z (hem)"""
    span = K.span
    for sx, s in K.sides():
        lb = f'leg.{s}'
        x0, x1 = 0.02 * sx, 0.13 * sx
        span(-0.055, 0.055, x0, x1, 0.04, 0.3, P['legk'], lb)
        span(-0.105, 0.06, 0.012 * sx, 0.138 * sx, 0.0, 0.03, P['shoe'], lb)            # sole
        span(-0.09, 0.045, 0.025 * sx, 0.125 * sx, 0.03, 0.045, P['skin'] if P.get('strap') else P['shoe'], lb)   # foot top
        if P.get('strap'):
            span(-0.07, -0.05, 0.018 * sx, 0.132 * sx, 0.03, 0.05, P['strap'], lb)       # sandal strap
            for dx in (0.05, 0.08, 0.11):                                               # toes
                span(-0.106, -0.096, (dx - 0.008) * sx, (dx + 0.008) * sx, 0.03, 0.042, P['skin2'], lb)
        if P.get('pants_z'):                                                             # shorts legs
            span(-0.065, 0.065, 0.012 * sx, 0.142 * sx, P['pants_z'], 0.3, P['pants'], lb)
            span(-0.067, 0.067, 0.01 * sx, 0.144 * sx, P['pants_z'], P['pants_z'] + 0.02, P['pants2'], lb)
        # arm: sleeve over the shoulder, skin below; forearm + chunky hand
        ab, fb = f'arm.{s}', f'fore.{s}'
        span(-0.05, 0.05, 0.15 * sx, 0.25 * sx, 0.42, 0.565, P['skin'], ab)
        if P.get('sleeve_z', 0.48) < 0.565:
            span(-0.062, 0.062, 0.145 * sx, 0.262 * sx, P.get('sleeve_z', 0.48), 0.585, P.get('sleeve', P['shirt']), ab)
            span(-0.064, 0.064, 0.143 * sx, 0.264 * sx, P.get('sleeve_z', 0.48), P.get('sleeve_z', 0.48) + 0.016, P.get('sleeve2', P['shirt2']), ab)
        span(-0.045, 0.045, 0.155 * sx, 0.245 * sx, 0.31, 0.42, P['skin'], fb)
        span(-0.055, 0.055, 0.15 * sx, 0.25 * sx, 0.24, 0.31, P['hand'], fb)              # fist
        span(-0.065, -0.055, 0.16 * sx, 0.2 * sx, 0.265, 0.3, P['skin2'], fb)            # thumb
    # hips / torso
    span(-0.09, 0.09, -0.15, 0.15, 0.28, 0.34, P['pants'], 'hips')
    span(-0.095, 0.095, -0.155, 0.155, 0.34, 0.58, P['shirt'], 'hips')
    span(-0.08, 0.08, -0.12, 0.12, 0.58, 0.6, P['skin'], 'hips')                         # neck
    # head box (hats / hair / muzzles are added by each character)
    span(FACE_Y, 0.16, -0.17, 0.17, HEAD_Z, 0.92, P['head'], 'head')


def eyes(K, P, k, d, z=0.745, x=0.07, w=0.026, h=0.03, ey=FACE_Y):
    """one face set's eyes; d = depth offset of the set"""
    y0, y1 = ey - d - 0.004, ey + 0.01 + d   # ey = the surface the eyes sit on (head front, or a face plate)
    for sx in (1, -1):
        cx = x * sx
        if k == 'H':     # closed happy arcs: ^ shape from two steps
            K.span(y0, y1, cx - w, cx + w, z + 0.008, z + 0.02, P['eye'], f'face{k}')
            K.span(y0, y1, cx - w - 0.008, cx - w + 0.006, z - 0.006, z + 0.01, P['eye'], f'face{k}')
            K.span(y0, y1, cx + w - 0.006, cx + w + 0.008, z - 0.006, z + 0.01, P['eye'], f'face{k}')
        elif k == 'B':   # half-closed: lid covers the top half
            K.span(y0, y1, cx - w, cx + w, z - h * 0.5, z + h * 0.2, P['eye'], f'face{k}')
            K.span(y0 - 0.002, y1, cx - w - 0.006, cx + w + 0.006, z + h * 0.2, z + h * 0.62, P['lid'], f'face{k}')
        else:
            K.span(y0, y1, cx - w, cx + w, z - h * 0.5, z + h * 0.5, P['eye'], f'face{k}')
            K.span(y0 - 0.002, y1, cx - w * 0.3 + 0.006 * sx, cx + w * 0.3 + 0.006 * sx, z + h * 0.05, z + h * 0.4, P['glint'], f'face{k}')
            if k == 'A':     # angry brows slanting down to the middle
                K.limb((cx + 0.045 * sx, y0 - 0.006, z + 0.05), (cx - 0.035 * sx, y0 - 0.006, z + 0.028), 0.016, 0.014, P['brow'], f'face{k}', 0.0)


def mouth(K, P, k, d, y, z=0.675, w=0.035):
    """mouth of one set on the plane y (head front, or a muzzle front)"""
    y0, y1 = y - d - 0.004, y + 0.01 + d
    b = f'face{k}'
    if k == 'N':
        K.span(y0, y1, -w * 0.6, w * 0.6, z, z + 0.01, P['mouth'], b)
    elif k == 'B':
        K.span(y0, y1, -w * 0.5 + 0.012, w * 0.5 + 0.012, z + 0.002, z + 0.011, P['mouth'], b)
    elif k == 'H':   # open smile: dark mouth, tongue
        K.span(y0, y1, -w, w, z - 0.024, z + 0.012, P['mouthin'], b)
        K.span(y0 - 0.002, y1, -w * 0.55, w * 0.55, z - 0.024, z - 0.01, P['tongue'], b)
        K.span(y0 - 0.002, y1, -w + 0.004, w - 0.004, z + 0.004, z + 0.012, P['teeth'], b)
    else:            # shouting: wide open, teeth on top
        K.span(y0, y1, -w * 0.9, w * 0.9, z - 0.028, z + 0.01, P['mouthin'], b)
        K.span(y0 - 0.002, y1, -w * 0.8, w * 0.8, z, z + 0.01, P['teeth'], b)
        K.span(y0 - 0.002, y1, -w * 0.4, w * 0.4, z - 0.028, z - 0.016, P['tongue'], b)


def faces(K, P, mouth_y=None, mouth_z=0.675, eye_z=0.745, eye_x=0.07, mouth_w=0.035, eye_y=FACE_Y):
    for i, k in enumerate(SETS):
        d = 0.003 * i
        sc = 1 + 0.06 * i
        eyes(K, P, k, d, eye_z, eye_x, 0.03 * sc, 0.04 * sc, eye_y)
        if mouth_y is not False:
            mouth(K, P, k, d, FACE_Y if mouth_y is None else mouth_y, mouth_z, mouth_w * sc)


def show(k):
    return {f'face{j}': (1.0 if j == k else HIDE) for j in SETS}


FACEPAL = dict(EY='1c1a22', GL='ffffff', MO='4a2a22', MI='6a2026', TG='e8707a', TE='fbfbf6')
FACE_KEYS = {'EY', 'GL', 'MO', 'MI', 'TG', 'TE'}   # + each character's skin keys = NOSTUD (smooth skin, as in ref B)
FACEROLES = dict(eye='EY', glint='GL', mouth='MO', mouthin='MI', tongue='TG', teeth='TE')


def checker(K, y0, y1, x0, x1, z0, z1, k1, k2, bone, c=0.024):
    """checked cloth (pakama) on a flat panel: cells of c, alternating colours"""
    nx, nz = max(1, round(abs(x1 - x0) / c)), max(1, round(abs(z1 - z0) / c))
    for i in range(nx):
        for j in range(nz):
            K.span(y0, y1, x0 + (x1 - x0) * i / nx, x0 + (x1 - x0) * (i + 1) / nx, z0 + (z1 - z0) * j / nz, z0 + (z1 - z0) * (j + 1) / nz,
                   k1 if (i + j) % 2 else k2, bone)


def flowers(K, spots, y, k_pet, k_mid, bone, s=0.02, d=-1):
    """little 5-box flowers on a front/back face at depth y (d = which way is outward)"""
    for x, z in spots:
        y0, y1 = (y - 0.004, y) if d < 0 else (y, y + 0.004)
        K.span(y0, y1, x - s, x + s, z - s * 0.4, z + s * 0.4, k_pet, bone)
        K.span(y0, y1, x - s * 0.4, x + s * 0.4, z - s, z + s, k_pet, bone)
        y0, y1 = (y - 0.006, y - 0.004) if d < 0 else (y + 0.004, y + 0.006)
        K.span(y0, y1, x - s * 0.35, x + s * 0.35, z - s * 0.35, z + s * 0.35, k_mid, bone)


def strawhat(K, kb, kc, kband, bone='head', z=0.9, r=0.27):
    K.span(-r + 0.01, r - 0.01, -r, r, z, z + 0.03, kb, bone)                         # brim
    K.span(-r, r, -r + 0.03, r - 0.03, z + 0.004, z + 0.026, kb, bone)
    K.span(-0.17, 0.17, -0.18, 0.18, z + 0.03, z + 0.13, kc, bone)                    # crown
    K.span(-0.175, 0.175, -0.185, 0.185, z + 0.03, z + 0.065, kband, bone)            # band
    K.span(-0.13, 0.13, -0.14, 0.14, z + 0.13, z + 0.16, kc, bone)                    # top step


# ---------------------------------------------------------------- clips
def _z():
    return {}


def walk(f, L=24):
    ph = TAU * f / L
    return {'leg.L': (-26 * S(ph), 0, 0), 'leg.R': (26 * S(ph), 0, 0), 'arm.L': (22 * S(ph), 0, 4), 'arm.R': (-22 * S(ph), 0, -4),
            'fore.L': (-12, 0, 0), 'fore.R': (-12, 0, 0), 'hips': (3, 0, 3 * S(ph)), 'head': (-2, 0, -2 * S(ph)),
            'root_loc': (0, 0, 0.02 * abs(S(ph)))}


def idle(f, L=96):
    ph = TAU * f / L
    return {'hips': (1.2 * S(ph * 2), 0, 0), 'head': (2 * S(ph * 2 + 0.5), 0, 10 * S(ph)), 'arm.L': (2 * S(ph * 2), 0, 3),
            'arm.R': (2 * S(ph * 2 + 1), 0, -3), 'fore.L': (-6, 0, 0), 'fore.R': (-6, 0, 0), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0),
            'root_loc': (0, 0, 0.004 * S(ph * 2))}


def happy(f):
    """wave with the right arm (viewer's left), little hops"""
    ph = TAU * f / 16
    up = EASE(f / 6)
    return {'arm.R': (-8 * up, 100 * up, 0), 'fore.R': (0, (55 + 22 * S(ph)) * up, 0),   # elbow out, hand up beside the head 'arm.L': (0, 0, 10), 'fore.L': (-20, 0, 0),
            'hips': (0, 0, 4 * S(ph / 2)), 'head': (-6 * up, 0, 6 * S(ph / 2)), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0),
            'root_loc': (0, 0, 0.03 * abs(S(ph / 2)) * up)}


def bored(f):
    """slumped, hands at the hips, head tipped, tapping one foot"""
    k = EASE(f / 8)
    tap = max(0.0, S(TAU * f / 12))
    return {'hips': (3 * k, 0, 0), 'head': (6 * k, 6 * k, 0), 'arm.L': (8 * k, -12 * k, 0), 'arm.R': (8 * k, 12 * k, 0),
            'fore.L': (-10 * k, -20 * k, 0), 'fore.R': (-10 * k, 20 * k, 0), 'leg.L': (-10 * tap * k, 0, 0), 'leg.R': (0, 0, 0),
            'root_loc': (0, 0, -0.008 * k)}


def angry(f):
    """fist raised and shaken, other fist clenched at the side, stomping"""
    k = EASE(f / 5)
    sh = S(TAU * f / 6)
    st = max(0.0, S(TAU * f / 20))
    return {'arm.R': (-110 * k, 25 * k, 0), 'fore.R': (-50 * k + 14 * sh * k, 0, 0), 'arm.L': (-6 * k, -10 * k, 0),
            'fore.L': (-60 * k, 0, 0), 'hips': (-4 * k, 0, 4 * sh * k), 'head': (-8 * k + 3 * sh * k, 0, 0),
            'leg.L': (-14 * st * k, 0, 0), 'leg.R': (0, 0, 0), 'root_loc': (0, 0, 0.01 * st * k)}


def eat(f):
    """sitting-style eating: hand to mouth, chew nods (used while the patience bar is paused)"""
    ph = TAU * f / 24
    lift = 0.5 + 0.5 * S(ph)
    return {'arm.R': (-50 - 20 * lift, 0, 0), 'fore.R': (-70 - 30 * lift, 0, 0), 'arm.L': (-30, 0, 0), 'fore.L': (-60, 0, 0),
            'head': (4 * S(ph * 2), 0, 0), 'hips': (-3, 0, 0), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0), 'root_loc': (0, 0, 0)}


def moods(f):
    """stand showcase: happy 0-40, bored 40-80, angry 80-120, settle back 120-132"""
    if f < 40:
        r = happy(f)
    elif f < 80:
        r = bored(f - 40)
    elif f < 120:
        r = angry(f - 80)
    else:
        a = angry(40)
        u = EASE((f - 120) / 12)
        b = idle(0)
        r = {}
        for key in set(a) | set(b):
            va, vb = a.get(key, (0, 0, 0)), b.get(key, (0, 0, 0))
            r[key] = tuple(va[i] + (vb[i] - va[i]) * u for i in range(3))
    return r


def mood_face(f):
    return 'H' if f < 40 else 'B' if f < 80 else 'A' if f < 124 else 'N'


def clips(extra=None):
    """extra(clip_name, f, pose) -> pose  lets a character add tail / ear / bag motion to every clip"""
    ex = extra or (lambda n, f, r: r)
    return {'Idle': (96, lambda f: ex('Idle', f, idle(f))), 'Walk': (24, lambda f: ex('Walk', f, walk(f))),
            'Happy': (32, lambda f: ex('Happy', f, happy(f))), 'Bored': (48, lambda f: ex('Bored', f, bored(f))),
            'Angry': (30, lambda f: ex('Angry', f, angry(f))), 'Eat': (48, lambda f: ex('Eat', f, eat(f))),
            'Moods': (132, lambda f: ex('Moods', f, moods(f)))}


SCALES = {'Idle': lambda f: show('N'), 'Walk': lambda f: show('N'), 'Happy': lambda f: show('H'), 'Bored': lambda f: show('B'),
          'Angry': lambda f: show('A'), 'Eat': lambda f: show('H'), 'Moods': lambda f: show(mood_face(f))}

PREVIEW = dict(target=(0, 0, 0.5), ortho=1.25, pitch=8, yaw=-30, shots=[('Moods', 20), ('Moods', 60), ('Moods', 96)], loop='Walk')
