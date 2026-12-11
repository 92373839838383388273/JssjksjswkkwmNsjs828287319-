-- This file was generated at discord.gg/syncrypt

local t2 = {
	value1 = game:GetService("TweenService"),
	value2 = game:GetService("UserInputService"),
	value3 = game:GetService("RunService")
}
local CoreGui = game:GetService("CoreGui")

t2.value4 = game:GetService("Players")
t2.value5 = t2.value4.LocalPlayer
t2.value6 = workspace.CurrentCamera
t2.value7 = {
	WalkSpeed = 16,
	Noclip = false,
	Fly = false,
	FlySpeed = 30,
	AutoGari = false,
	TweenSpeed = 25,
	AntiStaff = true,
	LocalColoredName = false,
	LocalDivineTag = false,
	StretchedScreen = false,
	AutoRevive = false,
	Aimbot = false,
	AimbotSmoothness = 0.15,
	SilentAim = false,
	Wallcheck = false,
	Teamcheck = false,
	ShowFov = false,
	FovRadius = 100,
	FovColorIndex = 1,
	HitboxColorIndex = 1,
	HitboxExpander = false,
	HitboxSize = 2,
	Spinbot = false,
	SpinSpeed = 45,
	EspGlow = false,
	EspName = false,
	EspInfo = false,
	EspBox = false,
	EspTracers = false,
	CarEsp = false
}
t2.value8 = {}

local value9 = {
	Color3.fromRGB(255, 0, 0),
	Color3.fromRGB(0, 255, 0),
	Color3.fromRGB(0, 0, 255),
	Color3.fromRGB(255, 255, 0),
	Color3.fromRGB(0, 255, 255),
	Color3.fromRGB(255, 0, 255),
	Color3.fromRGB(255, 165, 0),
	Color3.fromRGB(130, 0, 255),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(255, 130, 180),
	"RGB"
}

t2.value9 = nil
t2.value9 = value9

function t2.value10(p1)
	if p1 == 11 then
		local now = os.clock()
		local Color3_ = Color3
		local v7 = now * 0.4 % 1

		return Color3_.fromHSV(v7, 0.8, 1)
	else
		return t2.value9[p1] or Color3.fromRGB(255, 255, 255)
	end
end
function t2.value11(p2)
	return ({
		"Vermelho",
		"Verde",
		"Azul",
		"Amarelo",
		"Ciano",
		"Magenta",
		"Laranja",
		"Roxo",
		"Branco",
		"Rosa",
		"RGB Dinamico"
	})[p2] or "Desconhecido"
end

t2.value12 = {
	Vector3.new(-1243, 129, -5216),
	Vector3.new(-1212, 129, -5077),
	Vector3.new(-1261, 129, -5139),
	Vector3.new(-1215, 129, -5141),
	Vector3.new(-1248, 129, -5071)
}

if CoreGui:FindFirstChild("DivineHubUI") then
	CoreGui.DivineHubUI:Destroy()
end

if CoreGui:FindFirstChild("DivineEspFolder") then
	CoreGui.DivineEspFolder:Destroy()
end

if CoreGui:FindFirstChild("DivineCarEspFolder") then
	CoreGui.DivineCarEspFolder:Destroy()
end

t2.value13 = Instance.new("Folder", CoreGui)
t2.value13.Name = "DivineEspFolder"
t2.value14 = Instance.new("Folder", CoreGui)
t2.value14.Name = "DivineCarEspFolder"
t2.value15 = Instance.new("ScreenGui", CoreGui)
t2.value15.Name = "DivineHubUI"
t2.value15.ResetOnSpawn = false
t2.value16 = Instance.new("Frame", t2.value15)
t2.value16.Name = "DynamicFovCircle"
t2.value16.AnchorPoint = Vector2.new(0.5, 0.5)
t2.value16.Position = UDim2.new(0.5, 0, 0.5, 0)
t2.value16.BackgroundTransparency = 1
t2.value16.Visible = false
Instance.new("UICorner", t2.value16).CornerRadius = UDim.new(1, 0)
t2.value17 = Instance.new("UIStroke", t2.value16)
t2.value17.Thickness = 1.5
t2.value17.Transparency = 0.3
t2.value18 = Instance.new("Frame", t2.value15)
t2.value18.Name = "MainFrame"
t2.value18.Size = UDim2.new(0, 430, 0, 310)
t2.value18.Position = UDim2.new(0.5, -215, 0.5, -155)
t2.value18.BackgroundColor3 = Color3.fromRGB(15, 0, 25)
t2.value18.BackgroundTransparency = 0.25
t2.value18.Active = true
t2.value18.Draggable = true
t2.value18.ClipsDescendants = true
Instance.new("UICorner", t2.value18).CornerRadius = UDim.new(0, 12)

local UIStroke = Instance.new("UIStroke", t2.value18)

UIStroke.Thickness = 1.5
UIStroke.Color = Color3.fromRGB(85, 0, 145)
UIStroke.Transparency = 0.4
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local UIGradient = Instance.new("UIGradient", t2.value18)

UIGradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 0, 40)), ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 10)) })
UIGradient.Rotation = 45

local Frame = Instance.new("Frame", t2.value18)

Frame.Name = "Topbar"
Frame.Size = UDim2.new(1, 0, 0, 35)
Frame.BackgroundTransparency = 1

local TextLabel = Instance.new("TextLabel", Frame)

TextLabel.Size = UDim2.new(1, -70, 1, 0)
TextLabel.Position = UDim2.new(0, 15, 0, 0)
TextLabel.BackgroundTransparency = 1
TextLabel.Text = "DIVINE HUB — Sintonia RP"
TextLabel.Font = Enum.Font.SpecialElite
TextLabel.TextSize = 14
TextLabel.TextColor3 = Color3.fromRGB(220, 190, 255)
TextLabel.TextXAlignment = Enum.TextXAlignment.Left

local TextButton = Instance.new("TextButton", Frame)

TextButton.Size = UDim2.new(0, 25, 0, 25)
TextButton.Position = UDim2.new(1, -30, 0, 5)
TextButton.BackgroundTransparency = 1
TextButton.Text = "X"
TextButton.Font = Enum.Font.SpecialElite
TextButton.TextSize = 15
TextButton.TextColor3 = Color3.fromRGB(180, 20, 60)
TextButton.MouseButton1Click:Connect(function()
	t2.value15:Destroy()
	t2.value13:Destroy()
	t2.value14:Destroy()
end)
t2.value19 = Instance.new("TextButton", Frame)
t2.value19.Size = UDim2.new(0, 25, 0, 25)
t2.value19.Position = UDim2.new(1, -60, 0, 5)
t2.value19.BackgroundTransparency = 1
t2.value19.Text = "-"
t2.value19.Font = Enum.Font.SpecialElite
t2.value19.TextSize = 18
t2.value19.TextColor3 = Color3.fromRGB(200, 180, 245)
t2.value20 = Instance.new("Frame", t2.value18)
t2.value20.Size = UDim2.new(1, 0, 0, 1)
t2.value20.Position = UDim2.new(0, 0, 0, 35)
t2.value20.BackgroundColor3 = Color3.fromRGB(85, 0, 145)
t2.value20.BackgroundTransparency = 0.6
t2.value20.BorderSizePixel = 0
t2.value21 = Instance.new("Frame", t2.value18)
t2.value21.Name = "Sidebar"
t2.value21.Size = UDim2.new(0, 105, 1, -36)
t2.value21.Position = UDim2.new(0, 0, 0, 36)
t2.value21.BackgroundTransparency = 1

local UIListLayout = Instance.new("UIListLayout", t2.value21)

UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 4)

local UIPadding = Instance.new("UIPadding", t2.value21)

UIPadding.PaddingTop = UDim.new(0, 6)
UIPadding.PaddingLeft = UDim.new(0, 6)
t2.value22 = Instance.new("Frame", t2.value18)
t2.value22.Name = "PageContainer"
t2.value22.Size = UDim2.new(1, -116, 1, -46)
t2.value22.Position = UDim2.new(0, 110, 0, 41)
t2.value22.BackgroundTransparency = 1
t2.value23 = false
t2.value19.MouseButton1Click:Connect(function()
	t2.value23 = not t2.value23

	if t2.value23 then
		t2.value20.Visible = false
		t2.value21.Visible = false
		t2.value22.Visible = false
		t2.value18.Size = UDim2.new(0, 430, 0, 35)
		t2.value19.Text = "+"
	else
		t2.value20.Visible = true
		t2.value21.Visible = true
		t2.value22.Visible = true
		t2.value18.Size = UDim2.new(0, 430, 0, 310)
		t2.value19.Text = "-"
	end
end)
t2.value24 = Instance.new("Frame", t2.value18)
t2.value24.Name = "IntroFrame"
t2.value24.Size = UDim2.new(1, 0, 1, 0)
t2.value24.BackgroundColor3 = Color3.fromRGB(12, 4, 20)
t2.value24.ZIndex = 20
Instance.new("UICorner", t2.value24).CornerRadius = UDim.new(0, 12)

