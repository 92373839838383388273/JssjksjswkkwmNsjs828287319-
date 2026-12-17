--[[
	THOR - MJOLNIR V3 (VISUAL, SOMENTE CLIENTE)
	Cole e execute. Só você vê os efeitos; nada causa dano.

	PAINEL no canto direito (arraste pelo titulo, toque no "-" para recolher).
	Teclas:  F voar | E lancar | R raio | Z tempestade | X investida
	         C carga | V ciclone | B colosso | G golpe (ou clique/toque)
	Voando: Espaco / botao ▲ sobe, Ctrl / botao ▼ desce, direcao = camera.

	ANIMACOES: os IDs da tabela ANIM abaixo sao OFICIAIS da Roblox
	(documentacao "Use animations"), entao tocam em qualquer jogo.
	Se algum falhar, aparece um aviso e o script usa pose por codigo.
]]

------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------
local CONFIG = {
	USE_MESH = false,                 -- true = tenta a malha do ID abaixo
	MESH_ASSET = 17901115061,
	MESH_LENGTH = 4.2,
	MESH_ROT = Vector3.new(0, 0, 0),
	SOUND_ID = 6219510680,
	THROW_SPEED = 140,
	RETURN_SPEED = 110,
	MAX_RANGE = 160,
	FLY_SPEED = 70,
}

-- IDs oficiais (tabela de animacoes da documentacao da Roblox)
local ANIM = {
	hover = 616006778,   -- Levitation Idle
	flyMove = 616108001, -- Superhero Fall (pose de voo)
	dash = 656117878,    -- Ninja Jump
	landing = nil,       -- coloque aqui um ID de pouso se quiser
}

------------------------------------------------------------------
-- SERVICOS / UTIL
------------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local lp = Players.LocalPlayer
local BLUE = Color3.fromRGB(110, 190, 255)
local WHITE = Color3.fromRGB(235, 245, 255)
local GOLD = Color3.fromRGB(205, 170, 85)

if _G.ThorCleanup then pcall(_G.ThorCleanup) end
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local function rand(a, b) return a + math.random() * (b - a) end
local function alive(h) return h and h.Parent and h.Health > 0 end
local function A(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end

local function getChar()
	local char = lp.Character
	return char, char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
end

local toastShown = {}
local function toast(text, key)
	if key then
		if toastShown[key] then return end
		toastShown[key] = true
	end
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "Thor", Text = text, Duration = 4 })
	end)
end

-- estado compartilhado
local tool, gripBase
local busy, thrown, powered = false, false, false
local Fly = { on = false, vel = Vector3.zero, up = false, down = false }

------------------------------------------------------------------
-- EFEITOS DE TELA
------------------------------------------------------------------
for _, n in ipairs({ "ThorFlash", "ThorStorm", "ThorBloom" }) do
	local old = Lighting:FindFirstChild(n)
	if old then old:Destroy() end
end
local flashCC = Instance.new("ColorCorrectionEffect")
flashCC.Name = "ThorFlash"
flashCC.Parent = Lighting
local stormCC = Instance.new("ColorCorrectionEffect")
stormCC.Name = "ThorStorm"
stormCC.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "ThorBloom"
bloom.Intensity = 0
bloom.Size = 28
bloom.Threshold = 0.9
bloom.Parent = Lighting

local function flash(amount)
	flashCC.Brightness = amount
	TweenService:Create(flashCC, TweenInfo.new(0.4), { Brightness = 0 }):Play()
	bloom.Intensity = amount * 4
	TweenService:Create(bloom, TweenInfo.new(0.6), { Intensity = 0 }):Play()
end

local BASE_FOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
local function fovPulse(delta, t)
	local cam = workspace.CurrentCamera
	if not cam then return end
	TweenService:Create(cam, TweenInfo.new(0.07), { FieldOfView = BASE_FOV + delta }):Play()
	task.delay(0.07, function()
		TweenService:Create(cam, TweenInfo.new(t or 0.45), { FieldOfView = BASE_FOV }):Play()
	end)
end

local shakeEnd, shakeDur, shakeI = 0, 1, 0
local function shake(intensity, duration)
	shakeI, shakeDur, shakeEnd = intensity, duration, os.clock() + duration
end
track(RunService.RenderStepped:Connect(function()
	local _, hum = getChar()
	if not hum then return end
	local left = shakeEnd - os.clock()
	if left > 0 then
		local k = shakeI * (left / shakeDur)
		hum.CameraOffset = Vector3.new(rand(-1, 1) * k, rand(-1, 1) * k, 0)
	elseif hum.CameraOffset ~= Vector3.zero then
		hum.CameraOffset = Vector3.zero
	end
end))

------------------------------------------------------------------
-- EFEITOS 3D
------------------------------------------------------------------
local function fxPart(cf, size, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = BLUE
	p.Size = size
	p.CFrame = cf
	p.Parent = parent or workspace
	return p
end

local function emitterPart(pos, life)
	local p = fxPart(CFrame.new(pos), Vector3.new(1, 1, 1))
	p.Transparency = 1
	Debris:AddItem(p, life or 3)
	return p
end

-- som em camadas (agudo + grave) com variacao de tom
local function playSoundAt(pos, vol, pitch)
	local p = emitterPart(pos, 7)
	for i, spd in ipairs({ 1, 0.55 }) do
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. CONFIG.SOUND_ID
		s.Volume = (vol or 1.2) * (i == 1 and 1 or 0.7)
		s.PlaybackSpeed = (pitch or 1) * spd * rand(0.93, 1.07)
		s.RollOffMaxDistance = 220
		s.Parent = p
		s:Play()
	end
end

-- raio com zigue-zague, brilho e ramificacoes
local function bolt(a, b, thick, segs, life, jitScale, branch)
	local dir = b - a
	local len = dir.Magnitude
	if len < 0.5 then return end
	local unit = dir.Unit
	local right = unit:Cross(Vector3.yAxis)
	if right.Magnitude < 0.05 then right = Vector3.xAxis end
	right = right.Unit
	local up = right:Cross(unit).Unit
	local jit = math.clamp(len / segs * 0.45, 0.15, 5) * (jitScale or 1)

	local pts = { a }
	for i = 1, segs - 1 do
		pts[#pts + 1] = a + dir * (i / segs) + right * rand(-jit, jit) + up * rand(-jit, jit)
	end
	pts[#pts + 1] = b

	local folder = Instance.new("Folder")
	folder.Name = "ThorBolt"
	folder.Parent = workspace
	for i = 1, #pts - 1 do
		local p0, p1 = pts[i], pts[i + 1]
		local l = (p1 - p0).Magnitude
		if l > 0.05 then
			local u = (p1 - p0).Unit
			local upv = math.abs(u.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
			local cf = CFrame.lookAt((p0 + p1) / 2, p1, upv)
			local core = fxPart(cf, Vector3.new(thick, thick, l + thick * 0.5), folder)
			core.Color = WHITE
			local glow = fxPart(cf, Vector3.new(thick * 3.5, thick * 3.5, l + thick), folder)
			glow.Transparency = 0.65
			local halo = fxPart(cf, Vector3.new(thick * 8, thick * 8, l + thick), folder)
			halo.Transparency = 0.88
		end
	end
	for _, p in ipairs(folder:GetChildren()) do
		TweenService:Create(p, TweenInfo.new(life), { Transparency = 1 }):Play()
	end
	Debris:AddItem(folder, life + 0.15)

	if branch and branch > 0 then
		for i = 2, #pts - 1 do
			if math.random() < 0.35 then
				local rd = (unit * 0.6 + Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1)).Unit * 0.8).Unit
				bolt(pts[i], pts[i] + rd * len * rand(0.1, 0.25), thick * 0.45, 4, life * 0.8, 1, 0)
			end
		end
	end
end

local function sparks(pos, count)
	local p = emitterPart(pos)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dmp"
	e.Color = ColorSequence.new(BLUE, WHITE)
	e.Size = NumberSequence.new(0.7, 0)
	e.Lifetime = NumberRange.new(0.3, 0.9)
	e.Speed = NumberRange.new(20, 50)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 1
	e.Rate = 0
	e.Enabled = false
	e.Parent = p
	e:Emit(count or 50)
end

local function embers(pos, count)
	local p = emitterPart(pos + Vector3.new(0, 0.5, 0))
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/fire_main.dmp"
	e.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 90, 30))
	e.Size = NumberSequence.new(0.6, 0)
	e.Lifetime = NumberRange.new(0.8, 1.5)
	e.Speed = NumberRange.new(15, 38)
	e.Acceleration = Vector3.new(0, -40, 0)
	e.SpreadAngle = Vector2.new(60, 360)
	e.LightEmission = 1
	e.Rate = 0
	e.Enabled = false
	e.Parent = p
	e:Emit(count or 25)
