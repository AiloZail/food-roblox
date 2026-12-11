# Shared fish builder for the box-rig fish (snapper, mackerel...). Units metres, Z up, head at -Y.
# Body = stepped sections along Y; each section = belly / side / back spans (back narrower so the side top shows).
# Bones: body (head + front), tail1 (rear body), tail2 (tail base + caudal fin), pec.L / pec.R.
import math
S, TAU = math.sin, math.tau


def bones(P):
    zc = P['zc']
    return [('root', (0, 0, 0), (0, 0, 0.2), None),
            ('body', (0, -0.05, zc), (0, -0.25, zc), 'root'),
            ('tail1', (0, P['t1'], zc), (0, P['t2'], zc), 'body'),
            ('tail2', (0, P['t2'], zc), (0, P['t2'] + 0.2, zc), 'tail1'),
            ('pec.L', (P['pecw'], P['pecy'], zc - 0.03), (P['pecw'], P['pecy'] + 0.1, zc - 0.03), 'body'),
            ('pec.R', (-P['pecw'], P['pecy'], zc - 0.03), (-P['pecw'], P['pecy'] + 0.1, zc - 0.03), 'body')]


def bone_at(P, y):
    return 'body' if y < P['t1'] else 'tail1' if y < P['t2'] else 'tail2'


def build(K, P):
    span = K.span
    zc, prof, wk = P['zc'], P['prof'], P['wk']
    for (ya, ha), (yb, hb) in zip(prof, prof[1:]):
        h = max(ha, hb) if P.get('max', 1) else (ha + hb) / 2
        h = (ha + hb) / 2 + 0.25 * abs(ha - hb)
        w = h * wk
        b = bone_at(P, (ya + yb) / 2)
        span(ya, yb, -w, w, zc - h, zc - 0.3 * h, P['belly'], b)
        span(ya, yb, -w, w, zc - 0.3 * h, zc + 0.45 * h, P['side'], b)
        span(ya, yb, -0.75 * w, 0.75 * w, zc + 0.45 * h, zc + h, P['back'], b)
    # eye + mouth on the head section
    ey, ez, er = P['eye']
    for sx in (1, -1):
        x = P['eyew'] * sx
        span(ey - er, ey + er, x, x + 0.012 * sx, ez - er, ez + er, 'WH', 'body')
        span(ey - er * 0.6, ey + er * 0.6, x + 0.012 * sx, x + 0.02 * sx, ez - er * 0.6, ez + er * 0.6, 'EY', 'body')
        span(ey - er * 0.45, ey - er * 0.15, x + 0.02 * sx, x + 0.024 * sx, ez + er * 0.15, ez + er * 0.45, 'WH', 'body')
    my = prof[0][0]
    span(my - 0.005, my + 0.07, -0.03, 0.03, zc - 0.04, zc - 0.025, 'MO', 'body')
    # caudal fin (thin, forked) on tail2
    y0 = prof[-1][0]
    L, H = P['caudal']
    for i in range(6):
        ya = y0 + i * L / 6; yb = ya + L / 6
        spread = H * (0.35 + 0.65 * i / 5)
        notch = H * 0.5 * max(0, (i - 2) / 3) * P.get('fork', 1)
        span(ya, yb, -0.012, 0.012, zc + notch * 0.15, zc + spread, P['fin'], 'tail2')
        span(ya, yb, -0.012, 0.012, zc - spread, zc - notch * 0.15, P['fin'], 'tail2')
        span(ya, yb, -0.013, 0.013, zc - 0.02, zc + 0.02, P['fin2'], 'tail2') if i < 2 else None
    # dorsal fin: spines along the back (each its own little column)
    for (ya, yb, hgt) in P['dorsal']:
        zb = zc + P['hat'](ya) - 0.01
        span(ya, yb, -0.01, 0.01, zb, zb + hgt, P['fin'], bone_at(P, ya))
        span(ya, ya + 0.012, -0.011, 0.011, zb, zb + hgt * 1.08, P['fin2'], bone_at(P, ya))
    # anal + pelvic fins
    for (ya, yb, hgt) in P['anal']:
        zb = zc - P['hat'](ya) + 0.01
        span(ya, yb, -0.01, 0.01, zb - hgt, zb, P['fin'], bone_at(P, ya))
    # pectoral fins: thin plates angled back, own bones
    for sx, s in ((1, 'L'), (-1, 'R')):
        x = P['pecw'] * sx
        py = P['pecy']
        span(py, py + 0.12, x, x + 0.012 * sx, zc - 0.07, zc - 0.0, P['fin'], f'pec.{s}')
        span(py + 0.04, py + 0.15, x + 0.002 * sx, x + 0.014 * sx, zc - 0.09, zc - 0.05, P['fin'], f'pec.{s}')
    detail(K, P)


