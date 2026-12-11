# Adds per-bone scale keys to an exported <Name>Clips.luau (ModelAnimator reads k[3]; the critter exporter writes rotation
# + root translation only). The creature file declares SCALES = {'Clip': fn(frame) -> {bone: s}}; other bones stay 1.
# Also: a GLASS = {'GL', ...} set in the creature file marks palette keys as see-through glass in <Name>Data.luau (ModelBuild reads
# data.Glass). Usage: py clipscale.py <creature.py>  (run after run.ps1 export, before copying the Luau into src)
import importlib.util, os, re, sys
src = os.path.abspath(sys.argv[1])
spec = importlib.util.spec_from_file_location('c', src); C = importlib.util.module_from_spec(spec); spec.loader.exec_module(C)
path = os.path.join(os.path.dirname(src), 'out', C.NAME, C.NAME + 'Clips.luau')
lines = open(path, encoding='utf8').read().split('\n')
bm = next(re.search(r'Bones = \{(.*)\}', ln) for ln in lines if re.search(r'Bones = \{(.*)\}', ln))
bones = re.findall(r'"([^"]+)"', bm.group(1))   # the exporter's order (tree order), NOT C.BONES order
assert sorted(bones) == sorted(b[0] for b in C.BONES), 'bone list mismatch'
clip, out = None, []
for ln in lines:
    m = re.match(r'\s*(\w+) = \{ Length', ln)
    if m:
        clip = m.group(1)
    k = re.match(r'(\s*)\{(\d+),(\{[^}]*\})\}(,?)\s*$', ln)
    if k and clip in getattr(C, 'SCALES', {}):
        sc = C.SCALES[clip](int(k.group(2)))
        vals = ','.join(f'{sc.get(b, 1):.3f},{sc.get(b, 1):.3f},{sc.get(b, 1):.3f}' for b in bones)
        ln = f'{k.group(1)}{{{k.group(2)},{k.group(3)},{{{vals}}}}}{k.group(4)}'
    out.append(ln)
open(path, 'w', encoding='utf8').write('\n'.join(out))
n = sum(1 for ln in out if ln.count('{') >= 3 and '},{' in ln)
print('CLIPSCALE', C.NAME, n, 'keys with scale')
if getattr(C, 'GLASS', None):
    dp = os.path.join(os.path.dirname(src), 'out', C.NAME, C.NAME + 'Data.luau')
    d = open(dp, encoding='utf8').read()
    if 'Glass = {' not in d:
        glass = 'Glass = { ' + ', '.join(f'{k} = true' for k in sorted(C.GLASS)) + ' },'
        d = d.replace('Glow = {', glass + chr(10) + chr(9) + 'Glow = {', 1)
        open(dp, 'w', encoding='utf8').write(d)
    print('GLASS', C.NAME, sorted(C.GLASS))
if getattr(C, 'NOSTUD', None):   # smooth (unstudded) palette keys; replaces ModelBuild's DEFAULT_NOSTUD, so keep its keys too
    dp = os.path.join(os.path.dirname(src), 'out', C.NAME, C.NAME + 'Data.luau')
    d = open(dp, encoding='utf8').read()
    if 'NoStud = {' not in d:
        keys = sorted(set(C.NOSTUD) | {'EY', 'IR', 'WH', 'SH', 'PU'})
        d = d.replace('Glow = {', 'NoStud = { ' + ', '.join(f'{k} = true' for k in keys) + ' },' + chr(10) + chr(9) + 'Glow = {', 1)
        open(dp, 'w', encoding='utf8').write(d)
    print('NOSTUD', C.NAME, len(C.NOSTUD))
if getattr(C, 'COLLIDE', None) is not None and hasattr(C, 'build'):   # build() appends rail/post/step colliders: run it on a stub
    C.build(type('Stub', (), {'span': lambda *a: None, 'limb': lambda *a: None})())
if getattr(C, 'COLLIDE', None):   # invisible collision boxes (y0,y1,x0,x1,z0,z1 metres) -> Data.Collide {centre, size} in studs
    dp = os.path.join(os.path.dirname(src), 'out', C.NAME, C.NAME + 'Data.luau')
    d = open(dp, encoding='utf8').read()
    S_ = C.STUDS
    v = lambda a, b, c: f'Vector3.new({a:.3f}, {b:.3f}, {c:.3f})'
    rows = [f'{{ {v(-(x0 + x1) / 2 * S_, (z0 + z1) / 2 * S_, (y0 + y1) / 2 * S_)}, {v((x1 - x0) * S_, (z1 - z0) * S_, (y1 - y0) * S_)} }},'
            for y0, y1, x0, x1, z0, z1 in C.COLLIDE]   # Blender (x, y, z) -> Roblox (-x, z, y), as the exporter does
    if 'Collide = {' not in d:
        d = d.replace('Glow = {', 'Collide = {' + chr(10) + chr(9) * 2 + (chr(10) + chr(9) * 2).join(rows) + chr(10) + chr(9) + '},' + chr(10) + chr(9) + 'Glow = {', 1)
        open(dp, 'w', encoding='utf8').write(d)
    print('COLLIDE', C.NAME, len(rows), 'boxes')
