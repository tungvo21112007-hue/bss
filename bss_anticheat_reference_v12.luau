--============================================================================
-- BSS MASTER ANTI-CHEAT REFERENCE SUITE v12.0 (FINAL UNIFIED FILE)
-- Tổng hợp đầy đủ: Smooth In-Field (VelocityStep/CFrameStep) + AutoDig/FastDig
-- + Anti-Ban 4 lớp + Quest Overlap + Multi-Cannon/Parabolic Glider + Fuzzer
--============================================================================

local env = (typeof(getgenv) == "function" and getgenv()) or _G
if env.BSS_V12Cleanup then pcall(env.BSS_V12Cleanup) end

--// 1. TẢI FLUENT UI AN TOÀN (CÓ FALLBACK NATIVE UI CHO STUDIO / OFFLINE)
local Fluent = nil
local SaveManager, InterfaceManager

local function tryHttpLoad(url)
    if typeof(loadstring) ~= "function" then return nil end
    local ok, res = pcall(function()
        return loadstring(game:HttpGet(url))()
    end)
    return ok and res or nil
end

for _, url in ipairs({
    "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
    "https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/main/Fluent.luau",
}) do
    Fluent = tryHttpLoad(url)
    if Fluent then break end
end

if Fluent then
    SaveManager = tryHttpLoad("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua")
    InterfaceManager = tryHttpLoad("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua")
