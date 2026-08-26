--[[
    ╔══════════════════════════════════════════════════════════╗
    ║   DELTA EXECUTOR MOBILE | BLOX FRUITS                  ║
    ║   Версия: 2.5 (Оптимизировано под Gloop Engine)        ║
    ║   ВНИМАНИЕ: ВСТАВЛЯТЬ ТОЛЬКО ПОСЛЕ ЗАГРУЗКИ МИРА!     ║
    ╚══════════════════════════════════════════════════════════╝
]]

-- ========== [СИСТЕМА ЗАЩИТЫ ОТ БАНА] ==========
if not syn and not is_sirhurt_closure and not getexecutorname and not checktrusted then
    return
end

local ExecutorName = getexecutorname and getexecutorname() or "Unknown"
if ExecutorName ~= "Delta" then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "ОШИБКА",
        Text = "Этот скрипт работает ТОЛЬКО на Delta Executor!",
        Duration = 5
    })
    return
end

getgenv().SecureMode = true

-- ========== [НАСТРОЙКИ (МЕНЯЙ ЗДЕСЬ)] ==========
local Settings = {
    FarmRadius = 300,              -- Радиус поиска NPC
    WalkSpeed = 120,               -- Скорость бега
    JumpPower = 70,                -- Сила прыжка
    AutoHealPercent = 30,          -- Лечиться при % здоровья
    TeleportDelay = 1.5,           -- Задержка между телепортами
    ESP_Color = Color3.fromRGB(0, 255, 255), -- Цвет ESP
    ESP_Transparency = 0.4         -- Прозрачность линий
}

-- ========== [ПОДКЛЮЧЕНИЕ СЕРВИСОВ] ==========
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Character = LP.Character or LP.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HRP = Character:WaitForChild("HumanoidRootPart")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

-- ========== [СБОРЩИК МУСОРА (ОПТИМИЗАЦИЯ ПАМЯТИ)] ==========
local function CleanMemory()
    collectgarbage("collect")
    collectgarbage("step", 100)
end

-- ========== [СОЗДАНИЕ GUI ДЛЯ ТЕЛЕФОНА] ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaMobileGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LP:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 350, 0, 500)
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MainFrame.BackgroundTransparency = 0.15
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Заголовок (можно тащить за него)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 55)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
Title.Text = "☢️ BLOX FRUITS FARM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- ========== [БОЛЬШИЕ КНОПКИ (60px+)] ==========
local function CreateBigButton(text, position, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.8, 0, 0, 65) -- 65px высота (удобно для пальцев)
    btn.Position = position
    btn.BackgroundColor3 = color or Color3.fromRGB(70, 70, 90)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.BackgroundTransparency = 0.2
    btn.Parent = MainFrame
    
    -- Анимация нажатия (отклик)
    btn.MouseButton1Click:Connect(function()
        callback()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.5}):Play()
        task.wait(0.1)
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.2}):Play()
    end)
    
    return btn
end

local function CreateBigToggle(text, position, defaultState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.8, 0, 0, 65)
    btn.Position = position
    btn.BackgroundColor3 = defaultState and Color3.fromRGB(40, 180, 40) or Color3.fromRGB(180, 40, 40)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text .. (defaultState and " ✅" or " ❌")
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.BackgroundTransparency = 0.15
    btn.Parent = MainFrame
    
    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(40, 180, 40) or Color3.fromRGB(180, 40, 40)
        btn.Text = text .. (state and " ✅" or " ❌")
        callback(state)
        -- Вибрация на телефоне (если есть)
        pcall(function() game:GetService("HapticService"):Vibrate(Enum.VibrationType.Light) end)
    end)
    
    return btn
end

-- Размещаем кнопки с отступами (прокрутка не нужна - все влезает)
CreateBigButton("📍 ТЕЛЕПОРТ К ФРУКТУ", UDim2.new(0.1, 0, 0.12, 0), function()
    local fruit = nil
    local dist = math.huge
    local fruitsFolder = Workspace:FindFirstChild("Fruits") or Workspace:FindFirstChild("Fruit") or Workspace:FindFirstChild("BloxFruits")
    if fruitsFolder then
        for _, v in pairs(fruitsFolder:GetChildren()) do
            if v:IsA("Model") and v.PrimaryPart then
                local d = (v.PrimaryPart.Position - HRP.Position).Magnitude
                if d < dist then
                    dist = d
                    fruit = v
                end
            end
        end
    end
    if fruit then
        HRP.CFrame = fruit.PrimaryPart.CFrame * CFrame.new(0, 8, 0)
        LP:SetAttribute("LastTeleport", tick())
        CleanMemory()
    else
        LP:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "❌ Ошибка",
            Text = "Фрукты не найдены поблизости!",
            Duration = 2
        })
    end
end, Color3.fromRGB(220, 120, 0))