def sections(P):
    """(ya, yb, h, w, bone) of each body section, exactly as build() makes them."""
    out = []
    for (ya, ha), (yb, hb) in zip(P['prof'], P['prof'][1:]):
        h = (ha + hb) / 2 + 0.25 * abs(ha - hb)
        out.append((ya, yb, h, h * P['wk'], bone_at(P, (ya + yb) / 2)))
    return out


def detail(K, P):
    """detail level C (user picked C for every model, all 4 sides + underside): gill cover, eye ring,
    nostril, jaw line, lateral line, scale rows, fin rays and webs, pelvic fins, belly seam + vent, keels.
    Each layer stands a different distance proud so no two faces share a plane (flicker)."""
    span, zc, fin, fin2 = K.span, P['zc'], P['fin'], P['fin2']
    secs = sections(P)

    def sec(y):
        return next((s for s in secs if s[0] <= y < s[1]), secs[-1])

    def side(ya, yb, z0, z1, d, k, b, w):
        for sx in (1, -1):
            span(ya, yb, w * sx, (w + d) * sx, z0, z1, k, b)

    # gill cover: lighter cheek plate, dark curved edge
    gy = P['gill']
    ya, yb, h, w, b = sec(gy)
    side(max(ya + 0.003, gy - P.get('op', 0.05)), gy, zc - 0.35 * h, zc + 0.3 * h, 0.005, 'OP', b, w)
    side(gy, gy + 0.012, zc - 0.35 * h, zc + 0.42 * h, 0.012, 'GC', b, w)
    side(gy - 0.025, gy - 0.013, zc - 0.62 * h, zc - 0.35 * h, 0.012, 'GC', b, w)
    # eye: coloured ring + pupil + shine on the body surface (the old eye sits inside the head)
    ey, ez, er = P['eye']
    ws = max(sec(ey - er)[3], sec(ey + er - 1e-4)[3])
    for sx in (1, -1):
        span(ey - er, ey + er, ws * sx, (ws + 0.008) * sx, ez - er, ez + er, 'IR', 'body')
        span(ey - er * 0.6, ey + er * 0.6, (ws + 0.008) * sx, (ws + 0.014) * sx, ez - er * 0.6, ez + er * 0.6, 'EY', 'body')
        span(ey - er * 0.45, ey - er * 0.15, (ws + 0.014) * sx, (ws + 0.017) * sx, ez + er * 0.15, ez + er * 0.45, 'WH', 'body')
    ny = ey - er - 0.02
    side(ny - 0.006, ny + 0.006, ez - 0.006, ez + 0.006, 0.006, 'EY', 'body', sec(ny)[3])
    s0 = secs[0]
    side(s0[0] + 0.003, s0[1] - 0.008, zc - 0.045, zc - 0.037, 0.006, 'MO', 'body', s0[3])
    # lateral line + scale rows (brick offset), gill to tail base, one section at a time so they sit on its face
    step = P.get('sstep', 0.04)
    for ya, yb, h, w, b in secs:
        a, e = max(ya, gy + 0.02), min(yb, P['t2'])
        if e - a < 0.01:
            continue
        zl = zc + 0.22 * h
        side(a, e, zl, zl + 0.01, 0.01, 'LL', b, w)
        sz = min(0.022, 0.12 * h)
        for row, (f, k) in enumerate(P['scales']):
            wf = 0.75 * w if f > 0.45 else w
            z = zc + f * h
            y = a + 0.006 + (row % 2) * step / 2
            while y + sz <= e - 0.004:
                side(y, y + sz, z - sz / 2, z + sz / 2, 0.006, k, b, wf)
                y += step
        # underside: two scale rows on the belly face, either side of the seam
        y = a + 0.006
        while y + sz <= e - 0.004:
            for sx in (1, -1):
                span(y, y + sz, 0.45 * w * sx, (0.45 * w + sz) * sx, zc - h - 0.005, zc - h, P['scales'][0][1], b)
            y += step
    # caudal fin rays: two stepped lines fanning out on each lobe
    y0 = P['prof'][-1][0]
    L, H = P['caudal']
    for i in range(6):
        ya = y0 + i * L / 6
        spread = H * (0.35 + 0.65 * i / 5)
        lo = H * 0.5 * max(0, (i - 2) / 3) * P.get('fork', 1) * 0.15
        for k in (0.45, 0.85):
            zr = lo + k * (spread - lo)
            for sg in (1, -1):
                span(ya, ya + L / 6, -0.016, 0.016, zc + sg * zr - 0.004, zc + sg * zr + 0.004, fin2, 'tail2')
    # dorsal: web between separate spines; rays across the long soft fins
    dors = P['dorsal']
    if P.get('web'):
        for (_, b0, h0), (a1, _, h1) in zip(dors, dors[1:]):
            if a1 - b0 > 0.002:
                zb = zc + P['hat'](b0) - 0.01
                span(b0, a1, -0.006, 0.006, zb, zb + 0.6 * min(h0, h1), fin, bone_at(P, b0))
    for fins, up in ((dors, 1), (P['anal'], -1)):
        for ya, yb, hgt in fins:
            if yb - ya <= 0.05:
                continue
            zb = zc + up * (P['hat'](ya) - 0.01)
            y = ya + 0.02
            while y < yb - 0.01:
                z0, z1 = sorted((zb + up * 0.005, zb + up * hgt * 0.9))
                span(y, y + 0.006, -0.013, 0.013, z0, z1, fin2, bone_at(P, ya))
                y += 0.03
    # pectoral rays
    for sx, s in ((1, 'L'), (-1, 'R')):
        x = P['pecw'] * sx
        for zz in (-0.055, -0.032, -0.012):
            span(P['pecy'] + 0.01, P['pecy'] + 0.115, x + 0.012 * sx, x + 0.016 * sx, zc + zz - 0.003, zc + zz + 0.003, fin2, f'pec.{s}')
    # underside: pelvic fin pair, belly seam, vent
    p0, p1 = P['pelvic']
    zb = zc - sec(p0)[2]
    for sx in (1, -1):
        span(p0, p1, 0.02 * sx, 0.03 * sx, zb - 0.045, zb + 0.004, fin, 'body')
        span(p1 - 0.012, p1, 0.019 * sx, 0.031 * sx, zb - 0.05, zb - 0.03, fin2, 'body')
    vy = P['vent']
    for ya, yb, h, w, b in secs:
        a, e = max(ya, p1), min(yb, vy - 0.012)
        if e - a > 0.005:
            span(a, e, -0.008, 0.008, zc - h - 0.004, zc - h, 'BS', b)
    vs = sec(vy)
    span(vy - 0.012, vy, -0.01, 0.01, zc - vs[2] - 0.006, zc - vs[2], 'MO', vs[4])
    # keels on the tail base (mackerel)
    if P.get('keel'):
        ya, yb, h, w, b = secs[-1]
        for zz in (0.004, -0.012):
            side(ya + 0.005, yb - 0.005, zc + zz, zc + zz + 0.008, 0.012, fin2, b, w)


