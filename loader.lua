--============================================================
-- UNBOXING SIMULATOR - VERSÃO 2 (SEM RAYFIELD)
-- Esta versão NÃO depende de site externo, por isso abre
-- mesmo quando o Rayfield falha / o executor bloqueia HttpGet
-- Como usar:
--  1. Entre no Unboxing Simulator no Roblox
--  2. Abra seu executor (Delta, Fluxus, Arceus, etc.)
--  3. Cole TODO este arquivo e clique em Executar / Play
--  4. Se não aparecer nada em 5 segundos, execute de novo
--  5. RightShift abre/fecha o menu | arraste pelo título
--============================================================
print("[Hub V2] Iniciando...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Hub V2 carregado!",
        Text = "Se você viu isso, o script abriu.",
        Duration = 5
    })
end)

LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

--============================================================
-- CONFIG / REMOTES
--============================================================
getgenv().AutoBox = false
getgenv().AutoEgg = false
getgenv().SelectedBox = "Caixa Comum"
getgenv().SelectedEgg = "Ovo Comum"
getgenv().SelectedWorld = "Mundo Inicial"

local function FindRemote(names)
    for _, folder in ipairs({ReplicatedStorage, Workspace}) do
        for _, name in ipairs(names) do
            local r = folder:FindFirstChild(name, true)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
                return r
            end
        end
    end
    return nil
end

local Remotes = {
    OpenBox = FindRemote({"OpenBox", "Unbox", "OpenCrate", "Open", "BoxOpen"}),
    HatchEgg = FindRemote({"HatchEgg", "OpenEgg", "BuyEgg", "Hatch", "EggOpen"}),
    Teleport = FindRemote({"Teleport", "TeleportToWorld", "ChangeWorld", "Travel", "GoToWorld"}),
    Sell = FindRemote({"Sell", "SellPet", "SellAll"}),
}

local function Fire(remote, ...)
    if not remote then return false end
    local ok = pcall(function()
        if remote:IsA("RemoteEvent") then remote:FireServer(...) else remote:InvokeServer(...) end
    end)
    return ok
end

local function GetHRP()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    return char:FindFirstChild("HumanoidRootPart")
end

local function Notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = 3})
    end)
    print("[Hub V2] " .. title .. " - " .. text)
end

--============================================================
-- INTERFACE NATIVA (não precisa de internet)
--============================================================
-- Remove hub antigo se existir
pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("UnboxingHubV2")
    if old then old:Destroy() end
end)
pcall(function()
    local old2 = LocalPlayer.PlayerGui:FindFirstChild("UnboxingHubV2")
    if old2 then old2:Destroy() end
end)

local parentGui
local okHui, hui = pcall(gethui)
if okHui and hui then parentGui = hui
elseif pcall(function() return game:GetService("CoreGui") end) then parentGui = game:GetService("CoreGui")
else parentGui = LocalPlayer:WaitForChild("PlayerGui") end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UnboxingHubV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 520, 0, 380)
Main.Position = UDim2.new(0.5, -260, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 0, 45)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "📦 UNBOXING SIMULATOR  |  HUB V2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -40, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.white
CloseBtn.TextSize = 16
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Main
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Abas
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 38)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -20, 1, -100)
Content.Position = UDim2.new(0, 10, 0, 95)
Content.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
Content.BorderSizePixel = 0
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 10)

local pages = {}
local function CreatePage(name)
    local f = Instance.new("ScrollingFrame")
    f.Name = name
    f.Size = UDim2.new(1, -10, 1, -10)
    f.Position = UDim2.new(0, 5, 0, 5)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 4
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.Visible = false
    f.Parent = Content
    local layout = Instance.new("UIListLayout", f)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    pages[name] = f
    return f
end

local function ShowPage(name)
    for n, f in pairs(pages) do f.Visible = (n == name) end
end

local PageBox = CreatePage("Caixas")
local PageWorld = CreatePage("Mundos")
local PageEgg = CreatePage("Ovos")
local PageExtra = CreatePage("Extra")
ShowPage("Caixas")

local function CreateTabButton(text, pageName, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 115, 1, 0)
    b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(90, 90, 200)
    b.Text = text
    b.TextColor3 = Color3.white
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Parent = TabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() ShowPage(pageName) end)
    return b
end
CreateTabButton("📦 Caixas", "Caixas", 0)
CreateTabButton("🌍 Mundos", "Mundos", 120)
CreateTabButton("🥚 Ovos", "Ovos", 240)
CreateTabButton("⚙️ Extra", "Extra", 360)

-- Helpers de UI
local function Label(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -10, 0, 26)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(220, 220, 230)
    l.TextSize = 15
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function Button(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(70, 130, 230)
    b.Text = text
    b.TextColor3 = Color3.white
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() pcall(callback) end)
    return b
end

local function ToggleButton(parent, text, getState, setState)
    local b = Button(parent, text .. ": DESLIGADO", function() end)
    b.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    local function refresh()
        if getState() then
            b.Text = text .. ": LIGADO ✅"
            b.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
        else
            b.Text = text .. ": DESLIGADO"
            b.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        end
    end
    b.MouseButton1Click:Connect(function()
        setState(not getState())
        refresh()
    end)
    refresh()
    return b
end