local UIGradient2 = Instance.new("UIGradient", t2.value24)

UIGradient2.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(6, 2, 12)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 6, 42)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 2, 18)) })
UIGradient2.Rotation = 45

local Frame2 = Instance.new("Frame", t2.value24)

Frame2.Size = UDim2.new(1, 0, 0, 22)
Frame2.BackgroundTransparency = 1
Frame2.ZIndex = 22
t2.value25 = Instance.new("TextLabel", Frame2)
t2.value25.Size = UDim2.new(0, 55, 1, 0)
t2.value25.Position = UDim2.new(0, 16, 0, 2)
t2.value25.BackgroundTransparency = 1
t2.value25.Text = "09:41"
t2.value25.Font = Enum.Font.GothamBold
t2.value25.TextSize = 10
t2.value25.TextColor3 = Color3.fromRGB(210, 190, 250)
t2.value25.ZIndex = 22
t2.value26 = Instance.new("TextLabel", Frame2)
t2.value26.Size = UDim2.new(0, 65, 1, 0)
t2.value26.Position = UDim2.new(1, -80, 0, 2)
t2.value26.BackgroundTransparency = 1
t2.value26.Text = "📶 ⚙️ 🔋"
t2.value26.Font = Enum.Font.Gotham
t2.value26.TextSize = 10
t2.value26.TextColor3 = Color3.fromRGB(210, 190, 250)
t2.value26.ZIndex = 22
t2.value27 = Instance.new("TextLabel", t2.value24)
t2.value27.Size = UDim2.new(1, 0, 0, 40)
t2.value27.Position = UDim2.new(0, 0, 0.42, -20)
t2.value27.BackgroundTransparency = 1
t2.value27.Text = "“quem não xita não brilha”"
t2.value27.Font = Enum.Font.SpecialElite
t2.value27.TextSize = 17
t2.value27.TextColor3 = Color3.fromRGB(230, 175, 255)
t2.value27.ZIndex = 22
t2.value28 = Instance.new("TextLabel", t2.value24)
t2.value28.Size = UDim2.new(1, 0, 0, 20)
t2.value28.Position = UDim2.new(0, 0, 0.54, 0)
t2.value28.BackgroundTransparency = 1
t2.value28.Text = "Divine Hub, the best scripter"
t2.value28.Font = Enum.Font.SpecialElite
t2.value28.TextSize = 11
t2.value28.TextColor3 = Color3.fromRGB(155, 115, 195)
t2.value28.ZIndex = 22
t2.value29 = Instance.new("Frame", t2.value24)
t2.value29.Size = UDim2.new(0, 115, 0, 4)
t2.value29.Position = UDim2.new(0.5, -57, 1, -12)
t2.value29.BackgroundColor3 = Color3.fromRGB(150, 75, 240)
t2.value29.BackgroundTransparency = 0.3
t2.value29.ZIndex = 22
Instance.new("UICorner", t2.value29).CornerRadius = UDim.new(1, 0)
task.spawn(function()
	task.wait(3.5)

	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	t2.value1:Create(t2.value27, tweenInfo, {
		TextTransparency = 1
	}):Play()
	t2.value1:Create(t2.value28, tweenInfo, {
		TextTransparency = 1
	}):Play()
	t2.value1:Create(t2.value25, tweenInfo, {
		TextTransparency = 1
	}):Play()
	t2.value1:Create(t2.value26, tweenInfo, {
		TextTransparency = 1
	}):Play()
	t2.value1:Create(t2.value29, tweenInfo, {
		BackgroundTransparency = 1
	}):Play()

	local tween = t2.value1:Create(t2.value24, tweenInfo, {
		BackgroundTransparency = 1
	})

	local function v19()
		t2.value24:Destroy()
	end

	tween.Completed:Connect(v19)
	tween:Play()
end)
t2.value30 = {}
t2.value31 = {}
t2.value32 = nil

local v20, v21, v22 = ipairs({
	"Home",
	"Player",
	"Farm",
	"PvP",
	"Visual",
	"Veiculo",
	"Teleports",
	"Misc"
})
local t1 = {
	value2 = v20,
	value3 = v21,
	value4 = v22
}
local value4 = t1.value4
local value2 = t1.value2
local value3 = t1.value3

local function v26(p3, p4)
	local ScrollingFrame = Instance.new("ScrollingFrame", t2.value22)

	ScrollingFrame.Name = p3 .. "Page"
	ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
	ScrollingFrame.BackgroundTransparency = 1
	ScrollingFrame.Visible = false
	ScrollingFrame.ScrollBarThickness = 2
	ScrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(120, 30, 200)
	ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)

	local UIListLayout2 = Instance.new("UIListLayout", ScrollingFrame)

	UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout2.Padding = UDim.new(0, 10)

	local UIPadding2 = Instance.new("UIPadding", ScrollingFrame)

	UIPadding2.PaddingTop = UDim.new(0, 4)
	UIPadding2.PaddingLeft = UDim.new(0, 4)
	UIPadding2.PaddingRight = UDim.new(0, 4)
	UIListLayout2:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout2.AbsoluteContentSize.Y + 15)
	end)

	local TextButton2 = Instance.new("TextButton", t2.value21)

	TextButton2.Size = UDim2.new(0, 92, 0, 28)
	TextButton2.BackgroundColor3 = Color3.fromRGB(30, 5, 45)
	TextButton2.BackgroundTransparency = 0.5
	TextButton2.Text = "  " .. p3
	TextButton2.Font = Enum.Font.SpecialElite
	TextButton2.TextSize = 11
	TextButton2.TextColor3 = Color3.fromRGB(160, 140, 180)
	TextButton2.TextXAlignment = Enum.TextXAlignment.Left
	TextButton2.LayoutOrder = p4
	Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(0, 5)

	local UIStroke2 = Instance.new("UIStroke", TextButton2)

	UIStroke2.Thickness = 1
	UIStroke2.Color = Color3.fromRGB(80, 20, 130)
	UIStroke2.Transparency = 0.7
	t2.value30[p3] = ScrollingFrame
	t2.value31[p3] = TextButton2

	local function v32()
		if t2.value32 == p3 then
			return
		end

		if not t2.value32 then
			ScrollingFrame.Visible = true
			v44 = t2.value1
			v45 = TextButton2
			v46 = TweenInfo.new(0.15)
			v47 = Color3.fromRGB(95, 0, 170)
			v48 = Color3
			v44.Create(v44, v45, v46, {
				BackgroundColor3 = v47,
				TextColor3 = v48.fromRGB(255, 225, 255),
				BackgroundTransparency = 0.2
			}):Play()
			t2.value1:Create(UIStroke2, TweenInfo.new(0.15), {
				Color = Color3.fromRGB(190, 110, 255),
				Transparency = 0.2
			}):Play()

			return
		end

		t2.value30[t2.value32].Visible = false

		local value1 = t2.value1
		local v34 = t2.value31[t2.value32]
		local tweenInfo = TweenInfo.new(0.15)
		local color3 = Color3.fromRGB(30, 5, 45)
		local color32 = Color3.fromRGB

		value1.Create(value1, v34, tweenInfo, {
			BackgroundColor3 = color3,
			TextColor3 = color32(160, 140, 180),
			BackgroundTransparency = 0.5
		}):Play()

		local value12 = t2.value1
		local UIStroke3 = t2.value31[t2.value32].UIStroke
		local tweenInfo2 = TweenInfo.new(0.15)
		local color33 = Color3.fromRGB

		value12.Create(value12, UIStroke3, tweenInfo2, {
			Color = color33(80, 20, 130),
			Transparency = 0.7
		}):Play()
		ScrollingFrame.Visible = true

		local value13 = t2.value1
		local v43 = TextButton2
		local tweenInfo3 = TweenInfo.new(0.15)
		local color34 = Color3.fromRGB(95, 0, 170)
		local Color3_ = Color3

		value13.Create(value13, v43, tweenInfo3, {
			BackgroundColor3 = color34,
			TextColor3 = Color3_.fromRGB(255, 225, 255),
			BackgroundTransparency = 0.2
		}):Play()
		t2.value1:Create(UIStroke2, TweenInfo.new(0.15), {
			Color = Color3.fromRGB(190, 110, 255),
			Transparency = 0.2
		}):Play()
	end

	TextButton2.MouseButton1Click:Connect(v32)

	if p4 ~= 1 then
		return
	end

	v32()
end

