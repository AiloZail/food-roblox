# กองเกลือชื้นบนเขียง (damp salt heap) — ref: design/refs/food/fish-board-items-v2.webp slot 5 (approved 2026-12-15):
# a lumpy fist-sized heap of damp coarse white salt beside the board; it shrinks as the player rubs the crust on.
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')

NAME = 'SaltHeap'
STUDS = 3.0  # same as SaltSnapper
PALETTE = dict(SW='f6f5f0', SG='dcdbd2', SB='e8edf0', SS='ffffff')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('heap', (0, 0, 0), (0, 0, 0.05), 'root')]
PREVIEW = dict(target=(0, 0, 0.03), ortho=0.3, pitch=40, shots=[], loop='Idle')
R, H, V = 0.08, 0.06, 0.014   # radius, height, grain


def build(K):
    rng = random.Random(5)
    n = int(R / V) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x, y) / R
            if r > 1:
                continue
            h = H * (1 - r * r) ** 0.8 * (0.8 + 0.4 * rng.random()) + 0.006
            k = rng.choice(('SW', 'SW', 'SW', 'SG', 'SB'))
            K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, h, k, 'heap')
            if rng.random() < 0.25:   # a loose coarse grain on top
                g = V * 0.4
                K.span(y - g, y + g, x - g, x + g, h, h + g, 'SS', 'heap')


CLIPS = {'Idle': (12, lambda f: {})}
