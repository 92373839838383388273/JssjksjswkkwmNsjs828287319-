--[[
    MEGA ANTI LAG MOBILE v3  |  Blox Fruits  |  Delta Executor
    ---------------------------------------------------------------
    - Menu touch com abas, presets e botoes +/-
    - Otimizacao de graficos, iluminacao, agua, partes e efeitos
    - Esconde acessorios/roupas e players distantes
    - Congela animacao de players distantes
    - Auto-qualidade: se o FPS cair, o script liga mais otimizacoes
    - Modo AFK (desliga o 3D), anti-AFK kick, limpeza de memoria
    - HUD com FPS, ping e memoria
    - Salva suas configuracoes (se o executor tiver writefile)
]]

----------------------------------------------------------------------
-- 0. INICIO / RECARGA SEGURA
----------------------------------------------------------------------
local genv = (getgenv and getgenv()) or _G
if genv.MegaAntiLag then
    pcall(function() genv.MegaAntiLag.Unload() end)
end

local Players      = game:GetService("Players")
local Lighting     = game:GetService("Lighting")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local HttpService  = game:GetService("HttpService")
local Stats        = game:GetService("Stats")
local VirtualUser  = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

local LP     = Players.LocalPlayer
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local AL = { Conns = {}, Running = true, Version = "3.0" }
genv.MegaAntiLag = AL

----------------------------------------------------------------------
-- 1. UTILIDADES
----------------------------------------------------------------------
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(AL.Conns, c)
    return c
end

-- loop seguro; interval pode ser numero ou funcao que retorna numero
local function loop(interval, fn)
    task.spawn(function()
        while AL.Running do
            pcall(fn)
            local t = type(interval) == "function" and interval() or interval
            task.wait(t)
        end
    end)
end

local function getRoot(char)
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- acha o dono (Player) de qualquer objeto dentro de um personagem
local function ownerOf(v)
    local cur = v
    while cur and cur ~= workspace do
        if cur:IsA("Model") then
            local p = Players:GetPlayerFromCharacter(cur)
            if p then return p end
        end
        cur = cur.Parent
    end
    return nil
end

local function isOtherPlayerObj(v)
    local p = ownerOf(v)
    return p ~= nil and p ~= LP
end

local function isMine(v)
    return ownerOf(v) == LP
end

-- processa listas grandes em lotes para nao travar o celular
local function batch(list, size, fn)
    for i = 1, #list do
        pcall(fn, list[i])
        if i % size == 0 then task.wait() end
    end
end

local function hasFn(name)
    return type(genv[name]) == "function" or type(_G[name]) == "function"
        or (typeof(getfenv) == "function" and type(getfenv()[name]) == "function")
end

----------------------------------------------------------------------
-- 2. CONFIGURACAO + PRESETS
----------------------------------------------------------------------
local FILE = "MegaAntiLag_v3.json"

local DEFAULT = {
    -- numeros
    FpsCap = 60,
    Quality = 1,
    CullDistance = 120,
    AnimDistance = 80,
    MemoryInterval = 30,
    TargetFps = 40,
    SoundVolume = 3, -- 0 a 10 (usado em LowerSounds)

    -- iluminacao / mundo
    DisableShadows = false,
    DisablePostEffects = false,
    DisableAtmosphere = false,
    DisableFog = false,
    LegacyLighting = false,
    FlatWater = false,
    DisableDecoration = false,

    -- partes
    SmoothMaterials = false,
    RemoveReflectance = false,
    DisableCastShadow = false,
    LowMesh = false,
    RemoveMeshTextures = false,
    RemoveSurfaceAppearance = false,
    RemoveTextures = false,

    -- efeitos
    DisableParticles = false,
    DisableTrails = false,
    DisableBeams = false,
    DisableLights = false,
    DisableFireSmoke = false,
    DisableHighlights = false,
    DisableExplosions = false,
    ClearSkillEffects = false,
    DisableBillboards = false,

    -- players
    HideOtherClothes = false,
    HideOtherAccessories = false,
    FreezeFarAnimations = false,
    HideFarPlayers = false,

    -- som
    MuteSounds = false,
    LowerSounds = false,

    -- sistema
    AutoQuality = false,
    MemoryCleaner = false,
    AntiAFK = true,
    ShowHud = true,
}

local BOOL_KEYS = {}
for k, v in pairs(DEFAULT) do
    if type(v) == "boolean" then table.insert(BOOL_KEYS, k) end
end
table.sort(BOOL_KEYS)

