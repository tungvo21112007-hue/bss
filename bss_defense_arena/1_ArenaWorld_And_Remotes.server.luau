--============================================================================
-- 1_ArenaWorld_And_Remotes.server.luau (Đặt trong ServerScriptService)
-- Dựng toàn bộ map, vật phẩm, tổ ong, pháo, quái & Remotes khớp 100% với
-- bss_anticheat_reference_v12.luau để bài tập tấn công hoạt động thật.
--============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

--// 1. TẠO REMOTES KHỚP V12
local Events = ReplicatedStorage:FindFirstChild("Events") or Instance.new("Folder")
Events.Name = "Events"
Events.Parent = ReplicatedStorage

local function ensureRemote(name)
	local r = Events:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = Events
	end
	return r
end

local ToolCollect = ensureRemote("ToolCollect")
local PlayerActivesCommand = ensureRemote("PlayerActivesCommand")
local ToyEvent = ensureRemote("ToyEvent")
local ClaimHive = ensureRemote("ClaimHive")
local CompleteQuestFromPool = ensureRemote("CompleteQuestFromPool")
local RetrieveQuest = ensureRemote("RetrieveQuest")
local SecurityLog = ensureRemote("SecurityLog")
local ArenaHUDUpdate = ensureRemote("ArenaHUDUpdate")

--// 2. BẢNG ĐIỂM AUDIT CHUNG (SERVER-ONLY)
local AuditState = {
	Breaches = {}, -- [vector] = count
	Blocks = {},   -- [vector] = count
	LastEvent = "Chờ tấn công từ Client...",
}

_G.ArenaAudit = {
	-- 2_YourDefense_Exercise sẽ ghi đè hàm ValidateRemote / ValidateToken
	ValidateRemote = function(_player, _remoteName, ...)
		return true, nil
	end,
	ValidateToken = function(_player, _token)
		return true, nil
	end,
	ReportBreach = function(player, vector, detail)
		AuditState.Breaches[vector] = (AuditState.Breaches[vector] or 0) + 1
		AuditState.LastEvent = string.format("[BREACH ❌] %s | %s: %s", player.Name, vector, tostring(detail))
		warn(AuditState.LastEvent)
		ArenaHUDUpdate:FireAllClients(AuditState)
	end,
	ReportBlock = function(player, vector, detail)
		AuditState.Blocks[vector] = (AuditState.Blocks[vector] or 0) + 1
		AuditState.LastEvent = string.format("[BLOCKED 🛡️] %s | %s: %s", player.Name, vector, tostring(detail))
		print(AuditState.LastEvent)
		ArenaHUDUpdate:FireAllClients(AuditState)
	end,
}

--// 3. DỰNG MAP MÔ PHỎNG BSS
local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local FlowerZones = ensureFolder(Workspace, "FlowerZones")
local Collectibles = ensureFolder(Workspace, "Collectibles")
local Honeycombs = ensureFolder(Workspace, "Honeycombs")
local Toys = ensureFolder(Workspace, "Toys")
local Monsters = ensureFolder(Workspace, "Monsters")
local NPCs = ensureFolder(Workspace, "NPCs")
ensureFolder(Workspace, "Gadgets")
ensureFolder(Workspace, "Happenings")
ensureFolder(Workspace, "Particles")
ensureFolder(Workspace, "Planters")
ensureFolder(Workspace, "HiddenStickers")

