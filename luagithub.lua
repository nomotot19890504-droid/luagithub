-- [[ FTAP: Pallet Wings Hub - Fixed Version ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- 重複削除
if CoreGui:FindFirstChild("GitLuaHub") then CoreGui.GitLuaHub:Destroy() end

-- UI作成
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GitLuaHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 150)
Main.Position = UDim2.new(0.5, -130, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Main.Active = true
Main.Draggable = true 
Main.Parent = ScreenGui

local UICorner = Instance.new("UICorner", Main)
UICorner.CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "PALLET WINGS HUB"
Title.TextColor3 = Color3.fromRGB(255, 180, 50)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.BackgroundTransparency = 1
Title.Parent = Main

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 200, 0, 50)
ToggleBtn.Position = UDim2.new(0.5, -100, 0.5, -10)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
ToggleBtn.Text = "羽を出す"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamSemibold
ToggleBtn.TextSize = 14
ToggleBtn.Parent = Main

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)

-- 羽の変数
local active = false
local motors = {}
local wingModel = nil
local connection = nil

-- 羽を生成するメイン処理
local function spawnWings()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then 
        warn("Character not found!")
        return 
    end
    
    wingModel = Instance.new("Model", char)
    wingModel.Name = "CustomPalletWings"

    local function create(side, idx, last)
        local sm = (side == "Left" and -1 or 1)
        local b = Instance.new("Part", wingModel)
        b.Size = Vector3.new(0.1, 0.1, 0.1)
        b.Transparency = 1
        b.CanCollide = false
        b.Massless = true
        
        for i = -1, 1 do
            local p = Instance.new("Part", b)
            p.Size = Vector3.new(2.8, 0.15, 0.4)
            p.Color = Color3.fromRGB(163, 124, 86)
            p.Material = Enum.Material.Wood
            p.CanCollide = false
            p.Massless = true
            local w = Instance.new("Weld", p)
            w.Part0 = b
            w.Part1 = p
            w.C0 = CFrame.new(0, 0, i * 0.75)
        end
        
        local m = Instance.new("Motor6D", last)
        m.Part0 = last
        m.Part1 = b
        -- 接続位置を少し調整（HumanoidRootPartから生やす）
        if idx == 1 then
            m.C0 = CFrame.new(0.6 * sm, 1, 0.4) * CFrame.Angles(0, math.rad(90 * sm), 0)
        else
            m.C0 = CFrame.new(0, 0, 2.3)
        end
        table.insert(motors, {m = m, i = idx, s = sm})
        return b
    end

    local hrp = char.HumanoidRootPart
    local l, r = hrp, hrp
    for i = 1, 3 do 
        l = create("Left", i, l)
        r = create("Right", i, r) 
    end
    
    connection = RunService.RenderStepped:Connect(function()
        if not wingModel or not wingModel.Parent then return end
        local t = tick() * 3.5
        for _, d in ipairs(motors) do
            d.m.C1 = CFrame.Angles(0, math.sin(t - (d.i * 0.4)) * math.rad(35) * d.s, 0)
        end
    end)
end

-- ボタンクリックのイベントを修正
ToggleBtn.MouseButton1Click:Connect(function()
    active = not active
    if active then
        ToggleBtn.Text = "羽を消す"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(100, 50, 50)
        spawnWings()
    else
        ToggleBtn.Text = "羽を出す"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
        if wingModel then wingModel:Destroy() end
        if connection then connection:Disconnect() end
        motors = {}
    end
end)