-- chaves que cada preset LIGA (o resto fica desligado)
local MEDIO = {
    "DisableShadows", "DisablePostEffects", "DisableAtmosphere", "FlatWater",
    "DisableDecoration", "DisableCastShadow", "DisableLights",
    "DisableHighlights", "DisableBeams", "AntiAFK", "ShowHud",
}
local ALTO = {
    "SmoothMaterials", "RemoveReflectance", "DisableParticles", "DisableTrails",
    "DisableFireSmoke", "RemoveMeshTextures", "HideOtherClothes",
    "DisableExplosions", "MemoryCleaner", "DisableFog",
}
local BATATA = {
    "RemoveTextures", "RemoveSurfaceAppearance", "HideOtherAccessories",
    "ClearSkillEffects", "FreezeFarAnimations", "HideFarPlayers",
    "DisableBillboards", "LowerSounds", "LowMesh", "LegacyLighting",
}
local ULTRA = { "MuteSounds", "AutoQuality" }

local function concat(...)
    local out = {}
    for _, t in ipairs({ ... }) do
        for _, v in ipairs(t) do table.insert(out, v) end
    end
    return out
end

local PRESETS = {
    ["Medio"] = {
        on = MEDIO,
        nums = { FpsCap = 60, Quality = 3, CullDistance = 200, AnimDistance = 120 },
    },
    ["Alto"] = {
        on = concat(MEDIO, ALTO),
        nums = { FpsCap = 60, Quality = 2, CullDistance = 160, AnimDistance = 100 },
    },
    ["Batata"] = {
        on = concat(MEDIO, ALTO, BATATA),
        nums = { FpsCap = 45, Quality = 1, CullDistance = 110, AnimDistance = 70 },
    },
    ["Ultra Batata"] = {
        on = concat(MEDIO, ALTO, BATATA, ULTRA),
        nums = { FpsCap = 30, Quality = 1, CullDistance = 70, AnimDistance = 40 },
    },
}
local PRESET_ORDER = { "Medio", "Alto", "Batata", "Ultra Batata" }

local Cfg = {}
for k, v in pairs(DEFAULT) do Cfg[k] = v end

-- salvar / carregar
local function saveCfg()
    if type(writefile) ~= "function" then return end
    pcall(function() writefile(FILE, HttpService:JSONEncode(Cfg)) end)
end

local function loadCfg()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return false end
    local ok, data = pcall(function()
        if isfile(FILE) then return HttpService:JSONDecode(readfile(FILE)) end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if DEFAULT[k] ~= nil and type(v) == type(DEFAULT[k]) then Cfg[k] = v end
        end
        return true
    end
    return false
end

local hadSave = loadCfg()

local function applyPresetValues(name)
    local p = PRESETS[name]
    if not p then return end
    for _, k in ipairs(BOOL_KEYS) do
        if k ~= "AntiAFK" and k ~= "ShowHud" then Cfg[k] = false end
    end
    for _, k in ipairs(p.on) do Cfg[k] = true end
    for k, v in pairs(p.nums) do Cfg[k] = v end
end

-- primeira vez sem save: comeca no Alto
if not hadSave then applyPresetValues("Alto") end

----------------------------------------------------------------------
-- 3. NOTIFICACAO / GUI BASE (criada cedo para o resto poder avisar)
----------------------------------------------------------------------
local Gui = Instance.new("ScreenGui")
Gui.Name = "MegaAntiLagUI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
do
    local ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not Gui.Parent then
        Gui.Parent = LP:WaitForChild("PlayerGui")
    end
end

local Toast = Instance.new("TextLabel")
Toast.Size = UDim2.fromOffset(260, 26)
Toast.AnchorPoint = Vector2.new(0.5, 0)
Toast.Position = UDim2.new(0.5, 0, 0, 12)
Toast.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
Toast.BackgroundTransparency = 0.15
Toast.TextColor3 = Color3.new(1, 1, 1)
Toast.Font = Enum.Font.GothamMedium
Toast.TextSize = 12
Toast.Text = ""
Toast.Visible = false
Toast.ZIndex = 50
Toast.Parent = Gui
do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = Toast
end

local toastId = 0
local function notify(text)
    toastId += 1
    local my = toastId
    Toast.Text = text
    Toast.Visible = true
    task.delay(2.5, function()
        if my == toastId then Toast.Visible = false end
    end)
end

----------------------------------------------------------------------
-- 4. MODULOS DE OTIMIZACAO
----------------------------------------------------------------------
local Mod = {}

------------------------------ 4.1 GRAFICOS --------------------------
function Mod.graphics()
    local q = math.clamp(Cfg.Quality, 1, 10)
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel[string.format("Level%02d", q)]
    end)
    pcall(function()
        settings().Rendering.MeshPartDetailLevel =
            Cfg.LowMesh and Enum.MeshPartDetailLevel.Level01 or Enum.MeshPartDetailLevel.DistanceBased
    end)
    pcall(function() settings().Rendering.EagerBulkExecution = true end)
    pcall(function() settings().Physics.AllowSleep = true end)
    if type(setfpscap) == "function" then
        pcall(setfpscap, Cfg.FpsCap)
    end
end

------------------------------ 4.2 ILUMINACAO ------------------------
local LightOrig = {}
local PostOrig  = setmetatable({}, { __mode = "k" })
local AtmoOrig  = setmetatable({}, { __mode = "k" })