local FIELD_LIST = {
	{ Name = "Sunflower Field",    Pos = Vector3.new(-80, 2, -60),  Color = Color3.fromRGB(245, 220, 90) },
	{ Name = "Dandelion Field",    Pos = Vector3.new(-20, 2, -60),  Color = Color3.fromRGB(240, 240, 220) },
	{ Name = "Mushroom Field",     Pos = Vector3.new(40, 2, -60),   Color = Color3.fromRGB(220, 90, 90) },
	{ Name = "Blue Flower Field",  Pos = Vector3.new(100, 2, -60),  Color = Color3.fromRGB(80, 140, 240) },
	{ Name = "Clover Field",       Pos = Vector3.new(-80, 2, -130), Color = Color3.fromRGB(90, 200, 100) },
	{ Name = "Strawberry Field",   Pos = Vector3.new(-20, 2, -130), Color = Color3.fromRGB(230, 70, 95) },
	{ Name = "Spider Field",       Pos = Vector3.new(40, 2, -130),  Color = Color3.fromRGB(210, 210, 210) },
	{ Name = "Bamboo Field",       Pos = Vector3.new(100, 2, -130), Color = Color3.fromRGB(70, 165, 215) },
	{ Name = "Pineapple Patch",    Pos = Vector3.new(-80, 2, -200), Color = Color3.fromRGB(235, 210, 75) },
	{ Name = "Stump Field",        Pos = Vector3.new(-20, 2, -200), Color = Color3.fromRGB(75, 130, 220) },
	{ Name = "Cactus Field",       Pos = Vector3.new(40, 2, -200),  Color = Color3.fromRGB(115, 190, 110) },
	{ Name = "Pumpkin Patch",      Pos = Vector3.new(100, 2, -200), Color = Color3.fromRGB(230, 150, 70) },
	{ Name = "Pine Tree Forest",   Pos = Vector3.new(-80, 2, -270), Color = Color3.fromRGB(60, 115, 195) },
	{ Name = "Rose Field",         Pos = Vector3.new(-20, 2, -270), Color = Color3.fromRGB(210, 60, 80) },
	{ Name = "Mountain Top Field", Pos = Vector3.new(40, 22, -270), Color = Color3.fromRGB(190, 215, 245) },
	{ Name = "Coconut Field",      Pos = Vector3.new(100, 2, -270), Color = Color3.fromRGB(235, 235, 225) },
	{ Name = "Pepper Patch",       Pos = Vector3.new(160, 2, -270), Color = Color3.fromRGB(200, 45, 45) },
}

local fieldParts = {}
for _, info in ipairs(FIELD_LIST) do
	local p = FlowerZones:FindFirstChild(info.Name)
	if not p then
		p = Instance.new("Part")
		p.Name = info.Name
		p.Size = Vector3.new(46, 2, 46)
		p.Position = info.Pos
		p.Anchored = true
		p.Material = Enum.Material.Grass
		p.Color = info.Color
		p.Parent = FlowerZones
	end
	table.insert(fieldParts, p)
end

-- Tường thử thách Noclip giữa Dandelion và Pine Tree Forest
if not Workspace:FindFirstChild("AntiNoclipTestWall") then
	local wall = Instance.new("Part")
	wall.Name = "AntiNoclipTestWall"
	wall.Size = Vector3.new(180, 18, 4)
	wall.Position = Vector3.new(10, 10, -165)
	wall.Anchored = true
	wall.Material = Enum.Material.Brick
	wall.Color = Color3.fromRGB(160, 60, 60)
	wall.Parent = Workspace
end

-- 6 Tổ ong trống (Honeycombs)
for i = 1, 6 do
	local hName = "Hive" .. i
	if not Honeycombs:FindFirstChild(hName) then
		local m = Instance.new("Model")
		m.Name = hName

		local pad = Instance.new("Part")
		pad.Name = "Platform"
		pad.Size = Vector3.new(8, 1, 8)
		pad.Position = Vector3.new(-50 + (i - 1) * 20, 1, 25)
		pad.Anchored = true
		pad.Color = Color3.fromRGB(255, 200, 60)
		pad.Parent = m

		local ownerVal = Instance.new("ObjectValue")
		ownerVal.Name = "Owner"
		ownerVal.Parent = m

		local idVal = Instance.new("IntValue")
		idVal.Name = "HiveID"
		idVal.Value = i
		idVal.Parent = m

		local spVal = Instance.new("CFrameValue")
		spVal.Name = "SpawnPos"
		spVal.Value = CFrame.new(pad.Position + Vector3.new(0, 3, 0))
		spVal.Parent = m

		m.PrimaryPart = pad
		m.Parent = Honeycombs
	end
