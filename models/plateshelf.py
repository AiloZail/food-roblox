# ชั้นจานสะอาด (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.spec('PlateShelf', W.WOOD, W.shelf, 2.0, 6.0))