local function saveLighting()
    LightOrig.GlobalShadows = Lighting.GlobalShadows
    LightOrig.FogEnd = Lighting.FogEnd
    LightOrig.FogStart = Lighting.FogStart
    LightOrig.Brightness = Lighting.Brightness
    pcall(function() LightOrig.EnvDiffuse = Lighting.EnvironmentDiffuseScale end)
    pcall(function() LightOrig.EnvSpecular = Lighting.EnvironmentSpecularScale end)
    pcall(function() LightOrig.ShadowSoftness = Lighting.ShadowSoftness end)
    pcall(function()
        if gethiddenproperty then LightOrig.Tech = gethiddenproperty(Lighting, "Technology") end
    end)
end

local function handleEffect(e)
    if e:IsA("PostEffect") then
        if PostOrig[e] == nil then PostOrig[e] = e.Enabled end
        e.Enabled = not Cfg.DisablePostEffects and PostOrig[e] or false
    elseif e:IsA("Atmosphere") then
        if not AtmoOrig[e] then
            AtmoOrig[e] = { Density = e.Density, Haze = e.Haze, Glare = e.Glare }
        end
        if Cfg.DisableAtmosphere then
            e.Density, e.Haze, e.Glare = 0, 0, 0
        else
            local o = AtmoOrig[e]
            e.Density, e.Haze, e.Glare = o.Density, o.Haze, o.Glare
        end
    end
end

