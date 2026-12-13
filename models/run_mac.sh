#!/bin/zsh
# Build one stud model on macOS: ./run_mac.sh <model.py> [all|render|export]  -> out/<Name>/ (+ sheet.png via post.py)
# Copies <Name>Data.luau / <Name>Clips.luau into src/shared/Models when the mode exports.
set -e
HERE=${0:A:h}
SK=~/.claude/skills/lihfolk-stud-voxel/scripts
BL=${BLENDER_EXE:-/Applications/Blender.app/Contents/MacOS/Blender}
F=${1:A}; MODE=${2:-all}
NAME=$(sed -n "s/^NAME *= *'\([^']*\)'.*/\1/p" $F | head -1)
OUT=$HERE/out/$NAME
"$BL" -b --factory-startup --python $SK/studlib.py -- $F $MODE $OUT 2>&1 | grep -E 'STUD_RESULT|WARNING|Traceback|Error|line [0-9]+' || true
[[ $MODE != export ]] && python3 $SK/post.py $OUT | tail -1
# glass / smooth keys / scale keys / colliders (GLASS NOSTUD SCALES COLLIDE in the model file) -> clipscale.py edits the export
if [[ $MODE != render ]] && grep -qE "^(GLASS|NOSTUD|SCALES|COLLIDE)" $F; then python3 $HERE/clipscale.py $F | grep -v "^CLIPSCALE" || true; fi
if [[ $MODE != render && -f $OUT/${NAME}Data.luau ]]; then cp $OUT/${NAME}Data.luau $OUT/${NAME}Clips.luau $HERE/../src/shared/Models/; (. ~/.rokit/env 2>/dev/null; for _ in 1 2; do stylua $HERE/../src/shared/Models/${NAME}Data.luau $HERE/../src/shared/Models/${NAME}Clips.luau; done); fi
# customers (peoplekit): base clips + waiting acts in two compact modules -> src/shared/Models/<Name>Clips / <Name>Wait
if [[ $MODE != render ]] && grep -q "import peoplekit" $F; then python3 $HERE/clippack.py $F; fi
