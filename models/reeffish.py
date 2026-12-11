# Shared profiles for the small reef display fish (decoration, client-only in the sea). Each fish file picks one and paints it.
import fishkit as F

DEEP = [(-0.30, 0.05), (-0.26, 0.12), (-0.20, 0.19), (-0.10, 0.24), (0.02, 0.25), (0.12, 0.22), (0.20, 0.15), (0.25, 0.08), (0.28, 0.05)]
OVAL = [(-0.30, 0.05), (-0.26, 0.10), (-0.20, 0.14), (-0.10, 0.16), (0.02, 0.16), (0.12, 0.14), (0.20, 0.10), (0.26, 0.07), (0.30, 0.06)]


def deep(**kw):
    P = dict(zc=0.32, prof=DEEP, wk=0.32, t1=0.06, t2=0.22, pecw=0.08, pecy=-0.16, eye=(-0.235, 0.37, 0.02), eyew=0.04,
             caudal=(0.12, 0.12), fork=0.2, dorsal=[(-0.14 + i * 0.04, -0.11 + i * 0.04, 0.06) for i in range(9)],
             anal=[(0.0, 0.20, 0.06)], gill=-0.18, op=0.03, scales=[(-0.6, 'S1'), (-0.1, 'S1'), (0.75, 'S2')], sstep=0.035,
             web=1, pelvic=(-0.14, -0.10), vent=-0.02)
    P.update(kw); P['hat'] = F.hat_from(P['prof'])
    return P


def oval(**kw):
    P = dict(zc=0.26, prof=OVAL, wk=0.5, t1=0.04, t2=0.22, pecw=0.085, pecy=-0.16, eye=(-0.235, 0.29, 0.018), eyew=0.05,
             caudal=(0.12, 0.12), fork=0.0, dorsal=[(-0.14 + i * 0.035, -0.115 + i * 0.035, 0.05) for i in range(5)] + [(0.04, 0.2, 0.07)],
             anal=[(0.06, 0.2, 0.06)], gill=-0.18, op=0.03, scales=[(-0.6, 'S1'), (-0.1, 'S1'), (0.75, 'S2')], sstep=0.035,
             web=1, pelvic=(-0.14, -0.10), vent=0.02)
    P.update(kw); P['hat'] = F.hat_from(P['prof'])
    return P


def band(K, P, y0, y1, k, f0=-1.0, f1=1.0, d=0.012):
    """vertical colour band from y0 to y1 over every section it crosses, body-height fractions f0..f1 (sides + back + belly)"""
    for ya, yb, h, w, b in F.sections(P):
        a, e = max(ya, y0), min(yb, y1)
        if e - a < 0.004:
            continue
        zc = P['zc']
        lo, hi = max(f0, -1.0), min(f1, 1.0)
        for sx in (1, -1):
            if lo < 0.45:
                K.span(a, e, w * sx, (w + d) * sx, zc + max(lo, -1.0) * h, zc + min(hi, 0.45) * h, k, b)
            if hi > 0.45:
                K.span(a, e, 0.75 * w * sx, (0.75 * w + d) * sx, zc + max(lo, 0.45) * h, zc + hi * h, k, b)
        if hi >= 1.0:
            K.span(a, e, -0.75 * w - d, 0.75 * w + d, zc + h, zc + h + d * 0.5, k, b)
        if lo <= -1.0:
            K.span(a, e, -w - d, w + d, zc - h - d * 0.5, zc - h, k, b)