function Mod.lighting()
    pcall(function()
        Lighting.GlobalShadows = not Cfg.DisableShadows and LightOrig.GlobalShadows or false
        if Cfg.DisableFog then
            Lighting.FogEnd = 9e9
            Lighting.FogStart = 9e9
        else
            Lighting.FogEnd = LightOrig.FogEnd
            Lighting.FogStart = LightOrig.FogStart
        end
        if Cfg.DisableShadows then
            Lighting.Brightness = math.max(LightOrig.Brightness or 1, 1)
            pcall(function() Lighting.ShadowSoftness = 0 end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
        else
            pcall(function() Lighting.ShadowSoftness = LightOrig.ShadowSoftness or 0.2 end)
            pcall(function() Lighting.EnvironmentDiffuseScale = LightOrig.EnvDiffuse or 1 end)
            pcall(function() Lighting.EnvironmentSpecularScale = LightOrig.EnvSpecular or 1 end)
        end
    end)
    pcall(function()
        if sethiddenproperty then
            if Cfg.LegacyLighting then
                sethiddenproperty(Lighting, "Technology", Enum.Technology.Legacy)
            elseif LightOrig.Tech then
                sethiddenproperty(Lighting, "Technology", LightOrig.Tech)
            end
        end
    end)
    for _, e in ipairs(Lighting:GetChildren()) do pcall(handleEffect, e) end
    local cam = workspace.CurrentCamera
    if cam then
        for _, e in ipairs(cam:GetChildren()) do pcall(handleEffect, e) end
    end
end

------------------------------ 4.3 AGUA / TERRENO --------------------
local WaterOrig = {}
local function saveWater()
    if not Terrain then return end
    WaterOrig.Size = Terrain.WaterWaveSize
    WaterOrig.Speed = Terrain.WaterWaveSpeed
    WaterOrig.Refl = Terrain.WaterReflectance
    WaterOrig.Transp = Terrain.WaterTransparency
    pcall(function() WaterOrig.Deco = Terrain.Decoration end)
end

function Mod.water()
    if not Terrain then return end
    pcall(function()
        if Cfg.FlatWater then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 1
        else
            Terrain.WaterWaveSize = WaterOrig.Size
            Terrain.WaterWaveSpeed = WaterOrig.Speed
            Terrain.WaterReflectance = WaterOrig.Refl
            Terrain.WaterTransparency = WaterOrig.Transp
        end
    end)
    pcall(function()
        Terrain.Decoration = not Cfg.DisableDecoration and (WaterOrig.Deco ~= false) or false
    end)
end

------------------------------ 4.4 SONS ------------------------------
local SoundOrig = setmetatable({}, { __mode = "k" })

local function handleSound(s)
    if SoundOrig[s] == nil then SoundOrig[s] = s.Volume end
    if Cfg.MuteSounds then
        s.Volume = 0
    elseif Cfg.LowerSounds then
        s.Volume = SoundOrig[s] * (Cfg.SoundVolume / 10)
    else
        s.Volume = SoundOrig[s]
    end
end

function Mod.sounds()
    local list = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Sound") then table.insert(list, v) end
    end
    for _, v in ipairs(game:GetService("SoundService"):GetDescendants()) do
        if v:IsA("Sound") then table.insert(list, v) end
    end
    task.spawn(batch, list, 200, handleSound)
end

------------------------------ 4.5 OBJETOS (nucleo) ------------------
local EFFECT_FOLDER_WORDS = { "effect", "vfx", "fx", "skill" }

local function looksLikeEffectFolder(inst)
    local p = inst.Parent
    local depth = 0
    while p and p ~= workspace and depth < 4 do
        local n = string.lower(p.Name)
        for _, w in ipairs(EFFECT_FOLDER_WORDS) do
            if string.find(n, w, 1, true) then return true end
        end
        p = p.Parent
        depth += 1
    end
    return false
end

local function processPart(v)
    if Cfg.SmoothMaterials and not isMine(v) then
        if v.Material ~= Enum.Material.SmoothPlastic then
            v.Material = Enum.Material.SmoothPlastic
        end
    end
    if Cfg.RemoveReflectance and v.Reflectance ~= 0 then
        v.Reflectance = 0
    end
    if Cfg.DisableCastShadow and v.CastShadow then
        v.CastShadow = false
    end
    if Cfg.RemoveMeshTextures and v:IsA("MeshPart") and not isMine(v) then
        if v.TextureID ~= "" then v.TextureID = "" end
    end
end

local function processInstance(v)
    if not v or not v.Parent then return end

    if v:IsA("BasePart") then
        processPart(v)

    elseif v:IsA("ParticleEmitter") then
        if Cfg.DisableParticles then
            v.Enabled = false
            if Cfg.ClearSkillEffects then v:Destroy() end
        end

    elseif v:IsA("Trail") then
        if Cfg.DisableTrails then v.Enabled = false end

    elseif v:IsA("Beam") then
        if Cfg.DisableBeams then v.Enabled = false end

    elseif v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
        if Cfg.DisableFireSmoke then v.Enabled = false end

    elseif v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
        if Cfg.DisableLights then v.Enabled = false end

    elseif v:IsA("Highlight") then
        if Cfg.DisableHighlights then v.Enabled = false end

    elseif v:IsA("Explosion") then
        if Cfg.DisableExplosions then
            v.Visible = false
            v.BlastPressure = 0
            v.BlastRadius = 0
        end

    elseif v:IsA("Decal") or v:IsA("Texture") then
        if Cfg.RemoveTextures and not isMine(v) then v.Transparency = 1 end

    elseif v:IsA("SurfaceAppearance") then
        if Cfg.RemoveSurfaceAppearance and not isMine(v) then v:Destroy() end

    elseif v:IsA("BillboardGui") then
        if Cfg.DisableBillboards and isOtherPlayerObj(v) then v.Enabled = false end

    elseif v:IsA("Accessory") then
        if Cfg.HideOtherAccessories and isOtherPlayerObj(v) then v:Destroy() end

    elseif v:IsA("Clothing") or v:IsA("ShirtGraphic") then
        if Cfg.HideOtherClothes and isOtherPlayerObj(v) then v:Destroy() end

    elseif v:IsA("Sound") then
        handleSound(v)
    end

    -- limpa qualquer coisa que apareca em pastas de efeito
    if Cfg.ClearSkillEffects and not v:IsA("Sound") and not v:IsA("Humanoid")
        and (v:IsA("Attachment") or v:IsA("ParticleEmitter") or v:IsA("Trail")
        or v:IsA("Beam") or v:IsA("Explosion")) and looksLikeEffectFolder(v) then
        v:Destroy()
    end
end

local Scanning = false
function Mod.scan()
    if Scanning then return end
    Scanning = true
    task.spawn(function()
        local list = workspace:GetDescendants()
        batch(list, 250, processInstance)
        Scanning = false
        notify("Mapa otimizado (" .. #list .. " objetos)")
    end)
end

------------------------------ 4.6 PLAYERS / CULLING -----------------
local Culled = {}     -- [Player] = true quando escondido
local AnimFrozen = {} -- [Player] = true quando animacao congelada

local function setCharVisible(char, visible)
    local mod = visible and 0 or 1
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            d.LocalTransparencyModifier = mod
        elseif d:IsA("BillboardGui") and Cfg.DisableBillboards then
            d.Enabled = visible
        end
    end
end

local function setAnimSpeed(char, speed)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        pcall(function() track:AdjustSpeed(speed) end)
    end
end

function Mod.players()
    local myRoot = getRoot(LP.Character)
    if not myRoot then return end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local char = p.Character
            local hrp = getRoot(char)
            if char and hrp then
                local dist = (hrp.Position - myRoot.Position).Magnitude

                -- esconder players distantes
                local far = Cfg.HideFarPlayers and dist > Cfg.CullDistance
                if far then
                    setCharVisible(char, false)
                    Culled[p] = true
                elseif Culled[p] then
                    setCharVisible(char, true)
                    Culled[p] = nil
                end

                -- congelar animacoes distantes
                local freeze = Cfg.FreezeFarAnimations and dist > Cfg.AnimDistance
                if freeze then
                    setAnimSpeed(char, 0)
                    AnimFrozen[p] = true
                elseif AnimFrozen[p] then
                    setAnimSpeed(char, 1)
                    AnimFrozen[p] = nil
                end
            end
        end
    end
end

-- se desligar as opcoes, mostra todo mundo de novo
function Mod.restorePlayers()
    for p in pairs(Culled) do
        if p.Character then setCharVisible(p.Character, true) end
        Culled[p] = nil
    end
    for p in pairs(AnimFrozen) do
        if p.Character then setAnimSpeed(p.Character, 1) end
        AnimFrozen[p] = nil
    end
end

connect(Players.PlayerRemoving, function(p)
    Culled[p] = nil
    AnimFrozen[p] = nil
end)

------------------------------ 4.7 MEMORIA ---------------------------
function Mod.memory()
    pcall(collectgarbage, "collect")
    pcall(function() Stats:GetTotalMemoryUsageMb() end)
end

------------------------------ 4.8 ANTI-AFK --------------------------
connect(LP.Idled, function()
    if not Cfg.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

------------------------------ 4.9 MODO AFK (3D OFF) -----------------
local Render3D = true
function Mod.toggle3D(forceState)
    if forceState ~= nil then Render3D = forceState else Render3D = not Render3D end
    pcall(function() RunService:Set3dRenderingEnabled(Render3D) end)
    return Render3D
end

------------------------------ 4.10 APLICAR TUDO ---------------------
function Mod.applyAll()
    Mod.graphics()
    Mod.lighting()
    Mod.water()
    Mod.sounds()
    Mod.players()
    if not Cfg.HideFarPlayers and not Cfg.FreezeFarAnimations then
        Mod.restorePlayers()
    end
    Mod.scan()
    saveCfg()
end

----------------------------------------------------------------------
-- 5. MEDIDOR DE FPS + AUTO-QUALIDADE
----------------------------------------------------------------------
local Fps = { current = 60, avg = 60, frames = 0, acc = 0 }

connect(RunService.RenderStepped, function(dt)
    Fps.frames += 1
    Fps.acc += dt
    if Fps.acc >= 0.5 then
        Fps.current = math.floor(Fps.frames / Fps.acc + 0.5)
        Fps.frames = 0
        Fps.acc = 0
    end
end)

local LADDER = {
    "DisableParticles", "DisableFireSmoke", "DisableTrails", "DisableShadows",
    "DisableLights", "RemoveTextures", "HideOtherAccessories",
    "FreezeFarAnimations", "HideFarPlayers", "DisableBillboards",
    "LowerSounds", "MuteSounds",
}

local lowCount, lastEscalate = 0, 0

local function escalate()
    for _, key in ipairs(LADDER) do
        if not Cfg[key] then
            Cfg[key] = true
            notify("Auto-qualidade: ligou " .. key)
            Mod.lighting()
            Mod.water()
            Mod.scan()
            saveCfg()
            return true
        end
    end
    return false
end

loop(3, function()
    if not Cfg.AutoQuality then
        lowCount = 0
        return
    end
    if Render3D == false then return end
    if Fps.current < Cfg.TargetFps then
        lowCount += 1
    else
        lowCount = 0
    end
    if lowCount >= 2 and (os.clock() - lastEscalate) > 8 then
        lastEscalate = os.clock()
        lowCount = 0
        escalate()
    end
end)

----------------------------------------------------------------------
-- 6. LOOPS EM SEGUNDO PLANO
----------------------------------------------------------------------
loop(1, function()
    if Cfg.HideFarPlayers or Cfg.FreezeFarAnimations then Mod.players() end
end)

loop(function() return Cfg.MemoryInterval end, function()
    if Cfg.MemoryCleaner then Mod.memory() end
end)

-- objetos novos (skills, efeitos, players entrando)
connect(workspace.DescendantAdded, function(v)
    task.defer(processInstance, v)
end)

connect(Lighting.ChildAdded, function(e)
    task.defer(function() pcall(handleEffect, e) end)
end)

connect(Lighting.DescendantAdded, function(e)
    task.defer(function() pcall(handleEffect, e) end)
end)

-- reaplica quando o jogador renasce
connect(LP.CharacterAdded, function()
    task.wait(2)
    Mod.graphics()
    Mod.lighting()
end)

----------------------------------------------------------------------
-- 7. INTERFACE (MENU TOUCH)
----------------------------------------------------------------------
local C = {
    bg     = Color3.fromRGB(22, 22, 28),
    panel  = Color3.fromRGB(32, 32, 40),
    row    = Color3.fromRGB(40, 40, 50),
    accent = Color3.fromRGB(0, 150, 255),
    on     = Color3.fromRGB(0, 170, 90),
    off    = Color3.fromRGB(90, 40, 40),
    text   = Color3.fromRGB(235, 235, 240),
    dim    = Color3.fromRGB(150, 150, 160),
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

-- arrastar (touch e mouse). retorna funcao que diz se houve arraste
local function makeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    local moved = false
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and input == dragInput then
            local d = input.Position - dragStart
            if d.Magnitude > 6 then moved = true end
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
    return function() return moved end
end

-- ---------- janela principal ----------
local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(320, 370),
    Position = UDim2.new(0, 60, 0.5, -185),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = true,
}, Gui)
corner(Main, 12)
new("UIStroke", { Color = C.accent, Thickness = 1, Transparency = 0.4 }, Main)

local Title = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    Text = "  MEGA ANTI LAG v" .. AL.Version,
    TextColor3 = C.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Main)
corner(Title, 12)
makeDraggable(Title, Main)

local BtnMin = new("TextButton", {
    Size = UDim2.fromOffset(30, 26),
    Position = UDim2.new(1, -68, 0, 4),
    BackgroundColor3 = C.row,
    Text = "—",
    TextColor3 = C.text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
}, Main)
corner(BtnMin, 6)

local BtnClose = new("TextButton", {
    Size = UDim2.fromOffset(30, 26),
    Position = UDim2.new(1, -34, 0, 4),
    BackgroundColor3 = C.off,
    Text = "X",
    TextColor3 = C.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
}, Main)
corner(BtnClose, 6)

-- barra de abas
local TabBar = new("Frame", {
    Size = UDim2.new(1, -16, 0, 28),
    Position = UDim2.new(0, 8, 0, 40),
    BackgroundTransparency = 1,
}, Main)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, TabBar)

