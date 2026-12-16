# จานกินเสร็จ: ข้าวสวย (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.dirty_spec('LeftRice', W.left_rice))
