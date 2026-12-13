# Shared helpers for the land set (refs/land/M N P T O2): palm trunks, fronds, coconuts, leaf clumps and wind clips.
# Runs inside Blender (studlib.py imports the model file), so mathutils is available. Units metres, Z up, front -Y.
# Trees never get a sand base plate: in the game they stand on the beach Terrain.
import math
from mathutils import Matrix, Vector
S, C, TAU = math.sin, math.cos, math.tau


def frame_of(a, b, roll=0.0):
    """rotation whose local x runs a->b, local y lies level (perpendicular), turned `roll` degrees about x"""
    x = (Vector(b) - Vector(a)).normalized()
    up = Vector((0, 0, 1)) if abs(x.z) < 0.97 else Vector((1, 0, 0))
    y = up.cross(x).normalized()
    z = x.cross(y)
    r = math.radians(roll)
    y2 = y * C(r) + z * S(r)
    return Matrix((x, y2, x.cross(y2))).transposed(), y, z


def plate(K, a, b, w, t, k, bone, roll=0.0, extend=0.0):
    """flat plate from a to b, w wide, t thick (a LEGO plate seen as a leaf segment)"""
    a, b = Vector(a), Vector(b)
    R, _, _ = frame_of(a, b, roll)
    K.box((a + b) / 2, ((b - a).length + extend, w, t), k, bone, R=R)


def frond(K, base, yaw, pitches, lens, widths, keys, bone, t=0.08, rib=None):
    """palm frond as LEGO plates stepping outward from base along yaw (degrees). Segment i is lens[i] long, tilted
    pitches[i] degrees down (negative = rising), widths[i] wide. Each segment is a centre plate plus two narrower edge
    plates one plate-step lower (stepped, rounded cross-section like the ref). rib: darker strip along the top."""
    d = Vector((C(math.radians(yaw)), S(math.radians(yaw)), 0))
    p = Vector(base)
    pts = [p.copy()]
    for i, (pd, ln) in enumerate(zip(pitches, lens)):
        a = math.radians(pd)
        q = p + d * (ln * C(a)) - Vector((0, 0, ln * S(a)))
        w = widths[min(i, len(widths) - 1)]
        k = keys[i % len(keys)]
        plate(K, p, q, w * 0.56, t, k, bone, extend=0.05)
        R, y, z = frame_of(p, q)
        ke = keys[(i + 1) % len(keys)]
        for sg in (1, -1):   # edge plates: outboard, one step lower, a bit shorter
            off = y * sg * (w * 0.28 + w * 0.11) - z * (t * 0.55)
            u = (q - p) * 0.08
            plate(K, p + u + off, q - u + off, w * 0.22, t, ke, bone)
        if rib:
            off = z * (t * 0.5 + 0.004)
            plate(K, p + off, q + off, w * 0.12, 0.014, rib, bone)
        pts.append(q)
        p = q
    return pts


def trunk(K, pts, w0, w1, keys, band, bone_of, flare=None):
    """palm trunk through pts (list of xyz): one box per segment tapering w0 -> w1, a darker ring band at every joint.
    bone_of(i) gives the bone of segment i. flare: (width, height, key) root block at the foot."""
    n = len(pts) - 1
    for i in range(n):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        w = w0 + (w1 - w0) * i / max(1, n - 1)
        R, _, _ = frame_of(a, b)
        K.box((a + b) / 2, ((b - a).length + 0.02, w, w), keys[i % len(keys)], bone_of(i), R=R)
        if i:   # ring band: wider, short, darker
            e = (b - a).normalized() * 0.04
            K.box(a + e, (0.08, w + 0.05, w + 0.05), band, bone_of(i), R=R)
    if flare:
        fw, fh, fk = flare
        p = Vector(pts[0])
        K.span(p.y - fw / 2, p.y + fw / 2, p.x - fw / 2, p.x + fw / 2, p.z - 0.1, p.z + fh, fk, bone_of(0))
        for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):   # root toes
            cx, cy = p.x + sx * (fw / 2 + 0.07), p.y + sy * (fw / 2 + 0.07)
            hx, hy = (0.08, 0.14) if sx else (0.14, 0.08)
            K.span(cy - hy, cy + hy, cx - hx, cx + hx, p.z - 0.1, p.z + fh * 0.45, fk, bone_of(0))


def curve(p0, p1, p2, n):
    """quadratic bezier p0 -> p2 bent toward p1, n segments (n + 1 points)"""
    out = []
    for i in range(n + 1):
        u = i / n
        out.append(tuple((1 - u) ** 2 * p0[j] + 2 * (1 - u) * u * p1[j] + u * u * p2[j] for j in range(3)))
    return out


def nut(K, c, s, k, k2, bone):
    """coconut as a rounded brick: a body block, two narrower caps, a dark eye patch underneath"""
    x, y, z = c
    h = s * 0.42
    K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - h, z + h, k, bone)
    K.span(y - s * 0.36, y + s * 0.36, x - s * 0.36, x + s * 0.36, z + h, z + h + s * 0.12, k, bone)
    K.span(y - s * 0.36, y + s * 0.36, x - s * 0.36, x + s * 0.36, z - h - s * 0.12, z - h, k2, bone)
    K.span(y - s * 0.52, y + s * 0.52, x - s * 0.3, x + s * 0.3, z - h * 0.6, z + h * 0.6, k, bone)
    K.span(y - s * 0.3, y + s * 0.3, x - s * 0.52, x + s * 0.52, z - h * 0.6, z + h * 0.6, k, bone)


def crown(K, top, r, keys, bone):
    """the bud where fronds meet: two stacked blocks, a dark collar below"""
    x, y, z = top
    K.span(y - r, y + r, x - r, x + r, z - 0.16, z + 0.05, keys[0], bone)
    K.span(y - r * 0.72, y + r * 0.72, x - r * 0.72, x + r * 0.72, z + 0.05, z + 0.2, keys[1], bone)
    K.span(y - r * 1.12, y + r * 1.12, x - r * 1.12, x + r * 1.12, z - 0.26, z - 0.16, keys[2], bone)


def wind(f, L, trunk, fronds, amp=1.0, gust=0.0):
    """seamless wind loop (L frames): trunk bones lean and return, fronds flutter with their own phase.
    trunk: [(bone, degrees)], fronds: [(bone, yaw degrees, degrees)]. World-axis degrees for studlib clips."""
    ph = TAU * f / L
    g = 1.0 + gust * max(0.0, S(ph)) ** 2
    pose = {}
    for i, (b, deg) in enumerate(trunk):
        a = deg * amp * g * (0.75 + 0.25 * S(2 * ph + i))
        pose[b] = (a * 0.35 * S(ph + 0.4 * i), a * S(ph - 0.5 * i), 0)
    for j, (b, yaw, deg) in enumerate(fronds):
        y = math.radians(yaw)
        w = deg * amp * g * S(2 * ph + j * 1.7) + deg * 0.4 * amp * S(3 * ph + j)
        # flap about the level axis across the frond (lifts and drops the tip) + a small twist
        pose[b] = (-S(y) * w, C(y) * w, 2.0 * amp * S(ph + j))
    return pose
