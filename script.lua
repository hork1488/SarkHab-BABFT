local stages = {
    Vector3.new(-54, 55, 1100), Vector3.new(-54, 55, 2300), 
    Vector3.new(-54, 55, 3500), Vector3.new(-54, 55, 4700), 
    Vector3.new(-54, 55, 5900), Vector3.new(-54, 55, 7100), 
    Vector3.new(-54, 55, 8300), Vector3.new(-54, 55, 9400), 
    Vector3.new(-54, -34, 9490) -- Финал: Сам сундук
}
local Plrs = game:GetService("Players")
local LocalPlayer = Plrs.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Очистка старых менюшек
if LocalPlayer.PlayerGui:FindFirstChild("HorkShortMenu") then 
    pcall(function() LocalPlayer.PlayerGui.HorkShortMenu:Destroy() end)
end

-- СОЗДАНИЕ ИНТЕРФЕЙСА
local Gui = Instance.new("ScreenGui")
Gui.Name = "HorkShortMenu"
Gui.ResetOnSpawn = false
Gui.Parent = LocalPlayer.PlayerGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 260)
Frame.Position = UDim2.new(0.05, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = Gui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "  автофарм by hork"
Title.TextColor3 = Color3.fromRGB(0, 220, 255)
Title.TextSize = 18
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1
Title.Parent = Frame

local function makeBtn(text, yPos, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.88, 0, 0, 32)
    btn.Position = UDim2.new(0.06, 0, 0, yPos)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = Frame
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = btn
    return btn
end

local FarmBtn = makeBtn("АВТОФАРМ: OFF", 50, Color3.fromRGB(180, 50, 50))
local FlyBtn = makeBtn("ПОЛЁТ (FLY): OFF", 90, Color3.fromRGB(40, 100, 160))
local NoclipBtn = makeBtn("СКВОЗЬ СТЕНЫ: OFF", 130, Color3.fromRGB(75, 75, 85))
local SpeedBtn = makeBtn("СУПЕР-СКОРОСТЬ: OFF", 170, Color3.fromRGB(50, 50, 60))
local JumpBtn = makeBtn("СУПЕР-ПРЫЖОК: OFF", 210, Color3.fromRGB(50, 50, 60))

local isFarm, isFly, isNoclip, isSpeed, isJump = false, false, false, false, false

-- ПОСТОЯННЫЕ ЦИКЛЫ (Скорость, прыжок, ноклип, полет)
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    
    if hum then
        if isSpeed then hum.WalkSpeed = 120 end
        if isJump then hum.JumpPower = 150 end
    end
    
    if isNoclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    
    if isFly and root and hum then
        hum.PlatformStand = true
        local vel = Vector3.new(0,0,0)
        local cam = workspace.CurrentCamera.CFrame
        if UIS:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - Vector3.new(0,1,0) end
        root.Velocity = vel.Magnitude > 0 and vel.Unit * 60 or Vector3.new(0,0,0)
    end
end)

-- ПЛАВНОЕ ПЕРЕМЕЩЕНИЕ АВТОФАРМА
local function smoothFarmMove(targetPos, speed)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
    local root = char.HumanoidRootPart
    
    root.Anchored = true
    local startPos = root.Position
    local distance = (startPos - targetPos).Magnitude
    local duration = distance / speed
    local elapsed = 0
    
    while elapsed < duration and isFarm do
        if not char or not char.Parent or not root or not root.Parent then return false end
        elapsed = elapsed + task.wait()
        root.CFrame = CFrame.new(startPos:Lerp(targetPos, math.min(elapsed / duration, 1)))
    end
    
    root.Anchored = false -- 🔥 ВАЖНЫЙ ФИКС: Обязательно снимаем якорь после перемещения!
    return isFarm
end

-- ЦИКЛ АВТОФАРМА
task.spawn(function()
    while true do
        task.wait(0.5)
        if isFarm then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            
            if not char or not hum or hum.Health <= 0 or not root then
                task.wait(0.5)
                continue
            end
            
            local completed = true
            for i, pos in ipairs(stages) do
                if not isFarm or hum.Health <= 0 then completed = false break end
                
                local currentSpeed = 300
                if i == #stages then currentSpeed = 85 end -- Медленнее опускаемся на сам сундук
                
                if not smoothFarmMove(pos, currentSpeed) then completed = false break end
                task.wait(0.1)
            end
            
            -- Приземлились, жестко выключаем фиксацию и ждем зачисления золота
            if completed and isFarm and root then
                root.Anchored = false 
                local dieTime = tick()
                while isFarm and LocalPlayer.Character == char and hum.Health > 0 and (tick() - dieTime) < 7 do
                    task.wait(0.5)
                end
            end
        end
    end
end)

-- КНОПКИ
FarmBtn.MouseButton1Click:Connect(function()
    isFarm = not isFarm
    FarmBtn.Text = isFarm and "АВТОФАРМ: ON" or "АВТОФАРМ: OFF"
    FarmBtn.BackgroundColor3 = isFarm and Color3.fromRGB(45, 170, 85) or Color3.fromRGB(180, 50, 50)
end)

FlyBtn.MouseButton1Click:Connect(function()
    isFly = not isFly
    FlyBtn.Text = isFly and "ПОЛЁТ (FLY): ON" or "ПОЛЁТ (FLY): OFF"
    FlyBtn.BackgroundColor3 = isFly and Color3.fromRGB(45, 170, 85) or Color3.fromRGB(40, 100, 160)
    if not isFly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").PlatformStand = false
    end
end)

NoclipBtn.MouseButton1Click:Connect(function()
    isNoclip = not isNoclip
    NoclipBtn.Text = isNoclip and "СКВОЗЬ СТЕНЫ: ON" or "СКВОЗЬ СТЕНЫ: OFF"
    NoclipBtn.BackgroundColor3 = isNoclip and Color3.fromRGB(45, 170, 85) or Color3.fromRGB(75, 75, 85)
end)

SpeedBtn.MouseButton1Click:Connect(function()
    isSpeed = not isSpeed
    SpeedBtn.Text = isSpeed and "СУПЕР-СКОРОСТЬ: ON" or "СУПЕР-СКОРОСТЬ: OFF"
    SpeedBtn.BackgroundColor3 = isSpeed and Color3.fromRGB(45, 170, 85) or Color3.fromRGB(50, 50, 60)
    if not isSpeed and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
    end
end)

JumpBtn.MouseButton1Click:Connect(function()
    isJump = not isJump
    JumpBtn.Text = isJump and "СУПЕР-ПРЫЖОК: ON" or "СУПЕР-ПРЫЖОК: OFF"
    JumpBtn.BackgroundColor3 = isJump and Color3.fromRGB(45, 170, 85) or Color3.fromRGB(50, 50, 60)
    if not isJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").JumpPower = 50
    end
end)
