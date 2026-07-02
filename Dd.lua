-- Загрузка Kavo UI (работает в большинстве executors, включая Delta)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Delta GUI - ESP + Aimbot", "Sentinel") -- Можно сменить тему: Sentinel, Ocean и т.д.

local MainTab = Window:NewTab("Main")
local VisualsSection = MainTab:NewSection("Visuals (ESP)")
local CombatSection = MainTab:NewSection("Combat (Aimbot)")

-- Переменные
local ESP_Enabled = false
local Aimbot_Enabled = false
local Aimbot_FOV = 150
local Aimbot_Smoothness = 0.5
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESP_Drawings = {} -- Для хранения Drawing объектов

-- =============================================
-- ESP (Box + Name + Health + Distance) через Drawing API
-- =============================================
local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local Box = Drawing.new("Square")
    Box.Thickness = 2
    Box.Filled = false
    Box.Transparency = 1
    Box.Color = Color3.fromRGB(255, 0, 0)
    Box.Visible = false
    
    local Name = Drawing.new("Text")
    Name.Size = 16
    Name.Center = true
    Name.Outline = true
    Name.Color = Color3.fromRGB(255, 255, 255)
    Name.Visible = false
    
    ESP_Drawings[player] = {Box = Box, Name = Name}
end

local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player \~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Head") then
            local root = player.Character.HumanoidRootPart
            local head = player.Character.Head
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if ESP_Enabled and ESP_Drawings[player] then
                local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
                
                if onScreen then
                    local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 2, 0))
                    local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    
                    local height = bottom.Y - top.Y
                    local width = height / 2
                    
                    local esp = ESP_Drawings[player]
                    
                    -- Box
                    esp.Box.Size = Vector2.new(width, height)
                    esp.Box.Position = Vector2.new(screenPos.X - width/2, top.Y)
                    esp.Box.Visible = true
                    
                    -- Name
                    esp.Name.Text = player.Name .. " [" .. math.floor(humanoid.Health) .. "]"
                    esp.Name.Position = Vector2.new(screenPos.X, top.Y - 20)
                    esp.Name.Visible = true
                else
                    if ESP_Drawings[player] then
                        ESP_Drawings[player].Box.Visible = false
                        ESP_Drawings[player].Name.Visible = false
                    end
                end
            else
                if ESP_Drawings[player] then
                    ESP_Drawings[player].Box.Visible = false
                    ESP_Drawings[player].Name.Visible = false
                end
            end
        end
    end
end

-- Создаём ESP для текущих игроков
for _, player in pairs(Players:GetPlayers()) do
    CreateESP(player)
end
Players.PlayerAdded:Connect(CreateESP)

-- =============================================
-- Простой Aimbot (Silent / Mouse Move)
-- =============================================
local function GetClosestPlayer()
    local closest = nil
    local shortestDist = Aimbot_FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player \~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local headPos = Camera:WorldToViewportPoint(player.Character.Head.Position)
            local mousePos = Vector2.new(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
            local dist = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
            
            if dist < shortestDist then
                shortestDist = dist
                closest = player.Character.Head
            end
        end
    end
    return closest
end

local aimConnection
local function ToggleAimbot(state)
    Aimbot_Enabled = state
    if state then
        aimConnection = RunService.RenderStepped:Connect(function()
            if Aimbot_Enabled then
                local target = GetClosestPlayer()
                if target then
                    local targetPos = Camera:WorldToViewportPoint(target.Position)
                    local mousePos = UserInputService:GetMouseLocation()
                    
                    local moveX = (targetPos.X - mousePos.X) * Aimbot_Smoothness
                    local moveY = (targetPos.Y - mousePos.Y) * Aimbot_Smoothness
                    
                    mousemoverel(moveX, moveY) -- Работает в большинстве executors
                end
            end
        end)
    else
        if aimConnection then aimConnection:Disconnect() end
    end
end

-- =============================================
-- GUI Toggle'ы
-- =============================================
VisualsSection:NewToggle("ESP", "Включить Box + Name ESP", function(state)
    ESP_Enabled = state
end)

CombatSection:NewToggle("Aimbot", "Включить Aimbot (на E или всегда)", function(state)
    ToggleAimbot(state)
end)

CombatSection:NewSlider("FOV", "Радиус прицеливания", 500, 50, 500, function(value)
    Aimbot_FOV = value
end)

CombatSection:NewSlider("Smoothness", "Плавность (меньше = быстрее)", 1, 0.1, 1, function(value)
    Aimbot_Smoothness = value
end)

-- Run ESP loop
RunService.RenderStepped:Connect(UpdateESP)

print("GUI загружено! Удачи (но лучше не банься)")
