--============================================================================
-- 2_YourDefense_Exercise.server.luau (Đặt trong ServerScriptService)
-- BÀI TẬP PHÒNG THỦ CỦA BẠN:
--   - Để ENABLE_REFERENCE_SOLUTION = false để tự viết code def vào các hàm TODO.
--   - Khi còn lỗ hổng, Attacker (v12) sẽ ghi [BREACH ❌] lên HUD.
--   - Bật ENABLE_REFERENCE_SOLUTION = true nếu muốn xem/test đáp án mẫu chặn full v12.
--============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- ĐỔI THÀNH true ĐỂ XEM ĐÁP ÁN MẪU CHẶN FULL V12
local ENABLE_REFERENCE_SOLUTION = false

-- Chờ 1_ArenaWorld_And_Remotes khởi tạo _G.ArenaAudit
while not _G.ArenaAudit do task.wait(0.05) end
local Audit = _G.ArenaAudit

--// TRẠNG THÁI THEO DÕI MỖI NGƯỜI CHƠI
local Tracker = {} -- [player] = { lastPos, lastCheck, airTime, rateLimits = {}, lastDig = 0 }

Players.PlayerAdded:Connect(function(plr)
	Tracker[plr] = {
		lastPos = nil,
		lastCheck = os.clock(),
		airTime = 0,
		rateLimits = {},
		lastDig = 0,
	}
	plr.CharacterAdded:Connect(function(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if hrp and Tracker[plr] then
			Tracker[plr].lastPos = hrp.Position
			Tracker[plr].lastCheck = os.clock()
			Tracker[plr].airTime = 0
		end
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	Tracker[plr] = nil
end)

--// HÀM HỖ TRỢ KIỂM TRA DỮ LIỆU AN TOÀN
local function isFiniteNumber(v)
	return typeof(v) == "number" and v == v and math.abs(v) < math.huge
end

local function isPayloadSane(v, depth)
	depth = depth or 0
	if depth > 4 then return false, "Nested table quá sâu" end
	local t = typeof(v)
	if t == "number" then
		if not isFiniteNumber(v) then return false, "NaN hoặc Inf" end
		if v < -1000 or v > 100000 then return false, "Số vượt ngưỡng" end
	elseif t == "string" then
		if #v > 128 then return false, "Chuỗi quá dài (" .. #v .. ")" end
	elseif t == "Vector3" then
		if not (isFiniteNumber(v.X) and isFiniteNumber(v.Y) and isFiniteNumber(v.Z)) then
			return false, "Vector3 chứa NaN/Inf"
		end
	elseif t == "table" then
		local count = 0
		for k, val in pairs(v) do
			count += 1
			if count > 20 then return false, "Table quá nhiều key" end
			local ok1, r1 = isPayloadSane(k, depth + 1)
			if not ok1 then return false, r1 end
			local ok2, r2 = isPayloadSane(val, depth + 1)
			if not ok2 then return false, r2 end
		end
	elseif t ~= "boolean" and t ~= "nil" and t ~= "Instance" then
		return false, "Kiểu dữ liệu không hợp lệ: " .. t
	end
	return true, nil
end

--// 1. KIỂM TRA REMOTE & PAYLOAD (Chống Fuzzer, Remote Spam, FastDig, Remote ClaimHive)
Audit.ValidateRemote = function(plr, remoteName, ...)
	local args = { ... }
	local st = Tracker[plr]
	if not st then return false, "No tracker" end

	if not ENABLE_REFERENCE_SOLUTION then
		--====================================================================
		-- TODO 1: VIẾT CODE PHÒNG THỦ REMOTE CỦA BẠN TẠI ĐÂY
		-- Gợi ý: Nếu phát hiện payload NaN/Inf hoặc spam > 15 lần/giây -> return false, "lý do"
		-- Hiện tại đang mở toang để bạn thấy hậu quả bị v12 tấn công!
		--====================================================================
		for _, a in ipairs(args) do
			local ok, reason = isPayloadSane(a)
			if not ok then
				Audit.ReportBreach(plr, "RemoteFuzzer", remoteName .. ": " .. reason)
				return true, nil -- Cho qua để ghi nhận BREACH trong chế độ bài tập
			end
		end
		if remoteName == "ToolCollect" and (os.clock() - st.lastDig) < 0.25 then
			Audit.ReportBreach(plr, "FastDigRemote", "Dig quá nhanh (< 0.25s)")
		end
		st.lastDig = os.clock()
		return true, nil
	end

	--// ĐÁP ÁN MẪU (ENABLE_REFERENCE_SOLUTION = true)
	-- A. Payload Sanity Check
	for _, a in ipairs(args) do
		local ok, reason = isPayloadSane(a)
		if not ok then
			return false, "PayloadFuzzer: " .. reason
		end
	end

	-- B. Rate Limiter theo từng Remote (tối đa 10 req / giây)
	local now = os.clock()
	local rl = st.rateLimits[remoteName]
	if not rl or (now - rl.windowStart) >= 1.0 then
		rl = { windowStart = now, count = 0 }
		st.rateLimits[remoteName] = rl
	end
	rl.count += 1
	if rl.count > 10 then
		return false, string.format("RateLimit %s (%d/s)", remoteName, rl.count)
	end

	-- C. FastDig Cooldown
	if remoteName == "ToolCollect" then
		if (now - st.lastDig) < 0.35 then
			return false, "FastDig Cooldown (< 0.35s)"
		end
		st.lastDig = now
	end

	-- D. Distance Check cho ClaimHive & ToyEvent
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if remoteName == "ClaimHive" then
		local hiveId = args[1]
		local hive = Workspace.Honeycombs:FindFirstChild("Hive" .. tostring(hiveId))
		local pad = hive and hive:FindFirstChild("Platform")
		if not hrp or not pad or (hrp.Position - pad.Position).Magnitude > 22 then
			return false, "ClaimHive từ xa (> 22 studs)"
		end
	elseif remoteName == "ToyEvent" then
		local toyName = tostring(args[1])
		local toy = Workspace.Toys:FindFirstChild(toyName)
		local pad = toy and toy:FindFirstChild("Platform")
		if not hrp or not pad or (hrp.Position - pad.Position).Magnitude > 22 then
			return false, "Kích hoạt Toy từ xa: " .. toyName
		end
	end

	return true, nil
end

--// 2. KIỂM TRA NHẶT TOKEN (Chống firetouchinterest / Reach Hack)
Audit.ValidateToken = function(plr, tokenPart)
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not tokenPart then return false, "Missing HRP" end

	local dist = (hrp.Position - tokenPart.Position).Magnitude
	if not ENABLE_REFERENCE_SOLUTION then
		--====================================================================
		-- TODO 2: KIỂM TRA KHOẢNG CÁCH NHẶT TOKEN (dist > 14 studs)
		--====================================================================
		if dist > 14 then
			Audit.ReportBreach(plr, "TokenReach", string.format("Nhặt xa %.1f studs", dist))
		end
		return true, nil
	end

	if dist > 14 then
		return false, string.format("Reach %.1f > 14 studs", dist)
	end
	return true, nil
end

--// 3. GIÁM SÁT DI CHUYỂN SERVER-SIDE (Chống CFrameStep, Noclip, Glider/Fly)
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for _, plr in ipairs(Players:GetPlayers()) do
		local st = Tracker[plr]
		local char = plr.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (st and hrp and hum and hum.Health > 0) then continue end

		local dt = now - st.lastCheck
		if dt < 0.2 then continue end -- Kiểm tra mỗi 0.2s để giảm nhiễu ping
		st.lastCheck = now

		local currPos = hrp.Position
		if not st.lastPos then
			st.lastPos = currPos
			continue
		end

		local delta = currPos - st.lastPos
		local horizDist = Vector3.new(delta.X, 0, delta.Z).Magnitude
		local horizSpeed = horizDist / dt

		-- Raycast kiểm tra đi xuyên tường (Noclip)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, Workspace.Collectibles }
		local wallHit = nil
		if delta.Magnitude > 1.5 then
			wallHit = Workspace:Raycast(st.lastPos, delta, params)
		end

		-- Đếm thời gian lơ lửng (Glider / Fly)
		local groundHit = Workspace:Raycast(currPos, Vector3.new(0, -6, 0), params)
		if not groundHit then
			st.airTime += dt
		else
			st.airTime = 0
		end

		if not ENABLE_REFERENCE_SOLUTION then
			--================================================================
			-- TODO 3: VIẾT CODE CHẶN SPEED / NOCLIP / FLY + ROLLBACK hrp.CFrame
			-- Gợi ý: Nếu horizSpeed > 32 hoặc wallHit ~= nil hoặc st.airTime > 2.5
			-- thì giật nhân vật về st.lastPos!
			--================================================================
			if horizSpeed > 34 then
				Audit.ReportBreach(plr, "Speed/CFrameStep", string.format("%.1f studs/s", horizSpeed))
			elseif wallHit and wallHit.Instance and wallHit.Instance.CanCollide then
				Audit.ReportBreach(plr, "Noclip", "Xuyên " .. wallHit.Instance.Name)
			elseif st.airTime > 2.8 then
				Audit.ReportBreach(plr, "Glider/Fly", string.format("Lơ lửng %.1fs", st.airTime))
			end
			st.lastPos = currPos
		else
			--// ĐÁP ÁN MẪU: CHẶN & ROLLBACK
			if wallHit and wallHit.Instance and wallHit.Instance.CanCollide then
				Audit.ReportBlock(plr, "Noclip", "Xuyên " .. wallHit.Instance.Name)
				hrp.CFrame = CFrame.new(st.lastPos)
				hrp.AssemblyLinearVelocity = Vector3.zero
			elseif horizSpeed > 34 then
				Audit.ReportBlock(plr, "Speed/CFrameStep", string.format("%.1f studs/s", horizSpeed))
				hrp.CFrame = CFrame.new(st.lastPos)
				hrp.AssemblyLinearVelocity = Vector3.zero
			elseif st.airTime > 2.8 then
				Audit.ReportBlock(plr, "Glider/Fly", string.format("Lơ lửng %.1fs", st.airTime))
				hrp.CFrame = CFrame.new(st.lastPos)
				hrp.AssemblyLinearVelocity = Vector3.zero
				st.airTime = 0
			else
				st.lastPos = currPos
			end
		end
	end
end)
