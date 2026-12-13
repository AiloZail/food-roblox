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


# ---------- waiting variety (design/refs/customers/moods-*.jpg, approved 2026-12-13 "ผ่านทั้งหมด") ----------
# Each mood has a rest clip and four acts; CustomerController picks acts at random (Config CustomerLook.MoodActs), each
# guest on its own clock and speed. Every act eases in from rest and back out, so a cut between clips never pops.
# Axes (studlib): world degrees (rx, ry, rz) applied X then Y then Z. arm: -X lifts forward, +Y lifts the R arm out to
# the side (-Y for L); fore: -X bends the elbow; head/hips: +X nods forward, Z turns (+ = to the guest's left).


def _rot(axis, ang):
    x, y, z = axis
    n = math.sqrt(x * x + y * y + z * z)
    if n < 1e-9:
        return [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    x, y, z = x / n, y / n, z / n
    c, s_, t = C(ang), S(ang), 1 - C(ang)
    return [[t * x * x + c, t * x * y - s_ * z, t * x * z + s_ * y], [t * x * y + s_ * z, t * y * y + c, t * y * z - s_ * x],
            [t * x * z - s_ * y, t * y * z + s_ * x, t * z * z + c]]


def _swing(v):
    """the shortest rotation that turns a hanging bone (0, 0, -1) to point along v"""
    n = math.sqrt(sum(c * c for c in v))
    v = [c / n for c in v]
    return _rot((v[1], -v[0], 0.0), math.acos(max(-1.0, min(1.0, -v[2]))))


def _euler(m):
    """3x3 -> Blender 'XYZ' euler degrees (R = Rz Ry Rx), the format studlib reads"""
    y = math.asin(max(-1.0, min(1.0, -m[2][0])))
    return (math.degrees(math.atan2(m[2][1], m[2][2])), math.degrees(y), math.degrees(math.atan2(m[1][0], m[0][0])))


def reach(side, elbow, hand):
    """pose one arm so the elbow and hand head for these points. Points are (out, fwd, up) in metres in the hips frame at
    rest: out = away from the body on that arm's own side (negative crosses the body), fwd = toward the front, up = height
    above the feet. Bone lengths stay the rig's; only the directions are used."""
    sx = 1 if side == 'L' else -1
    w = lambda p: (p[0] * sx, -p[1], p[2])
    sh = (SH[0] * sx, 0.0, SH[2])
    e, h = w(elbow), w(hand)
    d1 = [e[i] - sh[i] for i in range(3)]
    d2 = [h[i] - e[i] for i in range(3)]
    ra = _swing(d1)
    local = [sum(ra[j][i] * d2[j] for j in range(3)) for i in range(3)]   # ra^T d2
    return {f'arm.{side}': _euler(ra), f'fore.{side}': _euler(_swing(local))}


def arms(*parts):
    out = {}
    for p in parts:
        out.update(p)
    return out


def _quat(e):
    hx, hy, hz = (math.radians(a) / 2 for a in e)
    cx, sx, cy, sy, cz, sz = C(hx), S(hx), C(hy), S(hy), C(hz), S(hz)
    # q = qz * qy * qx (Blender 'XYZ')
    return (cz * cy * cx + sz * sy * sx, cz * cy * sx - sz * sy * cx, cz * sy * cx + sz * cy * sx, sz * cy * cx - cz * sy * sx)


def _qmat(q):
    w, x, y, z = q
    return [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]


def _slerp(a, b, u):
    qa, qb = _quat(a), _quat(b)
    d = sum(qa[i] * qb[i] for i in range(4))
    if d < 0:
        qb, d = tuple(-c for c in qb), -d
    if d > 0.9995:
        q = [qa[i] + (qb[i] - qa[i]) * u for i in range(4)]
    else:
        th = math.acos(d)
        wa, wb = S((1 - u) * th) / S(th), S(u * th) / S(th)
        q = [wa * qa[i] + wb * qb[i] for i in range(4)]
    n = math.sqrt(sum(c * c for c in q))
    return _euler(_qmat([c / n for c in q]))


def _mix(a, b, u):
    """blend two poses: bone rotations along the shortest arc (big reach() angles would twist through odd poses if
    blended as euler numbers), root_loc straight"""
    out = {}
    for key in set(a) | set(b):
        va, vb = a.get(key, (0, 0, 0)), b.get(key, (0, 0, 0))
        out[key] = (tuple(va[i] + (vb[i] - va[i]) * u for i in range(3)) if key == 'root_loc' else _slerp(va, vb, u))
    return out


def _act(f, L, rest, pose, inn=8, out=8):
    """rest -> pose(f) -> rest over L frames: eases in over `inn` frames, back out over the last `out`"""
    u = EASE(f / inn) * EASE((L - f) / out)
    return _mix(rest(f), pose(f), u)


DOWN = {'L': ((0.21, 0.0, 0.42), (0.21, 0.03, 0.27)), 'R': ((0.21, 0.0, 0.42), (0.21, 0.03, 0.27))}
HIP = ((0.34, 0.02, 0.47), (0.22, -0.01, 0.34))           # hand on the hip, elbow out
FIST = ((0.25, 0.0, 0.43), (0.25, 0.08, 0.3))             # clenched at the side, elbow a little out


def happy_rest(f, L=96):
    """calm sway with a smile (neutral sheet 1)"""
    ph = TAU * f / L
    return arms({'hips': (1, 0, 2.5 * S(ph)), 'head': (-2, 0, 6 * S(ph + 0.6)), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0),
                 'root_loc': (0.008 * S(ph), 0, 0.004 * S(2 * ph))},
                reach('L', (0.22, 0.01 * S(ph), 0.42), (0.22, 0.05, 0.28)), reach('R', (0.22, -0.01 * S(ph), 0.42), (0.22, 0.05, 0.28)))


