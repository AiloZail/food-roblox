#!/bin/bash
# Windows (Git Bash) twin of run_mac.sh: ./run_win.sh <model.py> [all|render|export] -> out/<Name>/, src/shared/Models
HERE=$(cd "$(dirname "$0")" && pwd -W); SK=$(cygpath -m ~/.claude/skills/lihfolk-stud-voxel/scripts)
F=$(cygpath -m "$(realpath "$1")"); MODE=${2:-all}
NAME=$(sed -n "s/^NAME *= *'\([^']*\)'.*/\1/p" "$F" | head -1); OUT=$HERE/out/$NAME
"${BLENDER_EXE:-D:/Blender/blender.exe}" -b --factory-startup --python "$SK/studlib.py" -- "$F" "$MODE" "$OUT" 2>&1 | grep -E 'STUD_RESULT|WARNING|Traceback|Error|line [0-9]+'
[ "$MODE" != export ] && python "$SK/post.py" "$OUT" | tail -1
if [ "$MODE" != render ]; then
  grep -qE "^(GLASS|NOSTUD|SCALES|COLLIDE|PALETTE, GLOW, NOSTUD|GLOW, NOSTUD)" "$F" && python "$HERE/clipscale.py" "$F" | grep -v "^CLIPSCALE"
  cp "$OUT/${NAME}Data.luau" "$OUT/${NAME}Clips.luau" "$HERE/../src/shared/Models/"
  for _ in 1 2; do stylua "$HERE/../src/shared/Models/${NAME}Data.luau" "$HERE/../src/shared/Models/${NAME}Clips.luau"; done
fi