end

local function dust(pos)
	local p = emitterPart(pos + Vector3.new(0, 0.5, 0))
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dmp"
	e.Color = ColorSequence.new(Color3.fromRGB(170, 160, 145))
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
	e.Size = NumberSequence.new(3, 10)
	e.Lifetime = NumberRange.new(0.9, 1.5)
	e.Speed = NumberRange.new(12, 26)
	e.SpreadAngle = Vector2.new(85, 360)
	e.Rotation = NumberRange.new(0, 360)
	e.Rate = 0
	e.Enabled = false
	e.Parent = p
	e:Emit(28)
end

-- pedras com fisica propria (sobem, caem e param no chao)
local function rocks(pos, n, power)
	power = power or 1
	local list = {}
	for i = 1, n do
		local r = Instance.new("Part")
		local s = rand(0.4, 1.3)
		r.Size = Vector3.new(s, s * rand(0.6, 1), s)
		r.Color = Color3.fromRGB(110, 100, 90)
		r.Material = Enum.Material.Slate
		r.Anchored = true
		r.CanCollide = false
		r.CanQuery = false
		r.CanTouch = false
		r.CFrame = CFrame.new(pos + Vector3.new(rand(-3, 3), 0.8, rand(-3, 3))) * CFrame.Angles(rand(0, 6), rand(0, 6), 0)
		r.Parent = workspace
		Debris:AddItem(r, 3)
		task.delay(2.2, function()
			if r.Parent then TweenService:Create(r, TweenInfo.new(0.7), { Transparency = 1 }):Play() end
		end)
		list[i] = {
			p = r,
			v = Vector3.new(rand(-26, 26) * power, rand(26, 56) * power, rand(-26, 26) * power),
			av = Vector3.new(rand(-8, 8), rand(-8, 8), rand(-8, 8)),
			done = false,
		}
	end
	local gy, t0, conn = pos.Y, os.clock(), nil
	conn = RunService.Heartbeat:Connect(function(dt)
		for _, r in ipairs(list) do
			if r.p.Parent and not r.done then
				r.v += Vector3.new(0, -workspace.Gravity * dt, 0)
				local np = r.p.Position + r.v * dt
				local half = r.p.Size.Y / 2
				if np.Y <= gy + half and r.v.Y < 0 then
					np = Vector3.new(np.X, gy + half, np.Z)
					r.done = true
				end
				local rot = r.p.CFrame - r.p.Position
				r.p.CFrame = CFrame.new(np) * rot * CFrame.Angles(r.av.X * dt, r.av.Y * dt, r.av.Z * dt)
			end
		end
		if os.clock() - t0 > 3 then conn:Disconnect() end
	end)
end

local function shockRing(pos, radius)
	for i = 1, 2 do
		local ring = fxPart(
			CFrame.new(pos + Vector3.new(0, 0.4 + i * 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Vector3.new(0.35, 2, 2)
		)
		ring.Shape = Enum.PartType.Cylinder
		if i == 2 then ring.Color = WHITE end
		local d = radius * 2 * (i == 1 and 1 or 0.7)
		TweenService:Create(ring, TweenInfo.new(0.55 + i * 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.35, d, d), Transparency = 1 }):Play()
		Debris:AddItem(ring, 0.9)
	end
end

local function dome(pos, radius)
	local d = fxPart(CFrame.new(pos), Vector3.new(2, 2, 2))
	d.Shape = Enum.PartType.Ball
	d.Transparency = 0.45
	TweenService:Create(d, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(radius * 2, radius * 2, radius * 2), Transparency = 1 }):Play()
	Debris:AddItem(d, 0.5)
end

