--============ SOLYX HUB (Improved) ============--
-- Melhorias: Noclip mais estável + ESP mais limpo e leve
--================================================

--============ CARREGAMENTO SEGURO ============--
local SG = game:GetService("StarterGui")

local okLib, redzlib = pcall(function()
    return loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/92373839838383388273/Qoiqnmbzxbjswooa282873289192-2-k8-kakns-8-9---82873832938u/refs/heads/main/ScarletHub_Library_NOVA.lua"
    ))()
end)

if not okLib or not redzlib then
    pcall(function()
        SG:SetCore("SendNotification", {Title = "SOLYX HUB", Text = "Falha ao carregar a biblioteca.", Duration = 6})
    end)
    return
end

--============ SERVIÇOS ============--
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local HttpService      = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

--============ JANELA ============--
local Window
do
    local ok, w = pcall(function()
        return redzlib:MakeWindow({
            Title = "SOLYX HUB",
            SubTitle = "| By: cafezin and vitinwz22",
            SaveFolder = "SOLYX HUB"
        })
    end)
    Window = ok and w or nil
end

if not Window then
    pcall(function()
        SG:SetCore("SendNotification", {Title = "SOLYX HUB", Text = "MakeWindow falhou.", Duration = 6})
    end)
    return
end

pcall(function()
    Window:AddMinimizeButton({
        Button = {Image = "rbxassetid://106116686525699", BackgroundTransparency = 1},
        Corner = {CornerRadius = UDim.new(0, 12)}
    })
end)

--============ HELPERS ============--
local function notify(titulo, texto)
    pcall(function()
        SG:SetCore("SendNotification", {Title = titulo, Text = texto, Duration = 4})
    end)
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getHRP()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getSeatedVehicle()
    local hum = getHum()
    if not hum then return nil end
    local seat = hum.SeatPart
    if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
        return seat:FindFirstAncestorOfClass("Model") or seat.Parent, seat
    end
    return nil
end

local function getRootOf(model)
    if not model then return nil end
    if model.PrimaryPart then return model.PrimaryPart end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

--============ CAMADA DE UI ============--
local UI = {}

local function host(tab, sec, metodo)
    if tab and type(tab[metodo]) == "function" then return tab end
    if sec and type(sec[metodo]) == "function" then return sec end
    return nil
end

function UI.novaAba(nome, icone)
    local ok, tab = pcall(function()
        return Window:MakeTab({nome, icone})
    end)
    return ok and tab or nil
end

function UI.novaSecao(tab, nome)
    if not tab then return nil end
    local ok, sec = pcall(function() return tab:AddSection({Name = nome}) end)
    return ok and sec or tab
end

function UI.toggle(tab, sec, nome, padrao, callback)
    local h = host(tab, sec, "AddToggle")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddToggle({Name = nome, Default = padrao, Callback = callback})
    end)
    return ok and el or nil
end

function UI.slider(tab, sec, nome, min, max, padrao, callback, passo)
    local h = host(tab, sec, "AddSlider")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddSlider({
            Name = nome,
            Min = min,
            Max = max,
            Default = padrao,
            Increase = passo or 1,
            Callback = callback
        })
    end)
    return ok and el or nil
end

function UI.botao(tab, sec, nome, callback)
    local h = host(tab, sec, "AddButton")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddButton({Name = nome, Callback = callback})
    end)
    return ok and el or nil
end

function UI.dropdown(tab, sec, nome, opcoes, padrao, callback)
    local h = host(tab, sec, "AddDropdown")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddDropdown({Name = nome, Options = opcoes, Default = padrao, Callback = callback})
    end)
    return ok and el or nil
end

function UI.keybind(tab, sec, nome, padrao, callback)
    local h = host(tab, sec, "AddButton")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddButton({
            Name = nome .. " (" .. padrao.Name .. ")",
            Callback = function()
                notify("Keybind", "Aperte a tecla desejada...")
                local conn
                conn = UserInputService.InputBegan:Connect(function(input, processado)
                    if processado then return end
                    conn:Disconnect()
                    pcall(callback, input.KeyCode)
                    notify("Keybind", input.KeyCode.Name)
                end)
            end
        })
    end)
    return ok and el or nil
end

function UI.input(tab, sec, nome, placeholder, callback)
    local h = host(tab, sec, "AddTextBox")
    if not h then return nil end
    local ok, el = pcall(function()
        return h:AddTextBox({Name = nome, PlaceholderText = placeholder, Callback = callback})
    end)
    return ok and el or nil