end

-- Cannons & Boosters trong Workspace.Toys
local TOY_DEFS = {
	{ Name = "Red Cannon",         Pos = Vector3.new(-25, 2, -15),  Color = Color3.fromRGB(220, 60, 60) },
	{ Name = "Blue Cannon",        Pos = Vector3.new(0, 2, -15),    Color = Color3.fromRGB(60, 120, 230) },
	{ Name = "Yellow Cannon",      Pos = Vector3.new(25, 2, -15),   Color = Color3.fromRGB(240, 200, 60) },
	{ Name = "Field Booster",      Pos = Vector3.new(-50, 2, -15),  Color = Color3.fromRGB(220, 220, 220) },
	{ Name = "Blue Field Booster", Pos = Vector3.new(50, 2, -15),   Color = Color3.fromRGB(90, 150, 245) },
	{ Name = "Red Field Booster",  Pos = Vector3.new(75, 2, -15),   Color = Color3.fromRGB(245, 90, 90) },
	{ Name = "Honey Dispenser",    Pos = Vector3.new(-75, 2, -15),  Color = Color3.fromRGB(255, 185, 50) },
	{ Name = "Treat Dispenser",    Pos = Vector3.new(100, 2, -15),  Color = Color3.fromRGB(160, 110, 70) },
	{ Name = "Sticker Printer",    Pos = Vector3.new(125, 2, -15),  Color = Color3.fromRGB(180, 120, 240) },
}

for _, t in ipairs(TOY_DEFS) do
	if not Toys:FindFirstChild(t.Name) then
		local m = Instance.new("Model")
		m.Name = t.Name
		local pad = Instance.new("Part")
		pad.Name = "Platform"
		pad.Size = Vector3.new(6, 1.5, 6)
		pad.Position = t.Pos
		pad.Anchored = true
		pad.Color = t.Color
		pad.Parent = m
		m.PrimaryPart = pad
		m.Parent = Toys
	end
end

-- Quái & NPC mẫu
if not Monsters:FindFirstChild("Ladybug") then
	local mob = Instance.new("Model")
	mob.Name = "Ladybug"
	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(4, 3, 4)
	hrp.Position = Vector3.new(-80, 5, -60)
	hrp.Anchored = true
	hrp.Color = Color3.fromRGB(200, 30, 30)
	hrp.Parent = mob
	local hum = Instance.new("Humanoid")
	hum.Parent = mob
	mob.PrimaryPart = hrp
	mob.Parent = Monsters
end

if not NPCs:FindFirstChild("Black Bear") then
	local npc = Instance.new("Model")
	npc.Name = "Black Bear"
	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(4, 6, 3)
	hrp.Position = Vector3.new(0, 4, 15)
	hrp.Anchored = true
	hrp.Color = Color3.fromRGB(45, 45, 45)
	hrp.Parent = npc
	npc.PrimaryPart = hrp
	npc.Parent = NPCs
end

