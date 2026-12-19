# Coplanar-face scan for an exported <name>.json, AFTER ModelBuild's own anti z-fight push (ported 1:1 from
# src/shared/Models/ModelBuild.luau), with the visibility test of design/mock/zfight_scan.luau. Goal: hits=0.
# py zscan.py models/out/Songthaew/songthaew.json
import json, sys, itertools
PUSH, EPS, MIN, OUT = 0.02, 0.005, 0.02, 0.03


def canon(v):
    r = [round(a * 1e4) / 1e4 + 0.0 for a in v]
    if r[0] < 0 or (r[0] == 0 and (r[1] < 0 or (r[1] == 0 and r[2] < 0))):
        r = [-a + 0.0 for a in r]
    return tuple(r)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


J = json.load(open(sys.argv[1], encoding='utf8'))
boxes = []
for bx in J['boxes']:
    size, pos, xv, yv, zv = bx[2:5], bx[5:8], bx[8:11], bx[11:14], bx[14:17]
    f = sorted([canon(xv), canon(yv), canon(zv)], reverse=True)
    loc = lambda v: [dot(F, v) for F in f]
    ab = [[abs(a) for a in loc(v)] for v in (xv, yv, zv)]
    ext = [ab[0][i] * size[0] + ab[1][i] * size[1] + ab[2][i] * size[2] for i in range(3)]
    lp = loc(pos)
    boxes.append(dict(key=f, lo=[lp[i] - ext[i] / 2 for i in range(3)], hi=[lp[i] + ext[i] / 2 for i in range(3)],
                      plain=len(bx) == 17, k=bx[1]))


def overlap(a, b, axis):
    return all(not (a['hi'][o] <= b['lo'][o] + 1e-3 or b['hi'][o] <= a['lo'][o] + 1e-3) for o in range(3) if o != axis)


for j in range(1, len(boxes)):          # ModelBuild's push
    bj = boxes[j]
    if not bj['plain']:
        continue
    lo, hi = bj['lo'][:], bj['hi'][:]
    for _ in range(6):
        moved = False
        for a in range(3):
            cur = dict(lo=lo, hi=hi)
            fh, fl = [], []
            for i in range(j):
                bi = boxes[i]
                if bi['plain'] and bi['key'] == bj['key'] and overlap(bi, cur, a):
                    fh.append(bi['hi'][a]); fl.append(bi['lo'][a])
            clear = lambda v, faces: all(abs(v - f) >= PUSH - 1e-3 for f in faces)

            def solve(v, faces, out, ok):
                best = None
                for f in faces:
                    for c in (f + out * PUSH, f - out * PUSH):
                        m = c - v
                        if ok(m) and (best is None or abs(m) < abs(best) - 1e-6):
                            best = m
                return best
            th = hi[a] - lo[a]
            if not (clear(hi[a], fh) and clear(lo[a], fl)):
                moved = True
                if th < 4 * PUSH:
                    both = lambda m: clear(hi[a] + m, fh) and clear(lo[a] + m, fl)
                    m = solve(hi[a], fh, 1, both); m2 = solve(lo[a], fl, -1, both)
                    if m is None or (m2 is not None and abs(m2) < abs(m)):
                        m = m2
                    m = m or 0
                    lo[a] += m; hi[a] += m
                else:
                    if not clear(hi[a], fh):
                        hi[a] += solve(hi[a], fh, 1, lambda m: clear(hi[a] + m, fh) and th + m > PUSH) or 0
                    th = hi[a] - lo[a]
                    if not clear(lo[a], fl):
                        lo[a] += solve(lo[a], fl, -1, lambda m: clear(lo[a] + m, fl) and th - m > PUSH) or 0
        if not moved:
            break
    bj['lo'], bj['hi'] = lo, hi

# scan: same orientation group, same-facing faces level within EPS, overlapping > MIN, visible just outside
plain = [b for b in boxes if b['plain']]
hits = []
for b1, b2 in itertools.combinations(range(len(plain)), 2):
    A, C = plain[b1], plain[b2]
    if A['key'] != C['key']:
        continue
    for ax in range(3):
        o = [i for i in range(3) if i != ax]
        lo_o = [max(A['lo'][i], C['lo'][i]) for i in o]; hi_o = [min(A['hi'][i], C['hi'][i]) for i in o]
        if any(h - l <= MIN for l, h in zip(lo_o, hi_o)):
            continue
        for side, sgn in (('hi', 1), ('lo', -1)):
            if abs(A[side][ax] - C[side][ax]) < EPS:
                pt = [0, 0, 0]; pt[ax] = A[side][ax] + sgn * OUT
                pt[o[0]] = (lo_o[0] + hi_o[0]) / 2; pt[o[1]] = (lo_o[1] + hi_o[1]) / 2
                covered = any(all(D['lo'][i] < pt[i] < D['hi'][i] for i in range(3)) for D in plain if D['key'] == A['key'])
                if not covered:
                    hits.append((A['k'], C['k'], 'xyz'[ax] + side, [round(p, 2) for p in pt]))
for h in hits[:30]:
    print(h)
print('hits=%d' % len(hits), 'plain boxes', len(plain), 'of', len(boxes))