def happy_look(f, L=96):
    """hand shading the eyes, head and chest turning slowly left then right"""
    def p(f):
        t = S(TAU * f / L * 1.5)
        return arms({'head': (-6, 0, 26 * t), 'hips': (0, 0, 10 * t), 'root_loc': (0, 0, 0.006 * abs(t))},
                    reach('R', (0.34, 0.14, 0.66), (0.08, 0.24, 0.87)), reach('L', *DOWN['L']))
    return _act(f, L, happy_rest, p, 10, 10)


def happy_chat(f, L=72):
    """turned to the side, talking with one hand, little nods and laughs"""
    def p(f):
        ph = TAU * f / 12
        return arms({'hips': (0, 0, -22), 'head': (5 * S(ph), 0, -18), 'root_loc': (0, 0, 0.006 * abs(S(ph / 2)))},
                    reach('L', (0.27, 0.06, 0.43), (0.2 + 0.03 * S(ph / 2), 0.22, 0.48 + 0.05 * S(ph))), reach('R', *DOWN['R']))
    return _act(f, L, happy_rest, p)


def happy_point(f, L=64):
    """points eagerly at the restaurant (straight ahead), other hand on the hip, bouncing on the toes"""
    def p(f):
        ph = TAU * f / 10
        return arms({'hips': (-3, 0, -8), 'head': (-8, 0, -6), 'root_loc': (0, 0, 0.012 * abs(S(ph)))},
                    reach('R', (0.19, 0.14, 0.56), (0.17, 0.3, 0.6 + 0.02 * S(ph))), reach('L', *HIP))
    return _act(f, L, happy_rest, p, 6, 8)


