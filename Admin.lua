--[[
    ULTIMATE CONTROL - SURVIVE THE APOCALYPSE
]]
 
-- Inisialisasi
local Player = game.Players.LocalPlayer
local Mouse = Player:GetMouse()
 
-- Services
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
 
-- Variables for Fly
local flying = false
local flyBodyVelocity = nil
local flyConnection = nil
local Noclip = false
 
-- Variables for Spawning
local SelectedPlayer = nil
local ZombieType = nil
local ZombieModelList = {}
 
-- Fungsi buat nyari model zombie asli (biar damagenya real)
local function GetZombieModel()
    -- Cek kalo udah pernah di-cache
    if ZombieType then return ZombieType end
    -- Cari di berbagai folder
    local searchFolders = {Workspace, ReplicatedStorage, game:GetService("Lighting")}
    for _, folder in pairs(searchFolders) do
        for _, child in pairs(folder:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
                if child.Name:lower():find("zombie") or child.Name:lower():find("zomb") then
                    ZombieType = child
                    return ZombieType
                end
            end
        end
    end
    -- Fallback: Clone dari zombie yg ada di workspace
    for _, child in pairs(Workspace:GetDescendants()) do
        if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
            if child.Name:lower():find("zombie") or child.Name:lower():find("zomb") then
                ZombieType = child
                return ZombieType
            end
        end
    end
    return nil
end
 
-- Fungsi Spawn Zombie ke Player target
local function SpawnZombieAt(TargetPlayer)
    if not TargetPlayer or not TargetPlayer.Character or not TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        Player.Chat:Chat(" [Master Control] ❌ Target tidak valid", "All")
        return false
    end
    
    local ZombieToClone = GetZombieModel()
    if not ZombieToClone then
        Player.Chat:Chat(" [Master Control] ❌ Gagal menemukan model zombie!", "All")
        return
    end
    
    local TargetPos = TargetPlayer.Character.HumanoidRootPart.Position
    local NewZombie = ZombieToClone:Clone()
    NewZombie.Parent = Workspace
    
    local Humanoid = NewZombie:FindFirstChildOfClass("Humanoid")
    if Humanoid then
        Humanoid.WalkSpeed = 30
        Humanoid.JumpPower = 0
    end
    
    local PrimaryPart = NewZombie:FindFirstChild("HumanoidRootPart") or NewZombie:FindFirstChildWhichIsA("BasePart")
    if PrimaryPart then
        local Offset = Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
        PrimaryPart.CFrame = CFrame.new(TargetPos + Offset)
    else
        NewZombie:SetPrimaryPartCFrame(CFrame.new(TargetPos))
    end
    
    Player.Chat:Chat(" [Master Control] 🧟 Zombie telah dikirim untuk menjemput " .. TargetPlayer.Name, "All")
    return true
end
 
-- ========== DEDICATION TO MAKE GUI WORK ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AmbatukamUltimate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = Player.PlayerGui
 
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 450, 0, 550)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -275)
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 4
MainFrame.BorderColor3 = Color3.fromRGB(255, 0, 0)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
 
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.Text = "🔥 ULTIMATE CONTROL - MASTER ZOMBIE 🔥"
Title.TextColor3 = Color3.fromRGB(255, 50, 50)
Title.BackgroundColor3 = Color3.fromRGB(30, 0, 0)
Title.BackgroundTransparency = 0
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.BorderSizePixel = 1
Title.Parent = MainFrame
 
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -45, 0, 5)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
CloseBtn.BackgroundTransparency = 0
CloseBtn.Font = Enum.Font.Bold
CloseBtn.TextSize = 20
CloseBtn.Parent = MainFrame
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    if flying then
        flying = false
        if flyBodyVelocity then flyBodyVelocity:Destroy() end
    end
end)
 
