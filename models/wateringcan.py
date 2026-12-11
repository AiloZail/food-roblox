# บัวรดน้ำ (watering can) — ref: F-garden.jpeg bottom-right · green, tall body, arched handle, long spout with a rose head
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

NAME = 'WateringCan'
STUDS = 3.6  # x2 game scale (hand-held): real 0.45 m -> 6 x 0.45 / 0.75 modelled length
PALETTE = dict(C1='4aa84a', C2='3a8a3e', C3='6cc864', CD='2a6a30', IN='1e3a3a', WA='5ab8d8', RH='5cb85a', HO='1e4a24')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('can', (0, -0.14, 0.0), (0, 0.14, 0.0), 'root')]
PREVIEW = dict(target=(0, -0.1, 0.22), ortho=1.0, pitch=18, yaw=-55, shots=[('Pour', 16)], loop='Idle')


def build(K):
    span, limb = K.span, K.limb
    # body: tall box with rounded corners (inset corner columns), base rim, top shoulder, opening with water inside
    span(-0.13, 0.13, -0.11, 0.11, 0.0, 0.34, 'C1', 'can')
    span(-0.11, 0.11, -0.13, -0.11, 0.02, 0.32, 'C2', 'can')
    span(-0.11, 0.11, 0.11, 0.13, 0.02, 0.32, 'C2', 'can')
    span(-0.135, 0.135, -0.115, 0.115, 0.0, 0.025, 'CD', 'can')            # base rim
    span(-0.12, 0.12, -0.1, 0.1, 0.34, 0.37, 'C3', 'can')                  # shoulder
    span(-0.08, 0.08, -0.08, -0.06, 0.37, 0.4, 'C1', 'can')                # opening walls
    span(-0.08, 0.08, 0.06, 0.08, 0.37, 0.4, 'C1', 'can')
    span(-0.08, -0.06, -0.06, 0.06, 0.37, 0.4, 'C1', 'can')
    span(0.06, 0.08, -0.06, 0.06, 0.37, 0.4, 'C1', 'can')
    span(-0.06, 0.06, -0.06, 0.06, 0.37, 0.38, 'WA', 'can')               # water
    for z in (0.09, 0.24):                                                   # pressed ridges round the body
        span(-0.135, 0.135, -0.115, 0.115, z, z + 0.02, 'C2', 'can')
    span(-0.133, -0.13, -0.06, 0.06, 0.12, 0.2, 'C3', 'can')               # front label plate
    # handle: arch from the back of the top over to the back wall
    limb((0, 0.05, 0.38), (0, 0.1, 0.5), 0.04, 0.04, 'C1', 'can', 0.02)
    limb((0, 0.1, 0.5), (0, 0.2, 0.5), 0.04, 0.04, 'C1', 'can', 0.02)
    limb((0, 0.2, 0.5), (0, 0.2, 0.25), 0.04, 0.04, 'C1', 'can', 0.0)
    limb((0, 0.2, 0.25), (0, 0.13, 0.22), 0.04, 0.04, 'C2', 'can', 0.0)
    # spout: from the low front, angled up and forward, ending in the rose head
    a, c = (0, -0.13, 0.08), (0, -0.42, 0.33)
    limb(a, c, 0.045, 0.045, 'C1', 'can', 0.02)
    limb((0, -0.13, 0.1), (0, -0.24, 0.19), 0.06, 0.06, 'C2', 'can', 0.0)   # thicker root of the spout
    d = G.norm((0, -0.29, 0.25))
    rose = G.add(c, d, 0.03)
    limb(c, rose, 0.1, 0.1, 'RH', 'can', 0.0)
    face = G.add(rose, d, 0.004)
    for u in (-0.025, 0.0, 0.025):
        for v in (-0.025, 0.0, 0.025):
            if (u, v) != (0.0, 0.0):
                p = (u, face[1] + v * d[2], face[2] - v * d[1])
                limb(p, G.add(p, d, 0.006), 0.012, 0.012, 'HO', 'can', 0.0)


def idle(f):   # sits and rocks a touch, as if just set down
    return {'can': (1.2 * G.S(G.TAU * f / 48), 0, 0.6 * G.S(G.TAU * f / 96))}


def pour(f):   # tips forward on its front edge to pour, holds, sets back down with a bump
    k = G.EASE(f / 8) * (1 - G.EASE((f - 26) / 8))
    bump = 2.5 * G.S(max(0, f - 34) * 1.4) * (1 - G.EASE((f - 34) / 10)) if f > 34 else 0
    return {'can': (32 * k + bump + 2 * k * G.S(f * 0.9), 0, 0)}


CLIPS = {'Idle': (96, idle), 'Pour': (48, pour)}
