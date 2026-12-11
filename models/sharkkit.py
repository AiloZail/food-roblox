# Shared builder for sharks (blacktip, whale shark). Units metres, Z up, head at -Y. Same bone names as fishkit
# (body, tail1, tail2, pec.L/R) so fishkit.swim / fishkit.dart drive them.
import math
S, TAU = math.sin, math.tau


def bones(P):
    zc = P['zc']
    py, pw = P['pec'][0], P['pecx']
    return [('root', (0, 0, 0), (0, 0, 0.2), None),
            ('body', (0, -0.05, zc), (0, -0.25, zc), 'root'),
            ('tail1', (0, P['t1'], zc), (0, P['t2'], zc), 'body'),
            ('tail2', (0, P['t2'], zc), (0, P['t2'] + 0.2, zc), 'tail1'),
            ('pec.L', (pw, py, zc - 0.03), (pw + 0.1, py, zc - 0.03), 'body'),
            ('pec.R', (-pw, py, zc - 0.03), (-pw - 0.1, py, zc - 0.03), 'body')]


def bone_at(P, y):
    return 'body' if y < P['t1'] else 'tail1' if y < P['t2'] else 'tail2'


def sections(P):
    out = []
    for (ya, ha), (yb, hb) in zip(P['prof'], P['prof'][1:]):
        h = (ha + hb) / 2 + 0.25 * abs(ha - hb)
        out.append((ya, yb, h, h * P.get('wk_at', lambda y: P['wk'])((ya + yb) / 2), bone_at(P, (ya + yb) / 2)))
    return out


def sec(P, y):
    s = sections(P)
    return next((x for x in s if x[0] <= y < x[1]), s[-1])


def fin(K, ys, z0, H, rows, k, tip, b, up=1, t=0.012, sweep=0.5):
    """stepped triangular fin: base ys=(y0, y1) at height z0, height H, leading edge sweeps back by `sweep` of the base"""
    y0, y1 = ys
    L = y1 - y0
    for i in range(rows):
        f0, f1 = i / rows, (i + 1) / rows
        a = y0 + L * sweep * f1
        e = y1 - L * (1 - sweep) * f1 * 0.9 + L * 0.15 * f1
        if e - a < 0.012:
            e = a + 0.012
        za, zb = z0 + up * H * f0, z0 + up * H * f1
        K.span(a, e, -t, t, min(za, zb), max(za, zb), tip if (tip and i >= rows - max(1, rows // 4)) else k, b)


def build(K, P):
    span, zc = K.span, P['zc']
    for ya, yb, h, w, b in sections(P):
        span(ya, yb, -w, w, zc - h, zc - 0.25 * h, P['belly'], b)
        span(ya, yb, -w, w, zc - 0.25 * h, zc + 0.5 * h, P['side'], b)
        span(ya, yb, -0.75 * w, 0.75 * w, zc + 0.5 * h, zc + h, P['back'], b)
    hat = lambda y: sec(P, y)[2]
    wid = lambda y: sec(P, y)[3]
    # dorsal fins
    for ys, H, rows in P['dorsals']:
        fin(K, ys, zc + hat(ys[0]) - 0.01, H, rows, P['fin'], P.get('tip'), bone_at(P, ys[0]))
    # anal + pelvic fins (small, below)
    for ys, H, rows in P.get('lows', []):
        fin(K, ys, zc - hat(ys[0]) + 0.01, H, rows, P['fin'], None, bone_at(P, ys[0]), up=-1)
    # caudal: tall swept upper lobe with a forked trailing edge, shorter lower lobe (heterocercal)
    y0 = P['prof'][-1][0]
    L, Hu, Hl = P['caudal']
    n = 8
    for i in range(n):
        u0, u1 = i / n, (i + 1) / n
        a, e = y0 + L * u0, y0 + L * u1
        top = zc + 0.02 + Hu * u1
        bot = zc - 0.02 if u0 < 0.55 else zc - 0.02 + (Hu - 0.06) * ((u0 - 0.55) / 0.45) ** 1.3   # thick lobe, sharp tip
        span(a, e, -0.014, 0.014, bot, top, P['fin'] if i < n - 2 else P.get('tip') or P['fin'], 'tail2')
        if u1 <= 0.625:
            span(a, e, -0.014, 0.014, zc - 0.02 - Hl * u1 / 0.625, zc - 0.02 - (0.0 if u0 < 0.25 else Hl * (u0 - 0.25) / 0.375 * 0.8),
                 P['fin'] if u1 < 0.5 else P.get('tip') or P['fin'], 'tail2')
    # pectorals: wide horizontal plates sweeping back + down, own bones
    py, span_, chord = P['pec']
    for sx, s in ((1, 'L'), (-1, 'R')):
        x0 = P['pecx']
        for i in range(4):
            f = i / 4
            a = py + chord * 0.4 * f
            span(a, a + chord * (1 - 0.6 * f), (x0 + span_ * f) * sx, (x0 + span_ * (f + 0.25)) * sx,
                 zc - 0.06 - 0.03 * f - 0.012, zc - 0.06 - 0.03 * f + 0.012, P['fin'] if i < 3 else P.get('tip') or P['fin'], f'pec.{s}')
    # eyes, gill slits, mouth, nostrils
    ey, ez = P['eye']
    w = wid(ey)
    for sx in (1, -1):
        span(ey - 0.016, ey + 0.016, w * sx, (w + 0.008) * sx, zc + ez - 0.014, zc + ez + 0.014, 'EY', 'body')
        span(ey - 0.012, ey - 0.004, (w + 0.008) * sx, (w + 0.011) * sx, zc + ez + 0.002, zc + ez + 0.01, 'WH', 'body')
        for gy in P['gills']:
            gw = wid(gy)
            span(gy, gy + 0.008, gw * sx, (gw + 0.006) * sx, zc - 0.5 * hat(gy), zc + 0.25 * hat(gy), 'GS', 'body')


def cruise(f, L=48, amp=0.6):
    ph = TAU * f / L
    return {'body': (0, 0, 3 * amp * S(ph)), 'tail1': (0, 0, -10 * amp * S(ph - 0.9)), 'tail2': (0, 0, -18 * amp * S(ph - 1.8)),
            'pec.L': (0, 4 * S(ph), 0), 'pec.R': (0, -4 * S(ph), 0), 'root_loc': (0, 0, 0.01 * S(ph * 0.5))}