local function scorch(pos, radius)
	local d = fxPart(CFrame.new(pos + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Vector3.new(0.05, radius * 2, radius * 2))
	d.Shape = Enum.PartType.Cylinder
	d.Material = Enum.Material.SmoothPlastic
	d.Color = Color3.fromRGB(14, 14, 18)
	d.Transparency = 0.35
	TweenService:Create(d, TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
	Debris:AddItem(d, 5.2)
end

local function groundCracks(pos, n)
	n = n or 7
	for i = 1, n do
		local ang = (i / n) * math.pi * 2 + rand(-0.3, 0.3)
		local len = rand(8, 15)
		local from = pos + Vector3.new(0, 0.2, 0)
		local to = pos + Vector3.new(math.cos(ang) * len, 0.2, math.sin(ang) * len)
		bolt(from, to, 0.22, 6, 1.1, 0.45, 0)
	end
end

local function groundLight(pos)
	local p = emitterPart(pos + Vector3.new(0, 3, 0))
	local l = Instance.new("PointLight")
	l.Brightness = 14
	l.Range = 50
	l.Color = BLUE
	l.Parent = p
	TweenService:Create(l, TweenInfo.new(0.6), { Brightness = 0 }):Play()
end

local function skyStrike(pos, scale)
	scale = scale or 1
	local top = pos + Vector3.new(rand(-12, 12), 95, rand(-12, 12))
	bolt(top, pos, 0.9 * scale, 15, 0.45, 1, 1)
	for _ = 1, 2 do
		local mid = top:Lerp(pos, rand(0.3, 0.7))
		bolt(mid, pos + Vector3.new(rand(-14, 14), 0, rand(-14, 14)), 0.35 * scale, 7, 0.32, 1, 0)
	end
	groundLight(pos)
	shockRing(pos, 7 * scale)
	dome(pos + Vector3.new(0, 1, 0), 6 * scale)
	sparks(pos + Vector3.new(0, 1, 0), 40)
	embers(pos, 18)
	scorch(pos, 3.5 * scale)
	playSoundAt(pos, 1.3 * scale)
	-- arcos que ficam estalando no chao
	for i = 1, 5 do
		task.delay(0.06 * i, function()
			local o = Vector3.new(rand(-4, 4), 0.3, rand(-4, 4)) * scale
			bolt(pos + o, pos + o + Vector3.new(rand(-2, 2), rand(1.5, 3.5), rand(-2, 2)), 0.08, 4, 0.14, 1, 0)
		end)
	end
end

local function groundPos(char, from, up, down)
	up, down = up or 3, down or 15
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local r = workspace:Raycast(from + Vector3.new(0, up, 0), Vector3.new(0, -down, 0), params)
	return r and r.Position or (from - Vector3.new(0, 3, 0))
end

local function bigImpact(pos, scale)
	skyStrike(pos, scale)
	dust(pos)
	rocks(pos, math.floor(9 * scale), scale)
	groundCracks(pos, 7)
end

-- aura eletrica; retorna funcao para parar
local function aura(char, duration)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return function() end end
	local hl = Instance.new("Highlight")
	hl.FillColor = BLUE
	hl.FillTransparency = 0.8
	hl.OutlineColor = WHITE
	hl.OutlineTransparency = 0.2
	hl.Parent = char

	local em = Instance.new("ParticleEmitter")
	em.Texture = "rbxasset://textures/particles/sparkles_main.dmp"
	em.Color = ColorSequence.new(BLUE, WHITE)
	em.Size = NumberSequence.new(0.5, 0)
	em.Lifetime = NumberRange.new(0.4, 0.8)
	em.Speed = NumberRange.new(4, 10)
	em.SpreadAngle = Vector2.new(180, 180)
	em.LightEmission = 1
	em.Rate = 40
	em.Parent = root

	local light = Instance.new("PointLight")
	light.Brightness = 3
	light.Range = 18
	light.Color = BLUE
	light.Parent = root

	local parts = {}
	for _, d in ipairs(char:GetChildren()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then parts[#parts + 1] = d end
	end

	local active = true
	task.spawn(function()
		local t0 = os.clock()
		while active and char.Parent and root.Parent and (not duration or os.clock() - t0 < duration) do
			local a, b = parts[math.random(#parts)], parts[math.random(#parts)]
			if a and b and a ~= b then
				bolt(a.Position, b.Position + Vector3.new(rand(-3, 3), rand(-3, 3), rand(-3, 3)), 0.07, 4, 0.15, 1.2, 0)
			end
			task.wait(0.07)
		end
		active = false
		hl:Destroy()
		em:Destroy()
		light:Destroy()
	end)
	return function() active = false end
end

------------------------------------------------------------------
-- ANIMACOES (IDs) E ARTICULACOES
------------------------------------------------------------------
local animCache = {}

local function playAnim(id, label, looped, speed)
	if not id then return nil end
	local _, hum = getChar()
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return nil end
	local tr = animCache[id]
	if not tr then
		local ok, res = pcall(function()
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://" .. id
			return animator:LoadAnimation(a)
		end)
		if not ok or not res then
			toast("Animacao '" .. tostring(label) .. "' falhou, usando pose por codigo.", "anim" .. id)
			return nil
		end
		tr = res
		animCache[id] = tr
	end
	tr.Priority = Enum.AnimationPriority.Action4
	tr.Looped = looped or false
	tr:Play(0.15, 1, speed or 1)
	local t0 = os.clock()
	while tr.Length == 0 and os.clock() - t0 < 1.2 do task.wait() end
	if tr.Length == 0 then
		tr:Stop(0)
		animCache[id] = nil
		toast("Animacao '" .. tostring(label) .. "' nao carregou, usando pose por codigo.", "anim" .. id)
		return nil
	end
	return tr
end

local function stopTrack(tr, t)
	if tr then pcall(function() tr:Stop(t or 0.25) end) end
end

-- rig: ombros e cintura (R15). Base guardada em atributo para nunca "derivar".
local function rigOf(char)
	local ut = char:FindFirstChild("UpperTorso")
	local ra = char:FindFirstChild("RightUpperArm")
	local la = char:FindFirstChild("LeftUpperArm")
	local rig = {}
	local function add(name, m)
		if not m then return end
		local b = m:GetAttribute("ThorBase")
		if not b then
			b = m.C0
			m:SetAttribute("ThorBase", b)
		end
		rig[name] = { m = m, base = b }
	end
	add("waist", ut and ut:FindFirstChild("Waist"))
	add("rs", ra and ra:FindFirstChild("RightShoulder"))
	add("ls", la and la:FindFirstChild("LeftShoulder"))
	return rig
end

local function setJ(rig, name, cf, t)
	local j = rig[name]
	if j and j.m.Parent then
		TweenService:Create(j.m, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ C0 = j.base * cf }):Play()
	end
end

local function resetRig(rig, t)
	for _, j in pairs(rig) do
		if j.m.Parent then TweenService:Create(j.m, TweenInfo.new(t), { C0 = j.base }):Play() end
	end
	task.wait(t)
	for _, j in pairs(rig) do
		if j.m.Parent then j.m.C0 = j.base end
	end
end

local function restoreAll(char)
	if not char then return end
	for _, j in pairs(rigOf(char)) do
		if j.m.Parent then j.m.C0 = j.base end
	end
end

local function tweenGrip(cf, t)
	if tool and gripBase then
		TweenService:Create(tool, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Grip = gripBase * cf }):Play()
	end
end

local function hammerTrail(on)
	if not tool then return end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("Trail") then d.Enabled = on end
	end
end

------------------------------------------------------------------
-- MARTELO (estilo espada de Blox Fruits: runas, trilha, brilho)
------------------------------------------------------------------
local runeParts = {}

local function buildPartsHandle(s, forTool)
	s = s or 1
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.38, 3.4, 0.38) * s
	handle.Color = Color3.fromRGB(58, 44, 36)
	handle.Material = Enum.Material.Fabric

	local function add(name, size, pos, color, mat, shape, rot)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * s
		p.Color = color
		p.Material = mat
		if shape then p.Shape = shape end
		p.CanCollide = false
		p.Massless = true
		p.CFrame = handle.CFrame * CFrame.new(pos * s) * (rot or CFrame.identity)
		p.Parent = handle
		local w = Instance.new("WeldConstraint")
		w.Part0 = handle
		w.Part1 = p
		w.Parent = p
		return p
	end

	local STEEL = Color3.fromRGB(150, 156, 168)
	local DARK = Color3.fromRGB(92, 98, 110)
	local cyl = Enum.PartType.Cylinder
	local ringRot = CFrame.Angles(0, 0, math.rad(90))

	local head = add("Head", Vector3.new(1.5, 1.2, 2.5), Vector3.new(0, 1.95, 0), STEEL, Enum.Material.Metal)
	add("PlateF", Vector3.new(1.62, 1.34, 0.28), Vector3.new(0, 1.95, 1.3), DARK, Enum.Material.Metal)
	add("PlateB", Vector3.new(1.62, 1.34, 0.28), Vector3.new(0, 1.95, -1.3), DARK, Enum.Material.Metal)
	add("Top", Vector3.new(1.1, 0.12, 2.1), Vector3.new(0, 2.57, 0), Color3.fromRGB(112, 118, 130), Enum.Material.Metal)
	add("Bottom", Vector3.new(1.1, 0.12, 2.1), Vector3.new(0, 1.33, 0), Color3.fromRGB(112, 118, 130), Enum.Material.Metal)

	local r1 = add("RuneL", Vector3.new(0.06, 0.75, 1.7), Vector3.new(-0.77, 1.95, 0), BLUE, Enum.Material.Neon)
	local r2 = add("RuneR", Vector3.new(0.06, 0.75, 1.7), Vector3.new(0.77, 1.95, 0), BLUE, Enum.Material.Neon)
	local r3 = add("BandF", Vector3.new(1.56, 0.14, 0.1), Vector3.new(0, 1.95, 0.95), BLUE, Enum.Material.Neon)
	local r4 = add("BandB", Vector3.new(1.56, 0.14, 0.1), Vector3.new(0, 1.95, -0.95), BLUE, Enum.Material.Neon)

	add("Collar", Vector3.new(0.22, 0.72, 0.72), Vector3.new(0, 1.55, 0), GOLD, Enum.Material.Metal, cyl, ringRot)
	add("Collar2", Vector3.new(0.14, 0.6, 0.6), Vector3.new(0, 1.3, 0), GOLD, Enum.Material.Metal, cyl, ringRot)
	for i = 0, 4 do
		add("Wrap" .. i, Vector3.new(0.12, 0.5, 0.5), Vector3.new(0, -0.9 + i * 0.4, 0),
			Color3.fromRGB(35, 26, 20), Enum.Material.Fabric, cyl, ringRot)
	end
	add("Pommel", Vector3.new(0.62, 0.62, 0.62), Vector3.new(0, -1.85, 0), GOLD, Enum.Material.Metal, Enum.PartType.Ball)

	-- brilho, faiscas e trilha (so no martelo "de verdade")
	local light = Instance.new("PointLight")
	light.Name = "HeadLight"
	light.Color = BLUE
	light.Range = 12
	light.Brightness = 1.2
	light.Parent = head

	local sp = Instance.new("ParticleEmitter")
	sp.Texture = "rbxasset://textures/particles/sparkles_main.dmp"
	sp.Color = ColorSequence.new(BLUE, WHITE)
	sp.Size = NumberSequence.new(0.35 * s, 0)
	sp.Lifetime = NumberRange.new(0.3, 0.7)
	sp.Speed = NumberRange.new(2, 6)
	sp.SpreadAngle = Vector2.new(180, 180)
	sp.LightEmission = 1
	sp.Rate = 10
	sp.Parent = head

	local a0 = Instance.new("Attachment")
	a0.Name = "TrailA"
	a0.Position = Vector3.new(0, 0, 1.45) * s
	a0.Parent = head
	local a1 = Instance.new("Attachment")
	a1.Name = "TrailB"
	a1.Position = Vector3.new(0, 0, -1.45) * s
	a1.Parent = head
	local tr = Instance.new("Trail")
	tr.Attachment0 = a0
	tr.Attachment1 = a1
	tr.Lifetime = 0.35
	tr.LightEmission = 1
	tr.Color = ColorSequence.new(BLUE, WHITE)
	tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	tr.Enabled = false
	tr.Parent = head

	if forTool then runeParts = { r1, r2, r3, r4 } end
	return handle
end

local function buildMeshHandle(s)
	s = s or 1
	local ok, res = pcall(function()
		return game:GetObjects("rbxassetid://" .. CONFIG.MESH_ASSET)
	end)
	if not (ok and res and res[1]) then return nil end
	local obj = res[1]
	local h = (obj:IsA("Accessory") and obj:FindFirstChild("Handle")) or obj:FindFirstChildWhichIsA("BasePart", true)
	if not h then
		obj:Destroy()
		return nil
	end
	local handle = h:Clone()
	obj:Destroy()
	for _, c in ipairs(handle:GetChildren()) do
		if c:IsA("Attachment") or c:IsA("Weld") or c:IsA("WrapLayer") or c:IsA("TouchTransmitter") then
			c:Destroy()
		end
	end
	local maxDim = math.max(handle.Size.X, handle.Size.Y, handle.Size.Z)
	if maxDim ~= maxDim or maxDim < 0.05 then return nil end
	local k = CONFIG.MESH_LENGTH / maxDim * s
	if handle:IsA("MeshPart") then
		if handle.MeshId == "" then return nil end
		handle.Size = handle.Size * k
	else
		local sm = handle:FindFirstChildOfClass("SpecialMesh")
		if not sm then return nil end
		sm.Scale = sm.Scale * k
		handle.Size = handle.Size * k
	end
	handle.Transparency = 0
	handle.Name = "Handle"
	return handle
end

local function makeHandle(s, forTool)
	if CONFIG.USE_MESH then
		local h = buildMeshHandle(s)
		if h then return h, true end
		toast("Malha nao carregou, usando martelo de partes.", "mesh")
	end
	return buildPartsHandle(s, forTool), false
end

local function newTool()
	local t = Instance.new("Tool")
	t.Name = "Mjolnir"
	t.ToolTip = "Mjolnir"
	t.RequiresHandle = true
	t.CanBeDropped = false

	local handle, usedMesh = makeHandle(1, true)
	handle.Anchored = false
	handle.CanCollide = false
	handle.Massless = true

	if usedMesh then
		local r = CONFIG.MESH_ROT
		t.Grip = CFrame.new(0, -CONFIG.MESH_LENGTH * 0.25, 0) * A(r.X, r.Y, r.Z)
		local aur = Instance.new("ParticleEmitter")
		aur.Texture = "rbxasset://textures/particles/sparkles_main.dmp"
		aur.Color = ColorSequence.new(BLUE)
		aur.Size = NumberSequence.new(0.4, 0)
		aur.Lifetime = NumberRange.new(0.3, 0.6)
		aur.Speed = NumberRange.new(2, 6)
		aur.SpreadAngle = Vector2.new(180, 180)
		aur.LightEmission = 1
		aur.Rate = 12
		aur.Parent = handle
	else
		t.Grip = CFrame.new(0, -0.9, 0) -- segura na parte de baixo do cabo
	end
	gripBase = t.Grip
	handle.Parent = t
	return t
end

local function setHidden(t, hidden)
	for _, d in ipairs(t:GetDescendants()) do
		if d:IsA("BasePart") then
			if hidden then
				d:SetAttribute("OrigT", d.Transparency)
				d.Transparency = 1
			else
				d.Transparency = d:GetAttribute("OrigT") or 0
			end
		elseif d:IsA("ParticleEmitter") or d:IsA("PointLight") then
			d.Enabled = not hidden
		elseif d:IsA("Trail") and hidden then
			d.Enabled = false
		end
	end
end

local function aimPoint(char)
	local cam = workspace.CurrentCamera
	local screen
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then
		screen = cam.ViewportSize / 2
	else
		screen = UIS:GetMouseLocation()
	end
	local ray = cam:ViewportPointToRay(screen.X, screen.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local r = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	return r and r.Position or (ray.Origin + ray.Direction * 500)
end

-- animacao do proprio martelo: runas pulsando, luz respirando, arcos
local nextHeadArc = 0
track(RunService.Heartbeat:Connect(function()
	local char = lp.Character
	if not (tool and char and tool.Parent == char) or thrown then return end
	local handle = tool:FindFirstChild("Handle")
	local head = handle and handle:FindFirstChild("Head")
	if not head then return end
	local t = os.clock()
	local k = (math.sin(t * (powered and 8 or 3)) + 1) / 2
	for _, p in ipairs(runeParts) do
		if p.Parent then p.Transparency = 0.05 + 0.4 * (1 - k) end
	end
	local light = head:FindFirstChild("HeadLight")
	if light then light.Brightness = (powered and 2.5 or 0.8) + 1.6 * k end
	if t >= nextHeadArc then
		nextHeadArc = t + rand(powered and 0.08 or 0.3, powered and 0.2 or 0.8)
		bolt(head.Position, head.Position + Vector3.new(rand(-3, 3), rand(-3, 3), rand(-3, 3)), 0.05, 4, 0.12, 1, 0)
	end
end))

------------------------------------------------------------------
-- VOO
------------------------------------------------------------------
local function setFlyAnim(moving)
	if Fly.moving == moving or Fly.switching then return end
	Fly.switching = true
	Fly.moving = moving
	task.spawn(function()
		stopTrack(Fly.track)
		if moving then
			Fly.track = playAnim(ANIM.flyMove, "voo", true) or playAnim(ANIM.hover, "levitar", true)
		else
			Fly.track = playAnim(ANIM.hover, "levitar", true)
		end
		Fly.switching = false
	end)
end

local function stopFly()
	if not Fly.on then return end
	Fly.on = false
	if Fly.conn then Fly.conn:Disconnect() end
	if Fly.stopAura then Fly.stopAura() end
	stopTrack(Fly.track)
	for _, o in ipairs(Fly.objs or {}) do
		if o.Parent then o:Destroy() end
	end
	Fly.objs, Fly.track, Fly.moving, Fly.vel = nil, nil, nil, Vector3.zero
	local char, hum, root = getChar()
	if hum and hum.Parent then hum.PlatformStand = false end
	if root and root.Parent then
		local look = root.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
		root.AssemblyAngularVelocity = Vector3.zero
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), params)
		if hit then
			bigImpact(hit.Position, 0.7)
			shake(0.6, 0.3)
		end
	end
end

local function startFly()
	local char, hum, root = getChar()
	if not (char and alive(hum) and root) or Fly.on then return end
	Fly.on = true
	Fly.vel = Vector3.zero
	Fly.objs = {}

	hum.PlatformStand = true
	local att = Instance.new("Attachment")
	att.Name = "ThorFlyAtt"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 1e7
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = Vector3.new(0, 35, 0)
	lv.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.RigidityEnabled = false
	ao.MaxTorque = 1e8
	ao.Responsiveness = 18
	ao.CFrame = root.CFrame
	ao.Parent = root

	-- fita de vento/raio
	local ta0 = Instance.new("Attachment")
	ta0.Position = Vector3.new(-1.3, 0, 0)
	ta0.Parent = root
	local ta1 = Instance.new("Attachment")
	ta1.Position = Vector3.new(1.3, 0, 0)
	ta1.Parent = root
	local trail = Instance.new("Trail")
	trail.Attachment0 = ta0
	trail.Attachment1 = ta1
	trail.Lifetime = 0.6
	trail.LightEmission = 1
	trail.Color = ColorSequence.new(BLUE, WHITE)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
	trail.Enabled = false
	trail.Parent = root
	Fly.objs = { att, lv, ao, ta0, ta1, trail }

	local gp = groundPos(char, root.Position, 2, 10)
	shockRing(gp, 10)
	dust(gp)
	sparks(root.Position, 50)
	playSoundAt(root.Position, 1)
	shake(0.7, 0.4)
	flash(0.15)
	fovPulse(8, 0.5)
	Fly.stopAura = aura(char, nil)
	setFlyAnim(false)

	local nextArc = 0
	Fly.conn = RunService.Heartbeat:Connect(function(dt)
		local c, h, r = getChar()
		if not (c and alive(h) and r and r.Parent) then
			stopFly()
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local look, rightV = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flatF = Vector3.new(look.X, 0, look.Z)
		flatF = flatF.Magnitude > 0.01 and flatF.Unit or Vector3.zero
		local flatR = Vector3.new(rightV.X, 0, rightV.Z)
		flatR = flatR.Magnitude > 0.01 and flatR.Unit or Vector3.zero

		local md = h.MoveDirection
		local fwd, side = md:Dot(flatF), md:Dot(flatR)
		local target = (look * fwd + flatR * side) * CONFIG.FLY_SPEED
		if Fly.up then target += Vector3.new(0, CONFIG.FLY_SPEED * 0.8, 0) end
		if Fly.down then target -= Vector3.new(0, CONFIG.FLY_SPEED * 0.8, 0) end

		Fly.vel = Fly.vel:Lerp(target, math.clamp(dt * 5, 0, 1))
		lv.VectorVelocity = Fly.vel

		local speed = Fly.vel.Magnitude
		local ratio = math.clamp(speed / CONFIG.FLY_SPEED, 0, 1)
		local faceDir
		if speed > 2 then
			faceDir = Fly.vel.Unit
		elseif flatF.Magnitude > 0 then
			faceDir = flatF
		else
			faceDir = r.CFrame.LookVector
		end
		local base = CFrame.lookAt(r.Position, r.Position + faceDir)
		ao.CFrame = base * A(-85 * ratio, 0, 0)

		trail.Enabled = ratio > 0.35
		setFlyAnim(ratio > 0.35)

		if ratio > 0.3 and os.clock() >= nextArc then
			nextArc = os.clock() + 0.08
			bolt(r.Position, r.Position - Fly.vel.Unit * 9 + Vector3.new(rand(-1.5, 1.5), rand(-1.5, 1.5), rand(-1.5, 1.5)),
				0.18, 5, 0.25, 1, 0)
		end
	end)
end

local function toggleFly()
	if Fly.on then stopFly() else startFly() end
end

------------------------------------------------------------------
-- HABILIDADES
------------------------------------------------------------------
local function slamFn(char, hum, root)
	local rig = rigOf(char)
	hammerTrail(true)
	setJ(rig, "rs", A(165), 0.26)
	setJ(rig, "ls", A(-25, 0, -10), 0.26)
	setJ(rig, "waist", A(14), 0.26)
	tweenGrip(A(-35), 0.26)
	task.wait(0.28)
	if not alive(hum) then return end
	setJ(rig, "rs", A(30), 0.1)
	setJ(rig, "ls", A(25), 0.1)
	setJ(rig, "waist", A(-28), 0.1)
	tweenGrip(A(25), 0.1)
	task.wait(0.1)
	if alive(hum) then
		bigImpact(groundPos(char, root.Position + root.CFrame.LookVector * 5), 0.9)
		shake(0.8, 0.35)
		flash(0.14)
		fovPulse(5, 0.3)
	end
	task.wait(0.15)
	hammerTrail(false)
	tweenGrip(CFrame.identity, 0.25)
	resetRig(rig, 0.3)
end

local function throwFn(char, hum, root)
	local handle = tool:FindFirstChild("Handle")
	if not handle then return end
	local origin = handle.Position
	local toTarget = aimPoint(char) - origin
	if toTarget.Magnitude < 1 then return end
	local dir = toTarget.Unit

	local rig = rigOf(char)
	task.spawn(function()
		setJ(rig, "rs", A(170), 0.15)
		setJ(rig, "waist", A(12), 0.15)
		task.wait(0.15)
		setJ(rig, "rs", A(75), 0.1)
		setJ(rig, "ls", A(40), 0.1)
		setJ(rig, "waist", A(-20), 0.1)
		task.wait(0.25)
		resetRig(rig, 0.3)
	end)

	local proj = handle:Clone()
	proj.Name = "MjolnirProjectile"
	for _, d in ipairs(proj:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		elseif d:IsA("Trail") then
			d.Enabled = true
		end
	end
	proj.CanCollide = false
	proj.CanQuery = false
	proj.CanTouch = false
	proj.Anchored = true

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 1.2, 0)
	a0.Parent = proj
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -1.2, 0)
	a1.Parent = proj
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.4
	trail.LightEmission = 1
	trail.Color = ColorSequence.new(BLUE, WHITE)
	trail.Transparency = NumberSequence.new(0, 1)
	trail.Parent = proj
	local pl = Instance.new("PointLight")
	pl.Color = BLUE
	pl.Range = 18
	pl.Brightness = 3
	pl.Parent = proj

	proj:PivotTo(CFrame.lookAt(origin, origin + dir))
	proj.Parent = workspace

	thrown = true
	tool.Enabled = false
	setHidden(tool, true)
	playSoundAt(origin, 0.8, 1.3)

	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { char, proj }

	local pos, phase, traveled, spin, startT = origin, "out", 0, 0, os.clock()
	local conn, finished = nil, false

	local function finish(caught)
		if finished then return end
		finished = true
		if conn then conn:Disconnect() end
		local last = pos
		proj:Destroy()
		if tool and tool.Parent then
			setHidden(tool, false)
			tool.Enabled = true
		end
		thrown = false
		if caught then
			sparks(last, 35)
			shockRing(last - Vector3.new(0, 0, 0), 4)
			playSoundAt(last, 0.8, 1.2)
			shake(0.4, 0.2)
		end
	end

	conn = RunService.Heartbeat:Connect(function(dt)
		if not (tool and tool.Parent and char.Parent and alive(hum)) or os.clock() - startT > 10 then
			finish(false)
			return
		end
		spin += dt * math.rad(900)
		if math.random() > 0.75 then
			bolt(pos, pos + Vector3.new(rand(-4, 4), rand(-4, 4), rand(-4, 4)), 0.08, 3, 0.12, 1, 0)
		end

		if phase == "out" then
			local step = CONFIG.THROW_SPEED * dt
			local res = workspace:Raycast(pos, dir * step, rp)
			if res then
				pos = res.Position
				bigImpact(pos, 1)
				shake(1, 0.4)
				flash(0.18)
				fovPulse(6, 0.35)
				phase = "back"
			else
				pos += dir * step
				traveled += step
				if traveled >= CONFIG.MAX_RANGE then phase = "back" end
			end
		else
			local hand = char:FindFirstChild("RightHand") or root
			local to = hand.Position - pos
			local step = CONFIG.RETURN_SPEED * dt
			if to.Magnitude <= step + 2 then
				finish(true)
				return
			end
			dir = to.Unit
			pos += dir * step
		end
		proj:PivotTo(CFrame.lookAt(pos, pos + dir) * CFrame.Angles(spin, 0, 0))
	end)
end

local function skyFn(char, hum, root)
	local rig = rigOf(char)
	setJ(rig, "rs", A(170), 0.3)
	setJ(rig, "ls", A(-20, 0, -15), 0.3)
	setJ(rig, "waist", A(18), 0.3)
	local handle = tool and tool:FindFirstChild("Handle")
	if handle then sparks(handle.Position + Vector3.new(0, 2, 0), 30) end
	powered = true
	task.wait(0.3)
	if not alive(hum) then powered = false return end

	local target = aimPoint(char)
	local off = target - root.Position
	if off.Magnitude > 120 then target = root.Position + off.Unit * 120 end
	target = groundPos(char, target, 40, 120)

	flash(0.3)
	shake(1.5, 0.6)
	fovPulse(10, 0.5)
	skyStrike(target, 1.5)
	dust(target)
	rocks(target, 14, 1.4)
	groundCracks(target, 9)
	for i = 1, 5 do
		task.delay(0.08 * i, function()
			local p = target + Vector3.new(rand(-16, 16), 0, rand(-16, 16))
			skyStrike(groundPos(char, p, 40, 120), 0.9)
		end)
	end
	setJ(rig, "rs", A(40), 0.1)
	setJ(rig, "waist", A(-22), 0.1)
	task.wait(0.15)
	powered = false
	resetRig(rig, 0.35)
end

local function stormFn(char, hum, root)
	local DURATION = 6
	local rig = rigOf(char)
	setJ(rig, "rs", A(170), 0.35)
	setJ(rig, "ls", A(160), 0.35)
	setJ(rig, "waist", A(15), 0.35)

	-- levita
	hum.PlatformStand = true
	local att = Instance.new("Attachment")
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 1e7
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = Vector3.new(0, 10, 0)
	lv.Parent = root
	local ht = playAnim(ANIM.hover, "levitar", true)
	task.delay(0.45, function()
		if lv.Parent then lv.VectorVelocity = Vector3.zero end
	end)

	flash(0.4)
	shake(0.6, 0.5)
	powered = true
	local stopAura = aura(char, DURATION)

	TweenService:Create(stormCC, TweenInfo.new(0.8), {
		Brightness = -0.18, Contrast = 0.25, Saturation = -0.3, TintColor = Color3.fromRGB(150, 170, 230),
	}):Play()

	local rainPart = fxPart(CFrame.new(root.Position + Vector3.new(0, 45, 0)), Vector3.new(70, 1, 70))
	rainPart.Transparency = 1
	local rain = Instance.new("ParticleEmitter")
	rain.Color = ColorSequence.new(Color3.fromRGB(190, 210, 255))
	rain.Size = NumberSequence.new(0.15)
	rain.Transparency = NumberSequence.new(0.5)
	rain.Lifetime = NumberRange.new(0.6)
	rain.Speed = NumberRange.new(90)
	rain.EmissionDirection = Enum.NormalId.Bottom
	rain.Orientation = Enum.ParticleOrientation.VelocityParallel
	rain.Rate = 600
	rain.Parent = rainPart

	local t0, nextStrike = os.clock(), 0
	while os.clock() - t0 < DURATION and alive(hum) and root.Parent do
		rainPart.CFrame = CFrame.new(root.Position + Vector3.new(0, 45, 0))
		if os.clock() >= nextStrike then
			nextStrike = os.clock() + rand(0.22, 0.45)
			local ang, r = rand(0, math.pi * 2), rand(8, 40)
			local p = root.Position + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			skyStrike(groundPos(char, p, 30, 80), 0.8)
			shake(0.3, 0.15)
			if math.random() > 0.6 then flash(0.12) end
		end
		task.wait()
	end

	stopAura()
	powered = false
	rain.Enabled = false
	Debris:AddItem(rainPart, 2)
	TweenService:Create(stormCC, TweenInfo.new(1), {
		Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1),
	}):Play()
	if lv.Parent then lv:Destroy() end
	if att.Parent then att:Destroy() end
	stopTrack(ht, 0.3)
	if hum.Parent then hum.PlatformStand = false end
	resetRig(rig, 0.35)