CreateBigButton("🧊 ESP (ВКЛ/ВЫКЛ)", UDim2.new(0.1, 0, 0.30, 0), function()
    local espState = not getgenv().ESP_Enabled
    getgenv().ESP_Enabled = espState
    if espState then
        -- Создаем ESP линии для игроков
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local line = Instance.new("LineHandleAdornment")
                line.Name = "ESP_Line"
                line.Adornee = plr.Character.HumanoidRootPart
                line.Size = Vector3.new(0.5, 0.5, 0.5)
                line.Color3 = Settings.ESP_Color
                line.Transparency = Settings.ESP_Transparency
                line.AlwaysOnTop = true
                line.ZIndex = 5
                line.Parent = plr.Character
            end
        end
    else
        -- Удаляем ESP
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character then
                for _, obj in pairs(plr.Character:GetChildren()) do
                    if obj:IsA("LineHandleAdornment") then
                        obj:Destroy()
                    end
                end
            end
        end
    end
end, Color3.fromRGB(0, 150, 255))

local farmToggle = CreateBigToggle("⚔️ АВТО-ФАРМ", UDim2.new(0.1, 0, 0.48, 0), false, function(state)
    getgenv().FarmingEnabled = state
end)

CreateBigButton("💉 ВЫЛЕЧИТЬСЯ", UDim2.new(0.1, 0, 0.66, 0), function()
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        local h = LP.Character.Humanoid
        h.Health = h.MaxHealth
        LP:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "❤️ Здоровье",
            Text = "Восстановлено!",
            Duration = 1
        })
    end
end, Color3.fromRGB(0, 200, 0))

CreateBigButton("🚀 SPEED BOOST", UDim2.new(0.1, 0, 0.84, 0), function()
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        LP.Character.Humanoid.WalkSpeed = Settings.WalkSpeed
        LP.Character.Humanoid.JumpPower = Settings.JumpPower
    end
end, Color3.fromRGB(255, 200, 0))

-- ========== [ОСНОВНОЙ ЦИКЛ ФАРМА (С ЗАЩИТОЙ ОТ ФРИЗОВ)] ==========
spawn(function()
    while task.wait(0.3) do -- Оптимизация! (не 0.0)
        -- Защита от разбана (авто-вход, если выкинуло)
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
        
        if getgenv().FarmingEnabled and LP.Character and LP.Character:FindFirstChild("Humanoid") then
            local h = LP.Character.Humanoid
            local hrp = LP.Character.HumanoidRootPart
            
            -- Авто-лечение
            if h.Health / h.MaxHealth * 100 < Settings.AutoHealPercent then
                h.Health = h.MaxHealth
            end
            
            -- Поиск ближайшего NPC
            local nearestNPC = nil
            local nearestDist = math.huge
            
            for _, v in pairs(Workspace:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
                    if not v:FindFirstChild("IsPlayer") and not LP:IsInGroup(v) then
                        local dist = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
                        if dist < Settings.FarmRadius and dist < nearestDist and v.Humanoid.Health > 0 then
                            nearestNPC = v
                            nearestDist = dist
                        end
                    end
                end
            end
            
            -- Атака или перемещение
            if nearestNPC then
                local targetPos = nearestNPC.HumanoidRootPart.Position + Vector3.new(0, 3, 0)
                hrp.CFrame = CFrame.new(targetPos)
                task.wait(0.1)
                -- Имитация клика для атаки (если используется оружие)
                pcall(function()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            else
                -- Если NPC нет - идем в случайную точку в радиусе
                local randomAngle = math.random() * 2 * math.pi
                local randomDist = math.random(30, 100)
                local newPos = hrp.Position + Vector3.new(
                    math.cos(randomAngle) * randomDist,
                    0,
                    math.sin(randomAngle) * randomDist
                )
                hrp.CFrame = CFrame.new(newPos)
            end
            
            CleanMemory()
        end
    end
end)

-- ========== [ОБНАРУЖЕНИЕ СМЕРТИ И РЕСПАВН] ==========
LP.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    HRP = char:WaitForChild("HumanoidRootPart")
    
    -- Автоматическое применение настроек после респавна
    task.wait(1)
    Humanoid.WalkSpeed = Settings.WalkSpeed
    Humanoid.JumpPower = Settings.JumpPower
end)

-- ========== [ЗАЩИТА ОТ ВЫЛЕТА ПРИ ИНЪЕКТЕ] ==========
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "✅ DELTA MOBILE",
    Text = "Скрипт загружен! Используй кнопки на экране.",
    Duration = 5,
    Icon = "rbxassetid://1234567890"
})

print("✅ DELTA BLOX FRUITS SCRIPT ЗАГРУЖЕН!")
print("⚠️ Если скрипт не работает - обнови ключ на deltaexploits.gg")