local PageHolder = new("Frame", {
    Size = UDim2.new(1, -16, 1, -80),
    Position = UDim2.new(0, 8, 0, 72),
    BackgroundTransparency = 1,
}, Main)

local Pages, TabButtons = {}, {}

local function selectTab(name)
    for n, page in pairs(Pages) do
        page.Visible = (n == name)
        TabButtons[n].BackgroundColor3 = (n == name) and C.accent or C.row
    end
end

local function newPage(name, order)
    local btn = new("TextButton", {
        Size = UDim2.new(0.2, -4, 1, 0),
        BackgroundColor3 = C.row,
        Text = name,
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        LayoutOrder = order,
    }, TabBar)
    corner(btn, 6)

    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, PageHolder)
    new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    new("UIPadding", { PaddingRight = UDim.new(0, 4) }, page)

    Pages[name] = page
    TabButtons[name] = btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

-- ---------- componentes ----------
local rowOrder = 0
local function nextOrder()
    rowOrder += 1
    return rowOrder
end

local function addLabel(page, text)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.dim,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = nextOrder(),
    }, page)
end

local ToggleRefs = {} -- para atualizar visual quando preset muda

local function paintToggle(btn, state)
    btn.Text = state and "ON" or "OFF"
    btn.BackgroundColor3 = state and C.on or C.off