end

local function dashFn(char, hum, root)
	local cam = workspace.CurrentCamera
	local look = cam.CFrame.LookVector
	local dir = Vector3.new(look.X, math.clamp(look.Y, -0.2, 0.5) + 0.25, look.Z).Unit
	local rig = rigOf(char)
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude > 0.01 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end

	local track = playAnim(ANIM.dash, "investida", false)
	if not track then setJ(rig, "rs", A(120), 0.12) end
	hammerTrail(true)
	flash(0.2)
	shake(0.7, 0.3)
	fovPulse(10, 0.5)
	sparks(root.Position, 40)
	playSoundAt(root.Position, 1)
	hum:ChangeState(Enum.HumanoidStateType.Freefall)

	local t0, nextArc = os.clock(), 0
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not (root.Parent and alive(hum)) or os.clock() - t0 > 0.55 then
			conn:Disconnect()
			return
		end
		root.AssemblyLinearVelocity = dir * 95
		if os.clock() >= nextArc then
			nextArc = os.clock() + 0.05
			bolt(root.Position, root.Position - dir * 9 + Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1)), 0.25, 5, 0.25, 1, 1)
		end
	end)
	task.wait(0.6)
	hammerTrail(false)
	stopTrack(track, 0.2)

	local w0 = os.clock()
	while alive(hum) and hum.FloorMaterial == Enum.Material.Air and os.clock() - w0 < 1.5 do task.wait() end
	if alive(hum) then
		local land = playAnim(ANIM.landing, "pouso", false)
		if not land then
			setJ(rig, "waist", A(-35), 0.1)
			setJ(rig, "rs", A(40), 0.1)
			setJ(rig, "ls", A(-30, 0, -20), 0.1)
		end
		bigImpact(groundPos(char, root.Position), 0.9)
		shake(1, 0.4)
		fovPulse(6, 0.4)
		task.wait(0.45)
		stopTrack(land, 0.25)
	end
	resetRig(rig, 0.35)