def happy_sway(f, L=96):
    """swaying to the music: hips and shoulders side to side, arms loose and swinging, bobbing on the beat"""
    def p(f):
        ph = TAU * f / 32
        return arms({'hips': (0, 9 * S(ph), 6 * S(ph)), 'head': (0, -12 * S(ph), 0),
                     'root_loc': (0.02 * S(ph), 0, 0.012 * abs(S(2 * ph)))},
                    reach('L', (0.25, 0.03, 0.43), (0.27 + 0.03 * S(ph), 0.14, 0.33)),
                    reach('R', (0.25, 0.03, 0.43), (0.27 - 0.03 * S(ph), 0.14, 0.33)))
    return _act(f, L, happy_rest, p, 10, 10)


def hat_tip(f, L=64):
    """touches the hat brim, relaxed (neutral sheet 2)"""
    def p(f):
        return arms({'head': (4, 0, -6)}, reach('R', (0.34, 0.1, 0.67), (0.17, 0.22, 0.92)), reach('L', *DOWN['L']))
    return _act(f, L, happy_rest, p, 10, 12)


def bored_rest(f, L=96):
    """slumped, slow breathing"""
    ph = TAU * f / L
    return arms({'hips': (4 + 1.5 * S(ph), 0, 0), 'head': (8, 4, 0), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0),
                 'root_loc': (0, 0, -0.01 + 0.004 * S(ph))}, reach('L', *DOWN['L']), reach('R', *DOWN['R']))


def bored_watch(f, L=72):
    """lifts the wrist, stares at the watch, drops the arm with a sigh"""
    def p(f):
        look = EASE((f - 10) / 6) * EASE((54 - f) / 8)
        return arms({'head': (8 + 18 * look, 0, 14 * look), 'hips': (3, 0, 6), 'root_loc': (0, 0, -0.008)},
                    reach('L', (0.29, 0.08, 0.45), (0.1, 0.22, 0.53)), reach('R', *DOWN['R']))
    return _act(f, L, bored_rest, p, 10, 14)


def bored_sigh(f, L=64):
    """shoulders rise on the breath in, then slump hard with the head tipped back"""
    def p(f):
        up = EASE(f / 18) * (1 - EASE((f - 22) / 8))
        down = EASE((f - 22) / 8)
        return arms({'hips': (-4 * up + 9 * down, 0, 0), 'head': (-10 * up - 16 * down, 0, 0),
                     'root_loc': (0, 0, 0.02 * up - 0.02 * down)},
                    reach('L', (0.23, 0.0, 0.42 + 0.02 * up), (0.24, 0.02, 0.27)), reach('R', (0.23, 0.0, 0.42 + 0.02 * up), (0.24, 0.02, 0.27)))
    return _act(f, L, bored_rest, p, 2, 12)


CROSS = (((0.25, 0.08, 0.45), (-0.06, 0.17, 0.48)), ((0.25, 0.1, 0.43), (-0.06, 0.2, 0.45)))   # L on top, R under


def bored_cross(f, L=96):
    """arms folded, weight shifting from one foot to the other"""
    def p(f):
        w = S(TAU * f / 48)
        return arms({'hips': (2, 4 * w, 0), 'head': (6, -5 * w, 8 * w), 'leg.L': (0, -4 * max(0, w), 0),
                     'leg.R': (0, 4 * max(0, -w), 0), 'root_loc': (0.02 * w, 0, -0.004 * abs(w))},
                    reach('L', *CROSS[0]), reach('R', *CROSS[1]))
    return _act(f, L, bored_rest, p, 10, 10)


def bored_yawn(f, L=80):
    """a big yawn, one hand over the mouth, the other arm stretched up high"""
    def p(f):
        k = EASE((f - 4) / 14) * EASE((60 - f) / 12)
        up = reach('R', (0.29, 0.0, 0.7), (0.32, 0.02, 0.86))
        down = reach('R', *DOWN['R'])
        return arms({'head': (-18 * k, 0, 0), 'hips': (-6 * k, 0, 0), 'root_loc': (0, 0, 0.02 * k)},
                    _mix(down, up, k), reach('L', (0.25, 0.12, 0.46), (0.03, 0.24, 0.66)))
    return _act(f, L, bored_rest, p, 8, 12)