def mark(K, P, y, f, sy, sz, k, d=0.009):
    """Colour patch (spot, bar, stripe piece) on both flanks at body-height fraction f, clipped to its section."""
    ya, yb, h, w, b = next((s for s in sections(P) if s[0] <= y < s[1]), sections(P)[-1])
    wf = 0.75 * w if f > 0.45 else w
    z = P['zc'] + f * h
    for sx in (1, -1):
        K.span(y, min(y + sy, yb - 0.002), wf * sx, (wf + d) * sx, z - sz / 2, z + sz / 2, k, b)


def hat_from(prof):
    def hat(y):
        for (ya, ha), (yb, hb) in zip(prof, prof[1:]):
            if ya <= y < yb: return (ha + hb) / 2 + 0.25 * abs(ha - hb)
        return prof[-1][1]
    return hat


def swim(f, L=36, amp=1.0, speed=1.0):
    ph = TAU * f / L
    return {'body': (0, 0, 4 * amp * S(ph)), 'tail1': (0, 0, -14 * amp * S(ph - 0.9)), 'tail2': (0, 0, -24 * amp * S(ph - 1.8)),
            'pec.L': (0, 0, 18 + 14 * S(ph * 2)), 'pec.R': (0, 0, -18 - 14 * S(ph * 2)),
            'root_loc': (0, 0, 0.02 * S(ph * 0.5))}


def dart(f):   # startle: C-bend then 3 hard beats, settle
    if f < 6: c = f / 6; return {'body': (0, 0, 22 * c), 'tail1': (0, 0, 35 * c), 'tail2': (0, 0, 40 * c)}
    g = swim(f - 6, L=10, amp=2.2)
    if f > 36: k = max(0, 1 - (f - 36) / 12); g = {b: tuple(v * k for v in r) for b, r in g.items()}
    return g
