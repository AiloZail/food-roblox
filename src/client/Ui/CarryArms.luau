--!strict
-- Another player's arms reaching for what they carry (design/prompts/42-carry-pose.md ✅: the tray as B, the rest as A).
-- IKControls made on this client only, so the hands meet the thing on an avatar of any size and the legs walk as usual.

local Look = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook).Others

local CarryArms = {}

type Arm = { ik: IKControl, target: Attachment, pole: Attachment, weight: number }
export type Arms = { char: Model, arms: { [string]: Arm } } -- by side: Right, Left

function CarryArms.new(char: Model): Arms?
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not (root and hum) then
		return nil
	end
	local out: Arms = { char = char, arms = {} }
	for side, sign in { Right = 1, Left = -1 } do
		local hand, upper =
			char:FindFirstChild(side .. "Hand"), char:FindFirstChild(side .. "UpperArm")
		if not (hand and upper) then
			return nil -- still loading in, or an R6 body: the things are drawn, the arms hang
		end
		local target = Instance.new("Attachment")
		target.Name = side .. "Carry"
		local pole = target:Clone()
		pole.Position = Look.Pole * Vector3.new(sign, 1, 1)
		local ik = Instance.new("IKControl")
		ik.ChainRoot, ik.EndEffector, ik.Target, ik.Pole = upper, hand, target, pole
		ik.Type = Enum.IKControlType.Transform
		ik.SmoothTime = 0 -- the weight does the easing; the target moves with the body
		ik.Enabled = false
		target.Parent, pole.Parent, ik.Parent = root, root, hum
		out.arms[side] = { ik = ik, target = target, pole = pole, weight = 0 }
	end
	return out
end

--- Every frame. Where each hand goes, in the root part's space; nil lets that arm swing.
function CarryArms.step(a: Arms, right: CFrame?, left: CFrame?, dt: number)
	for side, arm in a.arms do
		local at = if side == "Right" then right else left
		arm.weight = math.clamp(arm.weight + (if at then dt else -dt) / Look.ArmSeconds, 0, 1)
		arm.ik.Weight = arm.weight
		arm.ik.Enabled = arm.weight > 0
		if at then
			arm.target.CFrame = at
		end
	end
end

function CarryArms.destroy(a: Arms)
	for _, arm in a.arms do
		arm.ik:Destroy()
		arm.target:Destroy()
		arm.pole:Destroy()
	end
end

return CarryArms