def worry(f, L=64):
    """happy turning bored: scratches the side of the head, unsure (neutral sheet 4)"""
    def p(f):
        sc = S(TAU * f / 8)
        return arms({'head': (4, -10, -8), 'hips': (2, 0, 0)},
                    reach('R', (0.37, 0.02, 0.7), (0.21, 0.03, 0.84 + 0.02 * sc)), reach('L', *HIP))
    return _act(f, L, happy_rest, p, 8, 10)


def angry_rest(f, L=32):
    """fists clenched at the sides, huffing"""
    ph = TAU * f / L
    return arms({'hips': (-3, 0, 0), 'head': (-4 + 2 * S(ph), 0, 0), 'leg.L': (0, 0, 0), 'leg.R': (0, 0, 0),
                 'root_loc': (0, 0, 0.006 * abs(S(ph)))}, reach('L', *FIST), reach('R', *FIST))


def angry_fist(f, L=60):
    """fist raised high and shaken, stomping one foot"""
    def p(f):
        sh = S(TAU * f / 6)
        st = max(0.0, S(TAU * f / 20))
        return arms({'hips': (-4, 0, 4 * sh), 'head': (-8 + 3 * sh, 0, 0), 'leg.L': (-14 * st, 0, 0),
                     'root_loc': (0, 0, 0.01 * st)},
                    reach('R', (0.3, 0.06, 0.66), (0.3 + 0.03 * sh, 0.08, 0.82)), reach('L', *FIST))
    return _act(f, L, angry_rest, p, 5, 8)


def angry_stomp(f, L=48):
    """both feet stamping in turn, fists clenched, whole body bouncing"""
    def p(f):
        ph = TAU * f / 16
        l, r = max(0.0, S(ph)), max(0.0, -S(ph))
        return arms({'leg.L': (-28 * l, 0, 0), 'leg.R': (-28 * r, 0, 0), 'hips': (-6, 0, 4 * S(ph)),
                     'head': (-6 + 4 * abs(S(ph)), 0, 0), 'root_loc': (0, 0, 0.025 * (l + r))},
                    reach('L', (0.26, 0.02, 0.43), (0.26, 0.12, 0.33 + 0.03 * l)), reach('R', (0.26, 0.02, 0.43), (0.26, 0.12, 0.33 + 0.03 * r)))
    return _act(f, L, angry_rest, p, 4, 6)


def angry_turn(f, L=80):
    """arms crossed tight, turns half away with the chin up, a huff now and then"""
    def p(f):
        huff = max(0.0, S(TAU * f / 40)) ** 3
        return arms({'hips': (-5, 0, 35), 'head': (-16 - 6 * huff, 0, 20), 'leg.L': (0, 0, 20), 'leg.R': (0, 0, 20),
                     'root_loc': (0, 0, 0.012 * huff)}, reach('L', *CROSS[0]), reach('R', *CROSS[1]))
    return _act(f, L, angry_rest, p, 10, 12)


def angry_point(f, L=56):
    """jabs a finger at the door again and again, leaning in, other hand on the hip"""
    def p(f):
        jab = max(0.0, S(TAU * f / 14)) ** 2
        bent = ((0.25, 0.1, 0.5), (0.2, 0.24, 0.56))
        straight = ((0.19, 0.14, 0.57), (0.17, 0.31, 0.59))
        return arms({'hips': (6 + 4 * jab, 0, -6), 'head': (-10 + 4 * jab, 0, -4), 'leg.R': (-10, 0, 0)},
                    _mix(reach('R', *bent), reach('R', *straight), jab), reach('L', *HIP))
    return _act(f, L, angry_rest, p, 5, 8)