else
    warn("[Testbench] Dùng Native Fallback UI (không cần HttpGet/Fluent).")
    local PlayersSvc = game:GetService("Players")
    local CoreGuiSvc = game:GetService("CoreGui")
    local lp = PlayersSvc.LocalPlayer
    Fluent = {}
    function Fluent:Notify(opts)
        print(string.format("[BSS v12] %s: %s", tostring(opts.Title or ""), tostring(opts.Content or "")))
    end
    function Fluent:CreateWindow(opts)
        local sg = Instance.new("ScreenGui")
        sg.Name = "BSS_Native_FallbackUI"; sg.ResetOnSpawn = false
        local okParent = pcall(function() sg.Parent = (typeof(gethui) == "function" and gethui()) or CoreGuiSvc end)
        if not okParent or not sg.Parent then sg.Parent = lp:WaitForChild("PlayerGui") end

        local root = Instance.new("Frame", sg)
        root.Size = opts.Size or UDim2.fromOffset(500, 360)
        root.Position = UDim2.new(0.5, -250, 0.5, -180)
        root.BackgroundColor3 = Color3.fromRGB(20, 22, 28); root.BorderSizePixel = 0
        root.Active = true; root.Draggable = true
        Instance.new("UICorner", root).CornerRadius = UDim.new(0, 8)

        local hdr = Instance.new("TextLabel", root)
        hdr.Size = UDim2.new(1, -16, 0, 30); hdr.Position = UDim2.fromOffset(10, 4)
        hdr.BackgroundTransparency = 1; hdr.Text = (opts.Title or "BSS v12") .. " (Native UI)"
        hdr.TextColor3 = Color3.fromRGB(250, 204, 21); hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 14
        hdr.TextXAlignment = Enum.TextXAlignment.Left

        local tabBar = Instance.new("ScrollingFrame", root)
        tabBar.Size = UDim2.new(0, 128, 1, -44); tabBar.Position = UDim2.fromOffset(8, 38)
        tabBar.BackgroundColor3 = Color3.fromRGB(28, 31, 40); tabBar.BorderSizePixel = 0
        tabBar.CanvasSize = UDim2.fromOffset(0, 0); tabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y; tabBar.ScrollBarThickness = 3
        Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 6)
        local tLay = Instance.new("UIListLayout", tabBar); tLay.Padding = UDim.new(0, 4)

        local pages = {}
        local win = {}
        function win:Minimize() root.Visible = not root.Visible end
        function win:Destroy() sg:Destroy() end
        function win:SelectTab(idx)
            for i, p in ipairs(pages) do p.Visible = (i == idx) end
        end
        function win:AddTab(tOpts)
            local page = Instance.new("ScrollingFrame", root)
            page.Size = UDim2.new(1, -150, 1, -44); page.Position = UDim2.fromOffset(142, 38)
            page.BackgroundTransparency = 1; page.BorderSizePixel = 0; page.Visible = (#pages == 0)
            page.CanvasSize = UDim2.fromOffset(0, 0); page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.ScrollBarThickness = 4
            local pLay = Instance.new("UIListLayout", page); pLay.Padding = UDim.new(0, 5)
            table.insert(pages, page)
            local myIdx = #pages

            local tb = Instance.new("TextButton", tabBar)
            tb.Size = UDim2.new(1, -6, 0, 30); tb.BackgroundColor3 = Color3.fromRGB(40, 45, 58)
            tb.Text = tOpts.Title or ("Tab " .. myIdx); tb.TextColor3 = Color3.fromRGB(230, 235, 245)
            tb.Font = Enum.Font.GothamMedium; tb.TextSize = 11
            Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
            tb.MouseButton1Click:Connect(function() win:SelectTab(myIdx) end)

            local tab = {}
            function tab:AddToggle(_, o)
                local val = o.Default == true
                local cb = function() end
                local btn = Instance.new("TextButton", page)
                btn.Size = UDim2.new(1, -8, 0, 28)
                btn.Font = Enum.Font.Gotham; btn.TextSize = 12; btn.TextColor3 = Color3.new(1, 1, 1)
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                local function refresh()
                    btn.BackgroundColor3 = val and Color3.fromRGB(34, 139, 94) or Color3.fromRGB(48, 52, 64)
                    btn.Text = (val and "[ON] " or "[OFF] ") .. (o.Title or "Toggle")
                end
                refresh()
                btn.MouseButton1Click:Connect(function() val = not val; refresh(); cb(val) end)
                local h = {}; function h:OnChanged(f) cb = f end; return h
            end
            function tab:AddButton(o)
                local btn = Instance.new("TextButton", page)
                btn.Size = UDim2.new(1, -8, 0, 28); btn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
                btn.Font = Enum.Font.GothamMedium; btn.TextSize = 12; btn.TextColor3 = Color3.new(1, 1, 1)
                btn.Text = o.Title or "Button"
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                btn.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
            end
            function tab:AddDropdown(_, o)
                local vals = o.Values or {}; local idx = table.find(vals, o.Default) or 1; local cb = function() end
                local btn = Instance.new("TextButton", page)
                btn.Size = UDim2.new(1, -8, 0, 28); btn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
                btn.Font = Enum.Font.Gotham; btn.TextSize = 11; btn.TextColor3 = Color3.fromRGB(235, 240, 250)
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                local function refresh() btn.Text = (o.Title or "Select") .. ": " .. tostring(vals[idx] or "-") end
                refresh()
                btn.MouseButton1Click:Connect(function()
                    if #vals == 0 then return end
                    idx = (idx % #vals) + 1; refresh(); cb(vals[idx])
                end)
                local h = {}; function h:OnChanged(f) cb = f end; return h
            end
            function tab:AddSlider(_, o)
                local val = o.Default or o.Min or 0; local step = math.max(1, math.floor(((o.Max or 100) - (o.Min or 0)) / 10))
                local cb = function() end
                local btn = Instance.new("TextButton", page)
                btn.Size = UDim2.new(1, -8, 0, 28); btn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
                btn.Font = Enum.Font.Gotham; btn.TextSize = 11; btn.TextColor3 = Color3.fromRGB(235, 240, 250)
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                local function refresh() btn.Text = string.format("%s: %s (Click +%d)", o.Title or "Val", tostring(val), step) end
                refresh()
                btn.MouseButton1Click:Connect(function()
                    val = val + step; if val > (o.Max or 100) then val = o.Min or 0 end
                    refresh(); cb(val)
                end)
                local h = {}; function h:OnChanged(f) cb = f end; return h
            end
            return tab
        end
        return win
    end
end

--// SERVICES & CLONEFUNCTION SHIELDING
local clone = (typeof(clonefunction) == "function" and clonefunction) or function(f) return f end
local safeGetService = clone(game.GetService)

local Players = safeGetService(game, "Players")
local RunService = safeGetService(game, "RunService")
local PathfindingService = safeGetService(game, "PathfindingService")
local TeleportService = safeGetService(game, "TeleportService")
local ReplicatedStorage = safeGetService(game, "ReplicatedStorage")
local HttpService = safeGetService(game, "HttpService")
local VirtualUser = safeGetService(game, "VirtualUser")
local Workspace = safeGetService(game, "Workspace")
local CoreGui = safeGetService(game, "CoreGui")

local safeRaycast = clone(Workspace.Raycast)
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local rng = Random.new()

--// MAID CLEANUP
local Maid = {}
Maid.__index = Maid
function Maid.new() return setmetatable({ tasks = {} }, Maid) end
function Maid:Give(t) table.insert(self.tasks, t); return t end
function Maid:Clean()
    for _, t in ipairs(self.tasks) do
        if typeof(t) == "RBXScriptConnection" then t:Disconnect()
        elseif typeof(t) == "Instance" then t:Destroy()
        elseif typeof(t) == "function" then pcall(t) end
    end
    table.clear(self.tasks)
end
local mainMaid = Maid.new()

--// 2. DỮ LIỆU CÁNH ĐỒNG & CANNON ROUTING
local FIELD_DB = {
    ["Sunflower Field"]    = { Color = "White", Mobs = { "Ladybug" } },
    ["Dandelion Field"]    = { Color = "White", Mobs = { "Ladybug" } },
    ["Mushroom Field"]     = { Color = "Red",   Mobs = { "Ladybug" } },
    ["Blue Flower Field"]  = { Color = "Blue",  Mobs = { "Rhino Beetle" } },
    ["Clover Field"]       = { Color = "Mixed", Mobs = { "Ladybug", "Rhino Beetle" } },
    ["Strawberry Field"]   = { Color = "Red",   Mobs = { "Ladybug" } },
    ["Spider Field"]       = { Color = "White", Mobs = { "Spider" } },
    ["Bamboo Field"]       = { Color = "Blue",  Mobs = { "Rhino Beetle" } },
    ["Pineapple Patch"]    = { Color = "White", Mobs = { "Rhino Beetle", "Mantis" } },
    ["Stump Field"]        = { Color = "Blue",  Mobs = { "Stump Snail" } },
    ["Cactus Field"]       = { Color = "Mixed", Mobs = {} },
    ["Pumpkin Patch"]      = { Color = "White", Mobs = { "Werewolf" } },
    ["Pine Tree Forest"]   = { Color = "Blue",  Mobs = { "Werewolf", "Mantis" } },
    ["Rose Field"]         = { Color = "Red",   Mobs = { "Scorpion" } },
    ["Mountain Top Field"] = { Color = "Mixed", Mobs = { "Mondo Chick" } },
    ["Coconut Field"]      = { Color = "White", Mobs = { "Coconut Crab" } },
    ["Pepper Patch"]       = { Color = "Red",   Mobs = {} }
}

local FIELDS = {}
for k in pairs(FIELD_DB) do table.insert(FIELDS, k) end
table.sort(FIELDS)

local CANNON_ROUTING = {
    ["Mountain Top Field"] = "Red Cannon",
    ["Pine Tree Forest"]   = "Red Cannon",
    ["Pumpkin Patch"]      = "Red Cannon",
    ["Cactus Field"]       = "Red Cannon",
    ["Rose Field"]         = "Red Cannon",
    ["Coconut Field"]      = "Yellow Cannon",
    ["Pepper Patch"]       = "Yellow Cannon",
    ["Bamboo Field"]       = "Blue Cannon",
    ["Blue Flower Field"]  = "Blue Cannon",
    ["Strawberry Field"]   = "Blue Cannon"
}

local Config = {
    Enabled = false,
    AutoDig = true,
    FastDigRemote = false,
    DigInterval = 0.12,
    TargetField = "Pine Tree Forest",
    AutoQuest = false,
    FieldMode = "VelocityStep",   -- VelocityStep | CFrameStep | MoveTo | TouchInterest
    Pattern = "CornerXSnake",     -- CornerXSnake | E_Loaf | Squares | Stationary
    StepSpeed = 54,
    GliderSpeed = 54,
    TweenSpeed = 85,
    FieldMargin = 4,
    ChainDeviateMax = 6.5,
    CrosshairHoldSec = 0.75,
    SprinklerCount = 1,
    AutoSprinkler = true,
    PrioritizeParticles = true,
    StayInMarks = true,
    FallPrediction = true,
    AutoEquipTool = true,
    AutoCoconut = false,
    AutoGumdrops = false,
    UseCannon = true,
    AutoClaimHive = true,
    AutoConvert = true,
    UseMicroConverter = false,
    AutoEvents = true,
    BossOrbit = true,
    OrbitRadius = 15,
    AutoMobHunt = false,
    AutoStickers = false,
    AutoPlanters = false,
    AutoBoosters = false,
    AutoDispensers = false,
    AvoidMonsters = true,
    MonsterSafeDist = 15,
    AntiBan = true,
    SafeMaxSpeed = 48,
    MaxRollbacksBeforeSlow = 2,
    SessionBreakEveryMin = 45,
    AntiAdmin = false,
    AdminGroupId = 0,
    AdminMinRank = 200,
    SimRadiusMax = false,
    PhysicsDesync = false,
    MicroDesync = false,
    SpoofAndFilter = false,
    RareESP = false,
    AntiAFK = true,
    ReloadURL = "",
    TokenWeights = {
        ["rbxassetid://1629547638"] = 500, -- Token Link
        ["rbxassetid://2028574353"] = 220, -- Inspire
        ["rbxassetid://1471882621"] = 200, -- Baby Love
        ["rbxassetid://2504978518"] = 180, -- Festive
        ["rbxassetid://1629649299"] = 160, -- Melody
        ["rbxassetid://1838129169"] = 150, -- Focus
        ["rbxassetid://6087969886"] = 140, -- Precisely / Super-Crit
    }
}

--// 3. NON-YIELDING HELPERS & OBJECT-SPACE GEOMETRY + CLAMPING
local function getCharFast()
    local c = LocalPlayer.Character
    if not c then return nil, nil, nil end
    return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function isInsideField(pos, fieldPart)
    local rel = fieldPart.CFrame:PointToObjectSpace(pos)
    local half = fieldPart.Size / 2
    return math.abs(rel.X) <= (half.X + 2) and math.abs(rel.Z) <= (half.Z + 2)
end

local function clampToField(worldPos, fieldPart)
    if not fieldPart then return worldPos end
    local rel = fieldPart.CFrame:PointToObjectSpace(worldPos)
    local maxX = math.max(2, (fieldPart.Size.X / 2) - Config.FieldMargin)
    local maxZ = math.max(2, (fieldPart.Size.Z / 2) - Config.FieldMargin)
    local clamped = Vector3.new(math.clamp(rel.X, -maxX, maxX), rel.Y, math.clamp(rel.Z, -maxZ, maxZ))
    return (fieldPart.CFrame * CFrame.new(clamped)).Position
end

local function fieldLocalToWorld(fieldPart, rx, rz)
    local halfX = math.max(4, (fieldPart.Size.X / 2) - Config.FieldMargin)
    local halfZ = math.max(4, (fieldPart.Size.Z / 2) - Config.FieldMargin)
    return (fieldPart.CFrame * CFrame.new(rx * halfX, 0, rz * halfZ)).Position
end

local function getBagRatio()
    local s = LocalPlayer:FindFirstChild("CoreStats")
    local p = s and s:FindFirstChild("Pollen")
    local c = s and s:FindFirstChild("Capacity")
    return (p and c and c.Value > 0) and (p.Value / c.Value) or 0
end

--// 4. COMMERCIAL QUEST ENGINE (DEEP PARSER + COMPLETION PROXIMITY + NPC TURN-IN)
local QUEST_NPCS = {
    "Black Bear", "Mother Bear", "Brown Bear", "Panda Bear",
    "Science Bear", "Polar Bear", "Bucko Bee", "Riley Bee",
    "Spirit Bear", "Onett", "Bee Bear"
}

local function parseNum(str)
    if not str then return 0 end
    return tonumber((str:gsub(",", ""))) or 0
end

local function isMobAlive(mobName)
    local monsters = Workspace:FindFirstChild("Monsters")
    if not monsters then return false end
    for _, m in ipairs(monsters:GetChildren()) do
        if string.find(m.Name, mobName, 1, true) then return true end
    end
    return false
end

local function parseQuestLine(text)
    local curStr, maxStr = string.match(text, "([%d,]+)%s*/%s*([%d,]+)")
    local progress = 0
    if curStr and maxStr then
        local cur, goal = parseNum(curStr), parseNum(maxStr)
        if goal > 0 then
            if cur >= goal then return nil end
            progress = cur / goal
        end
    elseif string.find(text, "Complete!", 1, true) then
        return nil
    end

    local info = {
        TargetField = nil,
        TargetColor = nil,
        TargetMob = nil,
        NeedsGoo = string.find(text, "Goo", 1, true) ~= nil,
        Progress = progress,
        Weight = 12 + (progress >= 0.85 and 40 or math.floor(progress * 20))
    }

    for fieldName in pairs(FIELD_DB) do
        local short = fieldName:gsub(" Field", ""):gsub(" Patch", "")
        if string.find(text, short, 1, true) then
            info.TargetField = fieldName
            info.Weight += 50
            break
        end
    end

    if string.find(text, "Red Pollen", 1, true) or string.find(text, "Red Boost", 1, true) or string.find(text, "Red Ability", 1, true) then
        info.TargetColor = "Red"
    elseif string.find(text, "Blue Pollen", 1, true) or string.find(text, "Blue Boost", 1, true) or string.find(text, "Blue Ability", 1, true) then
        info.TargetColor = "Blue"
    elseif string.find(text, "White Pollen", 1, true) then
        info.TargetColor = "White"
    end

    for _, mob in ipairs({ "Ladybug", "Rhino Beetle", "Spider", "Mantis", "Scorpion", "Werewolf" }) do
        if string.find(text, mob, 1, true) then
            info.TargetMob = mob
            -- Chỉ cộng điểm săn quái nếu quái đó đang sống trên map
            info.Weight += isMobAlive(mob) and 55 or 0
            break
        end
    end

    if not info.TargetField and not info.TargetColor and not info.TargetMob and not info.NeedsGoo then
        return nil
    end
    return info
end

local npcTurnInCooldown = {}

local function isQuestReadyText(txt)
    local low = string.lower(txt)
    return string.find(low, "complete", 1, true) ~= nil
        or string.find(low, "turn in", 1, true) ~= nil
        or string.find(low, "100%", 1, true) ~= nil
end

local function findNPCInText(txt)
    for _, npcName in ipairs(QUEST_NPCS) do
        if string.find(txt, npcName, 1, true) then
            return npcName
        end
    end
    return nil
end

local function findReadyTurnInNPC()
    local now = os.clock()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, obj in ipairs(pGui:GetDescendants()) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and isQuestReadyText(obj.Text) then
                -- Kiểm tra trực tiếp trong chính text hoặc leo tối đa 3 cấp cha để tìm tên NPC
                local direct = findNPCInText(obj.Text)
                if direct and (now - (npcTurnInCooldown[direct] or 0) >= 12) then
                    return direct
                end
                local ancestor = obj.Parent
                for _ = 1, 3 do
                    if not ancestor or ancestor == pGui then break end
                    for _, desc in ipairs(ancestor:GetDescendants()) do
                        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                            local matched = findNPCInText(desc.Text)
                            if matched and (now - (npcTurnInCooldown[matched] or 0) >= 12) then
                                return matched
                            end
                        end
                    end
                    ancestor = ancestor.Parent
                end
            end
        end
    end

    -- Fallback: kiểm tra BillboardGui / Attribute trên NPCs trong Workspace
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then
        for _, npc in ipairs(npcs:GetChildren()) do
            if now - (npcTurnInCooldown[npc.Name] or 0) >= 12 then
                if npc:GetAttribute("QuestReady") == true then return npc.Name end
                for _, d in ipairs(npc:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Visible and isQuestReadyText(d.Text) then
                        return npc.Name
                    end
                end
            end
        end
    end
    return nil
end

local function getOptimalQuestState()
    if not Config.AutoQuest then return nil, false, nil end
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return nil, false, nil end

    local tasks = {}
    local needsGoo = false
    for _, obj in ipairs(pGui:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Visible and #obj.Text >= 8 and #obj.Text <= 140 then
            local p = parseQuestLine(obj.Text)
            if p then
                table.insert(tasks, p)
                if p.NeedsGoo then needsGoo = true end
            end
        end
    end

    local readyNPC = findReadyTurnInNPC()
    if #tasks == 0 then return nil, needsGoo, readyNPC end

    local bestField, bestScore = nil, -1
    for fieldName, meta in pairs(FIELD_DB) do
        local sc = 0
        for _, t in ipairs(tasks) do
            if t.TargetField == fieldName then
                sc += t.Weight
            elseif t.TargetColor and (meta.Color == t.TargetColor or meta.Color == "Mixed") then
                sc += (meta.Color == t.TargetColor) and (25 + t.Weight * 0.4) or 10
            end
            if t.TargetMob and table.find(meta.Mobs, t.TargetMob) and isMobAlive(t.TargetMob) then
                sc += t.Weight
            end
        end
        if sc > bestScore then bestScore = sc; bestField = fieldName end
    end
    return bestField, needsGoo, readyNPC
end

--// 5. PARABOLIC CANNON-GLIDER & FALLBACK CRUISE ROUTER
local LockedCannons = {}

local function pathfindGrounded(targetPos, maxWaitSec, stopFn)
    local _, root, hum = getCharFast()
    if not root or not hum then return false end
    local path = PathfindingService:CreatePath({ AgentRadius = 2.5, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 7 })
    local ok = pcall(function() path:ComputeAsync(root.Position, targetPos) end)
    if not ok or path.Status ~= Enum.PathStatus.Success then return false end

    for _, wp in ipairs(path:GetWaypoints()) do
        if not Config.Enabled or (stopFn and stopFn()) then return false end
        if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
        hum:MoveTo(wp.Position)
        local t0 = os.clock()
        while (root.Position - wp.Position).Magnitude > 4.5 and os.clock() - t0 < (maxWaitSec or 1.6) do
            if not Config.Enabled or (stopFn and stopFn()) then return false end
            task.wait(0.05)
        end
    end
    return (root.Position - targetPos).Magnitude < 14
end

local function glideToTarget(destPos, gliderSpeed, stopFn)
    local active, reached = true, false
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        if not active then return end
        local char, root, hum = getCharFast()
        if not char or not root or not hum or hum.Health <= 0 or not Config.Enabled or (stopFn and stopFn()) then
            active = false; return
        end
        local horiz = Vector3.new(destPos.X - root.Position.X, 0, destPos.Z - root.Position.Z)
        if horiz.Magnitude <= 6 then reached = true; active = false; return end

        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        local ground = safeRaycast(Workspace, root.Position, Vector3.new(0, -4.5, 0), params)
        if ground and root.AssemblyLinearVelocity.Y <= 0.5 then active = false; return end

        local dirXZ = horiz.Unit
        local curVel = root.AssemblyLinearVelocity
        local targetVel = Vector3.new(dirXZ.X * gliderSpeed, math.max(curVel.Y, -11.5), dirXZ.Z * gliderSpeed)
        root.AssemblyLinearVelocity = curVel:Lerp(targetVel, math.clamp(dt * 8, 0, 1))
        root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + dirXZ), math.clamp(dt * 10, 0, 1))
    end)
    while active do task.wait(0.05) end
    if conn then conn:Disconnect() end
    return reached
end

local function fallbackStepMove(targetPos, speed, stopFn)
    local active, reached = true, false
    local conn
    local _, _, initHum = getCharFast()
    if initHum then initHum.PlatformStand = true end

    conn = RunService.RenderStepped:Connect(function(dt)
        if not active then return end
        local char, root, hum = getCharFast()
        if not char or not root or not hum or hum.Health <= 0 or not Config.Enabled or (stopFn and stopFn()) then
            active = false; return
        end
        hum.PlatformStand = true
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local delta = targetPos - root.Position
        if delta.Magnitude <= 3.5 then reached = true; active = false; return end

        local dir = delta.Unit
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        local hit = safeRaycast(Workspace, root.Position, dir * 8, params)
        if hit and hit.Instance and hit.Instance.CanCollide then
            dir = (dir + Vector3.new(0, 1.4, 0)).Unit
        end
        -- Di chuyển đúng 100% tốc độ speed * dt, chỉ Lerp góc xoay để không bị chậm & giật
        local nextPos = root.Position + dir * math.min(delta.Magnitude, speed * dt)
        local lookAt = Vector3.new(targetPos.X, nextPos.Y, targetPos.Z)
        local targetRot = (lookAt - nextPos).Magnitude > 0.1 and CFrame.lookAt(Vector3.zero, lookAt - nextPos).Rotation or root.CFrame.Rotation
        local smoothRot = root.CFrame.Rotation:Lerp(targetRot, math.clamp(dt * 14, 0, 1))
        root.CFrame = CFrame.new(nextPos) * smoothRot
    end)
    while active do RunService.Heartbeat:Wait() end
    if conn then conn:Disconnect() end
    local _, _, endHum = getCharFast()
    if endHum then endHum.PlatformStand = false end
    return reached
end

local function smartTravel(destPos, fieldName, stopFn)
    local char, root = getCharFast()
    if not char or not root then return false end
    local dist = (root.Position - destPos).Magnitude
    if dist < 14 then return true end
    if dist <= 160 and pathfindGrounded(destPos, 1.6, stopFn) then return true end

    if Config.UseCannon then
        local cannonName = (fieldName and CANNON_ROUTING[fieldName]) or "Red Cannon"
        if not LockedCannons[cannonName] then
            local toys = Workspace:FindFirstChild("Toys")
            local cannon = toys and toys:FindFirstChild(cannonName)
            local pad = cannon and (cannon:FindFirstChild("Platform") or cannon:FindFirstChildWhichIsA("BasePart"))
            if pad and pathfindGrounded(pad.Position + Vector3.new(0, 2, 0), 1.6, stopFn) then
                local ev = ReplicatedStorage:FindFirstChild("Events")
                local toyEv = ev and ev:FindFirstChild("ToyEvent")
                local actEv = ev and ev:FindFirstChild("PlayerActivesCommand")
                if toyEv then
                    local startY = root.Position.Y
                    toyEv:FireServer(cannonName)
                    task.wait(0.65)
                    if (root.Position.Y - startY > 8) or (root.AssemblyLinearVelocity.Y > 25) then
                        if actEv then pcall(actEv.FireServer, actEv, { Name = "Parachute" }) end
                        glideToTarget(destPos, Config.GliderSpeed, stopFn)
                    else
                        LockedCannons[cannonName] = true
                        warn("[Travel] Cannon chưa mở khóa:", cannonName)
                    end
                end
            end
        end
    end

    if (root.Position - destPos).Magnitude <= 120 and pathfindGrounded(destPos, 1.6, stopFn) then
        return true
    end

    local cruiseSpeed = Config.TweenSpeed or 85
    local cruiseY = math.max(root.Position.Y, destPos.Y) + 32
    if not fallbackStepMove(Vector3.new(root.Position.X, cruiseY, root.Position.Z), cruiseSpeed, stopFn) then return false end
    if not fallbackStepMove(Vector3.new(destPos.X, cruiseY, destPos.Z), cruiseSpeed, stopFn) then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    local ground = safeRaycast(Workspace, Vector3.new(destPos.X, cruiseY, destPos.Z), Vector3.new(0, -150, 0), params)
    local landPos = ground and (ground.Position + Vector3.new(0, 3.5, 0)) or (destPos + Vector3.new(0, 3, 0))
    return fallbackStepMove(landPos, cruiseSpeed * 0.85, stopFn)
end

--// 6. REMOTE FUZZER, ACTOR INJECTOR, DESYNC & ADMIN DETECTOR
local function testRemoteSanitization(remoteName)
    local ev = ReplicatedStorage:FindFirstChild("Events")
    local remote = ev and ev:FindFirstChild(remoteName)
    if not remote or not remote:IsA("RemoteEvent") then
        Fluent:Notify({ Title = "Fuzzer", Content = "Không thấy Remote: " .. remoteName, Duration = 3 })
        return
    end
    local payloads = { 0/0, math.huge, -999999, string.rep("A", 20000), { a = { b = 999 } }, nil }
    for _, val in ipairs(payloads) do pcall(remote.FireServer, remote, val); task.wait(0.05) end
    for _ = 1, 25 do pcall(remote.FireServer, remote, "Sprinkler Builder") end
    Fluent:Notify({ Title = "Fuzzer Done", Content = "Đã bắn bộ test tới " .. remoteName, Duration = 4 })
end

local function testActorInjection()
    if typeof(getactors) ~= "function" or typeof(run_on_actor) ~= "function" then
        Fluent:Notify({ Title = "Actor Test", Content = "Executor không hỗ trợ run_on_actor.", Duration = 3 })
        return
    end
    local actors = getactors()
    for i, act in ipairs(actors) do
        pcall(run_on_actor, act, string.format('warn("[ActorTest] Injected #%d")', i))
    end
    Fluent:Notify({ Title = "Actor Test", Content = "Đã thử tiêm vào " .. #actors .. " Actors.", Duration = 4 })
end

local function patchMemoryKey(keyName, val)
    if typeof(getgc) ~= "function" then return 0 end
    local n = 0
    for _, obj in ipairs(getgc(true)) do
        if typeof(obj) == "table" and typeof(rawget(obj, keyName)) == "number" then
            rawset(obj, keyName, val); n += 1
        end
    end
    return n
end

local function applyPhysicsTweaks()
    if Config.SimRadiusMax and typeof(sethiddenproperty) == "function" then
        pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", 1000)
        pcall(sethiddenproperty, LocalPlayer, "MaxSimulationRadius", 1000)
    end
    if typeof(setfflag) == "function" then
        pcall(setfflag, "S2PhysicsSenderRate", Config.PhysicsDesync and "1" or "15")
    end
end

local function serverHop()
    local api = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=50", game.PlaceId)
    local ok, raw = pcall(game.HttpGet, game, api)
    if not ok then return end
    local data = HttpService:JSONDecode(raw)
    for _, srv in ipairs(data.data or {}) do
        if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
            if typeof(queue_on_teleport) == "function" and Config.ReloadURL ~= "" then
                queue_on_teleport(string.format('loadstring(game:HttpGet("%s"))()', Config.ReloadURL))
            end
            TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
            break
        end
    end
end

mainMaid:Give(Players.PlayerAdded:Connect(function(plr)
    if not Config.AntiAdmin or plr == LocalPlayer or Config.AdminGroupId <= 0 then return end
    local ok, rank = pcall(plr.GetRankInGroup, plr, Config.AdminGroupId)
    if ok and rank >= Config.AdminMinRank then
        Config.Enabled = false
        Fluent:Notify({ Title = "Staff Detected!", Content = plr.Name .. " (Rank " .. rank .. ") -> Đã tắt script.", Duration = 6 })
    end
end))

task.spawn(function()
    while true do
        if Config.MicroDesync then
            local _, root = getCharFast()
            if root then root.Anchored = true; task.wait(0.25); root.Anchored = false end
        end
        task.wait(1.2)
    end
end)

--// 7. COMMERCIAL SMOOTH IN-FIELD ENGINE
local CachedTokens = {}
local TokenBlacklist = setmetatable({}, { __mode = "k" })
local currentTrackedToken, tokenStartTime = nil, 0
local holdPos, holdUntil = nil, 0
local LastItemUse = {}

local colFolder = Workspace:FindFirstChild("Collectibles")
if colFolder then
    for _, t in ipairs(colFolder:GetChildren()) do CachedTokens[t] = os.clock() end
    mainMaid:Give(colFolder.ChildAdded:Connect(function(t) CachedTokens[t] = os.clock() end))
    mainMaid:Give(colFolder.ChildRemoved:Connect(function(t) CachedTokens[t] = nil end))
end

local function isTokenUsable(tok, fieldPart, rootPos, now)
    if not tok or not tok.Parent or not tok:IsA("BasePart") or tok.Transparency >= 0.48 then return false end
    local exp = TokenBlacklist[tok]
    if exp and now < exp then return false end
    TokenBlacklist[tok] = nil
    if fieldPart and not isInsideField(tok.Position, fieldPart) then return false end

    local age = now - (CachedTokens[tok] or now)
    local dist = (tok.Position - rootPos).Magnitude
    return (dist / Config.StepSpeed) + 0.3 < (8.0 - age)
end

local function predictTokenPos(tok, char)
    if not Config.FallPrediction then return tok.Position end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char, tok }
    local hit = safeRaycast(Workspace, tok.Position, Vector3.new(0, -45, 0), params)
    return hit and (hit.Position + Vector3.new(0, 3, 0)) or tok.Position
end

local function findChainDetour(rootPos, targetPos, validTokens)
    local seg = Vector3.new(targetPos.X - rootPos.X, 0, targetPos.Z - rootPos.Z)
    local segLen = seg.Magnitude
    if segLen < 10 then return nil end
    local segDir = seg.Unit

    local bestDetour, bestDist = nil, math.huge
    for _, tok in ipairs(validTokens) do
        local toTok = Vector3.new(tok.Position.X - rootPos.X, 0, tok.Position.Z - rootPos.Z)
        local proj = toTok:Dot(segDir)
        if proj > 3 and proj < segLen - 3 then
            local perpDist = (toTok - segDir * proj).Magnitude
            if perpDist <= Config.ChainDeviateMax and toTok.Magnitude < bestDist then
                bestDist = toTok.Magnitude
                bestDetour = tok
            end
        end
    end
    return bestDetour
end

local lastSprinklerField, SprinklerAnchor = nil, nil
local function findExistingSprinkler(fieldPart)
    local gadgets = Workspace:FindFirstChild("Gadgets")
    if not gadgets then return nil end
    for _, g in ipairs(gadgets:GetChildren()) do
        if string.find(g.Name, "Sprinkler", 1, true) then
            local p = g:IsA("BasePart") and g or g:FindFirstChildWhichIsA("BasePart")
            if p and isInsideField(p.Position, fieldPart) then return p.Position end
        end
    end
    return nil
end

local function placeSprinklerGrid(fieldPart)
    if not Config.AutoSprinkler or lastSprinklerField == fieldPart.Name then return end
    local existing = findExistingSprinkler(fieldPart)
    if existing then
        lastSprinklerField = fieldPart.Name; SprinklerAnchor = existing; return
    end

    local ev = ReplicatedStorage:FindFirstChild("Events")
    local act = ev and ev:FindFirstChild("PlayerActivesCommand")
    local _, root, hum = getCharFast()
    if not act or not root or not hum then return end
    lastSprinklerField = fieldPart.Name
    SprinklerAnchor = fieldPart.Position

    local count = Config.SprinklerCount
    local offsets = (count <= 1) and { Vector3.zero } or {}
    if count > 1 then
        local r = math.min(fieldPart.Size.X, fieldPart.Size.Z) * 0.22
        for i = 1, count do
            local a = ((i - 1) / count) * math.pi * 2
            table.insert(offsets, Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
        end
    end
    for _, off in ipairs(offsets) do
        if not Config.Enabled then break end
        local p = fieldPart.Position + off
        hum:MoveTo(p)
        local t0 = os.clock()
        while (root.Position - p).Magnitude > 3 and os.clock() - t0 < 0.7 do task.wait(0.05) end
        hum.Jump = true; task.wait(0.18)
        act:FireServer({ Name = "Sprinkler Builder" })
        task.wait(0.24)
    end
end

local function triggerItemIfReady(itemName, cooldownSec)
    local now = os.clock()
    if (now - (LastItemUse[itemName] or 0)) < cooldownSec then return end
    local ev = ReplicatedStorage:FindFirstChild("Events")
    local act = ev and ev:FindFirstChild("PlayerActivesCommand")
    if act then
        LastItemUse[itemName] = now
        act:FireServer({ Name = itemName })
    end
end

local function ensureToolAndSwing(char, hum)
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool and Config.AutoEquipTool then
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local bpTool = bp and bp:FindFirstChildOfClass("Tool")
        if bpTool then hum:EquipTool(bpTool); tool = bpTool end
    end
    if tool then tool:Activate() end
end

local function scanWorldEvents()
    local monsters = Workspace:FindFirstChild("Monsters")
    if Config.AutoEvents and monsters then
        for _, mob in ipairs(monsters:GetChildren()) do
            if string.find(mob.Name, "Vicious") or string.find(mob.Name, "Windy") or string.find(mob.Name, "Mondo") then
                local r = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
                if r then return { Kind = "Boss", Name = mob.Name, Part = r } end
            end
        end
    end
    local hap = Workspace:FindFirstChild("Happenings")
    if Config.AutoEvents and hap then
        for _, fn in ipairs({ "Puffshrooms", "Sprouts" }) do
            local f = hap:FindFirstChild(fn)
            if f then
                for _, item in ipairs(f:GetChildren()) do
                    local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart")
                    if p then return { Kind = fn, Name = item.Name, Part = p } end
                end
            end
        end
    end
    if Config.AutoStickers and Workspace:FindFirstChild("HiddenStickers") then
        for _, st in ipairs(Workspace.HiddenStickers:GetChildren()) do
            local p = st:IsA("BasePart") and st or st:FindFirstChildWhichIsA("BasePart")
            if p then return { Kind = "Sticker", Name = st.Name, Part = p } end
        end
    end
    if Config.AutoMobHunt and monsters then
        for _, mob in ipairs(monsters:GetChildren()) do
            local r = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
            if r then return { Kind = "Mob", Name = mob.Name, Part = r } end
        end
    end
    return nil
end

local lastDisp, lastBoost, lastPlant, lastPrinter = 0, 0, 0, 0
local DISPENSERS = { "Honey Dispenser", "Treat Dispenser", "Blueberry Dispenser", "Strawberry Dispenser", "Wealth Clock" }
local BOOSTERS = { "Field Booster", "Red Field Booster", "Blue Field Booster" }

local function runBackgroundResources()
    local ev = ReplicatedStorage:FindFirstChild("Events")
    if not ev then return end
    local toyEv = ev:FindFirstChild("ToyEvent")
    local act = ev and ev:FindFirstChild("PlayerActivesCommand")
    if Config.AutoDispensers and toyEv and (os.clock() - lastDisp >= 60) then
        lastDisp = os.clock()
        for _, n in ipairs(DISPENSERS) do toyEv:FireServer(n); task.wait(0.1) end
    end
    if Config.AutoBoosters and toyEv and (os.clock() - lastBoost >= 120) then
        lastBoost = os.clock()
        for _, n in ipairs(BOOSTERS) do toyEv:FireServer(n); task.wait(0.1) end
    end
    if Config.AutoStickers and toyEv and (os.clock() - lastPrinter >= 180) then
        lastPrinter = os.clock()
        toyEv:FireServer("Sticker Printer")
    end
    if Config.AutoPlanters and act and (os.clock() - lastPlant >= 60) then
        lastPlant = os.clock()
        local pf = Workspace:FindFirstChild("Planters")
        if pf then
            for _, pl in ipairs(pf:GetChildren()) do
                if pl:GetAttribute("Owner") == LocalPlayer.Name and (pl:GetAttribute("Growth") or 0) >= 1 then
                    act:FireServer({ Name = "HarvestPlanter", Target = pl })
                end
            end
        end
    end
end

local function applyMonsterAvoidance(desiredPos, fieldPart)
    if not Config.AvoidMonsters then return clampToField(desiredPos, fieldPart) end
    local monsters = Workspace:FindFirstChild("Monsters")
    if not monsters then return clampToField(desiredPos, fieldPart) end
    local _, root = getCharFast()
    if not root then return clampToField(desiredPos, fieldPart) end
    local repel = Vector3.zero
    for _, mob in ipairs(monsters:GetChildren()) do
        local mr = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
        if mr then
            local d = Vector3.new(root.Position.X - mr.Position.X, 0, root.Position.Z - mr.Position.Z)
            if d.Magnitude > 0.1 and d.Magnitude < Config.MonsterSafeDist then
                repel += d.Unit * (Config.MonsterSafeDist - d.Magnitude)
            end
        end
    end
    return clampToField(desiredPos + repel, fieldPart)
end

local function selectBestInFieldTarget(fieldPart, rootPos, char)
    local now = os.clock()
    if now < holdUntil and holdPos then return holdPos, nil end

    local pf = Workspace:FindFirstChild("Particles")
    if Config.PrioritizeParticles and pf then
        for _, obj in ipairs(pf:GetChildren()) do
            if obj:IsA("BasePart") and (not fieldPart or isInsideField(obj.Position, fieldPart)) then
                if string.find(obj.Name, "Crosshair", 1, true) then
                    if Vector3.new(obj.Position.X - rootPos.X, 0, obj.Position.Z - rootPos.Z).Magnitude <= 3.5 then
                        holdPos = obj.Position; holdUntil = now + Config.CrosshairHoldSec
                    end
                    return obj.Position, nil
                elseif string.find(obj.Name, "Bubble", 1, true) or string.find(obj.Name, "Fuzz", 1, true) then
                    return obj.Position, nil
                end
            end
        end
    end

    local valid = {}
    for tok in pairs(CachedTokens) do
        if isTokenUsable(tok, fieldPart, rootPos, now) then
            table.insert(valid, tok)
        elseif not tok.Parent then
            CachedTokens[tok] = nil
        end
    end

    if #valid > 0 then
        local bestTok, bestScore = nil, -math.huge
        for _, tok in ipairs(valid) do
            local dist = (tok.Position - rootPos).Magnitude
            local dec = tok:FindFirstChildOfClass("Decal")
            local w = (dec and Config.TokenWeights[dec.Texture]) or 18
            local lockBonus = (tok == currentTrackedToken) and 30 or 0
            local cl = 0
            for _, o in ipairs(valid) do
                if o ~= tok and (o.Position - tok.Position).Magnitude <= 11 then cl += 14 end
            end
            local urgency = math.clamp((now - (CachedTokens[tok] or now)) * 3.5, 0, 22)
            local sc = w + lockBonus + cl + urgency - (dist * 1.15)
            if sc > bestScore then bestScore = sc; bestTok = tok end
        end
        if bestTok then
            local detour = findChainDetour(rootPos, bestTok.Position, valid)
            local chosen = detour or bestTok
            return predictTokenPos(chosen, char), chosen
        end
    end

    if Config.StayInMarks and pf then
        for _, obj in ipairs(pf:GetChildren()) do
            if obj:IsA("BasePart") and string.find(obj.Name, "Mark", 1, true) and (not fieldPart or isInsideField(obj.Position, fieldPart)) then
                return obj.Position, nil
            end
        end
    end
    return nil, nil
end

local PATTERNS = {
    Squares      = { { 0.7, 0.7 }, { -0.7, 0.7 }, { -0.7, -0.7 }, { 0.7, -0.7 } },
    CornerXSnake = { { -0.8, -0.8 }, { 0.8, -0.8 }, { 0.8, -0.3 }, { -0.8, -0.3 }, { -0.8, 0.3 }, { 0.8, 0.3 }, { 0.8, 0.8 }, { -0.8, 0.8 } },
    E_Loaf       = { { -0.6, -0.6 }, { 0.6, -0.6 }, { 0.0, 0.0 }, { -0.6, 0.6 }, { 0.6, 0.6 }, { 0.0, 0.0 } },
    Stationary   = { { 0.0, 0.0 } }
}
local patIdx, orbitAng = 1, 0
local function getNextPatternPos(fieldPart)
    local list = PATTERNS[Config.Pattern] or PATTERNS.CornerXSnake
    patIdx = (patIdx % #list) + 1
    local pt = list[patIdx]
    return fieldLocalToWorld(fieldPart, pt[1], pt[2])
end

local activeStepTarget = nil
local smoothedDir = Vector3.zero
local lastAutoJump = 0

mainMaid:Give(RunService.Heartbeat:Connect(function(dt)
    if not Config.Enabled or not activeStepTarget then return end
    if Config.FieldMode ~= "VelocityStep" and Config.FieldMode ~= "CFrameStep" then return end

    local char, root, hum = getCharFast()
    if not char or not root or not hum or hum.Health <= 0 then return end

    local rawDelta = Vector3.new(activeStepTarget.X - root.Position.X, 0, activeStepTarget.Z - root.Position.Z)
    local curVel = root.AssemblyLinearVelocity

    if rawDelta.Magnitude < 1.2 then
        root.AssemblyLinearVelocity = Vector3.new(0, curVel.Y, 0)
        return
    end

    local desiredDir = rawDelta.Unit
    smoothedDir = (smoothedDir.Magnitude < 0.01) and desiredDir or smoothedDir:Lerp(desiredDir, math.clamp(dt * 12, 0, 1)).Unit

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }

    if os.clock() - lastAutoJump >= 0.45 then
        local obs = safeRaycast(Workspace, root.Position, smoothedDir * 3.5, params)
        if obs and obs.Instance and obs.Instance.CanCollide then
            hum.Jump = true; lastAutoJump = os.clock()
        end
    end

    if Config.FieldMode == "VelocityStep" then
        local targetVel = Vector3.new(smoothedDir.X * Config.StepSpeed, curVel.Y, smoothedDir.Z * Config.StepSpeed)
        root.AssemblyLinearVelocity = curVel:Lerp(targetVel, math.clamp(dt * 16, 0, 1))
        hum:MoveTo(activeStepTarget)
    else
        root.AssemblyLinearVelocity = Vector3.new(0, curVel.Y, 0)
        local nextXZ = root.Position + smoothedDir * math.min(rawDelta.Magnitude, Config.StepSpeed * dt)
        local newY = root.Position.Y
        if curVel.Y <= 2 then
            local ground = safeRaycast(Workspace, nextXZ + Vector3.new(0, 6, 0), Vector3.new(0, -16, 0), params)
            if ground then
                newY = root.Position.Y + ((ground.Position.Y + 3) - root.Position.Y) * math.clamp(dt * 14, 0, 1)
            end
        end
        local pos = Vector3.new(nextXZ.X, newY, nextXZ.Z)
        local targetRot = CFrame.lookAt(Vector3.zero, smoothedDir).Rotation
        local smoothRot = root.CFrame.Rotation:Lerp(targetRot, math.clamp(dt * 16, 0, 1))
        root.CFrame = CFrame.new(pos) * smoothRot
    end
end))

--// 8. RARE ESP & ANTI-AFK
local espTxt = nil
mainMaid:Give(function() if espTxt then pcall(function() espTxt:Remove() end) end end)
mainMaid:Give(RunService.RenderStepped:Connect(function()
    if not Config.RareESP or typeof(Drawing) ~= "function" then
        if espTxt then espTxt.Visible = false end
        return
    end
    local evt = scanWorldEvents()
    if evt and evt.Part and evt.Part.Parent then
        if not espTxt then
            espTxt = Drawing.new("Text")
            espTxt.Size = 15; espTxt.Center = true; espTxt.Outline = true
            espTxt.Color = Color3.fromRGB(251, 191, 36)
        end
        local p2d, onScreen = Camera:WorldToViewportPoint(evt.Part.Position + Vector3.new(0, 4, 0))
        if onScreen then
            local _, mr = getCharFast()
            local d = mr and math.floor((evt.Part.Position - mr.Position).Magnitude) or 0
            espTxt.Text = string.format("[%s: %s] %dm", evt.Kind, evt.Name, d)
            espTxt.Position = Vector2.new(p2d.X, p2d.Y); espTxt.Visible = true
        else espTxt.Visible = false end
    elseif espTxt then espTxt.Visible = false end
end))

mainMaid:Give(LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end
end))

--// 9. FLUENT UI + MOBILE FLOATING TOGGLE
local Window = Fluent:CreateWindow({
    Title = "BSS Master Suite v12.0",
    SubTitle = "Anti-Cheat Reference",
    TabWidth = 135,
    Size = UDim2.fromOffset(520, 380),
    Acrylic = false,
    Theme = "Darker",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local mobGui = Instance.new("ScreenGui")
mobGui.Name = "BSS_Mobile_Toggle"; mobGui.ResetOnSpawn = false
pcall(function() mobGui.Parent = (typeof(gethui) == "function" and gethui()) or CoreGui end)
if not mobGui.Parent then mobGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
mainMaid:Give(mobGui)

local toggleBtn = Instance.new("TextButton", mobGui)
toggleBtn.Size = UDim2.fromOffset(52, 52); toggleBtn.Position = UDim2.new(0, 14, 0.25, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 212, 191); toggleBtn.Text = "UI"
toggleBtn.TextColor3 = Color3.fromRGB(15, 23, 42); toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 15
toggleBtn.Active = true; toggleBtn.Draggable = true
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
toggleBtn.MouseButton1Click:Connect(function() pcall(function() Window:Minimize() end) end)

local Tabs = {
    Farm = Window:AddTab({ Title = "In-Field & Quest", Icon = "wheat" }),
    Events = Window:AddTab({ Title = "Events & Travel", Icon = "swords" }),
    Resources = Window:AddTab({ Title = "Hive & Items", Icon = "package" }),
    Tests = Window:AddTab({ Title = "Anti-Ban & Fuzz", Icon = "shield" }),
    Settings = Window:AddTab({ Title = "Configs", Icon = "settings" })
}

Tabs.Farm:AddToggle("Enabled", { Title = "Bật Testbench", Default = false }):OnChanged(function(v)
    Config.Enabled = v; if not v then activeStepTarget = nil end
end)
Tabs.Farm:AddToggle("AutoDig", { Title = "Auto Dig (Vung vợt liên tục)", Default = true }):OnChanged(function(v) Config.AutoDig = v end)
Tabs.Farm:AddToggle("FastDigRemote", { Title = "Fast Dig (ToolCollect Remote)", Default = false }):OnChanged(function(v) Config.FastDigRemote = v end)
Tabs.Farm:AddToggle("AutoQuest", { Title = "Quest Overlap Engine", Default = false }):OnChanged(function(v) Config.AutoQuest = v end)
Tabs.Farm:AddDropdown("TargetField", { Title = "Chọn cánh đồng", Values = FIELDS, Default = "Pine Tree Forest" }):OnChanged(function(v)
    Config.TargetField = v; lastSprinklerField = nil
end)
Tabs.Farm:AddDropdown("FieldMode", { Title = "Kiểu di chuyển bãi", Values = { "VelocityStep", "CFrameStep", "MoveTo", "TouchInterest" }, Default = "VelocityStep" }):OnChanged(function(v) Config.FieldMode = v end)
Tabs.Farm:AddDropdown("Pattern", { Title = "Field Pattern", Values = { "CornerXSnake", "E_Loaf", "Squares", "Stationary" }, Default = "CornerXSnake" }):OnChanged(function(v) Config.Pattern = v end)
Tabs.Farm:AddSlider("StepSpeed", { Title = "Tốc độ In-Field", Default = 54, Min = 20, Max = 110, Rounding = 0 }):OnChanged(function(v) Config.StepSpeed = v end)
Tabs.Farm:AddSlider("SprinklerCount", { Title = "Số Sprinkler (1=Tâm)", Default = 1, Min = 1, Max = 4, Rounding = 0 }):OnChanged(function(v)
    Config.SprinklerCount = v; lastSprinklerField = nil
end)
Tabs.Farm:AddToggle("AutoSprinkler", { Title = "Tự đặt Sprinkler Grid", Default = true }):OnChanged(function(v) Config.AutoSprinkler = v end)
Tabs.Farm:AddToggle("FallPrediction", { Title = "Đón đầu Token đang rơi", Default = true }):OnChanged(function(v) Config.FallPrediction = v end)
Tabs.Farm:AddToggle("PrioritizeParticles", { Title = "Crosshair Hold + Bubbles", Default = true }):OnChanged(function(v) Config.PrioritizeParticles = v end)

Tabs.Events:AddToggle("UseCannon", { Title = "Multi-Cannon + Parabolic Glider", Default = true }):OnChanged(function(v) Config.UseCannon = v end)
Tabs.Events:AddSlider("GliderSpeed", { Title = "Tốc độ lượn dù", Default = 54, Min = 30, Max = 90, Rounding = 0 }):OnChanged(function(v) Config.GliderSpeed = v end)
Tabs.Events:AddSlider("TweenSpeed", { Title = "Tốc độ Tween (Bay/Chuyển vùng)", Default = 85, Min = 40, Max = 150, Rounding = 0 }):OnChanged(function(v) Config.TweenSpeed = v end)
Tabs.Events:AddToggle("AutoEvents", { Title = "Săn Boss / Puffshroom / Sprout", Default = true }):OnChanged(function(v) Config.AutoEvents = v end)
Tabs.Events:AddToggle("AutoStickers", { Title = "Auto Sticker (Hidden + Printer)", Default = false }):OnChanged(function(v) Config.AutoStickers = v end)
Tabs.Events:AddToggle("AutoMobHunt", { Title = "Auto Mob Hunt", Default = false }):OnChanged(function(v) Config.AutoMobHunt = v end)
Tabs.Events:AddToggle("BossOrbit", { Title = "Grounded Boss Orbiting", Default = true }):OnChanged(function(v) Config.BossOrbit = v end)
Tabs.Events:AddToggle("AvoidMonsters", { Title = "Né quái (Clamped Repel)", Default = true }):OnChanged(function(v) Config.AvoidMonsters = v end)

Tabs.Resources:AddToggle("AutoClaimHive", { Title = "Tự nhận tổ trống (Claim Hive)", Default = true }):OnChanged(function(v) Config.AutoClaimHive = v end)
Tabs.Resources:AddToggle("AutoConvert", { Title = "Tự về tổ Convert khi đầy", Default = true }):OnChanged(function(v) Config.AutoConvert = v end)
Tabs.Resources:AddToggle("UseMicro", { Title = "Dùng Micro-Converter (95%+)", Default = false }):OnChanged(function(v) Config.UseMicroConverter = v end)
Tabs.Resources:AddToggle("AutoCoconut", { Title = "Auto Coconut", Default = false }):OnChanged(function(v) Config.AutoCoconut = v end)
Tabs.Resources:AddToggle("AutoGumdrops", { Title = "Auto Gumdrops", Default = false }):OnChanged(function(v) Config.AutoGumdrops = v end)
Tabs.Resources:AddToggle("AutoPlanters", { Title = "Auto Planters", Default = false }):OnChanged(function(v) Config.AutoPlanters = v end)
Tabs.Resources:AddToggle("AutoBoosters", { Title = "Auto Field Boosters", Default = false }):OnChanged(function(v) Config.AutoBoosters = v end)
Tabs.Resources:AddToggle("AutoDispensers", { Title = "Auto Dispensers & Clock", Default = false }):OnChanged(function(v) Config.AutoDispensers = v end)

Tabs.Tests:AddToggle("AntiBan", { Title = "Anti-Ban (Slowdown & Break)", Default = true }):OnChanged(function(v) Config.AntiBan = v end)
Tabs.Tests:AddToggle("SpoofAndFilter", { Title = "Spoof WalkSpeed/GetState + Filter", Default = false }):OnChanged(function(v) Config.SpoofAndFilter = v end)
Tabs.Tests:AddToggle("SimRadiusMax", { Title = "Max SimulationRadius", Default = false }):OnChanged(function(v) Config.SimRadiusMax = v; applyPhysicsTweaks() end)
Tabs.Tests:AddToggle("PhysicsDesync", { Title = "Physics Desync (FFlag)", Default = false }):OnChanged(function(v) Config.PhysicsDesync = v; applyPhysicsTweaks() end)
Tabs.Tests:AddToggle("MicroDesync", { Title = "Anchored Micro-Desync Test", Default = false }):OnChanged(function(v) Config.MicroDesync = v end)
Tabs.Tests:AddToggle("AntiAdmin", { Title = "Anti-Admin Detector", Default = false }):OnChanged(function(v) Config.AntiAdmin = v end)
Tabs.Tests:AddButton({ Title = "Fuzz ToyEvent (NaN/Inf/Spam)", Callback = function() testRemoteSanitization("ToyEvent") end })
Tabs.Tests:AddButton({ Title = "Fuzz PlayerActivesCommand", Callback = function() testRemoteSanitization("PlayerActivesCommand") end })
Tabs.Tests:AddButton({ Title = "Test Actor Injection (run_on_actor)", Callback = testActorInjection })
Tabs.Tests:AddButton({ Title = "Patch Tool Cooldown (getgc)", Callback = function()
    local n = patchMemoryKey("Cooldown", 0.05)
    Fluent:Notify({ Title = "Memory Patch", Content = "Đã sửa " .. n .. " bảng Cooldown.", Duration = 3 })
end })
Tabs.Tests:AddButton({ Title = "Server Hop", Callback = serverHop })
Tabs.Tests:AddToggle("RareESP", { Title = "Rare Event / Sticker ESP", Default = false }):OnChanged(function(v) Config.RareESP = v end)
Tabs.Tests:AddButton({ Title = "Unload Testbench", Callback = function() mainMaid:Clean() end })

if SaveManager and InterfaceManager then
    pcall(function()
        SaveManager:SetLibrary(Fluent); InterfaceManager:SetLibrary(Fluent)
        SaveManager:IgnoreThemeSettings()
        InterfaceManager:SetFolder("BSS_Testbench_v12"); SaveManager:SetFolder("BSS_Testbench_v12/configs")
        InterfaceManager:BuildInterfaceSection(Tabs.Settings); SaveManager:BuildConfigSection(Tabs.Settings)
    end)
end
Window:SelectTab(1)

--// 10. SAFE STEALTH HOOKS & ANTI-BAN SYSTEM
if typeof(hookmetamethod) == "function" and typeof(newcclosure) == "function" then
    local BLOCKED = { "SecurityLog", "ClientFlag", "AntiCheat", "Report", "BanEvent" }
    local oldIndex, oldNamecall

    oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
        if not checkcaller() and Config.SpoofAndFilter and typeof(self) == "Instance" and key == "WalkSpeed" then
            if oldIndex(self, "ClassName") == "Humanoid" then return 16 end
        end
        return oldIndex(self, key)
    end))

    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local m = getnamecallmethod()
        if not checkcaller() and typeof(self) == "Instance" then
            if Config.AntiBan and self == LocalPlayer and m == "Kick" then
                warn("[Anti-Ban] Đã chặn lệnh Kick từ Client!")
                return nil
            end
            if Config.SpoofAndFilter then
                if m == "GetState" and oldIndex(self, "ClassName") == "Humanoid" then
                    return Enum.HumanoidStateType.Running
                end
                if m == "FireServer" or m == "InvokeServer" then
                    local n = oldIndex(self, "Name")
                    for _, bad in ipairs(BLOCKED) do
                        if string.find(n, bad, 1, true) then return nil end
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end))
end

