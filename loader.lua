-- UNBOXING HUB V8 - SO CAIXA, NA AREA ATUAL
-- Sem ovo, sem venda, sem teleporte.
-- Ataca so as caixas perto de voce, nao vai para outra area.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

StarterGui:SetCore("SendNotification", {Title = "Hub V8", Text = "Menu aberto", Duration = 5})

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local old = PlayerGui:FindFirstChild("HubV8")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HubV8"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 320, 0, 180)
main.Position = UDim2.new(0.5, -160, 0.5, -90)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "UNBOXING HUB V8 - CAIXAS"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = main

local function makeButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 38)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(70, 130, 230)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    b.MouseButton1Click:Connect(function() pcall(callback) end)
    return b
end

local function getNet(path)
    local cur = ReplicatedStorage
    for part in string.gmatch(path, "[^.]+") do
        cur = cur:FindFirstChild(part)
        if not cur then
            return nil
        end
    end
    return cur
end

local function fireNet(path, ...)
    local args = {...}
    local n = select("#", ...)
    local remote = getNet(path)
    if not remote then
        return false
    end
    pcall(function()
        if remote:IsA("RemoteEvent") then
            remote:FireServer(table.unpack(args, 1, n))
        else
            remote:InvokeServer(table.unpack(args, 1, n))
        end
    end)
    return true
end

local function getHRP()
    local char = LocalPlayer.Character
    if not char then
        return nil
    end
    return char:FindFirstChild("HumanoidRootPart")
end

local function findNearestBox()
    local hrp = getHRP()
    if not hrp then
        return nil, nil
    end
    local best = nil
    local bestPos = nil
    local bestDist = 150
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local name = d.Name
            local parentName = ""
            if d.Parent then
                parentName = d.Parent.Name
            end
            if string.find(name, "Box", 1, true) or string.find(parentName, "Box", 1, true) then
                local dist = (d.Position - hrp.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = d
                    bestPos = d.Position
                end
            end
        end
    end
    return best, bestPos
end

local function attackOnce()
    local box, pos = findNearestBox()
    local hrp = getHRP()
    if box and pos and hrp then
        if (pos - hrp.Position).Magnitude > 12 then
            hrp.CFrame = CFrame.new(pos.X, pos.Y + 3, pos.Z + 6)
        end
        pcall(function()
            fireNet("Net.Boxes.Focus", box)
        end)
        task.wait(0.1)
    end
    fireNet("Net.Boxes.Attack")
    fireNet("Net.Boxes.ClickCount")
    return box ~= nil
end

local autoBox = false

makeButton("ATACAR CAIXA 1x", 50, function()
    local ok = attackOnce()
    if ok then
        StarterGui:SetCore("SendNotification", {Title = "Caixa", Text = "Atacando a caixa mais proxima", Duration = 3})
    else
        StarterGui:SetCore("SendNotification", {Title = "Caixa", Text = "Nenhuma caixa perto de voce", Duration = 3})
    end
end)

local btnAutoBox = makeButton("AUTO CAIXA: OFF", 96, function() end)
btnAutoBox.MouseButton1Click:Connect(function()
    autoBox = not autoBox
    if autoBox then
        btnAutoBox.Text = "AUTO CAIXA: ON"
        btnAutoBox.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
    else
        btnAutoBox.Text = "AUTO CAIXA: OFF"
        btnAutoBox.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.35)
        if autoBox then
            attackOnce()
        end
    end
end)

print("Hub V8 criado")