local t3 = {
	CreateSlider = function(_, p5, p6, p7, p8, p9, p10)
		local Frame3 = Instance.new("Frame", p5)

		Frame3.Size = UDim2.new(1, -10, 0, 42)
		Frame3.BackgroundTransparency = 1

		local TextLabel2 = Instance.new("TextLabel", Frame3)

		TextLabel2.Size = UDim2.new(0.7, 0, 0, 18)
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.Text = p6
		TextLabel2.Font = Enum.Font.SpecialElite
		TextLabel2.TextSize = 12
		TextLabel2.TextColor3 = Color3.fromRGB(200, 180, 220)
		TextLabel2.TextXAlignment = Enum.TextXAlignment.Left

		local TextLabel3 = Instance.new("TextLabel", Frame3)

		TextLabel3.Size = UDim2.new(0.3, 0, 0, 18)
		TextLabel3.Position = UDim2.new(0.7, 0, 0, 0)
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Text = tostring(p9)
		TextLabel3.Font = Enum.Font.SpecialElite
		TextLabel3.TextSize = 12
		TextLabel3.TextColor3 = Color3.fromRGB(180, 100, 255)
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Right

		local TextButton2 = Instance.new("TextButton", Frame3)

		TextButton2.Size = UDim2.new(1, 0, 0, 5)
		TextButton2.Position = UDim2.new(0, 0, 0, 24)
		TextButton2.BackgroundColor3 = Color3.fromRGB(35, 15, 55)
		TextButton2.Text = ""
		TextButton2.AutoButtonColor = false
		Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(0, 3)

		local Frame4 = Instance.new("Frame", TextButton2)

		Frame4.Size = UDim2.new((p9 - p7) / (p8 - p7), 0, 1, 0)
		Frame4.BackgroundColor3 = Color3.fromRGB(150, 50, 250)
		Frame4.BorderSizePixel = 0
		Instance.new("UICorner", Frame4).CornerRadius = UDim.new(0, 3)

		local Frame5 = Instance.new("Frame", TextButton2)

		Frame5.Size = UDim2.new(0, 10, 0, 10)
		Frame5.Position = UDim2.new((p9 - p7) / (p8 - p7), -5, 0.5, -5)
		Frame5.BackgroundColor3 = Color3.fromRGB(230, 200, 255)
		Instance.new("UICorner", Frame5).CornerRadius = UDim.new(1, 0)

		local u54 = false

		local function v55(p11)
			local X = TextButton2.AbsoluteSize.X

			if X ~= 0 then
				local v57 = p11.Position.X - TextButton2.AbsolutePosition.X
				local v58 = math.clamp(v57 / X, 0, 1)

				Frame4.Size = UDim2.new(v58, 0, 1, 0)
				Frame5.Position = UDim2.new(v58, -5, 0.5, -5)

				local v59 = math.floor(p7 + (p8 - p7) * v58)

				TextLabel3.Text = tostring(v59)
				p10(v59)
			end
		end

		TextButton2.InputBegan:Connect(function(input)
			if not (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				return
			end

			u54 = true
			v55(input)
		end)
		t2.value2.InputChanged:Connect(function(input)
			local v60 = u54

			if v60 then
				v60 = input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
			end

			if not v60 then
				return
			end

			v55(input)
		end)
		t2.value2.InputEnded:Connect(function(input)
			local _ = input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		end)
	end,
	CreateToggle = function(_, p12, p13, p14, p15)
		local Frame3 = Instance.new("Frame", p12)

		Frame3.Size = UDim2.new(1, -10, 0, 32)
		Frame3.BackgroundTransparency = 1

		local TextLabel2 = Instance.new("TextLabel", Frame3)

		TextLabel2.Size = UDim2.new(0.8, 0, 1, 0)
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.Text = p13
		TextLabel2.Font = Enum.Font.SpecialElite
		TextLabel2.TextSize = 12
		TextLabel2.TextColor3 = Color3.fromRGB(200, 180, 220)
		TextLabel2.TextXAlignment = Enum.TextXAlignment.Left

		local TextButton2 = Instance.new("TextButton", Frame3)

		TextButton2.Size = UDim2.new(0, 34, 0, 16)
		TextButton2.Position = UDim2.new(1, -34, 0.5, -8)

		local color3

		if p14 then
			color3 = Color3.fromRGB(110, 30, 180)
		else
			color3 = p14
		end

		TextButton2.BackgroundColor3 = color3 or Color3.fromRGB(40, 20, 55)
		TextButton2.Text = ""
		TextButton2.AutoButtonColor = false
		Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(1, 0)

		local UIStroke2 = Instance.new("UIStroke", TextButton2)

		UIStroke2.Thickness = 1

		local color32

		if p14 then
			color32 = Color3.fromRGB(160, 80, 255)
		else
			color32 = p14
		end

		UIStroke2.Color = color32 or Color3.fromRGB(70, 40, 95)

		local Frame4 = Instance.new("Frame", TextButton2)

		Frame4.Size = UDim2.new(0, 10, 0, 10)

		local uDim2

		if p14 then
			uDim2 = UDim2.new(1, -13, 0.5, -5)
		else
			uDim2 = p14
		end

		Frame4.Position = uDim2 or UDim2.new(0, 3, 0.5, -5)
		Frame4.BackgroundColor3 = Color3.fromRGB(240, 230, 255)
		Instance.new("UICorner", Frame4).CornerRadius = UDim.new(1, 0)

		local u70 = p14

		TextButton2.MouseButton1Click:Connect(function()
			u70 = not u70

			local uDim22 = u70

			if uDim22 then
				uDim22 = UDim2.new(1, -13, 0.5, -5)
			end

			local uDim23 = uDim22 or UDim2.new(0, 3, 0.5, -5)
			local color33 = u70

			if color33 then
				color33 = Color3.fromRGB(110, 30, 180)
			end

			local color34 = color33 or Color3.fromRGB(40, 20, 55)
			local color35 = u70

			if not color35 then
				v92 = color35 or Color3.fromRGB(70, 40, 95)
				t2.value1:Create(Frame4, TweenInfo.new(0.18), {
					Position = uDim23
				}):Play()
				t2.value1:Create(TextButton2, TweenInfo.new(0.18), {
					BackgroundColor3 = color34
				}):Play()
				v93 = t2.value1
				v94 = UIStroke2
				v95 = TweenInfo
				v93.Create(v93, v94, v95.new(0.18), {
					Color = v92
				}):Play()
				p15(u70)

				return
			end

			color35 = Color3.fromRGB(160, 80, 255)

			local color36 = color35 or Color3.fromRGB(70, 40, 95)

			t2.value1:Create(Frame4, TweenInfo.new(0.18), {
				Position = uDim23
			}):Play()
			t2.value1:Create(TextButton2, TweenInfo.new(0.18), {
				BackgroundColor3 = color34
			}):Play()

			local value1 = t2.value1
			local v78 = UIStroke2
			local TweenInfo_ = TweenInfo

			value1.Create(value1, v78, TweenInfo_.new(0.18), {
				Color = color36
			}):Play()
			p15(u70)
		end)
	end,
	CreateSelector = function(_, p16, p17, p18, p19, p20)
		local Frame3 = Instance.new("Frame", p16)

		Frame3.Size = UDim2.new(1, -10, 0, 35)
		Frame3.BackgroundTransparency = 1

		local TextLabel2 = Instance.new("TextLabel", Frame3)

		TextLabel2.Size = UDim2.new(0.6, 0, 1, 0)
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.Text = p17
		TextLabel2.Font = Enum.Font.SpecialElite
		TextLabel2.TextSize = 12
		TextLabel2.TextColor3 = Color3.fromRGB(200, 180, 220)
		TextLabel2.TextXAlignment = Enum.TextXAlignment.Left

		local TextButton2 = Instance.new("TextButton", Frame3)

		TextButton2.Size = UDim2.new(0.4, 0, 0.8, 0)
		TextButton2.Position = UDim2.new(0.6, 0, 0.1, 0)
		TextButton2.BackgroundColor3 = Color3.fromRGB(45, 15, 65)
		TextButton2.Text = t2.value11(p19)
		TextButton2.Font = Enum.Font.SpecialElite
		TextButton2.TextSize = 11
		TextButton2.TextColor3 = Color3.fromRGB(230, 200, 255)
		Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(0, 5)
		Instance.new("UIStroke", TextButton2).Color = Color3.fromRGB(100, 30, 160)

		local u83 = p19

		TextButton2.MouseButton1Click:Connect(function()
			u83 = u83 + 1

			if not (p18 < u83) then
				TextButton2.Text = t2.value11(u83)
				p20(u83)

				return
			end

			u83 = 1
			TextButton2.Text = t2.value11(u83)
			p20(u83)
		end)
	end,
	CreateButton = function(_, p21, p22, p23)
		local Frame3 = Instance.new("Frame", p21)

		Frame3.Size = UDim2.new(1, -10, 0, 32)
		Frame3.BackgroundTransparency = 1

		local TextButton2 = Instance.new("TextButton", Frame3)

		TextButton2.Size = UDim2.new(1, 0, 1, 0)
		TextButton2.BackgroundColor3 = Color3.fromRGB(75, 20, 130)
		TextButton2.Text = p22
		TextButton2.Font = Enum.Font.SpecialElite
		TextButton2.TextSize = 11
		TextButton2.TextColor3 = Color3.fromRGB(240, 220, 255)
		Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(0, 6)

		local UIStroke2 = Instance.new("UIStroke", TextButton2)

		UIStroke2.Color = Color3.fromRGB(130, 50, 210)
		UIStroke2.Thickness = 1
		TextButton2.MouseButton1Click:Connect(function()
			TextButton2.BackgroundColor3 = Color3.fromRGB(45, 10, 80)
			p23()
			task.wait(0.1)
			TextButton2.BackgroundColor3 = Color3.fromRGB(75, 20, 130)
		end)
	end
}

while true do
	local v87

	value4, v87 = value2(value3, value4)
	t1.value1 = v87

	if not value4 then
		break
	end

	v26(t1.value1, value4)
end

local Home = t2.value30.Home

Home.UIListLayout:Destroy()

local ImageLabel = Instance.new("ImageLabel", Home)

ImageLabel.Size = UDim2.new(0, 100, 0, 100)
ImageLabel.Position = UDim2.new(0, 10, 0, 25)
ImageLabel.BackgroundColor3 = Color3.fromRGB(30, 20, 45)
ImageLabel.BackgroundTransparency = 0.3
ImageLabel.Image = "rbxthumb://type=AvatarHeadShot&id=" .. t2.value5.UserId .. "&x=150&y=150"
t1.value1 = Instance.new("UICorner", ImageLabel)
t1.value1.CornerRadius = UDim.new(1, 0)

local UIStroke2 = Instance.new("UIStroke", ImageLabel)

UIStroke2.Thickness = 2
UIStroke2.Color = Color3.fromRGB(145, 50, 230)

local TextLabel2 = Instance.new("TextLabel", Home)

TextLabel2.Size = UDim2.new(0, 120, 0, 20)
TextLabel2.Position = UDim2.new(0, 0, 0, 130)
TextLabel2.BackgroundTransparency = 1
TextLabel2.Text = t2.value5.DisplayName
TextLabel2.Font = Enum.Font.SpecialElite
TextLabel2.TextSize = 11
TextLabel2.TextColor3 = Color3.fromRGB(200, 180, 220)

local TextLabel3 = Instance.new("TextLabel", Home)

TextLabel3.Size = UDim2.new(1, -130, 0, 20)
TextLabel3.Position = UDim2.new(0, 125, 0, 25)
TextLabel3.BackgroundTransparency = 1
TextLabel3.Text = "Olá, seja bem-vindo ao DIVINE HUB"
TextLabel3.Font = Enum.Font.SpecialElite
TextLabel3.TextSize = 12
TextLabel3.TextColor3 = Color3.fromRGB(240, 230, 255)
TextLabel3.TextXAlignment = Enum.TextXAlignment.Left

local TextLabel4 = Instance.new("TextLabel", Home)

TextLabel4.Size = UDim2.new(1, -130, 0, 35)
TextLabel4.Position = UDim2.new(0, 125, 0, 50)
TextLabel4.BackgroundTransparency = 1
TextLabel4.Text = "O script para roblox focado no mapa\nSINTONIA RP"
TextLabel4.Font = Enum.Font.SpecialElite
TextLabel4.TextSize = 11
TextLabel4.TextColor3 = Color3.fromRGB(160, 140, 180)
TextLabel4.TextXAlignment = Enum.TextXAlignment.Left

local TextLabel5 = Instance.new("TextLabel", Home)

TextLabel5.Size = UDim2.new(1, -130, 0, 15)
TextLabel5.Position = UDim2.new(0, 125, 0, 95)
TextLabel5.BackgroundTransparency = 1
TextLabel5.Text = "Desenvolvedor"
TextLabel5.Font = Enum.Font.SpecialElite
TextLabel5.TextSize = 12
TextLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
TextLabel5.TextXAlignment = Enum.TextXAlignment.Center

local TextLabel6 = Instance.new("TextLabel", Home)

TextLabel6.Size = UDim2.new(1, -130, 0, 15)
TextLabel6.Position = UDim2.new(0, 125, 0, 115)
TextLabel6.BackgroundTransparency = 1
TextLabel6.Text = "By: divinehub.developer"
TextLabel6.Font = Enum.Font.SpecialElite
TextLabel6.TextSize = 10
TextLabel6.TextColor3 = Color3.fromRGB(150, 130, 170)
TextLabel6.TextXAlignment = Enum.TextXAlignment.Center
t2.value33 = Instance.new("TextButton", Home)
t2.value33.Size = UDim2.new(0, 140, 0, 32)
t2.value33.Position = UDim2.new(0.5, -10, 0, 150)
t2.value33.BackgroundColor3 = Color3.fromRGB(65, 35, 120)
t2.value33.Text = "Discord.link"
t2.value33.Font = Enum.Font.SpecialElite
t2.value33.TextSize = 12
t2.value33.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", t2.value33).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", t2.value33).Color = Color3.fromRGB(120, 70, 210)
t2.value33.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard("https://discord.gg/CQMFcX8fg")
	else
		if not toclipboard then
			t2.value33.Text = "Copiado com Sucesso!"
			task.wait(2)
			t2.value33.Text = "Discord.link"

			return
		end

		toclipboard("https://discord.gg/CQMFcX8fg")
	end

	t2.value33.Text = "Copiado com Sucesso!"
	task.wait(2)
	t2.value33.Text = "Discord.link"