end

local function chargeFn(char, hum, root)
	local rig = rigOf(char)
	setJ(rig, "rs", A(150), 0.25)
	setJ(rig, "ls", A(150), 0.25)
	setJ(rig, "waist", A(12), 0.25)
	task.wait(0.25)
	flash(0.35)
	shake(0.7, 0.4)
	fovPulse(8, 0.5)
	local gp = groundPos(char, root.Position)
	shockRing(gp, 12)
	task.delay(0.15, function() shockRing(gp, 16) end)
	dome(root.Position, 10)
	sparks(root.Position, 70)
	playSoundAt(root.Position, 1.1)
	powered = true
	aura(char, 10)
	task.delay(10, function() powered = false end)
	task.wait(0.5)
	resetRig(rig, 0.3)
end

local function cycloneFn(char, hum, root)
	local DURATION = 1.0
	local rig = rigOf(char)
	setJ(rig, "rs", A(90), 0.12)
	setJ(rig, "ls", A(-40, 0, -50), 0.12)
	hammerTrail(true)
	hum.AutoRotate = false
	playSoundAt(root.Position, 0.9, 1.2)
	flash(0.15)

	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		local el = os.clock() - t0
		if not (root.Parent and alive(hum)) or el > DURATION then
			conn:Disconnect()
			return
		end
		root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(720 / DURATION) * dt, 0)
		if tool and gripBase then tool.Grip = gripBase * A((el * 900) % 360) end
		if math.random() > 0.3 then
			local ang = rand(0, math.pi * 2)
			local from = root.Position + Vector3.new(0, rand(-1, 1.5), 0)
			bolt(from, from + Vector3.new(math.cos(ang), rand(-0.1, 0.2), math.sin(ang)) * rand(8, 12), 0.18, 6, 0.2, 0.6, 0)
		end
	end)
	local k = 0
	while os.clock() - t0 < DURATION and alive(hum) do
		k += 1
		if k % 12 == 1 then shockRing(groundPos(char, root.Position), 9) end
		task.wait(0.05)
	end
	hammerTrail(false)
	hum.AutoRotate = true
	tweenGrip(CFrame.identity, 0.2)
	if alive(hum) then
		bigImpact(groundPos(char, root.Position), 1)
		shake(1, 0.4)
	end
	resetRig(rig, 0.3)