end

function UI.paragrafo(tab, titulo, texto)
    if not tab then return nil end
    local ok, el = pcall(function()
        return tab:AddParagraph({Title = titulo, Text = texto})
    end)
    return ok and el or nil
end

--============ ESTADOS ============--
local WalkSpeedEnabled, WalkSpeedValue, SpeedMode = false, 16, "Velocity (Anticheat)"
local JumpEnabled, JumpValue = false, 50
local FlyEnabled, FlySpeed, FlyMode = false, 60, "Velocity (Anticheat)"
local NoclipEnabled, InfJumpEnabled, AntiVoidEnabled = false, false, false
local InvisLocal, InvisServer, GhostEnabled = false, false, false
local FullbrightEnabled, StretchedEnabled = false, false
local CarSpeedEnabled, CarSpeedValue = false, 200
local CarFlyEnabled, CarFlyValue = false, 120

local AimbotEnabled, AimbotHeld = false, false
local AimbotMode, AimbotKey = "Sempre ligado", Enum.KeyCode.Q
local AimbotFOV, AimbotSmooth = 120, 0.25
local AimbotPart = "Head"
local Teamcheck, Wallcheck, AimbotPrediction, AimbotCircle = true, false, 0.12, true

local SilentAimEnabled = false
local HitboxEnabled, HitboxSize = false, 2
local SpinbotEnabled, SpinSpeed = false, 45

local ColoredName, DivineTag = false, false
local AutoRevive, AutoGari, TweenSpeed = false, false, 25
local AntiStaff = true
local StaffGroupId = (game.CreatorType == Enum.CreatorType.Group) and tostring(game.CreatorId) or ""

local Ignorados = {}
local function isIgnorado(plr)
    return Ignorados[plr.Name:lower()] or Ignorados[plr.DisplayName:lower()] or false
end

--============ ABAS ============--
local TabPrincipal = UI.novaAba("Principal", "rbxassetid://10734896269")
local TabAimbot    = UI.novaAba("Aimbot", "rbxassetid://10734951092")
local TabPvP       = UI.novaAba("PvP", "rbxassetid://10734956162")
local TabESP       = UI.novaAba("ESP", "rbxassetid://10734952885")
local TabInvis     = UI.novaAba("Invisibilidade", "rbxassetid://10734960275")
local TabCarros    = UI.novaAba("Veículos", "rbxassetid://10734949562")
local TabFarm      = UI.novaAba("Farm", "rbxassetid://10734951563")
local TabVisual    = UI.novaAba("Visual", "rbxassetid://10734897112")
local TabUtil      = UI.novaAba("Utilidades", "rbxassetid://10734949065")
local TabInfo      = UI.novaAba("Info", "rbxassetid://10734950244")

--=========================================================
-- PRINCIPAL
--=========================================================
local SecPersonagem = UI.novaSecao(TabPrincipal, "Personagem")

UI.dropdown(TabPrincipal, SecPersonagem, "Modo de Velocidade",
    {"Velocity (Anticheat)", "Direto (WalkSpeed)"}, "Velocity (Anticheat)",
    function(v)
        SpeedMode = v
        local hum = getHum()
        if hum and v == "Velocity (Anticheat)" then hum.WalkSpeed = 16 end
    end)

UI.toggle(TabPrincipal, SecPersonagem, "Velocidade Customizada", false, function(v)
    WalkSpeedEnabled = v
    local hum = getHum()
    if not v and hum then hum.WalkSpeed = 16 end
end)

UI.slider(TabPrincipal, SecPersonagem, "Valor da Velocidade", 16, 500, 16, function(v)
    WalkSpeedValue = v
    if SpeedMode == "Direto (WalkSpeed)" and WalkSpeedEnabled then
        local hum = getHum()
        if hum then hum.WalkSpeed = v end
    end
end)

UI.toggle(TabPrincipal, SecPersonagem, "Força do Pulo Customizada", false, function(v)
    JumpEnabled = v
    local hum = getHum()
    if hum then hum.JumpPower = v and JumpValue or 50 end
end)

UI.slider(TabPrincipal, SecPersonagem, "Valor do Pulo", 50, 500, 50, function(v) JumpValue = v end)
UI.toggle(TabPrincipal, SecPersonagem, "Pulo Infinito", false, function(v) InfJumpEnabled = v end)