end)

local TextLabel7 = Instance.new("TextLabel", Home)

TextLabel7.Size = UDim2.new(1, 0, 0, 30)
TextLabel7.Position = UDim2.new(0, 0, 0, 205)
TextLabel7.BackgroundTransparency = 1
TextLabel7.Text = "Deseja relatar algum bug?\nEntre em nosso servidor do discord!"
TextLabel7.Font = Enum.Font.SpecialElite
TextLabel7.TextSize = 10
TextLabel7.TextColor3 = Color3.fromRGB(130, 115, 145)

local Player = t2.value30.Player

t3:CreateButton(Player, "⚡ Reviver Agora (Manual)", function()
	pcall(function()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local OrpheusShared = ReplicatedStorage:FindFirstChild("OrpheusShared")

		if OrpheusShared then
			OrpheusShared = ReplicatedStorage.OrpheusShared:FindFirstChild("Death")
		end

		if OrpheusShared then
			OrpheusShared = OrpheusShared:FindFirstChild("Action")
		end

		local isRemoteEvent

		if OrpheusShared then
			isRemoteEvent = OrpheusShared:IsA("RemoteEvent")
		else
			isRemoteEvent = OrpheusShared
		end

		if not isRemoteEvent then
			return
		end

		OrpheusShared:FireServer("Action1")
	end)
end)
t3:CreateToggle(Player, "Auto Reviver (Ao Morrer)", false, function(p24)
	t2.value7.AutoRevive = p24
end)
t3:CreateSlider(Player, "Velocidade (WalkSpeed)", 16, 150, 16, function(p25)
	t2.value7.WalkSpeed = p25
end)
t3:CreateToggle(Player, "Bypass Noclip (Anti-Kick)", false, function(p26)
	t2.value7.Noclip = p26
end)
t3:CreateToggle(Player, "Modo Voo (Fly)", false, function(p27)
	t2.value7.Fly = p27
end)
t3:CreateSlider(Player, "Velocidade do Voo", 10, 150, 30, function(p28)
	t2.value7.FlySpeed = p28
end)
t3:CreateToggle(Player, "Exibir Seu Nome Colorido (RGB)", false, function(p29)
	t2.value7.LocalColoredName = p29
end)
t3:CreateToggle(Player, "Exibir Tag Divine Hub (RGB)", false, function(p30)
	t2.value7.LocalDivineTag = p30
end)

local Farm = t2.value30.Farm

t3:CreateToggle(Farm, "Auto Gari", false, function(p31)
	t2.value7.AutoGari = p31
end)
t3:CreateSlider(Farm, "Velocidade do Tween", 5, 100, 25, function(p32)
	t2.value7.TweenSpeed = p32
end)

local PvP = t2.value30.PvP

t3:CreateToggle(PvP, "Silent Aim (Weapon Hook)", false, function(p33)
	t2.value7.SilentAim = p33
end)
t3:CreateToggle(PvP, "Aimbot Legítimo (Stealth)", false, function(p34)
	t2.value7.Aimbot = p34
end)
t3:CreateToggle(PvP, "Wallcheck (Verificação)", false, function(p35)
	t2.value7.Wallcheck = p35
end)
t3:CreateToggle(PvP, "Teamcheck (Ignorar Time)", false, function(p36)
	t2.value7.Teamcheck = p36
end)
t3:CreateToggle(PvP, "Exibir Circulo de FOV", false, function(p37)
	t2.value7.ShowFov = p37
end)
t3:CreateSlider(PvP, "Tamanho do FOV", 30, 400, 100, function(p38)
	t2.value7.FovRadius = p38
end)
t3:CreateSelector(PvP, "Cor do FOV e Hitbox", 11, 1, function(p39)
	t2.value7.FovColorIndex = p39
	t2.value7.HitboxColorIndex = p39
end)
t3:CreateToggle(PvP, "Hitbox Expander", false, function(p40)
	t2.value7.HitboxExpander = p40
end)
t3:CreateSlider(PvP, "Tamanho da Hitbox", 2, 15, 2, function(p41)
	t2.value7.HitboxSize = p41
end)
t3:CreateToggle(PvP, "Spin Bot (Hitbox Glitch)", false, function(p42)
	t2.value7.Spinbot = p42
end)
t3:CreateSlider(PvP, "Velocidade do Spin", 5, 150, 45, function(p43)
	t2.value7.SpinSpeed = p43
end)

