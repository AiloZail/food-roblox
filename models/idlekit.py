# Idle helpers for the props that used to stand dead still (user 2026-12-12: "every model must have animation", "same
# style as the friend's"). Same vocabulary as the owner's clips: the moving piece gets its own bone, the motion is a small
# story (stool rocks on one edge and settles, cloth lifts in the breeze, a lid rattles on the steam, a loose sign swings).
# Plain math only (no mathutils / bpy) so clipscale.py can import the wrappers.
import math
from contextlib import contextmanager

TAU, S, C = math.tau, math.sin, math.cos
_FUNCS = ('span', 'sym', 'box', 'limb', 'spike', 'wedge', 'cyl', 'ramp', 'stack')


@contextmanager
def part(K, bone, src=('root', 'body')):
    """boxes built inside this block go to `bone` instead of root / body (the builders hard-code 'root')"""
    saved = {}
    for n in _FUNCS:
        f = getattr(K, n, None)
        if f is None:
            continue
        saved[n] = f

        def w(*a, _f=f, **kw):
            a = tuple(bone if (isinstance(x, str) and x in src) else x for x in a)
            if kw.get('bone') in src:
                kw['bone'] = bone
            return _f(*a, **kw)
        setattr(K, n, w)
    try:
        yield
    finally:
        for n, f in saved.items():
            setattr(K, n, f)


def bone(name, head, parent='root', up=0.1):
    return (name, head, (head[0], head[1], head[2] + up), parent)


def wave(f, L, amp, n=1, ph=0.0):
    """loops cleanly: n whole waves per clip"""
    return amp * S(TAU * n * f / L + ph)


def sway(f, L, amp, ph=0.0, axis=0):
    """the friend's sign / lantern sway: a slow swing plus a faster small one"""
    a = wave(f, L, amp, 1, ph) + wave(f, L, amp * 0.4, 3, ph * 2)
    return tuple(a if i == axis else 0 for i in range(3))


def drift(f, L, amp, ph=0.0):
    """slow circular tilt (plate rocking a hair on the table, ice turning in water)"""
    return (wave(f, L, amp, 1, ph), wave(f, L, amp * 0.7, 1, ph + 1.6), 0)


def wobble(t, amp, decay=12.0, period=16.0, span=48):
    """the friend's stool wobble: knocked, rocks on one edge and settles; 0 outside [0, span]"""
    if t < 0 or t > span:
        return 0.0
    return amp * math.exp(-t / decay) * S(TAU * t / period)


def settle(t, amp, dur=60, turns=5.0):
    """the friend's tray settle: a coin-wobble whose tilt precesses round and dies away; (rx, ry)"""
    if t < 0 or t > dur:
        return 0.0, 0.0
    u = t / dur
    a = amp * (1 - u) ** 1.5 * min(t / 4.0, 1.0)   # 4-frame drop-in so the loop has no jump
    ph = TAU * (u * turns + 0.5 * turns * u * u)
    return a * S(ph), a * C(ph)


def rattle(t, amp, n=4, gap=5.0):
    """lid rattled by steam: n quick lifts and drops, each a half sine, last ones smaller; 0 between bursts"""
    if t < 0 or t >= n * gap:
        return 0.0
    i = int(t // gap)
    return amp * (1 - 0.18 * i) * abs(S(math.pi * (t - i * gap) / gap))


def gust(f, L, amp, at=0.25, width=0.35):
    """a gust that comes once a loop: 0 -> amp -> 0 with a little flutter on top"""
    u = (f / L - at) % 1.0
    if u > width:
        return 0.0
    e = S(math.pi * u / width)
    return amp * e * (0.85 + 0.15 * S(TAU * 6 * u / width))


def flicker(f, seed, lo=0.82, hi=1.12):
    """ember / flame scale flicker: three incommensurate waves, loops every 60 frames"""
    v = 0.5 + 0.22 * S(TAU * f / 60 * 3 + seed) + 0.18 * S(TAU * f / 60 * 7 + seed * 2.3) + 0.1 * S(TAU * f / 60 * 11 + seed * 0.7)
    return lo + (hi - lo) * min(max(v, 0.0), 1.0)