end

local function colossusFn(char, hum, root)
	local rig = rigOf(char)
	setJ(rig, "rs", A(170), 0.3)
	setJ(rig, "ls", A(160), 0.3)
	setJ(rig, "waist", A(18), 0.3)
	powered = true

	local target = aimPoint(char)
	local off = target - root.Position
	if off.Magnitude > 90 then target = root.Position + off.Unit * 90 end
	target = groundPos(char, target, 40, 120)

	-- aviso no chao
	local warn = fxPart(CFrame.new(target + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.2, 28, 28))
	warn.Shape = Enum.PartType.Cylinder
	warn.Transparency = 0.5
	TweenService:Create(warn, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true),
		{ Transparency = 0.85 }):Play()
	Debris:AddItem(warn, 1.2)
	flash(0.2)
	task.wait(0.55)

	local giant = makeHandle(5, false)
	giant.Anchored = true
	giant.CanCollide = false
	for _, d in ipairs(giant:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		elseif d:IsA("Trail") then
			d.Enabled = true
		end
	end
	local startCF = CFrame.new(target + Vector3.new(0, 140, 0)) * CFrame.Angles(math.pi, 0, 0)
	local endCF = CFrame.new(target + Vector3.new(0, 12.5, 0)) * CFrame.Angles(math.pi, 0, 0)
	giant:PivotTo(startCF)
	giant.Parent = workspace

	local t0, FALL = os.clock(), 0.5
	while true do
		local a = math.clamp((os.clock() - t0) / FALL, 0, 1)
		giant:PivotTo(startCF:Lerp(endCF, a * a))
		if a >= 1 then break end
		task.wait()
	end

	bigImpact(target, 2.4)
	dome(target + Vector3.new(0, 2, 0), 26)
	shockRing(target, 26)
	task.delay(0.12, function() shockRing(target, 34) end)
	task.delay(0.25, function() shockRing(target, 42) end)
	for i = 1, 6 do
		task.delay(0.07 * i, function()
			skyStrike(groundPos(char, target + Vector3.new(rand(-22, 22), 0, rand(-22, 22)), 40, 120), 0.9)
		end)
	end
	flash(0.6)
	shake(2.4, 0.9)
	fovPulse(14, 0.7)

	task.wait(0.5)
	for _, d in ipairs(giant:GetDescendants()) do
		if d:IsA("BasePart") then
			TweenService:Create(d, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end
	end
	TweenService:Create(giant, TweenInfo.new(0.5), { Transparency = 1 }):Play()
	Debris:AddItem(giant, 0.6)
	powered = false
	resetRig(rig, 0.4)
end

------------------------------------------------------------------
-- ABILIDADES: tabela, cooldown, disparo
------------------------------------------------------------------
local ABILITIES = {
	{ name = "fly", key = Enum.KeyCode.F, emoji = "🕊", label = "F", title = "Voar", cd = 0.6, air = true },
	{ name = "throw", key = Enum.KeyCode.E, emoji = "🔨", label = "E", title = "Lancar", cd = 2.5, fn = throwFn, air = true },
	{ name = "sky", key = Enum.KeyCode.R, emoji = "⚡", label = "R", title = "Raio", cd = 6, fn = skyFn, air = true },
	{ name = "storm", key = Enum.KeyCode.Z, emoji = "🌩", label = "Z", title = "Tempestade", cd = 15, fn = stormFn },
	{ name = "dash", key = Enum.KeyCode.X, emoji = "💨", label = "X", title = "Investida", cd = 4, fn = dashFn },
	{ name = "charge", key = Enum.KeyCode.C, emoji = "✨", label = "C", title = "Carga", cd = 14, fn = chargeFn, air = true },
	{ name = "cyclone", key = Enum.KeyCode.V, emoji = "🌀", label = "V", title = "Ciclone", cd = 8, fn = cycloneFn },
	{ name = "colossus", key = Enum.KeyCode.B, emoji = "☄", label = "B", title = "Colosso", cd = 20, fn = colossusFn, air = true },
	{ name = "slam", key = Enum.KeyCode.G, emoji = "💥", label = "G", title = "Golpe", cd = 0.9, fn = slamFn },
}
local cdUntil, cdTotal = {}, {}

local function trigger(ab)
	local char, hum, root = getChar()
	if not (char and alive(hum) and root) then return end
	if os.clock() < (cdUntil[ab.name] or 0) then return end

	if ab.name == "fly" then
		cdUntil.fly, cdTotal.fly = os.clock() + ab.cd, ab.cd
		toggleFly()
		return
	end

	if busy or thrown or not tool then return end
	if Fly.on and not ab.air then
		toast("Pouse para usar essa habilidade (F).", "air")
		return
	end
	if tool.Parent ~= char then
		pcall(function() hum:EquipTool(tool) end)
		task.wait(0.2)
		if tool.Parent ~= char then return end
	end

	cdUntil[ab.name], cdTotal[ab.name] = os.clock() + ab.cd, ab.cd
	busy = true
	local ok, err = pcall(ab.fn, char, hum, root)
	if not ok then warn("[Thor] " .. ab.name .. ": " .. tostring(err)) end
	busy = false
	-- limpeza de seguranca
	powered = false
	hammerTrail(false)
	if gripBase and tool then tool.Grip = gripBase end
	if hum.Parent then hum.AutoRotate = true end
	if not Fly.on then restoreAll(char) end
end

------------------------------------------------------------------
-- PAINEL (canto direito, arrastavel e recolhivel)
------------------------------------------------------------------
local old = (pcall(function() return gethui() end) and gethui() or lp:WaitForChild("PlayerGui")):FindFirstChild("ThorGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ThorGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
local okHui, hui = pcall(function() return gethui() end)
gui.Parent = (okHui and hui) or lp:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -10, 0, 62)
panel.Size = UDim2.fromOffset(160, 190)
panel.BackgroundColor3 = Color3.fromRGB(8, 14, 30)
panel.BackgroundTransparency = 0.18
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local pstroke = Instance.new("UIStroke", panel)
pstroke.Thickness = 1.6
pstroke.Color = BLUE
local pgrad = Instance.new("UIGradient", pstroke)
pgrad.Color = ColorSequence.new(BLUE, Color3.fromRGB(60, 90, 255))
pgrad.Rotation = 45

local scaleObj = Instance.new("UIScale", panel)
do
	local cam = workspace.CurrentCamera
	if cam then scaleObj.Scale = math.clamp(cam.ViewportSize.Y / 430, 0.75, 1.3) end
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 24)
header.BackgroundColor3 = Color3.fromRGB(20, 40, 85)
header.BackgroundTransparency = 0.2
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ MJOLNIR"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = header

local collapse = Instance.new("TextButton")
collapse.Size = UDim2.fromOffset(24, 24)
collapse.Position = UDim2.new(1, -24, 0, 0)
collapse.BackgroundTransparency = 1
collapse.Text = "–"
collapse.TextColor3 = BLUE
collapse.Font = Enum.Font.GothamBold
collapse.TextSize = 18
collapse.Parent = header

local grid = Instance.new("Frame")
grid.Position = UDim2.fromOffset(0, 24)
grid.Size = UDim2.new(1, 0, 1, -24)
grid.BackgroundTransparency = 1
grid.Parent = panel
local layout = Instance.new("UIGridLayout", grid)
layout.CellSize = UDim2.fromOffset(46, 46)
layout.CellPadding = UDim2.fromOffset(5, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local gpad = Instance.new("UIPadding", grid)
gpad.PaddingLeft = UDim.new(0, 5)
gpad.PaddingTop = UDim.new(0, 5)

local collapsed = false
track(collapse.Activated:Connect(function()
	collapsed = not collapsed
	grid.Visible = not collapsed
	panel.Size = collapsed and UDim2.fromOffset(160, 24) or UDim2.fromOffset(160, 190)
	collapse.Text = collapsed and "+" or "–"
end))

-- arrastar pelo cabecalho
local dragging, dragStart, startPos
track(header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = true, input.Position, panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end))
track(UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end))

