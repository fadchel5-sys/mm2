-- ==========================================
-- МЕНЮ И ЧИТЫ ДЛЯ ЛОКАЛЬНОЙ ИГРЫ (ROBLOX STUDIO)
-- Игра: Таня (Murder Mystery 2)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Настройки
local Settings = {
    ESP = false,
    Aimbot = false,
    AimbotSmoothness = 0.15 -- Плавность (от 0.01 до 1)
}

-- ==========================================
-- 1. СОЗДАНИЕ МЕНЮ (UI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MonakhovMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 250)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -125)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false -- Скрыто по умолчанию
MainFrame.Parent = ScreenGui

-- Закругление углов
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(14, 16, 23)
Title.Text = "  Александр Монахов | Порхунова"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- Функция для создания кнопок-тумблеров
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
            Btn.BackgroundColor3 = Color3.fromRGB(59, 130, 246) -- Синий
        else
            Btn.Text = name .. ": ВЫКЛ"
            Btn.BackgroundColor3 = Color3.fromRGB(42, 45, 58) -- Серый
        end
        callback(isToggled)
    end)
end

createToggle("ESP (Сквозь стены)", 60, function(state) Settings.ESP = state end)
createToggle("Aimbot (Наводка)", 105, function(state) Settings.Aimbot = state end)

-- Открытие/закрытие меню на клавишу RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ==========================================
-- 2. ЛОГИКА ESP (ВИДЕТЬ ИГРОКОВ СКВОЗЬ СТЕНЫ)
-- ==========================================
local function updateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local espTag = head:FindFirstChild("ESP_Tag")
                
                if Settings.ESP then
                    if not espTag then
                        -- Создаем 3D-текст над головой
                        local Billboard = Instance.new("BillboardGui")
                        Billboard.Name = "ESP_Tag"
                        Billboard.Size = UDim2.new(0, 100, 0, 50)
                        Billboard.AlwaysOnTop = true -- ВИДНО СКВОЗЬ СТЕНЫ
                        Billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                        Billboard.Parent = head

                        local Text = Instance.new("TextLabel")
                        Text.Size = UDim2.new(1, 0, 1, 0)
                        Text.BackgroundTransparency = 1
                        Text.Text = player.Name
                        Text.TextColor3 = Color3.fromRGB(255, 50, 50) -- Красный ник
                        Text.TextStrokeTransparency = 0
                        Text.Font = Enum.Font.GothamBold
                        Text.TextSize = 14
                        Text.Parent = Billboard
                    end
                else
                    if espTag then
                        espTag:Destroy() -- Удаляем, если ESP выключен
                    end
                end
            end
        end
    end
end

-- ==========================================
-- 3. ЛОГИКА AIMBOT (НАВОДКА КАМЕРЫ)
-- ==========================================
local function getClosestPlayer()
    local closestDist = math.huge
    local closestPlayer = nil
    local myPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    if not myPos then return nil end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local targetHead = player.Character:FindFirstChild("Head")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if targetRoot and targetHead and humanoid and humanoid.Health > 0 then
                local dist = (myPos.Position - targetRoot.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closestPlayer = targetHead
                end
            end
        end
    end
    return closestPlayer
end

-- Главный цикл обновления (работает каждый кадр)
RunService.RenderStepped:Connect(function()
    -- Обновляем ESP
    updateESP()

    -- Обновляем Aimbot
    if Settings.Aimbot then
        local target = getClosestPlayer()
        if target then
            local targetPos = target.Position
            -- Вычисляем нужный поворот камеры
            local lookAt = CFrame.lookAt(Camera.CFrame.Position, targetPos)
            -- Плавно поворачиваем камеру (Lerp)
            Camera.CFrame = Camera.CFrame:Lerp(lookAt, Settings.AimbotSmoothness)
        end
    end
end)