--============ NOCLIP MELHORADO ============--
local NoclipConnection = nil

local function setNoclipState(state)
    local char = LP.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

local function startNoclip()
    if NoclipConnection then return end
    NoclipConnection = RunService.Stepped:Connect(function()
        if NoclipEnabled then
            setNoclipState(true)
        end
    end)
end

local function stopNoclip()
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    setNoclipState(false)
end

UI.toggle(TabPrincipal, SecPersonagem, "Noclip (Melhorado)", false, function(v)
    NoclipEnabled = v
    if v then
        startNoclip()
    else
        stopNoclip()
    end
end)

UI.toggle(TabPrincipal, SecPersonagem, "Anti-Void", false, function(v) AntiVoidEnabled = v end)

LP.CharacterAdded:Connect(function()
    task.wait(0.6)
    if NoclipEnabled then
        startNoclip()
    end
end)

-- Voo
local SecMov = UI.novaSecao(TabPrincipal, "Voo")

local function atualizarFly()
    local hrp = getHRP()
    if not hrp then return end
    local bv = hrp:FindFirstChild("SOLYX_FLY")
    local bg = hrp:FindFirstChild("SOLYX_GYRO")
    local precisa = FlyEnabled and FlyMode ~= "Velocity (Anticheat)"

    if precisa and not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "SOLYX_FLY"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        bg = Instance.new("BodyGyro")
        bg.Name = "SOLYX_GYRO"
        bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bg.P = 2000
        bg.Parent = hrp
    elseif not precisa then
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end

UI.dropdown(TabPrincipal, SecMov, "Modo de Voo",
    {"Velocity (Anticheat)", "Suave (BodyVelocity)"}, "Velocity (Anticheat)",
    function(v)
        FlyMode = v
        atualizarFly()
    end)

UI.toggle(TabPrincipal, SecMov, "Voar", false, function(v)
    FlyEnabled = v
    atualizarFly()
    if not v then
        local hrp = getHRP()
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
    end
end)

UI.slider(TabPrincipal, SecMov, "Velocidade do Voo", 20, 400, 60, function(v) FlySpeed = v end)

-- Teleporte
local SecTP = UI.novaSecao(TabPrincipal, "Teleporte Seguro (Blink)")

local function smartTP(destino)
    local hrp = getHRP()
    local hum = getHum()
    if not hrp or not hum then return end

    local estado = hum:GetState()
    hum:ChangeState(Enum.HumanoidStateType.Physics)

    local alvo = destino.Position
    local guarda = 0

    while (alvo - hrp.Position).Magnitude > 45 and guarda < 300 do
        guarda = guarda + 1
        local nova = hrp.Position + (alvo - hrp.Position).Unit * 45
        hrp.CFrame = CFrame.new(nova, alvo)
        hrp.AssemblyLinearVelocity = Vector3.zero
        RunService.Heartbeat:Wait()
    end

    hrp.CFrame = destino
    hrp.AssemblyLinearVelocity = Vector3.zero
    hum:ChangeState(estado)
end

UI.botao(TabPrincipal, SecTP, "Ir para o Spawn", function()
    local sp = workspace:FindFirstChildOfClass("SpawnLocation")
    if sp then
        smartTP(sp.CFrame + Vector3.new(0, 3, 0))
        notify("Teleporte", "Enviado ao spawn.")
    end
end)

local PlayerSelected = nil
do
    local lista = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(lista, p.Name) end
    end
    UI.dropdown(TabPrincipal, SecTP, "Jogadores", lista, "", function(v) PlayerSelected = v end)
end

UI.botao(TabPrincipal, SecTP, "Teleportar para Jogador", function()
    local plr = PlayerSelected and Players:FindFirstChild(PlayerSelected)
    if plr and plr.Character then
        local alvo = plr.Character:FindFirstChild("HumanoidRootPart")
        if alvo then
            smartTP(alvo.CFrame + Vector3.new(0, 3, 0))
            notify("Teleporte", "Indo para " .. plr.Name)
        end
    end
end)

--=========================================================
-- AIMBOT
--=========================================================
local SecAim = UI.novaSecao(TabAimbot, "Configuração")

