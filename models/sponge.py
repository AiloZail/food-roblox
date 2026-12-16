# ฟองน้ำ (builder in washkit.py)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import washkit as W
globals().update(W.spec('Sponge', dict(SG='3f8f4a', SY='f4c93a', SO='d09a1c'), W.sponge, 0.2, 1.3, 35, ('SO',)))
