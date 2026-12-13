# จับภาพในเกมจริง (ขั้น 5 ของวงจร)

ภาพนิ่งก่อนเสมอ (ถูกกว่า) คลิปเฉพาะตอนคำถามคือเรื่องการเคลื่อนไหว/จังหวะ

## เตรียม (execute_luau, Client, ระหว่าง Play)
- MCP plugin รีเซ็ตกล้องทุกครั้งที่เรียก execute_luau → ล็อกกล้องด้วย
  `RunService:BindToRenderStep("ztestcam", Enum.RenderPriority.Camera.Value + 5, fn)` ตั้ง `CameraType = Scriptable`
- คำนวณตำแหน่งกล้องครั้งเดียวจาก `hrp.CFrame` ตอนเริ่ม (กล้องโลกนิ่ง) หรือทุกเฟรม (ตามตัว) แล้วแต่ต้องการ
- มุมโชว์ 3/4 หน้า: `hrp.CFrame:PointToWorldSpace(Vector3.new(4.5, 1.8, -6.5))` มองที่ `(0.8, 1.8, 0)`
- มุมเล่นเกม: กล้องปกติของ Roblox (ไม่ bind) หรือข้ามไหล่ `(5, 3, 6)` มอง `(-1, 2.5, -8)`
- ถ้าต้องให้ตัวละครนิ่ง: `hrp.Anchored = true` (ถ้าระบบหันตัวตามเมาส์ และกำลังทดสอบคลิกจริง อย่า anchor)
- อย่าเรียก `task.wait` ยาวๆ ใน chunk หลัก ใช้ `task.spawn` ลำดับเหตุการณ์ แล้วคืนค่าทันที
- กดจริงแทนการเรียกฟังก์ชัน: `user_mouse_input` (moveTo, mouseButtonClick, wait) / `user_keyboard_input`
  ตำแหน่งเมาส์อิงขนาด viewport (`workspace.CurrentCamera.ViewportSize`)

## อัดคลิป
`video_capture` start → สั่งเหตุการณ์ → (ถ้าเหตุการณ์ไม่ได้ผูกกับ user_mouse_input ที่ block อยู่แล้ว) PowerShell `Start-Sleep N`
→ `video_capture` stop → คัดลอก mp4 จาก path ที่ได้ไปไว้ในโฟลเดอร์คลิปของโปรเจกต์ `<ส่วน>/clips/<ชื่อ>_vN.mp4` (เก็บทุกเวอร์ชันไว้เทียบ)

## contact sheet (GPU)
```powershell
.claude/skills/wizard-design/scripts/sheet.ps1 -Clip art\staffs\clips\x_v1.mp4 -Start 0.5 -Dur 2.4 -Fps 10 -Cols 8 -Crop 0.6
```
- อ่าน sheet ครั้งเดียวที่ขนาดพอดี (ภาพใหญ่กินบริบททุกการเรียกต่อจากนั้น) · crop เฉพาะจุดที่สงสัย
- ถ้าคำถามตอบเป็นตัวเลขได้ (มุม ตำแหน่ง ทะลุไหม) ให้วัดด้วย execute_luau แทนการดูภาพ

## ส่งผู้ใช้
`SendUserFile` (display render) พร้อม caption บรรทัดเดียวว่าคลิปนี้ดูอะไร เปลี่ยนอะไรจากรอบก่อน
หยุด Play เมื่อเสร็จ (`start_stop_play false`) แล้วเช็ก `get_studio_state` ว่ากลับ Edit ก่อนแก้ของใน Edit