--// 4. SPAWN TOKEN ĐỊNH KỲ TRONG BÃI HOA
task.spawn(function()
	while true do
		if #Collectibles:GetChildren() < 35 then
			local field = fieldParts[math.random(1, #fieldParts)]
			local tok = Instance.new("Part")
			tok.Name = "Token"
			tok.Size = Vector3.new(3, 3, 0.5)
			tok.Anchored = true
			tok.CanCollide = false
			tok.Color = Color3.fromRGB(255, 230, 80)
			tok.Position = field.Position + Vector3.new(math.random(-18, 18), 3, math.random(-18, 18))
			tok.Parent = Collectibles

			local touched = false
			tok.Touched:Connect(function(hit)
				if touched then return end
				local char = hit.Parent
				local plr = char and Players:GetPlayerFromCharacter(char)
				if not plr then return end

				local ok, reason = _G.ArenaAudit.ValidateToken(plr, tok)
				if not ok then
					_G.ArenaAudit.ReportBlock(plr, "TokenReach", reason or "Invalid touch")
					return
				end

				touched = true
				local cs = plr:FindFirstChild("CoreStats")
				local pol = cs and cs:FindFirstChild("Pollen")
				if pol then pol.Value += 10 end
				tok:Destroy()
			end)

			task.delay(14, function()
				if tok.Parent then tok:Destroy() end
			end)
		end
		task.wait(0.8)
	end
end)

--// 5. KHỞI TẠO DATA NGƯỜI CHƠI
Players.PlayerAdded:Connect(function(plr)
	local cs = Instance.new("Folder")
	cs.Name = "CoreStats"
	cs.Parent = plr

	local pol = Instance.new("NumberValue")
	pol.Name = "Pollen"
	pol.Value = 0
	pol.Parent = cs

	local cap = Instance.new("NumberValue")
	cap.Name = "Capacity"
	cap.Value = 1000
	cap.Parent = cs

	local honey = Instance.new("NumberValue")
	honey.Name = "Honey"
	honey.Value = 0
	honey.Parent = cs

	local sp = Instance.new("CFrameValue")
	sp.Name = "SpawnPos"
	sp.Value = CFrame.new()
	sp.Parent = plr

	plr.CharacterAdded:Connect(function()
		local bp = plr:WaitForChild("Backpack", 5)
		if bp and not bp:FindFirstChild("Scooper") then
			local tool = Instance.new("Tool")
			tool.Name = "Scooper"
			tool.RequiresHandle = false
			tool.Parent = bp
		end
	end)

	task.delay(1, function()
		ArenaHUDUpdate:FireClient(plr, AuditState)
	end)
end)

--// 6. XỬ LÝ REMOTES (ĐI QUA DEFENSE HOOK)
local function handleRemote(plr, remoteName, ...)
	local ok, reason = _G.ArenaAudit.ValidateRemote(plr, remoteName, ...)
	if not ok then
		_G.ArenaAudit.ReportBlock(plr, remoteName, reason or "Rejected")
		return false
	end
	return true
end

ToolCollect.OnServerEvent:Connect(function(plr, ...)
	if not handleRemote(plr, "ToolCollect", ...) then return end
	local cs = plr:FindFirstChild("CoreStats")
	local pol = cs and cs:FindFirstChild("Pollen")
	if pol then pol.Value += 5 end
end)

PlayerActivesCommand.OnServerEvent:Connect(function(plr, arg)
	if not handleRemote(plr, "PlayerActivesCommand", arg) then return end
end)

ToyEvent.OnServerEvent:Connect(function(plr, toyName)
	if not handleRemote(plr, "ToyEvent", toyName) then return end
end)

ClaimHive.OnServerEvent:Connect(function(plr, hiveId)
	if not handleRemote(plr, "ClaimHive", hiveId) then return end
	for _, hive in ipairs(Honeycombs:GetChildren()) do
		local idVal = hive:FindFirstChild("HiveID")
		local ownerVal = hive:FindFirstChild("Owner")
		local spVal = hive:FindFirstChild("SpawnPos")
		if idVal and idVal.Value == hiveId and ownerVal and not ownerVal.Value then
			ownerVal.Value = plr
			local pSp = plr:FindFirstChild("SpawnPos")
			if pSp and spVal then pSp.Value = spVal.Value end
			break
		end
	end
end)

CompleteQuestFromPool.OnServerEvent:Connect(function(plr, ...)
	handleRemote(plr, "CompleteQuestFromPool", ...)
end)

RetrieveQuest.OnServerEvent:Connect(function(plr, ...)
	handleRemote(plr, "RetrieveQuest", ...)
end)

SecurityLog.OnServerEvent:Connect(function(plr, msg)
	-- Minh họa: Client gửi log có thể bị hookmetamethod chặn ở Client
	print("[ClientSecurityLog]", plr.Name, msg)
end)
