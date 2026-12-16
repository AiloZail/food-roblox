# ที่วางจานสกปรก (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.spec('DirtyRack', {**W.BAMBOO, **W.TIN}, W.rack, 1.4, 5.4))