local Frame3 = Instance.new("Frame", PvP)

Frame3.Size = UDim2.new(1, -10, 0, 70)
Frame3.BackgroundTransparency = 1
t2.value34 = Instance.new("TextBox", Frame3)
t2.value34.Size = UDim2.new(0.6, -5, 0, 32)
t2.value34.BackgroundColor3 = Color3.fromRGB(30, 15, 45)
t2.value34.Text = ""
t2.value34.PlaceholderText = "Nick para ignorar..."
t2.value34.Font = Enum.Font.SpecialElite
t2.value34.TextSize = 11
t2.value34.TextColor3 = Color3.fromRGB(240, 230, 255)
t2.value34.PlaceholderColor3 = Color3.fromRGB(130, 110, 150)
Instance.new("UICorner", t2.value34).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", t2.value34).Color = Color3.fromRGB(90, 30, 150)

local TextButton2 = Instance.new("TextButton", Frame3)

TextButton2.Size = UDim2.new(0.4, 0, 0, 32)
TextButton2.Position = UDim2.new(0.6, 5, 0, 0)
TextButton2.BackgroundColor3 = Color3.fromRGB(75, 20, 130)
TextButton2.Text = "Ignorar/Tirar"
TextButton2.Font = Enum.Font.SpecialElite
TextButton2.TextSize = 11
TextButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", TextButton2).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", TextButton2).Color = Color3.fromRGB(130, 50, 210)
t2.value35 = Instance.new("TextLabel", Frame3)
t2.value35.Size = UDim2.new(1, 0, 0, 30)
t2.value35.Position = UDim2.new(0, 0, 0, 38)
t2.value35.BackgroundTransparency = 1
t2.value35.Text = "Ignorados: Nenhum"
t2.value35.Font = Enum.Font.SpecialElite
t2.value35.TextSize = 10
t2.value35.TextColor3 = Color3.fromRGB(150, 130, 170)
t2.value35.TextXAlignment = Enum.TextXAlignment.Left
TextButton2.MouseButton1Click:Connect(function()
	local v105 = t2.value34.Text:lower()

	if v105 == "" then
		return
	end

	local v106 = nil

	for _, player in ipairs(t2.value4:GetPlayers()) do
		if player.Name:lower():find(v105) or player.DisplayName:lower():find(v105) then
			v106 = player.Name:lower()

			break
		end
	end

	local v109 = v106 or v105

	if t2.value8[v109] then
		t2.value8[v109] = nil
	else
		t2.value8[v109] = true
	end

	local v110, v111, v112 = pairs(t2.value8)
	local t4 = {}

	while true do
		local v114

		v112, v114 = v110(v111, v112)

		if not v112 then
			break
		end

		table.insert(t4, v112)
	end

	if #t4 == 0 then
		t2.value35.Text = "Ignorados: Nenhum"
	else
		t2.value35.Text = "Ignorados: " .. table.concat(t4, ", ")
	end

	t2.value34.Text = ""
end)

local Visual = t2.value30.Visual

t3:CreateToggle(Visual, "Glow Silhouette ESP (Chamber)", false, function(p44)
	t2.value7.EspGlow = p44
end)
t3:CreateToggle(Visual, "Exibir Nome dos Jogadores", false, function(p45)
	t2.value7.EspName = p45
end)
t3:CreateToggle(Visual, "Exibir Info (Vida & Distancia)", false, function(p46)
	t2.value7.EspInfo = p46
end)
t3:CreateToggle(Visual, "Box ESP (Moldura Player)", false, function(p47)
	t2.value7.EspBox = p47
end)
t3:CreateToggle(Visual, "Tracers ESP (Linhas)", false, function(p48)
	t2.value7.EspTracers = p48
end)
t3:CreateToggle(Visual, "Esp Carros (Mão Limpa / Cheia)", false, function(p49)
	t2.value7.CarEsp = p49
end)

local Veiculo = t2.value30.Veiculo
local TextLabel8 = Instance.new("TextLabel", Veiculo)

TextLabel8.Text = "Aba [Veiculo] limpa."
TextLabel8.Font = Enum.Font.SpecialElite
TextLabel8.TextColor3 = Color3.fromRGB(120, 100, 140)
TextLabel8.TextSize = 12
TextLabel8.Size = UDim2.new(1, 0, 0, 20)
TextLabel8.BackgroundTransparency = 1

local Teleports = t2.value30.Teleports
local TextLabel9 = Instance.new("TextLabel", Teleports)

TextLabel9.Size = UDim2.new(1, -10, 0, 35)
TextLabel9.BackgroundTransparency = 1
TextLabel9.Text = "🛡️ [SMART BLINK TP ATIVADO] 🛡️\nBypass anti-cframe integrado com fatiamento de frames."
TextLabel9.Font = Enum.Font.SpecialElite
TextLabel9.TextSize = 10
TextLabel9.TextColor3 = Color3.fromRGB(150, 220, 255)
TextLabel9.TextXAlignment = Enum.TextXAlignment.Center
t2.value36 = Instance.new("TextBox", Teleports)
t2.value36.Size = UDim2.new(1, -10, 0, 32)
t2.value36.BackgroundColor3 = Color3.fromRGB(30, 15, 45)
t2.value36.Text = ""
t2.value36.PlaceholderText = "Digite 2 ou mais letras do nome/apelido..."
t2.value36.Font = Enum.Font.SpecialElite
t2.value36.TextSize = 11
t2.value36.TextColor3 = Color3.fromRGB(240, 230, 255)
t2.value36.PlaceholderColor3 = Color3.fromRGB(130, 110, 150)
Instance.new("UICorner", t2.value36).CornerRadius = UDim.new(0, 6)

local UIStroke3 = Instance.new("UIStroke", t2.value36)

UIStroke3.Color = Color3.fromRGB(90, 30, 150)
UIStroke3.Thickness = 1
t2.value37 = Instance.new("TextButton", Teleports)
t2.value37.Size = UDim2.new(1, -10, 0, 35)
t2.value37.BackgroundColor3 = Color3.fromRGB(85, 20, 140)
t2.value37.Text = "Executar Teleporte Seguro"
t2.value37.Font = Enum.Font.SpecialElite
t2.value37.TextSize = 11
t2.value37.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", t2.value37).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", t2.value37).Color = Color3.fromRGB(140, 50, 220)

function t2.value38(p50)
	if #p50 < 2 then
		t2.value37.Text = "❌ Digite ao menos 2 letras!"
		task.wait(1.5)
		t2.value37.Text = "Executar Teleporte Seguro"

		return
	end

	local v121, v122, v123 = ipairs(t2.value4:GetPlayers())
	local v124 = nil

	while true do
		local v125

		v123, v125 = v121(v122, v123)

		if not v123 then
			v125 = v124

			break
		end

		if v125 ~= t2.value5 then
			local Name = v125.Name
			local lower = p50.lower
			local pos = Name:lower():find(lower(p50), 1, true)

			if not pos then
				local DisplayName = v125.DisplayName
				local lower2 = DisplayName.lower
				local lower3 = p50.lower

				pos = lower2(DisplayName):find(lower3(p50), 1, true)
			end

			if pos then
				break
			end
		end
	end

	if not v176 then
		t2.value37.Text = "❌ Alvo não encontrado!"
		task.wait(1.5)
		t2.value37.Text = "Executar Teleporte Seguro"

		return
	end

	local Character = t2.value5.Character
	local Character2 = v176.Character

	if Character2 then
		Character2 = Character2:FindFirstChild("HumanoidRootPart")
	end

	local HumanoidRootPart

	if Character then
		HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
	else
		HumanoidRootPart = Character
	end

	if Character then
		Character = Character:FindFirstChildOfClass("Humanoid")
	end

	local v135

	if HumanoidRootPart then
		v135 = Character2 and Character
	else
		v135 = HumanoidRootPart
	end

	if not v135 then
		return
	end

	t2.value37.Text = "🛡️ Bypass Ativo... Indo!"
	t2.value37.BackgroundColor3 = Color3.fromRGB(50, 30, 75)

	local state = Character:GetState()

	Character:ChangeState(Enum.HumanoidStateType.Physics)

	local Position = HumanoidRootPart.Position
	local v138 = Character2.Position + Vector3.new(0, 3, 0)
	local Unit = (v138 - Position).Unit
	local n1 = 45

	while n1 < (v138 - Position).Magnitude and (HumanoidRootPart and Character2) do
		Position = Position + Unit * n1
		HumanoidRootPart.CFrame = CFrame.new(Position, v138)
		HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		t2.value3.Heartbeat:Wait()
	end

	if HumanoidRootPart and Character2 then
		HumanoidRootPart.CFrame = Character2.CFrame * CFrame.new(0, 3, 0)
		HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end

	Character:ChangeState(state)
	t2.value37.Text = "✅ Chegou com Segurança!"
	t2.value37.BackgroundColor3 = Color3.fromRGB(30, 130, 60)
	task.wait(1.5)
	t2.value37.Text = "Executar Teleporte Seguro"
	t2.value37.BackgroundColor3 = Color3.fromRGB(85, 20, 140)