UI.toggle(TabAimbot, SecAim, "Ativar Aimbot", false, function(v) AimbotEnabled = v end)
UI.dropdown(TabAimbot, SecAim, "Modo", {"Sempre ligado", "Segurar tecla"}, "Sempre ligado", function(v) AimbotMode = v end)
UI.keybind(TabAimbot, SecAim, "Tecla do Aimbot", Enum.KeyCode.Q, function(v) AimbotKey = v end)
UI.slider(TabAimbot, SecAim, "FOV", 20, 600, 120, function(v) AimbotFOV = v end)
UI.slider(TabAimbot, SecAim, "Suavidade", 5, 100, 25, function(v) AimbotSmooth = v / 100 end, 1)
UI.slider(TabAimbot, SecAim, "Predição", 0, 50, 12, function(v) AimbotPrediction = v / 100 end)
UI.dropdown(TabAimbot, SecAim, "Parte Alvo", {"Head", "HumanoidRootPart", "Torso", "Mais próxima"}, "Head", function(v) AimbotPart = v end)
UI.toggle(TabAimbot, SecAim, "Checar Time", true, function(v) Teamcheck = v end)
UI.toggle(TabAimbot, SecAim, "Checar Parede", false, function(v) Wallcheck = v end)
UI.toggle(TabAimbot, SecAim, "Mostrar Círculo do FOV", true, function(v) AimbotCircle = v end)

local SecSilent = UI.novaSecao(TabAimbot, "Silent Aim")
UI.toggle(TabAimbot, SecSilent, "Silent Aim (Hook)", false, function(v)
    SilentAimEnabled = v
    notify("Silent Aim", v and "Ligado." or "Desligado.")
end)

local SecIgnorar = UI.novaSecao(TabAimbot, "Ignorados")

local function alternarIgnorado(nome)
    local busca = nome:lower()
    if busca == "" then return end
    local achado = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(busca, 1, true) or p.DisplayName:lower():find(busca, 1, true) then
            achado = p.Name:lower()
            break
        end
    end
    local chave = achado or busca
    if Ignorados[chave] then
        Ignorados[chave] = nil
        notify("Ignorados", "Removido: " .. chave)
    else
        Ignorados[chave] = true
        notify("Ignorados", "Adicionado: " .. chave)
    end
end

UI.input(TabAimbot, SecIgnorar, "Nick para ignorar", "Digite e confirme", alternarIgnorado)
UI.botao(TabAimbot, SecIgnorar, "Limpar Lista de Ignorados", function()
    Ignorados = {}
    notify("Ignorados", "Lista limpa.")
end)

local FovCircle
if Drawing then
    FovCircle = Drawing.new("Circle")
    FovCircle.Thickness = 1.6
    FovCircle.NumSides = 72
    FovCircle.Radius = AimbotFOV
    FovCircle.Filled = false
    FovCircle.Color = Color3.fromRGB(160, 90, 255)
    FovCircle.Visible = false
end

--=========================================================
-- PVP
--=========================================================
local SecHit = UI.novaSecao(TabPvP, "Hitbox")
local HitboxOriginais = {}

local function aplicarHitbox(plr)
    local char = plr.Character
    if not char then return end
    local escala = HitboxSize / 2
    for _, nome in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso"}) do
        local parte = char:FindFirstChild(nome)
        if parte then
            local chave = plr.Name .. "_" .. nome
            if not HitboxOriginais[chave] then HitboxOriginais[chave] = parte.Size end
            parte.Size = HitboxOriginais[chave] * escala
        end
    end
end

local function restaurarHitbox()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            for _, nome in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso"}) do
                local parte = plr.Character:FindFirstChild(nome)
                local chave = plr.Name .. "_" .. nome
                if parte and HitboxOriginais[chave] then parte.Size = HitboxOriginais[chave] end
            end
        end
    end
    HitboxOriginais = {}
end

UI.toggle(TabPvP, SecHit, "Expandir Hitbox (Real)", false, function(v)
    HitboxEnabled = v
    if not v then restaurarHitbox() end
end)
UI.slider(TabPvP, SecHit, "Tamanho da Hitbox", 2, 15, 2, function(v) HitboxSize = v end)

local SecSpin = UI.novaSecao(TabPvP, "Spinbot")
UI.toggle(TabPvP, SecSpin, "Spinbot", false, function(v) SpinbotEnabled = v end)
UI.slider(TabPvP, SecSpin, "Velocidade do Spin", 5, 150, 45, function(v) SpinSpeed = v end)