local AntiBanState = { RecentRollbacks = {}, CooldownUntil = 0, SessionStart = os.clock(), SavedMode = nil }
local lastMonPos = nil

mainMaid:Give(RunService.Heartbeat:Connect(function()
    local _, root = getCharFast()
    if not root then return end
    if lastMonPos and (root.Position - lastMonPos).Magnitude > 18 then
        local now = os.clock()
        warn("[Rollback Monitor] Server kéo về!")
        if Config.AntiBan and Config.Enabled then
            table.insert(AntiBanState.RecentRollbacks, now)
            for i = #AntiBanState.RecentRollbacks, 1, -1 do
                if now - AntiBanState.RecentRollbacks[i] > 15 then table.remove(AntiBanState.RecentRollbacks, i) end
            end
            if #AntiBanState.RecentRollbacks >= Config.MaxRollbacksBeforeSlow then
                AntiBanState.CooldownUntil = now + 20
                if Config.FieldMode ~= "MoveTo" then
                    AntiBanState.SavedMode = Config.FieldMode
                    Config.FieldMode = "MoveTo"
                end
                Config.StepSpeed = math.min(Config.StepSpeed, 28)
                Fluent:Notify({ Title = "Anti-Ban Triggered", Content = "Server kéo về -> Hạ sang MoveTo (28) trong 20s.", Duration = 5 })
            end
        end
    end
    lastMonPos = root.Position
end))