local overlays = {}
for i, ab in ipairs(ABILITIES) do
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = i
	btn.BackgroundColor3 = Color3.fromRGB(20, 42, 90)
	btn.BackgroundTransparency = 0.1
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.ClipsDescendants = true
	btn.Parent = grid
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
	local st = Instance.new("UIStroke", btn)
	st.Color = BLUE
	st.Thickness = 1.2
	st.Transparency = 0.35

	local ico = Instance.new("TextLabel")
	ico.Size = UDim2.new(1, 0, 0, 26)
	ico.Position = UDim2.fromOffset(0, 5)
	ico.BackgroundTransparency = 1
	ico.Text = ab.emoji
	ico.TextSize = 22
	ico.TextColor3 = WHITE
	ico.Parent = btn

	local nm = Instance.new("TextLabel")
	nm.Size = UDim2.new(1, 0, 0, 12)
	nm.Position = UDim2.new(0, 0, 1, -14)
	nm.BackgroundTransparency = 1
	nm.Text = ab.title
	nm.TextColor3 = Color3.fromRGB(190, 215, 255)
	nm.Font = Enum.Font.GothamMedium
	nm.TextSize = 9
	nm.Parent = btn

	local key = Instance.new("TextLabel")
	key.Size = UDim2.fromOffset(14, 14)
	key.Position = UDim2.fromOffset(3, 2)
	key.BackgroundTransparency = 1
	key.Text = ab.label
	key.TextColor3 = BLUE
	key.Font = Enum.Font.GothamBold
	key.TextSize = 10
	key.Parent = btn

	local fill = Instance.new("Frame")
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	fill.Size = UDim2.fromScale(1, 0)
	fill.BackgroundColor3 = Color3.new(0, 0, 0)
	fill.BackgroundTransparency = 0.45
	fill.BorderSizePixel = 0
	fill.ZIndex = 5
	fill.Parent = btn

	local num = Instance.new("TextLabel")
	num.Size = UDim2.fromScale(1, 1)
	num.BackgroundTransparency = 1
	num.Text = ""
	num.TextColor3 = WHITE
	num.Font = Enum.Font.GothamBold
	num.TextSize = 15
	num.ZIndex = 6
	num.Parent = btn

	overlays[ab.name] = { fill = fill, num = num, stroke = st }
	track(btn.Activated:Connect(function() trigger(ab) end))
