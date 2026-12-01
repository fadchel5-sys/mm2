-- ==========================================
-- FIXED VERSION ДЛЯ ЭКЗЕКЬЮТОРА (XENO)
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Settings = { ESP = false, Aimbot = false, Smoothness = 0.2 }

-- 1. БЕЗОПАСНОЕ СОЗДАНИЕ МЕНЮ (В CoreGui)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MonakhovMenu_Private"
ScreenGui.ResetOnSpawn = false

-- Пытаемся спрятать в CoreGui (защита от обнаружения)
local success = pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 220)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(14, 16, 23)
Title.Text = "  Александр Монахов | MM2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- Кнопки-тумблеры
local function createToggle(name, yPos, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.8, 0, 0, 35)
    Btn.Position = UDim2.new(0.1, 0, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(42, 45, 58)
    Btn.Text = name .. ": ВЫКЛ"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 14
    Btn.Parent = MainFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = Btn

    local isToggled = false
    Btn.MouseButton1Click:Connect(function()
        isToggled = not isToggled
        if isToggled then
            Btn.Text = name .. ": ВКЛ"
            Btn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
        else
            Btn.Text = name .. ": ВЫКЛ"
            Btn.BackgroundColor3 = Color3.fromRGB(42, 45, 58)
        end
        callback(isToggled)
    end)
end

createToggle("ESP (Сквозь стены)", 60, function(state) Settings.ESP = state end)
createToggle("Aimbot (Наводка)", 105, function(state) Settings.Aimbot = state end)

-- Открытие/закрытие на RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- 2. ESP БЕЗОПАСНЫЙ (Через 2D-текст на экране, чтобы не крашить игру)
local espCache = {}

local function updateESP()
    -- Очищаем старые метки
    for playerName, gui in pairs(espCache) do
        if not Settings.ESP or not Players:FindFirstChild(playerName) then
            gui:Destroy()
            espCache[playerName] = nil
        end
    end

    if not Settings.ESP then return end

    -- Создаем новые метки
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if not espCache[player.Name] then
                local TextGui = Instance.new("TextLabel")
                TextGui.Parent = ScreenGui
                TextGui.BackgroundTransparency = 1
                TextGui.Size = UDim2.new(0, 100, 0, 20)
                TextGui.Font = Enum.Font.GothamBold
                TextGui.TextSize = 14
                TextGui.TextColor3 = Color3.fromRGB(255, 50, 50)
                TextGui.TextStrokeTransparency = 0
                TextGui.Text = player.Name
                TextGui.Visible = false
                espCache[player.Name] = TextGui
            end
            
            local head = player.Character.Head
            local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                espCache[player.Name].Position = UDim2.new(0, screenPos.X - 50, 0, screenPos.Y - 20)
                espCache[player.Name].Visible = true
            else
                espCache[player.Name].Visible = false
            end
        end
    end
end

-- 3. AIMBOT БЕЗОПАСНЫЙ
local function getClosestPlayer()
    local closestDist = math.huge
    local closestHead = nil
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = myChar.HumanoidRootPart.Position

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if head and humanoid and humanoid.Health > 0 then
                local dist = (myPos - head.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closestHead = head
                end
            end
        end
    end
    return closestHead
end

-- 4. ГЛАВНЫЙ ЦИКЛ (Обернут в pcall, чтобы не крашить игру)
RunService.RenderStepped:Connect(function()
    pcall(function()
        updateESP()
        
        if Settings.Aimbot then
            local target = getClosestPlayer()
            if target then
                local lookAt = CFrame.lookAt(Camera.CFrame.Position, target.Position)
                Camera.CFrame = Camera.CFrame:Lerp(lookAt, Settings.Smoothness)
            end
        end
    end)
end)