--// 11. CÁC LUỒNG CHẠY ĐỘC LẬP (AUTO DIG, ANTI-BAN BREAK & MAIN SCHEDULER)
local running = true
mainMaid:Give(function()
    running = false; Config.Enabled = false; Config.MicroDesync = false; activeStepTarget = nil
    Config.PhysicsDesync = false; applyPhysicsTweaks()
    pcall(function() Fluent:Destroy() end)
end)
env.BSS_V12Cleanup = function() mainMaid:Clean() end

-- Luồng Auto Dig độc lập
task.spawn(function()
    while running do
        if Config.Enabled and Config.AutoDig then
            local char, _, hum = getCharFast()
            if char and hum and hum.Health > 0 and not (Config.AutoConvert and getBagRatio() >= 1) then
                ensureToolAndSwing(char, hum)
                if Config.FastDigRemote then
                    local ev = ReplicatedStorage:FindFirstChild("Events")
                    local tc = ev and ev:FindFirstChild("ToolCollect")
                    if tc and tc:IsA("RemoteEvent") then pcall(tc.FireServer, tc) end
                end
            end
        end
        task.wait(Config.DigInterval + rng:NextNumber(0.01, 0.05))
    end
end)

-- Luồng Anti-Ban Recovery & Session Break
task.spawn(function()
    while running do
        if Config.AntiBan and Config.Enabled then
            local now = os.clock()
            if AntiBanState.SavedMode and now >= AntiBanState.CooldownUntil then
                Config.FieldMode = AntiBanState.SavedMode
                Config.StepSpeed = math.min(Config.StepSpeed, Config.SafeMaxSpeed)
                AntiBanState.SavedMode = nil
            end
            if (now - AntiBanState.SessionStart) >= (Config.SessionBreakEveryMin * 60) then
                local was = Config.Enabled
                Config.Enabled = false; activeStepTarget = nil
                local brk = rng:NextInteger(120, 180)
                Fluent:Notify({ Title = "Anti-Ban Break", Content = "Tạm nghỉ " .. brk .. "s giả lập người thật.", Duration = 6 })
                task.wait(brk)
                AntiBanState.SessionStart = os.clock()
                Config.Enabled = was
            end
        end
        task.wait(2)
    end
end)

