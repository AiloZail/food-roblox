# Shared helpers for the back-garden plants (F-garden.jpeg): leaves, stems, flower spikes, sway clips.
import math, random
S, C, TAU = math.sin, math.cos, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))


def add(a, b, s=1.0):
    return tuple(a[i] + b[i] * s for i in range(3))


def norm(d):
    m = math.sqrt(sum(v * v for v in d)) or 1.0
    return tuple(v / m for v in d)


def leaf(K, base, d, L, w, k, vein, bone, t=0.014):
    """flat leaf from base along d: wide inner half, narrow tip, darker vein on top"""
    d = norm(d)
    mid = add(base, d, L * 0.55)
    tip = add(base, d, L)
    K.limb(base, mid, w, t, k, bone, 0.0)
    K.limb(mid, tip, w * 0.6, t, k, bone, 0.0)
    if vein:
        K.limb(add(base, (0, 0, t * 0.75)), add(tip, (0, 0, t * 0.75)), w * 0.16, t * 0.5, vein, bone, -L * 0.15)


def stem(K, a, c, w, k, bone):
    K.limb(a, c, w, w, k, bone, w * 0.5)


def leaves_along(K, rng, a, c, n, L, w, k, vein, bone, up=0.35, start=0.25, phase=0.0):
    """n leaves in opposite pairs up a stem, each pair turned 90 deg (basil / chili habit)"""
    for i in range(n):
        f = start + (1 - start) * (i // 2) / max(1, (n - 1) // 2)
        p = tuple(a[j] + (c[j] - a[j]) * min(f, 1.0) for j in range(3))
        ang = phase + (i // 2) * math.pi / 2 + (math.pi if i % 2 else 0) + rng.uniform(-0.3, 0.3)
        leaf(K, p, (C(ang), S(ang), up + rng.uniform(-0.15, 0.15)), L * rng.uniform(0.85, 1.1), w, k, vein, bone)


def spike(K, top, h, n, k1, k2, bone):
    """flower spike: stacked little crosses, smaller towards the top (holy basil)"""
    for i in range(n):
        z = top[2] + i * h / n
        s = 0.016 * (1 - 0.45 * i / n)
        kk = k1 if i % 2 == 0 else k2
        K.span(top[1] - s, top[1] + s, top[0] - s * 0.45, top[0] + s * 0.45, z, z + h / n * 0.8, kk, bone)
        K.span(top[1] - s * 0.45, top[1] + s * 0.45, top[0] - s, top[0] + s, z + h / n * 0.1, z + h / n * 0.7, kk, bone)


def sway(f, L, bones, amp=3.0, lag=0.8):
    ph = TAU * f / L
    return {b: (amp * S(ph - lag * i), amp * 0.6 * S(ph * 0.5 + 1.3 - lag * i), 0) for i, b in enumerate(bones)}


def shake(f, bones, amp=9.0):   # rustled by hand: quick wobble that dies away
    k = 1 - EASE(f / 24)
    return {b: (amp * k * S(f * 1.6 + i), amp * k * S(f * 1.2 + i * 2), 0) for i, b in enumerate(bones)}