-- Fly & Noclip Section
local FlyBtn = Instance.new("TextButton")
FlyBtn.Size = UDim2.new(0.45, 0, 0, 40)
FlyBtn.Position = UDim2.new(0.03, 0, 0, 55)
FlyBtn.Text = "🕊️ FLY: OFF"
FlyBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
FlyBtn.TextColor3 = Color3.fromRGB(255,255,255)
FlyBtn.Font = Enum.Font.GothamBold
FlyBtn.TextSize = 16
FlyBtn.Parent = MainFrame
 
local NoclipBtn = Instance.new("TextButton")
NoclipBtn.Size = UDim2.new(0.45, 0, 0, 40)
NoclipBtn.Position = UDim2.new(0.52, 0, 0, 55)
NoclipBtn.Text = "🚪 NOCLIP: OFF"
NoclipBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
NoclipBtn.TextColor3 = Color3.fromRGB(255,255,255)
NoclipBtn.Font = Enum.Font.GothamBold
NoclipBtn.TextSize = 16
NoclipBtn.Parent = MainFrame
 
local startFly = function()
    if not Player.Character then return end
    local HumanoidRootPart = Player.Character:FindFirstChild("HumanoidRootPart")
    if not HumanoidRootPart then return end
    flyBodyVelocity = Instance.new("BodyVelocity")
    flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBodyVelocity.Velocity = Vector3.new(0,0,0)
    flyBodyVelocity.Parent = HumanoidRootPart
    if flyConnection then flyConnection:Disconnect() end
    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not flyBodyVelocity or not flyBodyVelocity.Parent then
            if flyConnection then flyConnection:Disconnect() end
            return
        end
        local MoveDirection = Vector3.new(
            (Mouse.X - (Workspace.CurrentCamera.ViewportSize.X / 2)) / (Workspace.CurrentCamera.ViewportSize.X / 2),
            (Mouse.Y - (Workspace.CurrentCamera.ViewportSize.Y / 2)) / (Workspace.CurrentCamera.ViewportSize.Y / 2),
            0
        )
        local CameraCFrame = Workspace.CurrentCamera.CFrame
        local Forward = CameraCFrame.LookVector
        local Right = CameraCFrame.RightVector
        local Up = CameraCFrame.UpVector
        local Vel = Vector3.new()
        if UIS:IsKeyDown(Enum.KeyCode.W) then Vel = Vel + Forward end
        if UIS:IsKeyDown(Enum.KeyCode.S) then Vel = Vel - Forward end
        if UIS:IsKeyDown(Enum.KeyCode.D) then Vel = Vel + Right end
        if UIS:IsKeyDown(Enum.KeyCode.A) then Vel = Vel - Right end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then Vel = Vel + Up end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then Vel = Vel - Up end
        if Vel.Magnitude > 0 then
            Vel = Vel.Unit * 60
        end
        flyBodyVelocity.Velocity = Vel
    end)
end
 
FlyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    if flying then
        FlyBtn.Text = "🕊️ FLY: ON"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(0,150,0)
        startFly()
    else
        FlyBtn.Text = "🕊️ FLY: OFF"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
        if flyBodyVelocity then flyBodyVelocity:Destroy() end
    end
end)
 