local lastQuestCheck, lastPollenVal, lastPollenTime = 0, 0, os.clock()
local pendingTurnInNPC = nil

local function getHivePadPos(hive)
    local pad = hive:FindFirstChild("Platform") or hive:FindFirstChild("SpawnPos") or hive.PrimaryPart or hive:FindFirstChildWhichIsA("BasePart")
    if not pad then return nil, nil end
    local pos = pad:IsA("CFrameValue") and pad.Value.Position or (pad:IsA("Vector3Value") and pad.Value) or pad.Position
    return pos, pad
end

local function triggerInteractables(container)
    for _, d in ipairs(container:GetDescendants()) do
        if d:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, d)
        elseif d:IsA("ClickDetector") and typeof(fireclickdetector) == "function" then
            pcall(fireclickdetector, d)
        end
    end
end

local function hasOwnedHive(hives, sp)
    local myHive = LocalPlayer:FindFirstChild("Honeycomb")
    if myHive and myHive.Value ~= nil then return true end
    if sp and sp.Value and typeof(sp.Value) == "CFrame" and sp.Value.Position.Magnitude > 5 then return true end
    if hives then
        for _, hive in ipairs(hives:GetChildren()) do
            local owner = hive:FindFirstChild("Owner")
            if owner and owner.Value == LocalPlayer then return true end
        end
    end
    return false
