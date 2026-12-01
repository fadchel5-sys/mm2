local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Settings = { ESP = false, Aimbot = false, Fly = false, Smoothness = 0.2 }

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MonakhovMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 99999
ScreenGui.IgnoreGuiInset = true
pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 260)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(14, 16, 23)
Title.Text = "  Александр Монахов"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

local dragging, dragInput, dragStart, startPos
Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = MainFrame
local CloseCorner = Instance.new("UICorner"); CloseCorner.CornerRadius = UDim.new(0, 6); CloseCorner.Parent = CloseBtn
CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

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
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = Btn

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
createToggle("Fly (Полёт)", 150, function(state) Settings.Fly = state end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.RightControl then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local espCache = {}
local function updateESP()
    for playerName, gui in pairs(espCache) do
        if not Settings.ESP or not Players:FindFirstChild(playerName) then gui:Destroy(); espCache[playerName] = nil end
    end
    if not Settings.ESP then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if not espCache[player.Name] then
                local TextGui = Instance.new("TextLabel")
                TextGui.Parent = ScreenGui; TextGui.BackgroundTransparency = 1
                TextGui.Size = UDim2.new(0, 100, 0, 20); TextGui.Font = Enum.Font.GothamBold
                TextGui.TextSize = 14; TextGui.TextColor3 = Color3.fromRGB(255, 50, 50)
                TextGui.TextStrokeTransparency = 0; TextGui.Text = player.Name
                TextGui.Visible = false; espCache[player.Name] = TextGui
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
                if dist < closestDist then closestDist = dist; closestHead = head end
            end
        end
    end
    return closestHead
end

-- ==========================================
-- ФИНАЛЬНАЯ ЛОГИКА FLY (Отключает гравитацию)
-- ==========================================
local flyBV = nil
local flyBG = nil
local originalGravity = workspace.Gravity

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

        -- FLY
        local char = LocalPlayer.Character
        if Settings.Fly and char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            
            if hrp and hum then
                -- 1. Отключаем гравитацию игры (чтобы не тянуло вниз)
                workspace.Gravity = 0
                
                -- 2. Создаем физические объекты
                if not flyBV then
                    flyBV = Instance.new("BodyVelocity")
                    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    flyBV.Velocity = Vector3.new(0, 0, 0)
                    flyBV.Parent = hrp
                    
                    flyBG = Instance.new("BodyGyro")
                    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                    flyBG.Parent = hrp
                    
                    hum.PlatformStand = true -- Отключаем анимации и падения
                end
                
                -- 3. Движение
                local speed = 60
                local moveDir = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end
                
                if moveDir.Magnitude > 0 then
                    flyBV.Velocity = moveDir.Unit * speed
                else
                    flyBV.Velocity = Vector3.new(0, 0, 0)
                end
                flyBG.CFrame = Camera.CFrame
            end
        else
            -- ВЫКЛЮЧЕНИЕ ПОЛЕТА
            if flyBV then flyBV:Destroy(); flyBV = nil end
            if flyBG then flyBG:Destroy(); flyBG = nil end
            
            -- Возвращаем гравитацию как было
            if workspace.Gravity ~= originalGravity then
                workspace.Gravity = originalGravity
            end
            
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.PlatformStand then 
                    hum.PlatformStand = false 
                end
            end
        end
    end)
end)