--=========================================================
-- ESP MELHORADO
--=========================================================
local ESP = {
    Players = false,
    Car = false,
    Glow = true,
    Fill = true,
    Name = true,
    Health = true,
    Distance = true,
    Box = false,
    Tracer = false,
    objs = {}
}

local function limparESP()
    for key, lista in pairs(ESP.objs) do
        for _, obj in ipairs(lista) do
            pcall(function()
                if typeof(obj) == "Instance" then
                    obj:Destroy()
                elseif obj and obj.Remove then
                    obj:Remove()
                end
            end)
        end
        ESP.objs[key] = nil
    end
end

local function getHighlight(char, key)
    local data = ESP.objs[key]
    if data and data[1] and data[1].Parent then
        return data[1]
    end

    local hl = Instance.new("Highlight")
    hl.Name = "SOLYX_HL"
    hl.FillColor = Color3.fromRGB(160, 90, 255)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0.15
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = char

    ESP.objs[key] = {hl}
    return hl
end

local function getLabel(adornee, key, cor)
    local data = ESP.objs[key]
    if data and data[1] and data[1].Parent then
        return data[1], data[2]
    end

    local bg = Instance.new("BillboardGui")
    bg.Name = "SOLYX_LABEL"
    bg.Adornee = adornee
    bg.Size = UDim2.fromOffset(220, 38)
    bg.StudsOffsetWorldSpace = Vector3.new(0, 3.1, 0)
    bg.AlwaysOnTop = true
    bg.MaxDistance = 1800
    bg.Parent = adornee

    local tl = Instance.new("TextLabel")
    tl.BackgroundTransparency = 1
    tl.Size = UDim2.fromScale(1, 1)
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 13
    tl.TextStrokeTransparency = 0.35
    tl.TextColor3 = cor or Color3.fromRGB(255, 255, 255)
    tl.Text = ""
    tl.Parent = bg

    ESP.objs[key] = {bg, tl}
    return bg, tl
end

local SecESPP = UI.novaSecao(TabESP, "Jogadores")
UI.toggle(TabESP, SecESPP, "ESP de Jogadores", false, function(v)
    ESP.Players = v
    if not v and not ESP.Car then limparESP() end
end)
UI.toggle(TabESP, SecESPP, "Glow / Silhueta", true, function(v) ESP.Glow = v end)
UI.toggle(TabESP, SecESPP, "Preenchimento", true, function(v) ESP.Fill = v end)
UI.toggle(TabESP, SecESPP, "Caixa (Box)", false, function(v) ESP.Box = v end)
UI.toggle(TabESP, SecESPP, "Tracers", false, function(v) ESP.Tracer = v end)
UI.toggle(TabESP, SecESPP, "Nome", true, function(v) ESP.Name = v end)
UI.toggle(TabESP, SecESPP, "Vida", true, function(v) ESP.Health = v end)
UI.toggle(TabESP, SecESPP, "Distância", true, function(v) ESP.Distance = v end)

local SecESPC = UI.novaSecao(TabESP, "Veículos")
UI.toggle(TabESP, SecESPC, "ESP de Carros", false, function(v)
    ESP.Car = v
    if not v and not ESP.Players then limparESP() end
end)

