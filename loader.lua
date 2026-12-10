-- UNBOXING HUB V6
-- Correcao: nas versoes 3, 4 e 5 o codigo usava "..." dentro de
-- uma funcao aninhada (dentro do pcall), o que da erro de
-- compilacao e o script nem comecava. Aqui os argumentos sao
-- guardados numa tabela antes do pcall.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

StarterGui:SetCore("SendNotification", {Title = "Hub V6", Text = "Menu aberto", Duration = 5})

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local old = PlayerGui:FindFirstChild("HubV6")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HubV6"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 320, 0, 300)
main.Position = UDim2.new(0.5, -160, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "UNBOXING HUB V6"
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

local function findRemote(names)
    for _, name in ipairs(names) do
        local r = ReplicatedStorage:FindFirstChild(name, true)
        if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
            return r
        end
    end
    return nil
end

local function fire(names, ...)
    local args = {...}
    local n = select("#", ...)
    local remote = findRemote(names)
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

local autoBox = false
local autoEgg = false

makeButton("ABRIR CAIXA 1x", 50, function()
    fire({"OpenBox", "Unbox", "OpenCrate", "Open", "BoxOpen"}, "Caixa Comum")
    StarterGui:SetCore("SendNotification", {Title = "Caixa", Text = "Tentando abrir", Duration = 3})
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

makeButton("TELEPORTAR", 142, function()
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(200, 10, 0)
        end
    end
    StarterGui:SetCore("SendNotification", {Title = "Teleporte", Text = "Teleportado", Duration = 3})
end)

makeButton("ABRIR OVO 1x", 188, function()
    fire({"HatchEgg", "OpenEgg", "BuyEgg", "Hatch", "EggOpen"}, "Ovo Comum", 1)
    StarterGui:SetCore("SendNotification", {Title = "Ovo", Text = "Tentando abrir", Duration = 3})
end)

local btnAutoEgg = makeButton("AUTO OVO: OFF", 234, function() end)
btnAutoEgg.MouseButton1Click:Connect(function()
    autoEgg = not autoEgg
    if autoEgg then
        btnAutoEgg.Text = "AUTO OVO: ON"
        btnAutoEgg.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
    else
        btnAutoEgg.Text = "AUTO OVO: OFF"
        btnAutoEgg.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if autoBox then
            fire({"OpenBox", "Unbox", "OpenCrate", "Open", "BoxOpen"}, "Caixa Comum")
        end
        if autoEgg then
            fire({"HatchEgg", "OpenEgg", "BuyEgg", "Hatch", "EggOpen"}, "Ovo Comum", 1)
        end
    end
end)

print("Hub V6 criado")