--============================================================
-- ABA CAIXAS
--============================================================
Label(PageBox, "Caixa selecionada: (toque numa abaixo)")
local BoxLabel = Label(PageBox, "📦 Atual: Caixa Comum")
local boxes = {"Caixa Comum", "Caixa Rara", "Caixa Épica", "Caixa Lendária", "Caixa Mítica"}
for _, name in ipairs(boxes) do
    Button(PageBox, "📦 " .. name, function()
        getgenv().SelectedBox = name
        BoxLabel.Text = "📦 Atual: " .. name
        Notify("Caixa", "Selecionada: " .. name)
    end)
end
Button(PageBox, "📦 ABRIR 1x AGORA", function()
    Fire(Remotes.OpenBox, getgenv().SelectedBox)
    Notify("Caixa", "Abrindo: " .. getgenv().SelectedBox)
end)
Button(PageBox, "📦📦 ABRIR 10x", function()
    for i = 1, 10 do Fire(Remotes.OpenBox, getgenv().SelectedBox) task.wait(0.5) end
end)
ToggleButton(PageBox, "🔁 AUTO ABRIR CAIXA SOZINHO",
    function() return getgenv().AutoBox end,
    function(v) getgenv().AutoBox = v end)

--============================================================
-- ABA MUNDOS
--============================================================
Label(PageWorld, "Toque no mundo para teleportar:")
local Worlds = {
    ["Mundo Inicial"] = CFrame.new(0, 10, 0),
    ["Praia"] = CFrame.new(200, 10, 0),
    ["Deserto"] = CFrame.new(-200, 10, 0),
    ["Neve"] = CFrame.new(0, 10, 200),
    ["Selva"] = CFrame.new(0, 10, -200),
    ["Lava / Vulcão"] = CFrame.new(400, 10, 400),
    ["Espaço"] = CFrame.new(-400, 10, -400),
    ["Céu / Nuvens"] = CFrame.new(0, 200, 0),
    ["Ilha Secreta"] = CFrame.new(800, 10, 0),
    ["Mundo Final"] = CFrame.new(-800, 10, 0),
}
local function TeleportToWorld(worldName)
    local cf = Worlds[worldName]
    Fire(Remotes.Teleport, worldName)
    task.wait(0.3)
    local hrp = GetHRP()
    if hrp and cf then hrp.CFrame = cf end
    Notify("Teleporte", "Indo para: " .. worldName)
end
for name in pairs(Worlds) do
    Button(PageWorld, "🌍 " .. name, function() TeleportToWorld(name) end)
end

--============================================================
-- ABA OVOS
--============================================================
Label(PageEgg, "Ovo selecionado: (toque num abaixo)")
local EggLabel = Label(PageEgg, "🥚 Atual: Ovo Comum")
local eggs = {"Ovo Comum", "Ovo Raro", "Ovo Épico", "Ovo Lendário", "Ovo Dourado", "Ovo de Diamante"}
for _, name in ipairs(eggs) do
    Button(PageEgg, "🥚 " .. name, function()
        getgenv().SelectedEgg = name
        EggLabel.Text = "🥚 Atual: " .. name
        Notify("Ovo", "Selecionado: " .. name)
    end)
end
Button(PageEgg, "🥚 ABRIR 1 OVO AGORA", function()
    Fire(Remotes.HatchEgg, getgenv().SelectedEgg, 1)
    Notify("Ovo", "Abrindo: " .. getgenv().SelectedEgg)
end)
ToggleButton(PageEgg, "🔁 AUTO OVO (sem parar)",
    function() return getgenv().AutoEgg end,
    function(v) getgenv().AutoEgg = v end)
Button(PageEgg, "💸 Vender pets", function()
    Fire(Remotes.Sell)
    Notify("Venda", "Comando de venda enviado")
end)

--============================================================
-- ABA EXTRA
--============================================================
Label(PageExtra, "Extras:")
Button(PageExtra, "🏃 Velocidade 100", function()
    local hum = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 100 end
end)
Button(PageExtra, "🏃 Velocidade normal (16)", function()
    local hum = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 16 end
end)
Button(PageExtra, "🔄 Re-executar / Recarregar Hub", function()
    Notify("Hub", "Feche e execute o script de novo")
end)
Label(PageExtra, "RightShift = esconder/mostrar o menu")
Label(PageExtra, "Arraste o menu pelo título para mover")

--============================================================
-- LOOPS AUTOMÁTICOS
--============================================================
task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().AutoBox then
            if not Fire(Remotes.OpenBox, getgenv().SelectedBox) then
                local hrp = GetHRP()
                if hrp then
                    for _, obj in ipairs(Workspace:GetDescendants()) do
                        if obj:IsA("ClickDetector") and obj.Parent and obj.Parent.Name:find("Box") then
                            fireclickdetector(obj) break
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if getgenv().AutoEgg then
            if not Fire(Remotes.HatchEgg, getgenv().SelectedEgg, 1) then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ClickDetector") and obj.Parent and obj.Parent.Name:find("Egg") then
                        fireclickdetector(obj) break
                    end
                end
            end
        end
    end
end)

-- RightShift esconde/mostra
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

Notify("Hub V2 pronto!", "Menu aberto na tela. RightShift esconde/mostra.")
print("[Hub V2] Interface criada com sucesso!")
