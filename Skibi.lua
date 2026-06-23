-- ==========================================================
-- 👑 NAGI-HUB PRO V10: ULTIMATE SKIBI DEFENSE 👑
-- ==========================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if getgenv().NagiHubExecuted then return end
getgenv().NagiHubExecuted = true

getgenv().Nagi = {
    ESP = false,
    AntiAFK = true,
    FastSpeed = false,
    Recording = false,
    Playing = false,
    Actions = {} -- Хранит данные о кликах: тип (UI или 3D-мир) и позицию
}

-- ==========================================================
-- 🎨 PREMIUM UI (MOBILE & PC)
-- ==========================================================
local UI = Instance.new("ScreenGui", CoreGui)
UI.Name = "NagiHubProV10"

local MainFrame = Instance.new("Frame", UI)
MainFrame.Size = UDim2.new(0, 240, 0, 380)
MainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

-- Скругление углов
local Corner = Instance.new("UICorner", MainFrame)
Corner.CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(115, 0, 230)
Title.Text = "👑 NAGI-HUB PRO V10"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14

local TitleCorner = Instance.new("UICorner", Title)
TitleCorner.CornerRadius = UDim.new(0, 8)

local MinBtn = Instance.new("TextButton", Title)
MinBtn.Size = UDim2.new(0, 40, 1, 0)
MinBtn.Position = UDim2.new(1, -40, 0, 0)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "−"
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.TextSize = 20

local Scroll = Instance.new("ScrollingFrame", MainFrame)
Scroll.Size = UDim2.new(1, 0, 1, -45)
Scroll.Position = UDim2.new(0, 0, 0, 45)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 2
Scroll.CanvasSize = UDim2.new(0, 0, 0, 430)

local Layout = Instance.new("UIListLayout", Scroll)
Layout.Padding = UDim.new(0, 6)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Scroll.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 240, 0, 40) or UDim2.new(0, 240, 0, 380)
    MinBtn.Text = minimized and "+" or "−"
end)

local function CreateToggle(name, stateKey, callback)
    local Btn = Instance.new("TextButton", Scroll)
    Btn.Size = UDim2.new(0.92, 0, 0, 38)
    Btn.BackgroundColor3 = getgenv().Nagi[stateKey] and Color3.fromRGB(20, 150, 50) or Color3.fromRGB(30, 30, 35)
    Btn.Text = name .. (getgenv().Nagi[stateKey] and " [ON]" or " [OFF]")
    Btn.TextColor3 = Color3.new(1, 1, 1)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    
    local BCorner = Instance.new("UICorner", Btn)
    BCorner.CornerRadius = UDim.new(0, 6)
    
    Btn.MouseButton1Click:Connect(function()
        getgenv().Nagi[stateKey] = not getgenv().Nagi[stateKey]
        Btn.BackgroundColor3 = getgenv().Nagi[stateKey] and Color3.fromRGB(20, 150, 50) or Color3.fromRGB(30, 30, 35)
        Btn.Text = name .. (getgenv().Nagi[stateKey] and " [ON]" or " [OFF]")
        if callback then callback(getgenv().Nagi[stateKey]) end
    end)
end

-- ==========================================================
-- ⚙️ ADVANCED ENGINE (3D MACRO & NO-LAG)
-- ==========================================================

local function PreciseTap(screenPos)
    VirtualUser:CaptureController()
    VirtualUser:MouseButton1Down(Vector2.new(screenPos.X, screenPos.Y))
    task.wait(0.04)
    VirtualUser:MouseButton1Up(Vector2.new(screenPos.X, screenPos.Y))
end

-- Умная запись кликов
UIS.InputBegan:Connect(function(input, gameProcessed)
    if not getgenv().Nagi.Recording then return end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mousePos = UIS:GetMouseLocation()
        
        -- Если клик был по кнопке интерфейса игры
        if gameProcessed then
            table.insert(getgenv().Nagi.Actions, {Type = "UI", Position = mousePos})
        else
            -- Если клик был по карте (ставим башню), переводим его в 3D координаты
            local unitRay = Camera:ScreenPointToRay(mousePos.X, mousePos.Y)
            local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000)
            
            if raycastResult then
                table.insert(getgenv().Nagi.Actions, {Type = "3D", Position = raycastResult.Position})
            else
                table.insert(getgenv().Nagi.Actions, {Type = "UI", Position = mousePos})
            end
        end
    end