end

t2.value37.MouseButton1Click:Connect(function()
	t2.value38(t2.value36.Text)
end)

local Misc = t2.value30.Misc

t2.value39 = Instance.new("TextLabel", Misc)
t2.value39.Size = UDim2.new(1, -10, 0, 25)
t2.value39.BackgroundTransparency = 1
t2.value39.Text = "FPS: --"
t2.value39.Font = Enum.Font.SpecialElite
t2.value39.TextSize = 13
t2.value39.TextColor3 = Color3.fromRGB(190, 160, 235)
t2.value39.TextXAlignment = Enum.TextXAlignment.Left
t3:CreateToggle(Misc, "Anti Staff Avançado", true, function(p51)
	t2.value7.AntiStaff = p51
end)
t3:CreateToggle(Misc, "Tela Esticada (Stretched)", false, function(p52)
	t2.value7.StretchedScreen = p52

	if p52 then
		t2.value6.FieldOfView = 110
	else
		t2.value6.FieldOfView = 70
	end
end)
task.spawn(function()
	while true do
		repeat
			task.wait(0.5)
		until t2.value7.AutoRevive

		local function v142()
			local Character = t2.value5.Character

			if Character then
				Character = Character:FindFirstChildOfClass("Humanoid")
			end

			if Character then
				Character = Character.Health <= 0
			end

			if not Character then
				return
			end

			pcall(function()
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local OrpheusShared = ReplicatedStorage:FindFirstChild("OrpheusShared")

				if OrpheusShared then
					OrpheusShared = ReplicatedStorage.OrpheusShared:FindFirstChild("Death")
				end

				if OrpheusShared then
					OrpheusShared = OrpheusShared:FindFirstChild("Action")
				end

				local isRemoteEvent

				if OrpheusShared then
					isRemoteEvent = OrpheusShared:IsA("RemoteEvent")
				else
					isRemoteEvent = OrpheusShared
				end

				if not isRemoteEvent then
					return
				end

				OrpheusShared:FireServer("Action1")
			end)
			task.wait(4)
		end

		pcall(v142)
	end
end)
t2.value3.Stepped:Connect(function()
	if not t2.value7.Noclip then
		return
	end

	local Character = t2.value5.Character

	if not Character then
		return
	end

	for _, child in ipairs(Character:GetChildren()) do
		local isBasePart = child:IsA("BasePart")

		if isBasePart then
			isBasePart = child.CanCollide
		end

		if isBasePart then
			child.CanCollide = false
		end
	end
end)
t2.value3.Heartbeat:Connect(function()
	pcall(function()
		local Character = t2.value5.Character
		local HumanoidRootPart

		if Character then
			HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
		else
			HumanoidRootPart = Character
		end

		if Character then
			Character = Character:FindFirstChildOfClass("Humanoid")
		end

		if not (HumanoidRootPart and Character) then
			return
		end

		if t2.value7.Fly then
			local MoveDirection = Character.MoveDirection
			local vector3 = Vector3.new(0, 0, 0)

			if MoveDirection.Magnitude > 0 then
			elseif vector3.Magnitude > 0 then
				HumanoidRootPart.AssemblyLinearVelocity = vector3 * t2.value7.FlySpeed

				return
			else
				HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

				return
			end

			local Unit = Vector3.new(t2.value6.CFrame.LookVector.X, 0, t2.value6.CFrame.LookVector.Z).Unit

			vector3 = (Vector3.new(MoveDirection.X, 0, MoveDirection.Z) + Vector3.new(0, t2.value6.CFrame.LookVector.Y * MoveDirection:Dot(Unit), 0)).Unit

			if vector3.Magnitude > 0 then
				HumanoidRootPart.AssemblyLinearVelocity = vector3 * t2.value7.FlySpeed

				return
			else
				HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

				return
			end
		else
			local v156 = t2.value7.WalkSpeed > 16

			if v156 then
				v156 = Character.MoveDirection.Magnitude > 0

				if v156 then
					v156 = not t2.value7.AutoGari
				end
			end

			if not v156 then
				return
			end

			local Y = HumanoidRootPart.AssemblyLinearVelocity.Y
			local MoveDirection = Character.MoveDirection

			HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(MoveDirection.X * t2.value7.WalkSpeed, Y, MoveDirection.Z * t2.value7.WalkSpeed)
		end
	end)
end)

local function v159()
	local Character = t2.value5.Character or t2.value5.CharacterAdded:Wait()
	local Head = Character:WaitForChild("Head", 10)

	if not Head or Head:FindFirstChild("DivineLocalTags") then
		return
	end

	local BillboardGui = Instance.new("BillboardGui", Head)

	BillboardGui.Name = "DivineLocalTags"
	BillboardGui.Adornee = Head
	BillboardGui.Size = UDim2.new(0, 200, 0, 50)
	BillboardGui.StudsOffset = Vector3.new(0, 3.5, 0)
	BillboardGui.AlwaysOnTop = true

	local TextLabel10 = Instance.new("TextLabel", BillboardGui)

	TextLabel10.Size = UDim2.new(1, 0, 0.5, 0)
	TextLabel10.BackgroundTransparency = 1
	TextLabel10.Text = t2.value5.DisplayName
	TextLabel10.Font = Enum.Font.SpecialElite
	TextLabel10.TextSize = 14
	TextLabel10.TextStrokeTransparency = 0.2
	TextLabel10.Visible = false

	local TextLabel11 = Instance.new("TextLabel", BillboardGui)

	TextLabel11.Size = UDim2.new(1, 0, 0.5, 0)
	TextLabel11.Position = UDim2.new(0, 0, 0.5, 0)
	TextLabel11.BackgroundTransparency = 1
	TextLabel11.Text = "✨ DIVINE HUB ✨"
	TextLabel11.Font = Enum.Font.SpecialElite
	TextLabel11.TextSize = 13
	TextLabel11.TextStrokeTransparency = 0.2
	TextLabel11.Visible = false

	local connection = nil

	connection = t2.value3.RenderStepped:Connect(function()
		if Character and (Character.Parent and (Head and BillboardGui.Parent)) then
			local v166 = t2.value10(11)

			TextLabel10.Visible = t2.value7.LocalColoredName
			TextLabel10.TextColor3 = v166
			TextLabel11.Visible = t2.value7.LocalDivineTag
			TextLabel11.TextColor3 = v166
		else
			connection:Disconnect()
		end
	end)
end

t2.value5.CharacterAdded:Connect(v159)

if t2.value5.Character then
	task.spawn(v159)
end

function t2.value40()
	local FovRadius = t2.value7.FovRadius
	local vector2 = Vector2.new(t2.value6.ViewportSize.X / 2, t2.value6.ViewportSize.Y / 2)
	local ipairs_ = ipairs
	local value42 = t2.value4
	local v171 = nil

	for _, player in ipairs_(value42.GetPlayers(value42)) do
		local v174 = player ~= t2.value5

		if v174 then
			v174 = player.Character

			if v174 then
				v174 = player.Character:FindFirstChild("HumanoidRootPart")

				if v174 then
					v174 = player.Character:FindFirstChildOfClass("Humanoid")
				end
			end
		end

		if v174 and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
			if not t2.value8[player.Name:lower()] then
				local Teamcheck = t2.value7.Teamcheck

				if Teamcheck then
					Teamcheck = player.Team == t2.value5.Team
				end

				if not Teamcheck then
					local Head = player.Character:FindFirstChild("Head")

					if Head then
						local v177, v178 = t2.value6:WorldToViewportPoint(Head.Position)

						if v178 then
							local Magnitude = (Vector2.new(v177.X, v177.Y) - vector2).Magnitude

							if Magnitude < FovRadius then
								if t2.value7.Wallcheck then
									local raycastParams = RaycastParams.new()

									raycastParams.FilterDescendantsInstances = { t2.value5.Character, player.Character }
									raycastParams.FilterType = Enum.RaycastFilterType.Exclude

									if not workspace:Raycast(t2.value6.CFrame.Position, Head.Position - t2.value6.CFrame.Position, raycastParams) then
										v171 = player
										FovRadius = Magnitude
									end
								else
									v171 = player
									FovRadius = Magnitude
								end
							end
						end
					end
				end
			end
		end
	end

	return v171
end