end

local function ensureHiveClaimed()
    if not Config.AutoClaimHive then return true end
    local hives = Workspace:FindFirstChild("Honeycombs")
    local sp = LocalPlayer:FindFirstChild("SpawnPos")
    if hasOwnedHive(hives, sp) then return true end

    local ev = ReplicatedStorage:FindFirstChild("Events")
    local claimEv = ev and ev:FindFirstChild("ClaimHive")
    if not hives or not claimEv then return false end

    local _, root = getCharFast()
    local emptyHives = {}
    for _, hive in ipairs(hives:GetChildren()) do
        local owner = hive:FindFirstChild("Owner")
        local hiveID = hive:FindFirstChild("HiveID")
        if owner and owner.Value == nil and hiveID then
            local padPos = getHivePadPos(hive)
            local dist = (root and padPos) and (root.Position - padPos).Magnitude or 9999
            table.insert(emptyHives, { Hive = hive, Owner = owner, ID = hiveID.Value, Pos = padPos, Dist = dist })
        end
    end
    table.sort(emptyHives, function(a, b) return a.Dist < b.Dist end)

    for _, item in ipairs(emptyHives) do
        if item.Owner.Value ~= nil then continue end
        -- Thử gọi trực tiếp trước (nếu Server không check khoảng cách)
        pcall(claimEv.FireServer, claimEv, item.ID)
        task.wait(0.25)
        if hasOwnedHive(hives, sp) then return true end

        -- Chạy tới tổ trống gần nhất (hủy ngay nếu có người khác nhận mất)
        if item.Pos then
            activeStepTarget = nil
            smartTravel(item.Pos + Vector3.new(0, 3, 0), nil, function()
                return not Config.AutoClaimHive or item.Owner.Value ~= nil
            end)
            if item.Owner.Value ~= nil then continue end

            local _, curRoot, hum = getCharFast()
            if curRoot and hum and (curRoot.Position - item.Pos).Magnitude > 6 then
                hum:MoveTo(item.Pos + Vector3.new(0, 2, 0))
                local t0 = os.clock()
                while (curRoot.Position - item.Pos).Magnitude > 6 and os.clock() - t0 < 2 and item.Owner.Value == nil do
                    task.wait(0.05)
                end
            end
            if item.Owner.Value ~= nil then continue end

            triggerInteractables(item.Hive)
            pcall(claimEv.FireServer, claimEv, item.ID)
            task.wait(0.45)
            if hasOwnedHive(hives, sp) then return true end
        end
    end
    return false