# ---------- greeting when the player takes the group (night-greet step 4, approved sheet
# design/refs/greet/take/wai-sheet.webp, user 2026-12-13 "อนุมัติ แยกตามอารมณ์"): a Thai wai, one clip per mood ----------
# Hands meet under the chin with a small gap between the two fists (never on one plane: no z-fight), small bow.
# WAI_HANDS = (elbow, hand, roll): reach() points, plus a roll of the forearm about its own axis (degrees, mirrored per
# side) that stands the fists upright, palm side to palm side. Tuned with a headless box test of all 8 customers, every
# frame, worst sink <= 0.03 studs (2026-12-13). The chibi arms are short (upper arm and forearm 0.8 studs each against a
# 1.7-stud-wide shirt), so the hands can only meet with the forearms near level; every 4 degrees more lift sinks the
# forearm by the elbow ~0.01 studs deeper into the shirt corner (the old pose, 25 degrees, sank 0.16; the gull's wing
# feather 0.23). Here: 12 degrees, fists 0.04 apart, just under the chin, worst 0.009 studs (forearm by the elbow vs the
# shirt corner). Hands higher sink into the bowed chin (otter / turtle snouts first); elbows further in or back sink the
# forearm into the shirt; without the roll the gull's wing feather sinks 0.17 into its body.
WAI_HANDS = ((0.174, 0.192, 0.481), (-0.186, 0.473, 0.577), -15.5)
# hands on the way down: first open forward and out (clear of the chest), then drop beside the body from outside, so they
# never sweep through the shirt, the skirts (granny, student, gull) or the turtle's bag
WAI_DOWN = (((0.3, 0.25, 0.4), (0.32, 0.4, 0.25)), ((0.3, 0.02, 0.42), (0.33, 0.04, 0.27)))
OUT_ARMS = ((0.27, 0.02, 0.45), (0.33, 0.06, 0.32))       # arms a little out from the body (surprise, landing)
UP_ARMS = ((0.31, 0.02, 0.5), (0.4, 0.05, 0.42))          # arms out and up in the air (hop)


def _keys(f, keys):
    """pose at frame f from [(frame, pose_fn), ...]: eased blend between the two keys around f"""
    if f <= keys[0][0]:
        return keys[0][1](f)
    for (fa, pa), (fb, pb) in zip(keys, keys[1:]):
        if f <= fb:
            return _mix(pa(f), pb(f), EASE((f - fa) / (fb - fa)))
    return keys[-1][1](f)


def greet_happy(f, L=56):
    """taken quickly: notices the player, a happy hop, lands into a wai with a small bow, straightens, hands down"""
    def wreach(side, elbow, hand, roll):
        """reach() plus a roll of the forearm about its own axis (the fist turns, the forearm keeps its direction)"""
        r = reach(side, elbow, hand)
        m, t = _qmat(_quat(r[f'fore.{side}'])), _rot((0, 0, 1), math.radians(roll if side == 'L' else -roll))
        r[f'fore.{side}'] = _euler([[sum(m[i][k] * t[k][j] for k in range(3)) for j in range(3)] for i in range(3)])
        return r
    hands = lambda: arms(wreach('L', *WAI_HANDS), wreach('R', *WAI_HANDS))
    wai = lambda bow, head, z: (lambda f: arms({'hips': (bow, 0, 0), 'head': (head + 1.2 * S(TAU * f / 20), 0, 0),
                                                'root_loc': (0, 0, z)}, hands()))
    notice = lambda f: arms({'hips': (-2, 0, 0), 'head': (-9, 0, 0)}, reach('L', *OUT_ARMS), reach('R', *OUT_ARMS))
    crouch = lambda f: arms({'hips': (5, 0, 0), 'head': (-2, 0, 0), 'root_loc': (0, 0, -0.025)},
                           reach('L', *OUT_ARMS), reach('R', *OUT_ARMS))
    air = lambda f: arms({'hips': (-5, 0, 0), 'head': (-12, 0, 0), 'leg.L': (-10, 0, 0), 'leg.R': (6, 0, 0),
                          'root_loc': (0, 0, 0.11)}, reach('L', *UP_ARMS), reach('R', *UP_ARMS))
    land = lambda f: arms({'hips': (6, 0, 0), 'head': (4, 0, 0), 'root_loc': (0, 0, -0.02)},
                         reach('L', *OUT_ARMS), reach('R', *OUT_ARMS))
    # landing -> wai: hands rise in front and outside first (straight from the landing they swept through the turtle's
    # bag 0.21 and the gull's skirt)
    rise = lambda f: arms({'hips': (8, 0, 0), 'head': (4, 0, 0), 'root_loc': (0, 0, -0.014)},
                         reach('L', (0.3, 0.15, 0.42), (0.3, 0.3, 0.45)), reach('R', (0.3, 0.15, 0.42), (0.3, 0.3, 0.45)))
    down = lambda k: (lambda f: arms({'hips': (0, 0, 0), 'head': (-2, 0, 0)}, reach('L', *k), reach('R', *k)))
    return _keys(f, [(0, happy_rest), (4, notice), (8, crouch), (13, air), (18, land), (20.5, rise), (23, wai(10, 3, -0.008)),
                     (36, wai(11, 4, -0.008)), (42, wai(0, -2, 0)), (47, wai(0, -2, 0)), (50, down(WAI_DOWN[0])),
                     (53, down(WAI_DOWN[1])), (L, happy_rest)])