-- Loop do ESP
task.spawn(function()
    while task.wait(0.40) do
        pcall(function()
            if not ESP.Players and not ESP.Car then
                limparESP()
                return
            end

            local hrp = getHRP()
            local minhaPos = hrp and hrp.Position or Vector3.zero
            local ativos = {}

            if ESP.Players then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LP and not isIgnorado(plr) and plr.Character then
                        local char = plr.Character
                        local head = char:FindFirstChild("Head")
                        local hum = char:FindFirstChildOfClass("Humanoid")

                        if head and hum and hum.Health > 0 then
                            local kHL = "PH_" .. plr.Name
                            local kLB = "PL_" .. plr.Name
                            ativos[kHL] = true
                            ativos[kLB] = true

                            local hl = getHighlight(char, kHL)
                            hl.Enabled = ESP.Glow
                            hl.FillTransparency = ESP.Fill and 0.55 or 1

                            local bg, tl = getLabel(head, kLB)
                            local partes = {}
                            if ESP.Name then
                                table.insert(partes, plr.DisplayName ~= "" and plr.DisplayName or plr.Name)
                            end
                            if ESP.Health then
                                table.insert(partes, math.floor(hum.Health) .. " HP")
                            end
                            if ESP.Distance and hrp then
                                table.insert(partes, math.floor((head.Position - minhaPos).Magnitude) .. "m")
                            end
                            tl.Text = table.concat(partes, " | ")
                            bg.Enabled = #partes > 0

                            if Drawing then
                                local kBX = "PB_" .. plr.Name
                                ativos[kBX] = true

                                if not ESP.objs[kBX] then
                                    local box = Drawing.new("Square")
                                    box.Thickness = 1
                                    box.Filled = false
                                    box.Color = Color3.fromRGB(190, 120, 255)

                                    local line = Drawing.new("Line")
                                    line.Thickness = 1
                                    line.Color = Color3.fromRGB(190, 120, 255)

                                    ESP.objs[kBX] = {box, line}
                                end

                                local box, line = ESP.objs[kBX][1], ESP.objs[kBX][2]
                                local topo, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.9, 0))
                                local basePos = (char:FindFirstChild("HumanoidRootPart") or head).Position - Vector3.new(0, 3.1, 0)
                                local base, baseOn = Camera:WorldToViewportPoint(basePos)

                                if onScreen and baseOn and ESP.Box then
                                    local h = math.abs(base.Y - topo.Y)
                                    local w = h * 0.55
                                    box.Position = Vector2.new(topo.X - w/2, topo.Y)
                                    box.Size = Vector2.new(w, h)
                                    box.Visible = true
                                else
                                    box.Visible = false
                                end

                                if onScreen and ESP.Tracer then
                                    line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                                    line.To = Vector2.new(topo.X, baseOn and base.Y or topo.Y)
                                    line.Visible = true
                                else
                                    line.Visible = false
                                end
                            end
                        end
                    end
                end
            end

            if ESP.Car then
                for _, seat in ipairs(workspace:GetDescendants()) do
                    if seat:IsA("VehicleSeat") then
                        local model = seat:FindFirstAncestorOfClass("Model")
                        local root = model and (model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true))
                        if model and root then
                            local kLB = "CL_" .. tostring(seat)
                            ativos[kLB] = true

                            local bg, tl = getLabel(root, kLB, Color3.fromRGB(0, 255, 100))
                            local ocupado = seat.Occupant ~= nil
                            local partes = {ocupado and "[Ocupado]" or "[Livre]"}
                            if ESP.Name then table.insert(partes, model.Name) end
                            if ESP.Distance and hrp then
                                table.insert(partes, math.floor((root.Position - minhaPos).Magnitude) .. "m")
                            end
                            tl.Text = table.concat(partes, " | ")
                            tl.TextColor3 = ocupado and Color3.fromRGB(255, 220, 50) or Color3.fromRGB(0, 255, 120)
                            bg.Enabled = true
                        end
                    end
                end
            end

            for key, lista in pairs(ESP.objs) do
                if not ativos[key] then
                    for _, obj in ipairs(lista) do
                        pcall(function()
                            if typeof(obj) == "Instance" then
                                obj:Destroy()
                            elseif obj and obj.Remove then
                                obj:Remove()
                            end
                        end)
                    end
                    ESP.objs[key] = nil
                end
            end
        end)
    end
end)

--=========================================================
-- INVISIBILIDADE
--=========================================================
local SecInvis = UI.novaSecao(TabInvis, "Modos")
UI.toggle(TabInvis, SecInvis, "Invisível (Local)", false, function(v) InvisLocal = v end)
UI.toggle(TabInvis, SecInvis, "Invisível (Servidor)", false, function(v)
    InvisServer = v
    if not v and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.Transparency = 0 end
            if p:IsA("Decal") then p.Transparency = 0 end
        end
    end
end)
UI.toggle(TabInvis, SecInvis, "Fantasma (Sem Colisão)", false, function(v)
    GhostEnabled = v
    if not v and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true p.Transparency = 0 end
        end
    end
end)
UI.botao(TabInvis, SecInvis, "Restaurar Personagem", function()
    InvisLocal, InvisServer, GhostEnabled = false, false, false
    if LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Transparency = 0
                p.CanCollide = true
                p.LocalTransparencyModifier = 0
            end
            if p:IsA("Decal") then p.Transparency = 0 end
        end
    end
    notify("Invis", "Personagem restaurado.")
end)

