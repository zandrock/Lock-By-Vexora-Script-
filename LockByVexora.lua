-- Lock By Vexora - V5 ULTRA FIX: Botón 100% FUNCIONAL + 0 Delay + Target FIJO
-- FIX DEFINITIVO: Usamos Draggable = true (nativo Roblox) + MouseButton1Click
-- Funciona en TODOS exploits (Solara, Fluxus, Delta, mobile/PC) - Sin custom drag buggy
-- 0 Delay: CFrame directo. Target se FIJA al activar y NO cambia
-- Educativo - Ban riesgo alto (Byfron 2025-2026)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Camera = workspace.CurrentCamera
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local LockEnabled = false
local LockedTarget = nil
local AimPart = "Head"  -- "HumanoidRootPart" para body
local Prediction = 0.168
local MaxDistance = 500

local function Notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title;
            Text = text;
            Duration = duration or 3;
        })
    end)
end

local function GetClosestPlayer()
    local Closest = nil
    local ClosestDistance = math.huge
    
    for _, Player in pairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health > 0 then
            local Root = Player.Character:FindFirstChild("HumanoidRootPart")
            local Part = Player.Character:FindFirstChild(AimPart)
            if Root and Part then
                local Distance = (Root.Position - Camera.CFrame.Position).Magnitude
                if Distance < MaxDistance and Distance < ClosestDistance then
                    -- Raycast FIX: Visible check correcto
                    local Direction = Part.Position - Camera.CFrame.Position
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
                    local ray = Workspace:Raycast(Camera.CFrame.Position, Direction, raycastParams)
                    if not ray or ray.Instance:IsDescendantOf(Player.Character) then
                        ClosestDistance = Distance
                        Closest = Player
                    end
                end
            end
        end
    end
    return Closest
end

-- GUI: Draggable NATIVO + Click PERFECTO
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VexoraLockGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game.CoreGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 70, 0, 70)
ToggleButton.Position = UDim2.new(0.9, -80, 0.5, -35)
ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
ToggleButton.BorderSizePixel = 0
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = ToggleButton
ToggleButton.BorderColor3 = Color3.fromRGB(255, 50, 50)
ToggleButton.Text = "🔒"
ToggleButton.TextSize = 45
ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.ZIndex = 999
ToggleButton.Parent = ScreenGui

-- ¡FIX MAGIC! Draggable nativo + Click nativo
ToggleButton.Draggable = true  -- Arrastra fácil
ToggleButton.Active = true

-- Toggle en click (100% funciona)
ToggleButton.MouseButton1Click:Connect(function()
    ToggleLock()
end)

function ToggleLock()
    LockEnabled = not LockEnabled
    if LockEnabled then
        LockedTarget = GetClosestPlayer()
        if LockedTarget then
            ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 60, 20)
            ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 100)
            ToggleButton.Text = "✅"
            Notify("Lock By Vexora", "🔒 ACTIVO en " .. (LockedTarget.DisplayName or LockedTarget.Name) .. " - 0 Delay!", 3)
        else
            LockEnabled = false
            Notify("Lock By Vexora", "❌ Nadie cerca para lockear", 2)
            ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
            ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
            ToggleButton.Text = "🔒"
        end
    else
        LockedTarget = nil
        ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
        ToggleButton.Text = "🔒"
        Notify("Lock By Vexora", "❌ DESACTIVADO", 2)
    end
end

-- Q Toggle backup
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q then
        ToggleLock()
    end
end)

-- Loop 0 Delay
RunService.RenderStepped:Connect(function()
    if LockEnabled and LockedTarget and LockedTarget.Character then
        local Character = LockedTarget.Character
        local TargetPart = Character:FindFirstChild(AimPart)
        local Root = Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = Character:FindFirstChild("Humanoid")
        
        if TargetPart and Root and Humanoid and Humanoid.Health > 0 then
            local Velocity = Root.Velocity
            local PredictedPos = TargetPart.Position + (Velocity * Prediction)
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, PredictedPos)
        else
            ToggleLock()  -- Auto off si muere
        end
    end
end)

Notify("Lock By Vexora", "V5 FIXED BRO! 🔥 Botón DRAGGABLE + CLICK | Q | 0 Delay", 5)
print("Vexora Lock v5 - Botón PERFECTO con Draggable nativo!")
