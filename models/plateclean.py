# จานสะอาดในกอง (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.spec('PlateClean', W.PLATE, W.clean, 0.1, 2.0, 40, W.PLATE))