--=========================================================
-- VEÍCULOS
--=========================================================
local SecCar = UI.novaSecao(TabCarros, "Controles")
UI.toggle(TabCarros, SecCar, "Velocidade do Carro", false, function(v) CarSpeedEnabled = v end)
UI.slider(TabCarros, SecCar, "Valor da Velocidade", 50, 500, 200, function(v) CarSpeedValue = v end)
UI.toggle(TabCarros, SecCar, "Voar com Carro", false, function(v) CarFlyEnabled = v end)
UI.slider(TabCarros, SecCar, "Velocidade do Voo", 50, 400, 120, function(v) CarFlyValue = v end)

--=========================================================
-- VISUAL / UTIL / INFO (básico)
--=========================================================
local SecVisual = UI.novaSecao(TabVisual, "Efeitos")
UI.toggle(TabVisual, SecVisual, "Fullbright", false, function(v)
    FullbrightEnabled = v
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
    end
end)

UI.paragrafo(TabInfo, "SOLYX HUB", "Versão melhorada\nNoclip + ESP otimizados\nBy: cafezin and vitinwz22")

--=========================================================
-- LOOP PRINCIPAL
--=========================================================
RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = LP.Character
        local hum = getHum()
        local hrp = getHRP()

        if AntiVoidEnabled and hrp and hrp.Position.Y < -40 then
            local sp = workspace:FindFirstChildOfClass("SpawnLocation")
            hrp.CFrame = sp and (sp.CFrame + Vector3.new(0, 5, 0)) or CFrame.new(0, 50, 0)
        end

        if WalkSpeedEnabled and hum and hrp then
            if SpeedMode == "Direto (WalkSpeed)" then
                hum.WalkSpeed = WalkSpeedValue
            else
                hum.WalkSpeed = 16
                local dir = hum.MoveDirection
                if dir.Magnitude > 0 and not FlyEnabled then
                    local y = hrp.AssemblyLinearVelocity.Y
                    hrp.AssemblyLinearVelocity = Vector3.new(dir.X, 0, dir.Z).Unit * WalkSpeedValue + Vector3.new(0, y, 0)
                end
            end
        end

        if JumpEnabled and hum then hum.JumpPower = JumpValue end

        if InfJumpEnabled and hum and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end

        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if InvisLocal then
                    if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = 1 end
                elseif InvisServer or GhostEnabled then
                    if p:IsA("BasePart") then
                        p.Transparency = 1
                        if GhostEnabled then p.CanCollide = false end
                    end
                    if p:IsA("Decal") then p.Transparency = 1 end
                end
            end
        end

        if FlyEnabled and hrp then
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

            if FlyMode == "Velocity (Anticheat)" then
                if dir.Magnitude > 0 then
                    hrp.AssemblyLinearVelocity = dir.Unit * FlySpeed
                else
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
            else
                local bv = hrp:FindFirstChild("SOLYX_FLY")
                local bg = hrp:FindFirstChild("SOLYX_GYRO")
                if bv and bg then
                    bg.CFrame = Camera.CFrame
                    bv.Velocity = dir.Magnitude > 0 and dir.Unit * FlySpeed or Vector3.zero
                end
            end
        end

        if SpinbotEnabled and hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(SpinSpeed), 0)
        end

        local model, seat = getSeatedVehicle()
        if model and seat then
            local root = getRootOf(model)
            if root then
                if CarSpeedEnabled then
                    local bv = root:FindFirstChild("SOLYX_CARSPEED")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "SOLYX_CARSPEED"
                        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                        bv.Parent = root
                    end
                    bv.Velocity = seat.CFrame.LookVector * CarSpeedValue
                else
                    local bv = root:FindFirstChild("SOLYX_CARSPEED")
                    if bv then bv:Destroy() end
                end

                if CarFlyEnabled then
                    local bv = root:FindFirstChild("SOLYX_CARFLY")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "SOLYX_CARFLY"
                        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                        bv.Parent = root
                    end
                    local dir = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                    bv.Velocity = dir.Magnitude > 0 and dir.Unit * CarFlyValue or Vector3.zero
                else
                    local bv = root:FindFirstChild("SOLYX_CARFLY")
                    if bv then bv:Destroy() end
                end
            end
        end
    end)
end)

-- Hitbox loop
task.spawn(function()
    while task.wait(0.6) do
        if not HitboxEnabled then continue end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then pcall(aplicarHitbox, plr) end
        end
    end
end)

notify("SOLYX HUB", "Carregado (versão melhorada).")
print("[SOLYX HUB] Loaded - Noclip + ESP improved")
