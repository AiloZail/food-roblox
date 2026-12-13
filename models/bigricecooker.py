# หม้อหุงข้าวใหญ่ (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 3). Same build as the starter
# rice cooker (open lid onto the inner pot and rice), scaled 1.5x: a commercial cooker that serves many plates.
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from ricecooker import *   # noqa: F401,F403  (BONES, PALETTE, build, CLIPS, PREVIEW)

NAME = 'BigRiceCooker'
STUDS = 6.75  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 4.5:1.5 x the starter cooker at ~3 studs per real metre (0.45 x 0.51 x 0.4 m)