end

task.spawn(function()
    while running do
        if Config.Enabled then
            local char, root, hum = getCharFast()
            if char and root and hum and hum.Health > 0 then
                ensureHiveClaimed()
                runBackgroundResources()

                if Config.AutoQuest and (os.clock() - lastQuestCheck >= 4) then
                    lastQuestCheck = os.clock()
                    local qField, needsGoo, readyNPC = getOptimalQuestState()
                    if needsGoo then Config.AutoGumdrops = true end
                    pendingTurnInNPC = readyNPC
                    if qField and qField ~= Config.TargetField then
                        Config.TargetField = qField; lastSprinklerField = nil
                    end
                end

                -- Tự động tới NPC trả & nhận Quest mới theo cooldown từng NPC
                if Config.AutoQuest and pendingTurnInNPC then
                    local npcName = pendingTurnInNPC
                    local npcs = Workspace:FindFirstChild("NPCs")
                    local npcModel = npcs and npcs:FindFirstChild(npcName)
                    local npcPart = npcModel and (npcModel:FindFirstChild("HumanoidRootPart") or npcModel:FindFirstChild("Platform") or npcModel.PrimaryPart or npcModel:FindFirstChildWhichIsA("BasePart"))
                    if npcPart then
                        activeStepTarget = nil
                        if smartTravel(npcPart.Position + Vector3.new(0, 3, 0), nil, function() return not Config.AutoQuest end) then
                            local _, curRoot = getCharFast()
                            if curRoot and (curRoot.Position - npcPart.Position).Magnitude <= 14 then
                                npcTurnInCooldown[npcName] = os.clock()
                                triggerInteractables(npcModel)
                                local ev = ReplicatedStorage:FindFirstChild("Events")
                                local completeEv = ev and ev:FindFirstChild("CompleteQuestFromPool")
                                local retrieveEv = ev and ev:FindFirstChild("RetrieveQuest")
                                if completeEv then pcall(completeEv.FireServer, completeEv, npcName) end
                                task.wait(0.35)
                                if retrieveEv then pcall(retrieveEv.FireServer, retrieveEv, npcName) end
                                pendingTurnInNPC = nil
                                lastQuestCheck = 0 -- Quét lại quest mới ngay lập tức
                            end
                        end
                    end
                end

                local bag = getBagRatio()
                if Config.UseMicroConverter and bag >= 0.95 then
                    triggerItemIfReady("Micro-Converter", 5)
                end

                if Config.AutoConvert and bag >= 1 then
                    activeStepTarget = nil; lastSprinklerField = nil
                    local sp = LocalPlayer:FindFirstChild("SpawnPos")
                    if sp and sp.Value and typeof(sp.Value) == "CFrame" and sp.Value.Position.Magnitude > 1 then
                        if smartTravel(sp.Value.Position, nil, function() return getBagRatio() < 1 end) then
                            local ev = ReplicatedStorage:FindFirstChild("Events")
                            local cmd = ev and ev:FindFirstChild("PlayerHiveCommand")
                            if cmd then cmd:FireServer("ToggleHoneyMaking") end
                            repeat task.wait(0.5) until not running or not Config.Enabled or getBagRatio() <= 0.02
                            task.wait(1.2)
                        end
                    end
                else
                    local evt = scanWorldEvents()
                    if evt and evt.Part and evt.Part.Parent then
                        if (root.Position - evt.Part.Position).Magnitude > 45 then
                            activeStepTarget = nil
                            smartTravel(evt.Part.Position + Vector3.new(0, 4, 0), nil, function() return not evt.Part.Parent end)
                        elseif (evt.Kind == "Boss" or evt.Kind == "Mob") and Config.BossOrbit then
                            orbitAng += 0.38
                            local op = evt.Part.Position + Vector3.new(math.cos(orbitAng)*Config.OrbitRadius, 0, math.sin(orbitAng)*Config.OrbitRadius)
                            if Config.FieldMode == "VelocityStep" or Config.FieldMode == "CFrameStep" then
                                activeStepTarget = op
                            else
                                activeStepTarget = nil; hum:MoveTo(op)
                            end
                            if rng:NextNumber() < 0.2 then hum.Jump = true end
                        else
                            local tPos = selectBestInFieldTarget(nil, root.Position, char)
                            local dest = tPos or evt.Part.Position
                            if Config.FieldMode == "VelocityStep" or Config.FieldMode == "CFrameStep" then
                                activeStepTarget = dest
                            else
                                activeStepTarget = nil; hum:MoveTo(dest)
                            end
                        end
                    else
                        local zones = Workspace:FindFirstChild("FlowerZones")
                        local field = zones and zones:FindFirstChild(Config.TargetField)
                        if field then
                            if not isInsideField(root.Position, field) then
                                activeStepTarget = nil
                                smartTravel(field.Position + Vector3.new(0, 4, 0), Config.TargetField, function() return getBagRatio() >= 1 end)
                            else
                                placeSprinklerGrid(field)
                                if Config.AutoCoconut then triggerItemIfReady("Coconut", 25) end
                                if Config.AutoGumdrops then triggerItemIfReady("Gumdrops", 3) end

                                local stats = LocalPlayer:FindFirstChild("CoreStats")
                                local pol = stats and stats:FindFirstChild("Pollen")
                                if pol then
                                    if pol.Value ~= lastPollenVal then
                                        lastPollenVal = pol.Value; lastPollenTime = os.clock()
                                    elseif os.clock() - lastPollenTime > 3.5 then
                                        hum.Jump = true; lastPollenTime = os.clock()
                                    end
                                end

                                if Config.FieldMode == "TouchInterest" and typeof(firetouchinterest) == "function" then
                                    activeStepTarget = nil
                                    for tok in pairs(CachedTokens) do
                                        if isTokenUsable(tok, field, root.Position, os.clock()) and tok:FindFirstChildOfClass("TouchTransmitter") then
                                            firetouchinterest(root, tok, 0); firetouchinterest(root, tok, 1)
                                        end
                                    end
                                else
                                    local tPos, tokObj = selectBestInFieldTarget(field, root.Position, char)
                                    if tokObj ~= currentTrackedToken then
                                        currentTrackedToken = tokObj; tokenStartTime = os.clock()
                                    elseif tokObj and (os.clock() - tokenStartTime > 1.5) then
                                        TokenBlacklist[tokObj] = os.clock() + 5
                                        currentTrackedToken = nil; tPos = nil
                                    end

                                    local dest = applyMonsterAvoidance(tPos or getNextPatternPos(field), field)
                                    if Config.FieldMode == "VelocityStep" or Config.FieldMode == "CFrameStep" then
                                        activeStepTarget = dest
                                    else
                                        activeStepTarget = nil; hum:MoveTo(dest)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        else
            activeStepTarget = nil
        end
        task.wait(rng:NextNumber(0.08, 0.16))
    end
end)