local function setNoclip(state)
    Noclip = state
    if Noclip then
        local SteppedConnection
        SteppedConnection = RunService.Stepped:Connect(function()
            if not Noclip then SteppedConnection:Disconnect() return end
            if Player.Character then
                for _, v in pairs(Player.Character:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end
        end)
    else
        if Player.Character then
            for _, v in pairs(Player.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end
    end
end
 
NoclipBtn.MouseButton1Click:Connect(function()
    Noclip = not Noclip
    if Noclip then
        NoclipBtn.Text = "🚪 NOCLIP: ON"
        NoclipBtn.BackgroundColor3 = Color3.fromRGB(0,150,0)
    else
        NoclipBtn.Text = "🚪 NOCLIP: OFF"
        NoclipBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
    end
    setNoclip(Noclip)
end)
 
-- Player List
local PlayerListFrame = Instance.new("ScrollingFrame")
PlayerListFrame.Size = UDim2.new(0.9, 0, 0, 250)
PlayerListFrame.Position = UDim2.new(0.05, 0, 0, 105)
PlayerListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
PlayerListFrame.BackgroundTransparency = 0
PlayerListFrame.BorderSizePixel = 2
PlayerListFrame.BorderColor3 = Color3.fromRGB(150,0,0)
PlayerListFrame.Parent = MainFrame
 
local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Parent = PlayerListFrame
PlayerListLayout.Padding = UDim.new(0, 6)
 
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0.9, 0, 0, 35)
StatusLabel.Position = UDim2.new(0.05, 0, 0, 370)
StatusLabel.Text = "Pilih target player yang malang..."
StatusLabel.TextColor3 = Color3.fromRGB(255,200,100)
StatusLabel.BackgroundTransparency = 0
StatusLabel.BackgroundColor3 = Color3.fromRGB(0,0,0)
StatusLabel.Font = Enum.Font.SourceSansBold
StatusLabel.TextSize = 14
StatusLabel.Parent = MainFrame
 
local SpawnBtn = Instance.new("TextButton")
SpawnBtn.Size = UDim2.new(0.8, 0, 0, 55)
SpawnBtn.Position = UDim2.new(0.1, 0, 0, 420)
SpawnBtn.Text = "🧟 KIRIM ZOMBIE 🧟"
SpawnBtn.TextColor3 = Color3.fromRGB(255,255,255)
SpawnBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
SpawnBtn.BackgroundTransparency = 0
SpawnBtn.Font = Enum.Font.GothamBold
SpawnBtn.TextSize = 20
SpawnBtn.Parent = MainFrame
 
local function RefreshPlayerList()
    for _, child in pairs(PlayerListFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player then
            local Btn = Instance.new("TextButton")
            Btn.Size = UDim2.new(1, -10, 0, 40)
            Btn.Text = "👤 " .. p.Name
            if SelectedPlayer == p then
                Btn.BackgroundColor3 = Color3.fromRGB(180,0,0)
            else
                Btn.BackgroundColor3 = Color3.fromRGB(50,50,80)
            end
            Btn.BackgroundTransparency = 0
            Btn.TextColor3 = Color3.fromRGB(255,255,255)
            Btn.Font = Enum.Font.SourceSansBold
            Btn.TextSize = 16
            Btn.Parent = PlayerListFrame
            Btn.MouseButton1Click:Connect(function()
                SelectedPlayer = p
                StatusLabel.Text = "🎯 Target: " .. p.Name .. " (Siap jadi bancian)"
                RefreshPlayerList()
            end)
        end
    end
    local CanvasHeight = PlayerListLayout.AbsoluteContentSize.Y
    PlayerListFrame.CanvasSize = UDim2.new(0, 0, 0, CanvasHeight + 10)
end
 
SpawnBtn.MouseButton1Click:Connect(function()
    if not SelectedPlayer then
        StatusLabel.Text = "⚠️ Belum milih target, banci!"
        Player.Chat:Chat(" [Master Control] ⚠️ Belum milih target, banci!", "All")
        return
    end
    SpawnZombieAt(SelectedPlayer)
end)
 
RefreshPlayerList()
spawn(function()
    while ScreenGui and ScreenGui.Parent do
        wait(3)
        RefreshPlayerList()
    end
end)
 
game:GetService("ContextActionService"):BindAction("UltimateSpawn", function()
    if SelectedPlayer then
        SpawnZombieAt(SelectedPlayer)
    end
end, false, Enum.KeyCode.P)
 
Player.Chat:Chat(" [Master Control] 🔥 ULTIMATE CONTROL AKTIF! Tekan P untuk spam zombie!", "All")
StatusLabel.Text = "✅ SIAP! Pilih target, klik KIRIM ZOMBIE, atau spam P"