end

-- modulos: lista de funcoes a rodar quando o toggle muda
local function addToggle(page, label, key, runs)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = C.row,
        LayoutOrder = nextOrder(),
    }, page)
    corner(row, 6)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = C.text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    local btn = new("TextButton", {
        Size = UDim2.fromOffset(54, 24),
        Position = UDim2.new(1, -60, 0.5, -12),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = C.text,
        Text = "",
    }, row)
    corner(btn, 6)
    paintToggle(btn, Cfg[key])
    ToggleRefs[key] = btn

    btn.MouseButton1Click:Connect(function()
        Cfg[key] = not Cfg[key]
        paintToggle(btn, Cfg[key])
        for _, fn in ipairs(runs or {}) do pcall(fn) end
        saveCfg()
    end)
end

local StepperRefs = {}

local function addStepper(page, label, key, min, max, step, runs)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = C.row,
        LayoutOrder = nextOrder(),
    }, page)
    corner(row, 6)
    new("TextLabel", {
        Size = UDim2.new(1, -130, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = C.text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local minus = new("TextButton", {
        Size = UDim2.fromOffset(28, 24),
        Position = UDim2.new(1, -122, 0.5, -12),
        BackgroundColor3 = C.panel,
        Text = "-",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
    }, row)
    corner(minus, 6)

    local value = new("TextLabel", {
        Size = UDim2.fromOffset(48, 24),
        Position = UDim2.new(1, -92, 0.5, -12),
        BackgroundTransparency = 1,
        Text = tostring(Cfg[key]),
        TextColor3 = C.accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    }, row)
    StepperRefs[key] = value

    local plus = new("TextButton", {
        Size = UDim2.fromOffset(28, 24),
        Position = UDim2.new(1, -36, 0.5, -12),
        BackgroundColor3 = C.panel,
        Text = "+",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
    }, row)
    corner(plus, 6)

    local function change(delta)
        Cfg[key] = math.clamp(Cfg[key] + delta, min, max)
        value.Text = tostring(Cfg[key])
        for _, fn in ipairs(runs or {}) do pcall(fn) end
        saveCfg()
    end
    minus.MouseButton1Click:Connect(function() change(-step) end)
    plus.MouseButton1Click:Connect(function() change(step) end)
end

local function addButton(page, label, color, fn)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = color or C.accent,
        Text = label,
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        LayoutOrder = nextOrder(),
    }, page)
    corner(btn, 6)
    btn.MouseButton1Click:Connect(function() pcall(fn, btn) end)
    return btn
end

local function refreshUI()
    for key, btn in pairs(ToggleRefs) do paintToggle(btn, Cfg[key]) end
    for key, lbl in pairs(StepperRefs) do lbl.Text = tostring(Cfg[key]) end
end

-- ---------- abas ----------
local pPreset  = newPage("Preset", 1)
local pGraph   = newPage("Grafico", 2)
local pFx      = newPage("Efeitos", 3)
local pPlayers = newPage("Players", 4)
local pSys     = newPage("Sistema", 5)

local runGraphics = Mod.graphics
local runLight    = Mod.lighting
local runWater    = Mod.water
local runScan     = Mod.scan
local runSounds   = Mod.sounds
local runPlayers  = function()
    Mod.players()
    if not Cfg.HideFarPlayers and not Cfg.FreezeFarAnimations then Mod.restorePlayers() end
end

-- Aba Preset
addLabel(pPreset, "ESCOLHA UM PRESET (aplica tudo de uma vez)")
for _, name in ipairs(PRESET_ORDER) do
    addButton(pPreset, "Preset: " .. name, C.panel, function()
        applyPresetValues(name)
        refreshUI()
        Mod.applyAll()
        notify("Preset " .. name .. " aplicado")
    end)
end
addLabel(pPreset, "DICA")
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 78),
    BackgroundTransparency = 1,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Celular fraco? Use Batata ou Ultra Batata. "
        .. "O Ultra liga a auto-qualidade: se o FPS cair, "
        .. "ele liga mais otimizacoes sozinho. "
        .. "Algumas mudancas em partes do mapa so voltam ao normal se voce entrar em outro servidor.",
    TextColor3 = C.dim,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    LayoutOrder = nextOrder(),
}, pPreset)