GREET = {'GreetHappy': (56, greet_happy)}
GREET_FACE = {'GreetHappy': 'H', 'GreetBored': 'B', 'GreetAngry': 'A'}


WAIT = {'HappyRest': (96, happy_rest), 'HappyLook': (96, happy_look), 'HappyChat': (72, happy_chat), 'HappyPoint': (64, happy_point),
        'HappySway': (96, happy_sway), 'HappyHat': (64, hat_tip), 'BoredRest': (96, bored_rest), 'BoredWatch': (72, bored_watch),
        'BoredSigh': (64, bored_sigh), 'BoredCross': (96, bored_cross), 'BoredYawn': (80, bored_yawn), 'Worry': (64, worry),
        'AngryRest': (32, angry_rest), 'AngryFist': (60, angry_fist), 'AngryStomp': (48, angry_stomp), 'AngryTurn': (80, angry_turn),
        'AngryPoint': (56, angry_point)}
WAIT_FACE = {n: ('H' if n.startswith('Happy') else 'B' if n.startswith('Bored') or n == 'Worry' else 'A') for n in WAIT}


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
            'Moods': (132, lambda f: ex('Moods', f, moods(f))),
            **{n: (L, (lambda n, fn: lambda f: ex(n, f, fn(f)))(n, fn)) for n, (L, fn) in WAIT.items()},
            **{n: (L, (lambda n, fn: lambda f: ex(n, f, fn(f)))(n, fn)) for n, (L, fn) in GREET.items()}}


SCALES = {'Idle': lambda f: show('N'), 'Walk': lambda f: show('N'), 'Happy': lambda f: show('H'), 'Bored': lambda f: show('B'),
          'Angry': lambda f: show('A'), 'Eat': lambda f: show('H'), 'Moods': lambda f: show(mood_face(f)),
          **{n: (lambda k: lambda f: show(k))(k) for n, k in WAIT_FACE.items()},
          **{n: (lambda k: lambda f: show(k))(GREET_FACE[n]) for n in GREET}}
# stand / sheet preview: one key frame of every waiting act
WAIT_SHOTS = [(n, L // 2) for n, (L, _) in WAIT.items() if not n.endswith('Rest')]

PREVIEW = dict(target=(0, 0, 0.5), ortho=1.25, pitch=8, yaw=-30, shots=[('Moods', 20), ('Moods', 60), ('Moods', 96)], loop='Walk')