t2.value41 = {}
task.spawn(function()
	while true do
		while true do
			task.wait(0.2)

			if not t2.value7.HitboxExpander then
				break
			end

			local function v181()
				local ipairs_ = ipairs
				local value42 = t2.value4

				for _, player in ipairs_(value42.GetPlayers(value42)) do
					local v186 = player ~= t2.value5

					if v186 then
						v186 = player.Character

						if v186 then
							v186 = player.Character:FindFirstChild("HumanoidRootPart")
						end
					end

					if v186 then
						local HumanoidRootPart = player.Character.HumanoidRootPart
						local Name = player.Name
						local SelectionBox = t2.value41[Name]

						if not (SelectionBox and SelectionBox.Parent) then
							SelectionBox = Instance.new("SelectionBox")
							SelectionBox.Name = "VisualBox_" .. Name
							SelectionBox.Parent = t2.value13
							SelectionBox.LineThickness = 0.04
							t2.value41[Name] = SelectionBox
						end

						SelectionBox.Adornee = HumanoidRootPart
						SelectionBox.Color3 = t2.value10(t2.value7.HitboxColorIndex)
					end
				end
			end

			pcall(v181)
		end

		for k, v in pairs(t2.value41) do
			if v then
				v:Destroy()
			end

			t2.value41[k] = nil
		end
	end
end)
task.spawn(function()
	while true do
		while true do
			task.wait(1.5)

			if not t2.value7.CarEsp then
				break
			end

			local function v192()
				local ipairs_ = ipairs
				local workspace_ = workspace

				for _, descendant in ipairs_(workspace_.GetDescendants(workspace_)) do
					local isVehicleSeat = descendant:IsA("VehicleSeat")

					if not isVehicleSeat then
						isVehicleSeat = descendant:IsA("Seat")

						if isVehicleSeat then
							isVehicleSeat = descendant.Name:lower():find("drive")
						end
					end

					if isVehicleSeat then
						local value14 = t2.value14
						local GetDebugId = descendant.GetDebugId
						local BillboardGui = value14.FindFirstChild(value14, "CarTag_" .. GetDebugId(descendant))

						if not BillboardGui then
							BillboardGui = Instance.new("BillboardGui", t2.value14)
							BillboardGui.Name = "CarTag_" .. descendant:GetDebugId()
							BillboardGui.Adornee = descendant
							BillboardGui.Size = UDim2.new(0, 140, 0, 35)
							BillboardGui.StudsOffset = Vector3.new(0, 3, 0)
							BillboardGui.AlwaysOnTop = true

							local TextLabel10 = Instance.new("TextLabel", BillboardGui)

							TextLabel10.Size = UDim2.new(1, 0, 1, 0)
							TextLabel10.BackgroundTransparency = 1
							TextLabel10.Font = Enum.Font.SpecialElite
							TextLabel10.TextSize = 11
							TextLabel10.TextStrokeTransparency = 0.2
						end

						local Occupant = descendant.Occupant

						if Occupant then
							Occupant = descendant.Occupant:IsA("Humanoid")
						end

						if Occupant then
							BillboardGui.TextLabel.Text = "Esp car\n[Mão Cheia]"
							BillboardGui.TextLabel.TextColor3 = Color3.fromRGB(255, 235, 0)
						else
							BillboardGui.TextLabel.Text = "Esp car\n[Mão Limpa]"
							BillboardGui.TextLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
						end
					end
				end
			end

			pcall(v192)
		end

		t2.value14:ClearAllChildren()
	end
end)

local function v203(player)
	if player == t2.value5 then
		return
	end

	local function v204()
		local Character = player.Character or player.CharacterAdded:Wait()
		local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart", 10)
		local Head = Character:WaitForChild("Head", 10)
		local Humanoid = Character:WaitForChild("Humanoid", 10)

		if not (HumanoidRootPart and (Head and Humanoid)) then
			return
		end

		if t2.value13:FindFirstChild(player.Name) then
			t2.value13[player.Name]:Destroy()
		end

		local Folder = Instance.new("Folder", t2.value13)

		Folder.Name = player.Name

		local Highlight = Instance.new("Highlight", Folder)

		Highlight.Adornee = Character
		Highlight.FillColor = Color3.fromRGB(140, 45, 255)
		Highlight.FillTransparency = 0.65
		Highlight.OutlineColor = Color3.fromRGB(230, 190, 255)
		Highlight.OutlineTransparency = 0.1

		local BillboardGui = Instance.new("BillboardGui", Folder)

		BillboardGui.Adornee = Head
		BillboardGui.Size = UDim2.new(0, 200, 0, 60)
		BillboardGui.StudsOffset = Vector3.new(0, 3, 0)
		BillboardGui.AlwaysOnTop = true

		local TextLabel10 = Instance.new("TextLabel", BillboardGui)

		TextLabel10.Size = UDim2.new(1, 0, 1, 0)
		TextLabel10.BackgroundTransparency = 1
		TextLabel10.Font = Enum.Font.SpecialElite
		TextLabel10.TextSize = 11
		TextLabel10.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel10.TextStrokeTransparency = 0.15

		local t5 = {}

		for i = 1, 4 do
			local Frame4 = Instance.new("Frame", t2.value15)

			Frame4.BackgroundColor3 = Color3.fromRGB(180, 100, 255)
			Frame4.BorderSizePixel = 0
			Frame4.Visible = false
			t5[i] = Frame4
		end

		local Frame4 = Instance.new("Frame", t2.value15)

		Frame4.BackgroundColor3 = Color3.fromRGB(200, 80, 255)
		Frame4.BorderSizePixel = 0
		Frame4.Visible = false

		local v217 = nil
		local RenderStepped = t2.value3.RenderStepped

		v217 = RenderStepped.Connect(RenderStepped, function()
			if not (Character and (Character.Parent and (HumanoidRootPart and (Humanoid and Folder.Parent)))) then
				v217:Disconnect()

				for _, v in ipairs(t5) do
					v:Destroy()
				end

				Frame4:Destroy()

				return
			end

			Highlight.Enabled = t2.value7.EspGlow
			BillboardGui.Enabled = t2.value7.EspName or t2.value7.EspInfo

			local Character2 = t2.value5.Character

			if Character2 then
				Character2 = t2.value5.Character:FindFirstChild("HumanoidRootPart")
			end

			if Character2 then
				local Magnitude = (Character2.Position - HumanoidRootPart.Position).Magnitude

				Character2 = math.floor(Magnitude)
			end

			local v223 = Character2 or 0

			if BillboardGui.Enabled then
				local text = ""

				if t2.value7.EspName then
					text = text .. player.DisplayName .. "\n"
				end

				if t2.value7.EspInfo then
					local Health = Humanoid.Health

					text = text .. "❤️ " .. math.floor(Health) .. "% | 📍 " .. v223 .. "m"
				end

				TextLabel10.Text = text
			end

			local v226, EspTracers = t2.value6:WorldToViewportPoint(HumanoidRootPart.Position)
			local EspBox

			if EspTracers then
				EspBox = t2.value7.EspBox
			else
				EspBox = EspTracers
			end

			if EspBox then
				local v229 = t2.value6:WorldToViewportPoint(Head.Position + Vector3.new(0, 2, 0)).Y - t2.value6:WorldToViewportPoint(HumanoidRootPart.Position - Vector3.new(0, 3, 0)).Y
				local v230 = v229 / 1.5

				t5[1].Position = UDim2.new(0, v226.X - v230 / 2, 0, v226.Y - v229 / 2)
				t5[1].Size = UDim2.new(0, v230, 0, 2)
				t5[2].Position = UDim2.new(0, v226.X - v230 / 2, 0, v226.Y + v229 / 2)
				t5[2].Size = UDim2.new(0, v230, 0, 2)
				t5[3].Position = UDim2.new(0, v226.X - v230 / 2, 0, v226.Y - v229 / 2)
				t5[3].Size = UDim2.new(0, 2, 0, v229)
				t5[4].Position = UDim2.new(0, v226.X + v230 / 2, 0, v226.Y - v229 / 2)
				t5[4].Size = UDim2.new(0, 2, 0, v229)

				for _, v in ipairs(t5) do
					v.Visible = true
				end
			else
				for _, v in ipairs(t5) do
					v.Visible = false
				end
			end

			if not EspTracers then
				if EspTracers then
					Frame4.Position = UDim2.new(0, v226.X, 0, v226.Y)
					Frame4.Size = UDim2.new(0, 2, 0, t2.value6.ViewportSize.Y - v226.Y)
					Frame4.Visible = true
				else
					Frame4.Visible = false
				end

				return
			end

			EspTracers = t2.value7.EspTracers

			if EspTracers then
				Frame4.Position = UDim2.new(0, v226.X, 0, v226.Y)
				Frame4.Size = UDim2.new(0, 2, 0, t2.value6.ViewportSize.Y - v226.Y)
				Frame4.Visible = true
			else
				Frame4.Visible = false
			end
		end)
	end

	player.CharacterAdded:Connect(v204)

	if not player.Character then
		return
	end

	task.spawn(v204)
end

for _, player in ipairs(t2.value4:GetPlayers()) do
	v203(player)
end

t2.value4.PlayerAdded:Connect(v203)

local RenderStepped = t2.value3.RenderStepped