-- Aba Grafico
addLabel(pGraph, "QUALIDADE")
addStepper(pGraph, "Nivel grafico (1-10)", "Quality", 1, 10, 1, { runGraphics })
addStepper(pGraph, "Limite de FPS", "FpsCap", 15, 120, 5, { runGraphics })
addToggle(pGraph, "Malhas em baixo detalhe", "LowMesh", { runGraphics })
addLabel(pGraph, "ILUMINACAO")
addToggle(pGraph, "Sem sombras", "DisableShadows", { runLight })
addToggle(pGraph, "Sem efeitos de tela (bloom/blur)", "DisablePostEffects", { runLight })
addToggle(pGraph, "Sem atmosfera / nevoa leve", "DisableAtmosphere", { runLight })
addToggle(pGraph, "Sem neblina", "DisableFog", { runLight })
addToggle(pGraph, "Iluminacao Legacy (leve)", "LegacyLighting", { runLight })
addLabel(pGraph, "MUNDO")
addToggle(pGraph, "Agua plana", "FlatWater", { runWater })
addToggle(pGraph, "Sem grama/decoracao", "DisableDecoration", { runWater })
addToggle(pGraph, "Materiais lisos", "SmoothMaterials", { runScan })
addToggle(pGraph, "Sem reflexo", "RemoveReflectance", { runScan })
addToggle(pGraph, "Sem sombra por objeto", "DisableCastShadow", { runScan })
addToggle(pGraph, "Sem textura de mesh", "RemoveMeshTextures", { runScan })
addToggle(pGraph, "Sem SurfaceAppearance", "RemoveSurfaceAppearance", { runScan })
addToggle(pGraph, "Sem decals/texturas", "RemoveTextures", { runScan })

-- Aba Efeitos
addLabel(pFx, "EFEITOS DE SKILL")
addToggle(pFx, "Sem particulas", "DisableParticles", { runScan })
addToggle(pFx, "Sem trails", "DisableTrails", { runScan })
addToggle(pFx, "Sem beams (raios)", "DisableBeams", { runScan })
addToggle(pFx, "Sem fogo/fumaca/brilho", "DisableFireSmoke", { runScan })
addToggle(pFx, "Sem luzes", "DisableLights", { runScan })
addToggle(pFx, "Sem highlights", "DisableHighlights", { runScan })
addToggle(pFx, "Sem explosoes visuais", "DisableExplosions", { runScan })
addToggle(pFx, "Apagar efeitos em pastas FX", "ClearSkillEffects", { runScan })
addToggle(pFx, "Sem nomes/barras (outros)", "DisableBillboards", { runScan })

-- Aba Players
addLabel(pPlayers, "OUTROS PLAYERS")
addToggle(pPlayers, "Remover roupas", "HideOtherClothes", { runScan })
addToggle(pPlayers, "Remover acessorios", "HideOtherAccessories", { runScan })
addToggle(pPlayers, "Esconder players longe", "HideFarPlayers", { runPlayers })
addStepper(pPlayers, "Distancia p/ esconder", "CullDistance", 30, 500, 10, { runPlayers })
addToggle(pPlayers, "Congelar anim. longe", "FreezeFarAnimations", { runPlayers })
addStepper(pPlayers, "Distancia p/ congelar", "AnimDistance", 20, 300, 10, { runPlayers })

