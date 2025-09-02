local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- ✅ GUI en pantalla (esquina sup. izquierda) oculto al inicio
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RunnerCounterGUI"
ScreenGui.Parent = PlayerGui
ScreenGui.Enabled = false

local CounterLabel = Instance.new("TextLabel")
CounterLabel.Size = UDim2.new(0, 200, 0, 50)
CounterLabel.Position = UDim2.new(0, 10, 0, 10)
CounterLabel.BackgroundTransparency = 0.3
CounterLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
CounterLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
CounterLabel.Font = Enum.Font.SourceSansBold
CounterLabel.TextSize = 28
CounterLabel.Text = ""
CounterLabel.Parent = ScreenGui

-- ✅ Billboard como en tu script
local function CreateLabel(p)
    local character = p.Character
    if character then
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            local billboard = humanoidRootPart:FindFirstChild("BeastPowerBillboard")
            if not billboard then
                billboard = Instance.new("BillboardGui")
                billboard.Name = "BeastPowerBillboard"
                billboard.Size = UDim2.new(2, 0, 1, 0)
                billboard.StudsOffset = Vector3.new(0, 3, 0)
                billboard.AlwaysOnTop = true
                billboard.LightInfluence = 1
                billboard.Parent = humanoidRootPart

                local label = Instance.new("TextLabel")
                label.Name = "BeastPowerLabel"
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundTransparency = 1
                label.Font = Enum.Font.Arcade
                label.TextSize = 20
                label.Text = ""
                label.TextStrokeTransparency = 0.5
                label.TextColor3 = Color3.new(1, 1, 1)
                label.TextStrokeColor3 = Color3.new(0, 0, 0)
                label.Parent = billboard
            end
            return billboard.BeastPowerLabel
        end
    end
    return nil
end

-- ✅ Mostrar contador en pantalla según BeastPowers
local function UpdateLabels()
    local beastFound = false
    for _, p in ipairs(Players:GetPlayers()) do
        local label = p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
            and p.Character.HumanoidRootPart:FindFirstChild("BeastPowerBillboard") 
            and p.Character.HumanoidRootPart.BeastPowerBillboard.BeastPowerLabel
        if label then
            local beastPowers = p.Character:FindFirstChild("BeastPowers")
            if beastPowers then
                local numberValue = beastPowers:FindFirstChildOfClass("NumberValue")
                if numberValue then
                    local roundedValue = math.round(numberValue.Value * 100)
                    label.Text = tostring(roundedValue) .. "%"

                    -- ⚡ Si baja de 100 = runner activo
                    if roundedValue < 100 then
                        beastFound = true
                        ScreenGui.Enabled = true
                        CounterLabel.Text = "Runner: " .. roundedValue .. "%"
                    end
                else
                    label.Text = ""
                end
            else
                label.Text = ""
            end
        end
    end

    -- Si no hay bestia o no usa runner → ocultar contador
    if not beastFound then
        ScreenGui.Enabled = false
    end
end

-- ✅ Eventos de jugadores
local function PlayerAdded(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        CreateLabel(p)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        CreateLabel(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    PlayerAdded(p)
    task.wait(1)
    CreateLabel(p)
end)

RunService.Heartbeat:Connect(function()
    UpdateLabels()
end)