end

-- botoes de subir/descer (so aparecem voando)
local flyBar = Instance.new("Frame")
flyBar.Position = UDim2.new(0, 0, 1, 6)
flyBar.Size = UDim2.fromOffset(160, 34)
flyBar.BackgroundTransparency = 1
flyBar.Visible = false
flyBar.Parent = panel
local function holdButton(text, xScale, flag)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.48, 0, 1, 0)
	b.Position = UDim2.new(xScale, 0, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(20, 42, 90)
	b.BackgroundTransparency = 0.1
	b.Text = text
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.Parent = flyBar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
	local s = Instance.new("UIStroke", b)
	s.Color = BLUE
	s.Thickness = 1.2
	track(b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			Fly[flag] = true
		end
	end))
	track(b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			Fly[flag] = false
		end
	end))
end
holdButton("▲ subir", 0, "up")
holdButton("▼ descer", 0.52, "down")

track(RunService.Heartbeat:Connect(function()
	flyBar.Visible = Fly.on and not collapsed
	for _, ab in ipairs(ABILITIES) do
		local o = overlays[ab.name]
		local left = (cdUntil[ab.name] or 0) - os.clock()
		local total = cdTotal[ab.name] or 1
		if left > 0 and total > 1 then
			o.fill.Size = UDim2.fromScale(1, math.clamp(left / total, 0, 1))
			o.num.Text = string.format("%.0f", math.ceil(left))
		else
			o.fill.Size = UDim2.fromScale(1, 0)
			o.num.Text = ""
		end
		o.stroke.Color = (ab.name == "fly" and Fly.on) and WHITE or BLUE
	end
end))

------------------------------------------------------------------
-- ENTRADAS E CICLO DE VIDA
------------------------------------------------------------------
track(UIS.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.Space then Fly.up = true end
	if input.KeyCode == Enum.KeyCode.LeftControl then Fly.down = true end
	if processed then return end
	for _, ab in ipairs(ABILITIES) do
		if input.KeyCode == ab.key then trigger(ab) end
	end
end))
track(UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then Fly.up = false end
	if input.KeyCode == Enum.KeyCode.LeftControl then Fly.down = false end
end))

local function giveTool()
	local backpack = lp:WaitForChild("Backpack")
	if tool then tool:Destroy() end
	busy, thrown, powered = false, false, false
	tool = newTool()
	tool.Activated:Connect(function()
		if tool.Enabled then
			for _, ab in ipairs(ABILITIES) do
				if ab.name == "slam" then trigger(ab) end
			end
		end
	end)
	tool.Parent = backpack
end

local function onCharacter(char)
	animCache = {}
	Fly.on, Fly.up, Fly.down = false, false, false
	if Fly.conn then Fly.conn:Disconnect() end
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		hum.Died:Connect(function() stopFly() end)
	end
	task.wait(0.5)
	giveTool()
end

track(lp.CharacterAdded:Connect(onCharacter))

_G.ThorCleanup = function()
	stopFly()
	for _, c in ipairs(conns) do c:Disconnect() end
	if gui then gui:Destroy() end
	if tool then tool:Destroy() end
	flashCC:Destroy()
	stormCC:Destroy()
	bloom:Destroy()
end

if lp.Character then
	task.spawn(function()
		restoreAll(lp.Character)
		giveTool()
		toast("Mjolnir pronto! Use o painel no canto direito.", "ready")
	end)
end
