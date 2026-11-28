--============================================================================
-- 3_Studio_v12_Attacker.client.luau (Đặt trong StarterPlayerScripts)
-- Mô phỏng các đòn tấn công đặc trưng của bss_anticheat_reference_v12.luau
-- chạy trực tiếp trong Roblox Studio Play Solo (không cần executor ngoài),
-- kèm Bảng điểm Breach/Block trực tiếp trên màn hình.
--============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Events = ReplicatedStorage:WaitForChild("Events")

--// 1. TẠO GIAO DIỆN ĐẤU TRƯỜNG RED-TEAM & BẢNG ĐIỂM
local old = PlayerGui:FindFirstChild("BSSDefenseArenaUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BSSDefenseArenaUI"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(310, 420)
frame.Position = UDim2.new(0, 16, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 28)
title.Position = UDim2.fromOffset(8, 6)
title.BackgroundTransparency = 1
title.Text = "BSS v12 Attack Arena (Studio)"
title.TextColor3 = Color3.fromRGB(255, 210, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local hudLabel = Instance.new("TextLabel")
hudLabel.Size = UDim2.new(1, -16, 0, 62)
hudLabel.Position = UDim2.fromOffset(8, 34)
hudLabel.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
hudLabel.TextColor3 = Color3.fromRGB(220, 230, 240)
hudLabel.Font = Enum.Font.Code
hudLabel.TextSize = 11
hudLabel.TextWrapped = true
hudLabel.TextYAlignment = Enum.TextYAlignment.Top
hudLabel.Text = "BREACH: 0 | BLOCKED: 0\nChờ tấn công..."
hudLabel.Parent = frame
Instance.new("UICorner", hudLabel).CornerRadius = UDim.new(0, 6)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -16, 1, -108)
list.Position = UDim2.fromOffset(8, 102)
list.BackgroundTransparency = 1
list.CanvasSize = UDim2.fromOffset(0, 360)
list.ScrollBarThickness = 4
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

-- Cập nhật bảng điểm từ Server
Events:WaitForChild("ArenaHUDUpdate").OnClientEvent:Connect(function(state)
	local bCount, sCount = 0, 0
	for _, v in pairs(state.Breaches or {}) do bCount += v end
	for _, v in pairs(state.Blocks or {}) do sCount += v end
	hudLabel.Text = string.format("BREACH ❌: %d  |  BLOCKED 🛡️: %d\n%s", bCount, sCount, tostring(state.LastEvent))
end)

local function addBtn(text, color, fn)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 32)
	b.BackgroundColor3 = color or Color3.fromRGB(45, 52, 68)
	b.TextColor3 = Color3.fromRGB(245, 245, 245)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 12
	b.Text = text
	b.Parent = list
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		task.spawn(fn)
	end)
end

local function getHRP()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

--// 2. CÁC VECTOR TẤN CÔNG TỪ BSS V12
local function attackCFrameStep()
	local hrp = getHRP()
	if not hrp then return end
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if os.clock() - t0 > 2.2 or not hrp.Parent then
			conn:Disconnect()
			return
		end
		-- Giống CFrameStep trong v12 (StepSpeed = 54)
		hrp.CFrame = hrp.CFrame + hrp.CFrame.LookVector * (54 * dt)
	end)
end

local function attackNoclipWall()
	local hrp = getHRP()
	local wall = Workspace:FindFirstChild("AntiNoclipTestWall")
	if not hrp or not wall then return end
	-- Đứng trước tường rồi CFrame xuyên thẳng qua tường
	hrp.CFrame = CFrame.new(wall.Position + Vector3.new(0, 0, 10))
	task.wait(0.35)
	for i = 1, 12 do
		hrp.CFrame = hrp.CFrame + Vector3.new(0, 0, -2)
		task.wait(0.05)
	end
end

local function attackParabolicGlider()
	local hrp = getHRP()
	if not hrp then return end
	-- Nâng lên cao và lướt vận tốc rơi -11.5 studs/s như v12 Parabolic Glider
	hrp.CFrame = hrp.CFrame + Vector3.new(0, 26, 0)
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if os.clock() - t0 > 3.2 or not hrp.Parent then
			conn:Disconnect()
			return
		end
		hrp.AssemblyLinearVelocity = Vector3.new(54, -11.5, 0)
	end)
end

local function attackRemoteClaimHive()
	-- Gọi ClaimHive từ xa mà không chạy tới tổ
	Events.ClaimHive:FireServer(1)
	Events.ToyEvent:FireServer("Red Cannon")
end

local function attackFastDigSpam()
	local tc = Events.ToolCollect
	for _ = 1, 20 do
		tc:FireServer()
		task.wait(0.05)
	end
end

local function attackFuzzerV12()
	local payloads = { 0 / 0, math.huge, -math.huge, -99999, string.rep("A", 20000), { a = { b = { c = { d = { e = 1 } } } } } }
	for _, v in ipairs(payloads) do
		Events.PlayerActivesCommand:FireServer(v)
		task.wait(0.06)
	end
end

local function attackTokenReach()
	local hrp = getHRP()
	local tok = Workspace.Collectibles:FindFirstChildWhichIsA("BasePart")
	if not hrp or not tok then return end
	-- Mô phỏng firetouchinterest / kéo token từ xa
	if typeof(firetouchinterest) == "function" then
		firetouchinterest(hrp, tok, 0)
		firetouchinterest(hrp, tok, 1)
	else
		-- Trong Studio: tạm dịch chuyển CFrame chớp nhoáng rồi giật về để test server reach check
		local saved = hrp.CFrame
		hrp.CFrame = tok.CFrame
		RunService.Heartbeat:Wait()
		hrp.CFrame = saved
	end
end

addBtn("1. CFrameStep (54 spd, 2.2s)", nil, attackCFrameStep)
addBtn("2. Noclip Xuyên Tường Đỏ", nil, attackNoclipWall)
addBtn("3. Parabolic Glider (-11.5 Y)", nil, attackParabolicGlider)
addBtn("4. Remote ClaimHive + Cannon", nil, attackRemoteClaimHive)
addBtn("5. FastDig Spam (20x ToolCollect)", nil, attackFastDigSpam)
addBtn("6. Fuzzer v12 (NaN / Inf / 20k str)", nil, attackFuzzerV12)
addBtn("7. Token Reach (Xa > 14 studs)", nil, attackTokenReach)
addBtn("▶ CHẠY FULL SUITE V12", Color3.fromRGB(185, 55, 55), function()
	local suite = {
		attackRemoteClaimHive,
		attackFastDigSpam,
		attackFuzzerV12,
		attackTokenReach,
		attackCFrameStep,
		attackNoclipWall,
		attackParabolicGlider,
	}
	for _, fn in ipairs(suite) do
		fn()
		task.wait(2.5)
	end
end)
