local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Window = Fluent:CreateWindow({
    Title = "THAI X LIVE PRO",
    SubTitle = "Blox Fruits 2026",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local GuiFrame = game:GetService("CoreGui").Fluent.Main
GuiFrame.Size = UDim2.fromOffset(0, 0)
GuiFrame.AnchorPoint = Vector2.new(0.5, 0.5)
GuiFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
game:GetService("TweenService"):Create(GuiFrame, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(580, 460)}):Play()

local Tabs = {
    Main = Window:AddTab({ Title = "Auto Farm", Icon = "home" }),
    Combat = Window:AddTab({ Title = "Combat PvP", Icon = "sword" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

local ToggleFarm = Tabs.Main:AddToggle("ThaiFarm", {Title = "THAI | Auto Farm Level", Default = false})
ToggleFarm:OnChanged(function() _G.AutoFarm = Fluent.Options.ThaiFarm.Value end)

local ToggleAttack = Tabs.Combat:AddToggle("ThaiFastAttack", {Title = "THAI | Fast Attack", Default = false})
ToggleAttack:OnChanged(function() _G.FastAttack = Fluent.Options.ThaiFastAttack.Value end)

local TogglePvP = Tabs.Combat:AddToggle("ThaiAutoPvP", {Title = "THAI | Auto PvP Ghost", Default = false})
TogglePvP:OnChanged(function() _G.ThaiAutoPvP = Fluent.Options.ThaiAutoPvP.Value end)

local ToggleGunAim = Tabs.Combat:AddToggle("ThaiGunAim", {Title = "THAI | Bắn Siêu Nhân", Default = false})
ToggleGunAim:OnChanged(function() _G.ThaiGunAim = Fluent.Options.ThaiGunAim.Value end)

local ToggleSafe = Tabs.Settings:AddToggle("ThaiSafe", {Title = "THAI | Safe Mode", Default = false})
ToggleSafe:OnChanged(function() _G.ThaiSafeMode = Fluent.Options.ThaiSafe.Value end)

local remote, idremote
for _, v in next, ({game.ReplicatedStorage.Util, game.ReplicatedStorage.Common, game.ReplicatedStorage.Remotes}) do
    for _, n in next, v:GetChildren() do
        if n:IsA("RemoteEvent") and n:GetAttribute("Id") then
            remote, idremote = n, n:GetAttribute("Id")
        end
    end
end

function GetClosestPlayer()
    local target, dist = nil, 1000
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= game.Players.LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character.Humanoid.Health > 0 then
            local m = (v.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if m < dist then dist = m; target = v end
        end
    end
    return target
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if _G.ThaiGunAim and method == "FireServer" and tostring(self) == "RemoteEvent" then
        local target = GetClosestPlayer()
        if target then
            args[1] = target.Character.HumanoidRootPart.Position
            return oldNamecall(self, unpack(args))
        end
    end
    return oldNamecall(self, ...)
end)

task.spawn(function()
    while task.wait(0.05) do
        if _G.FastAttack then
            pcall(function()
                local char = game.Players.LocalPlayer.Character
                local root = char.HumanoidRootPart
                local parts = {}
                for _, x in ipairs({workspace.Enemies, workspace.Characters}) do
                    for _, v in ipairs(x:GetChildren()) do
                        if v ~= char and v:FindFirstChild("HumanoidRootPart") and (v.HumanoidRootPart.Position - root.Position).Magnitude <= 60 then
                            for _, _v in ipairs(v:GetChildren()) do if _v:IsA("BasePart") then parts[#parts+1] = {v, _v} end end
                        end
                    end
                end
                if #parts > 0 then
                    game.ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()
                    game.ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(parts[1][1].Head, parts, {}, tostring(game.Players.LocalPlayer.UserId):sub(2,4))
                end
            end)
        end
    end
end)

task.spawn(function()
    while task.wait(0.9) do
        if _G.ThaiAutoPvP then
            local target = GetClosestPlayer()
            if target then
                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(math.random(0,360)), 0) * CFrame.new(0, 40, 40)
            end
        end
    end
end)

task.spawn(function()
    local escaping = false
    while task.wait(0.1) do
        if _G.ThaiSafeMode then
            local hum = game.Players.LocalPlayer.Character.Humanoid
            if hum.Health / hum.MaxHealth <= 0.25 and not escaping then
                escaping = true
                local hrp = game.Players.LocalPlayer.Character.HumanoidRootPart
                local last = hrp.CFrame
                hrp.CFrame = CFrame.new(math.random(5000,10000), 2000, math.random(5000,10000))
                repeat task.wait() until hum.Health / hum.MaxHealth >= 0.95
                hrp.CFrame = last
                escaping = false
            end
        end
    end
end)

function CheckQuest()
    local lvl = game.Players.LocalPlayer.Data.Level.Value
    if lvl < 10 then 
        NameQuest = "BanditQuest1"; CFrameQuest = CFrame.new(1059, 15, 1549); CFrameMon = CFrame.new(1145, 17, 1630)
    elseif lvl < 15 then 
        NameQuest = "JungleQuest"; CFrameQuest = CFrame.new(-1598, 36, 153); CFrameMon = CFrame.new(-1448, 22, 161)
    end
end

spawn(function()
    while task.wait() do
        if _G.AutoFarm then
            pcall(function()
                CheckQuest()
                local hrp = game.Players.LocalPlayer.Character.HumanoidRootPart
                if not game.Players.LocalPlayer.PlayerGui.Main.Quest.Visible then
                    hrp.CFrame = CFrameQuest
                    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StartQuest", NameQuest, 1)
                else
                    hrp.CFrame = CFrameMon
                end
            end)
        end
    end
end)

Fluent:Notify({Title = "THAI X LIVE", Content = "Script Ready", Duration = 5})
Window:SelectTab(1)