-- Aba Sistema
addLabel(pSys, "SOM")
addToggle(pSys, "Silenciar tudo", "MuteSounds", { runSounds })
addToggle(pSys, "Diminuir volume", "LowerSounds", { runSounds })
addStepper(pSys, "Volume (0-10)", "SoundVolume", 0, 10, 1, { runSounds })
addLabel(pSys, "DESEMPENHO")
addToggle(pSys, "Auto-qualidade", "AutoQuality", {})
addStepper(pSys, "FPS minimo desejado", "TargetFps", 15, 60, 5, {})
addToggle(pSys, "Limpar memoria", "MemoryCleaner", {})
addStepper(pSys, "Intervalo limpeza (s)", "MemoryInterval", 10, 120, 10, {})
addToggle(pSys, "Anti-AFK (nao ser kickado)", "AntiAFK", {})
addLabel(pSys, "FERRAMENTAS")

local hudToggleRef
addToggle(pSys, "Mostrar HUD (FPS/ping)", "ShowHud", { function()
    if hudToggleRef then hudToggleRef() end
end })

addButton(pSys, "Modo AFK: desligar 3D", C.panel, function(btn)
    local on = Mod.toggle3D()
    btn.Text = on and "Modo AFK: desligar 3D" or "Modo AFK: LIGAR 3D de novo"
    btn.BackgroundColor3 = on and C.panel or C.on
end)
addButton(pSys, "Reaplicar tudo agora", C.accent, function()
    Mod.applyAll()
end)
addButton(pSys, "Limpar memoria agora", C.panel, function()
    Mod.memory()
    notify("Memoria limpa")
end)
addButton(pSys, "Restaurar config padrao", C.off, function()
    for k, v in pairs(DEFAULT) do Cfg[k] = v end
    refreshUI()
    Mod.lighting()
    Mod.water()
    Mod.restorePlayers()
    Mod.graphics()
    saveCfg()
    notify("Padrao restaurado (rejoin p/ mapa)")
end)

selectTab("Preset")

-- minimizar / fechar
local minimized = false
local FullSize = Main.Size
BtnMin.MouseButton1Click:Connect(function()
    minimized = not minimized
    PageHolder.Visible = not minimized
    TabBar.Visible = not minimized
    Main.Size = minimized and UDim2.fromOffset(320, 34) or FullSize
end)

-- ---------- botao flutuante ----------
local Bubble = new("TextButton", {
    Name = "Bubble",
    Size = UDim2.fromOffset(40, 40),
    Position = UDim2.new(0, 8, 0.35, 0),
    BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.15,
    Text = "AL",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    ZIndex = 20,
}, Gui)
corner(Bubble, 20)
local bubbleMoved = makeDraggable(Bubble, Bubble)

Bubble.MouseButton1Click:Connect(function()
    if bubbleMoved() then return end
    Main.Visible = not Main.Visible
end)

-- fechar = esconder o menu (bolinha continua); Unload via funcao
BtnClose.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- ---------- HUD ----------
local Hud = new("TextLabel", {
    Name = "Hud",
    Size = UDim2.fromOffset(150, 18),
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -8, 0, 4),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.55,
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    Text = "",
    ZIndex = 30,
}, Gui)
corner(Hud, 5)

hudToggleRef = function() Hud.Visible = Cfg.ShowHud end
hudToggleRef()

local function getPing()
    local ok, v = pcall(function()
        return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
    end)
    return ok and v or 0
end

local function fpsColor(f)
    if f >= 50 then return Color3.fromRGB(120, 255, 140) end
    if f >= 30 then return Color3.fromRGB(255, 220, 100) end
    return Color3.fromRGB(255, 110, 110)
end

loop(0.5, function()
    if not Cfg.ShowHud then return end
    local mem = 0
    pcall(function() mem = math.floor(Stats:GetTotalMemoryUsageMb()) end)
    Hud.Text = string.format("FPS %d | %dms | %dMB", Fps.current, getPing(), mem)
    Hud.TextColor3 = fpsColor(Fps.current)
end)

----------------------------------------------------------------------
-- 8. DESCARREGAR / INICIAR
----------------------------------------------------------------------
function AL.Unload()
    AL.Running = false
    for _, c in ipairs(AL.Conns) do pcall(function() c:Disconnect() end) end
    AL.Conns = {}
    pcall(Mod.restorePlayers)
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    pcall(function() Gui:Destroy() end)
    genv.MegaAntiLag = nil
end

AL.Cfg = Cfg
AL.Mod = Mod

task.spawn(function()
    saveLighting()
    saveWater()
    Mod.applyAll()
    notify("Mega Anti Lag v" .. AL.Version .. " ativo! Toque em AL")
end)

print("[MegaAntiLag] v" .. AL.Version .. " carregado")