RenderStepped.Connect(RenderStepped, function()
	local v238 = t2.value40()

	if t2.value7.ShowFov then
		local v239 = t2.value7.FovRadius * 2

		t2.value16.Size = UDim2.new(0, v239, 0, v239)
		t2.value16.Visible = true

		local value17 = t2.value17
		local s1 = "Color"
		local color3

		if v238 then
			color3 = Color3.fromRGB(0, 255, 0)
		else
			color3 = v238
		end

		if not color3 then
			local v243

			if t2.value7.FovColorIndex == 11 then
				v243 = t2.value10(11)
			else
				v243 = false
			end

			color3 = v243 or Color3.fromRGB(255, 0, 0)
		end

		value17[s1] = color3
	else
		t2.value16.Visible = false
	end

	local Aimbot = t2.value7.Aimbot

	if Aimbot then
		if v238 then
			Aimbot = v238.Character

			if Aimbot then
				Aimbot = v238.Character:FindFirstChild("Head")
			end
		else
			Aimbot = v238
		end
	end

	if Aimbot then
		local Position = v238.Character.Head.Position
		local cFrame = CFrame.new(t2.value6.CFrame.Position, Position)

		t2.value6.CFrame = t2.value6.CFrame:Lerp(cFrame, t2.value7.AimbotSmoothness)
	end

	if not t2.value7.Spinbot then
		return
	end

	local function v247()
		local Character = t2.value5.Character

		if Character then
			Character = t2.value5.Character:FindFirstChild("HumanoidRootPart")
		end

		if not Character then
			return
		end

		local CFrame_ = Character.CFrame
		local cFrame = CFrame.Angles
		local SpinSpeed = t2.value7.SpinSpeed

		Character.CFrame = CFrame_ * cFrame(0, math.rad(SpinSpeed), 0)
	end

	pcall(v247)
end)
task.spawn(function()
	local function v252()
		local OrpheusShared = game:GetService("ReplicatedStorage"):WaitForChild("OrpheusShared", 15)

		if not OrpheusShared then
			return
		end

		local GunSys = OrpheusShared:WaitForChild("GunSys", 10)

		if GunSys then
			GunSys = OrpheusShared.GunSys:WaitForChild("Framework", 10)
		end

		if not GunSys then
			return
		end

		local WeaponRaycastController = GunSys:WaitForChild("WeaponRaycastController", 10)

		if not WeaponRaycastController then
			return
		end

		local module = require(WeaponRaycastController)
		local clonefunction_ = clonefunction

		if clonefunction_ then
			clonefunction_ = clonefunction(module.PerformRaycast)
		end

		local PerformRaycast = clonefunction_ or module.PerformRaycast

		local function v259(p53, p54, p55)
			if not t2.value7.SilentAim then
				return PerformRaycast(p53, p54, p55)
			end

			local Character = t2.value5.Character

			if not Character then
				return PerformRaycast(p53, p54, p55)
			end

			local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

			if not HumanoidRootPart then
				return PerformRaycast(p53, p54, p55)
			end

			local v262, v263, v264 = pairs(t2.value4:GetPlayers())
			local huge = math.huge
			local v266 = nil

			while true do
				local v267

				v264, v267 = v262(v263, v264)

				if v264 then
				elseif v266 then
					local Spread = p53.Config.Spread
					local Position = v266.Position
					local Unit = (HumanoidRootPart.Position - v266.Position).Unit
					local cFrame = CFrame.new(t2.value6.Focus.Position, t2.value6.CFrame.LookVector * 500)
					local cFrame2 = CFrame.Angles
					local v273 = -Spread + math.random() * (Spread * 2)
					local v274 = math.rad(v273)
					local v275 = -Spread + math.random() * (Spread * 2)

					return v266, Position, Unit, (cFrame * cFrame2(v274, math.rad(v275), 0)).LookVector
				else
					return PerformRaycast(p53, p54, p55)
				end

				local Head, Magnitude

				if v267 == t2.value5 or t2.value8[v267.Name:lower()] then
					Head = v266
					Magnitude = huge
				else
					local Teamcheck = t2.value7.Teamcheck

					if Teamcheck then
						Teamcheck = v267.Team == t2.value5.Team
					end

					if Teamcheck or not v267.Character then
						Head = v266
						Magnitude = huge
					else
						Head = v267.Character:FindFirstChild("Head")

						local Humanoid = v267.Character:FindFirstChildOfClass("Humanoid")

						if Head then
							if Humanoid then
								Humanoid = Humanoid.Health > 0
							end
						else
							Humanoid = Head
						end

						if Humanoid then
							if t2.value7.Wallcheck then
								local raycastParams = RaycastParams.new()

								raycastParams.FilterDescendantsInstances = { Character, v267.Character }
								raycastParams.FilterType = Enum.RaycastFilterType.Exclude

								if workspace:Raycast(t2.value6.CFrame.Position, Head.Position - t2.value6.CFrame.Position, raycastParams) then
									Head = v266
									Magnitude = huge
								else
									Magnitude = (Head.Position - HumanoidRootPart.Position).Magnitude

									if Magnitude >= huge then
										Head = v266
										Magnitude = huge
									end
								end
							else
								Magnitude = (Head.Position - HumanoidRootPart.Position).Magnitude

								if Magnitude >= huge then
									Head = v266
									Magnitude = huge
								end
							end
						else
							Head = v266
							Magnitude = huge
						end
					end
				end

				v266 = Head
				huge = Magnitude

				continue
			end
		end

		module.PerformRaycast = newcclosure(v259)
	end

	local _ = pcall(v252)
end)
task.spawn(function()
	local n2 = 1
	local tween = nil

	while true do
		task.wait(0.1)

		local AutoGari = t2.value7.AutoGari

		if AutoGari then
			AutoGari = t2.value7.TweenSpeed > 0
		end

		if AutoGari then
			local function v286()
				local Character = t2.value5.Character

				if Character then
					Character = t2.value5.Character:FindFirstChild("HumanoidRootPart")
				end

				if not Character then
					return
				end

				local v288 = t2.value12[n2]
				local Magnitude = (Character.Position - v288).Magnitude

				if Magnitude < 4 then
					local Parent, isBasePart, isModel, Position

					if not tween then
						v342 = ipairs
						v343 = workspace

						for _, descendant in v342(v343.GetDescendants(v343)) do
							if descendant:IsA("ProximityPrompt") then
								Parent = descendant.Parent

								if Parent then
									isBasePart = Parent:IsA("BasePart") or Parent:IsA("Model")
								else
									isBasePart = Parent
								end

								if isBasePart then
									isModel = Parent:IsA("Model")

									if isModel then
										isModel = Parent:GetPivot().Position
									end

									Position = isModel or Parent.Position

									if (Character.Position - Position).Magnitude <= 12 then
										fireproximityprompt(descendant)
									end
								end
							end
						end

						task.wait(3.1)
						n2 = n2 + 1

						if n2 > #t2.value12 then
							n2 = 1

							return
						else
							return
						end
					end

					tween:Cancel()
					tween = nil

					local ipairs_ = ipairs
					local workspace_ = workspace

					for _, descendant in ipairs_(workspace_.GetDescendants(workspace_)) do
						if descendant:IsA("ProximityPrompt") then
							Parent = descendant.Parent

							if Parent then
								isBasePart = Parent:IsA("BasePart") or Parent:IsA("Model")
							else
								isBasePart = Parent
							end

							if isBasePart then
								isModel = Parent:IsA("Model")

								if isModel then
									isModel = Parent:GetPivot().Position
								end

								Position = isModel or Parent.Position

								if (Character.Position - Position).Magnitude <= 12 then
									fireproximityprompt(descendant)
								end
							end
						end
					end

					task.wait(3.1)
					n2 = n2 + 1

					if n2 > #t2.value12 then
						n2 = 1

						return
					else
						return
					end
				end

				local v300 = Magnitude / t2.value7.TweenSpeed

				tween = t2.value1:Create(Character, TweenInfo.new(v300, Enum.EasingStyle.Linear), {
					CFrame = CFrame.new(v288)
				})
				tween:Play()

				local u301 = false
				local connection = tween.Completed:Connect(function()
					u301 = true
				end)

				while true do
					local v303 = not u301

					if v303 then
						v303 = t2.value7.AutoGari
					end

					if not v303 then
						break
					end

					task.wait(0.05)
				end

				if not connection then
					return
				end

				connection:Disconnect()
			end

			pcall(v286)
		elseif tween then
			tween:Cancel()
			tween = nil
		end
	end
end)
task.spawn(function()
	local n3 = 0
	local v305 = os.clock() + 1

	t2.value3.RenderStepped:Connect(function()
		n3 = n3 + 1

		local now = os.clock()

		if not (v305 <= now) then
			return
		end

		if t2.value39 then
			local v307 = n3

			t2.value39.Text = "FPS: " .. tostring(v307)
		end

		local _ = now + 1
	end)
end)
print("[Divine Hub]: Injetado com sucesso! Sistema inteligente de Bypass CFrame ativado.")
