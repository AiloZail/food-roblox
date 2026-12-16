# จานกินเสร็จ: ปลาเผาเกลือ (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.dirty_spec('LeftFish', W.left_fish))