end)

-- Умное воспроизведение макроса
task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().Nagi.Playing and #getgenv().Nagi.Actions > 0 then
            for _, action in ipairs(getgenv().Nagi.Actions) do
                if not getgenv().Nagi.Playing then break end
                
                if action.Type == "UI" then
                    PreciseTap(action.Position)
                elseif action.Type == "3D" then
                    -- Конвертируем сохраненную 3D точку назад в пиксели экрана текущей камеры
                    local screenPos, onScreen = Camera:WorldToViewportPoint(action.Position)
                    if onScreen then
                        PreciseTap(Vector2.new(screenPos.X, screenPos.Y))
                    end
                end
                task.wait(0.5)
            end
        end
    end
end)

-- Оптимизированный ESP (раз в 1.2 секунды — идеальный баланс плавности и FPS)
task.spawn(function()
    while true do
        task.wait(1.2)
        if getgenv().Nagi.ESP then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("Model") and (v.Name:lower():find("skibi") or v.Name:lower():find("toilet")) then
                    if not v:FindFirstChild("NagiHighlight") then
                        local h = Instance.new("Highlight", v)
                        h.Name = "NagiHighlight"
                        h.FillColor = Color3.fromRGB(180, 0, 255) -- Элегантный фиолетовый ESP
                        h.OutlineColor = Color3.fromRGB(255, 255, 255)
                        h.AlwaysOnTop = true
                    end
                end
            end
        else
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name == "NagiHighlight" then v:Destroy() end
            end
        end
    end
end)

-- Профессиональный Anti-AFK
LocalPlayer.Idled:Connect(function()
    if getgenv().Nagi.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end
end)

-- Корректировка скорости
RunService.Heartbeat:Connect(function()
    if getgenv().Nagi.FastSpeed and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 35
    end
end)

-- ==========================================================
-- 🔘 СБОРКА ИНТЕРФЕЙСА
-- ==========================================================

CreateToggle("⏺ RECORD MACRO (Smart 3D)", "Recording", function(state)
    if state then
        getgenv().Nagi.Actions = {}
        getgenv().Nagi.Playing = false
    end
end)

CreateToggle("▶ PLAY MACRO LOOP", "Playing", function(state)
    if state then getgenv().Nagi.Recording = false end
end)

CreateToggle("Monster ESP Highlight", "ESP")
CreateToggle("Fast Speed (WalkSpeed 35)", "FastSpeed")
CreateToggle("Anti-AFK Protect", "AntiAFK")

-- PRO-Оптимизатор текстур
local BtnFPS = Instance.new("TextButton", Scroll)
BtnFPS.Size = UDim2.new(0.92, 0, 0, 38)
BtnFPS.BackgroundColor3 = Color3.fromRGB(180, 80, 0)
BtnFPS.Text = "🚀 ULTRA FPS BOOSTER"
BtnFPS.TextColor3 = Color3.new(1, 1, 1)
BtnFPS.Font = Enum.Font.GothamSemibold
BtnFPS.TextSize = 12

local FCorner = Instance.new("UICorner", BtnFPS)
FCorner.CornerRadius = UDim.new(0, 6)

BtnFPS.MouseButton1Click:Connect(function()
    game.Lighting.GlobalShadows = false
    settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.DefaultAuto
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then 
            v.Material = Enum.Material.SmoothPlastic 
        end
        if v:IsA("Decal") or v:IsA("Texture") or v:IsA("ParticleEmitter") or v:IsA("Trail") then 
            v:Destroy() 
        end
    end
    BtnFPS.Text = "🚀 PERFORMANCE MODE: ACTIVE"
    BtnFPS.BackgroundColor3 = Color3.fromRGB(0, 120, 180)
end)

print("👑 Nagi-Hub PRO V10 successfully injected!")
