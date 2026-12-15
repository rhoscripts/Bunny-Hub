-- Bunny Hub | Maintenance | by rhoscripts

-- Config (edit here)
local CONFIG = {
	Title = "Bunny Hub",
	Subtitle = "Maintenance", 
	Tagline = "", 

	Heading = "Under Maintenance",
	Message = "Bunny Hub is being updated and is temporarily unavailable. Please check back soon.",
	ETA = "", 

	Links = {
		Discord = "https://discord.gg/2UF2gw3evv",
	},

	Options = {
		Blur = true,
		SoundEffects = true,
	},

	Callbacks = {
		OnClose = nil, 
	},
}

local Icons = {
	Logo = "rbxassetid://107875599349186",
	Discord = "rbxassetid://114788168661244", 
	Check = "rbxassetid://136296156172488",
	Warning = "rbxassetid://75597866114292", 
	Wrench = "rbxassetid://107243045415689", 
	Clock = "rbxassetid://79423344465925", 
}

local Sounds = {
	Open = "rbxassetid://135244211779631",
	Close = "rbxassetid://8968249849",
	Click = "rbxassetid://127366656618533",
	Notify = "rbxassetid://104000340117740",
}

-- Services / environment
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local genv = _G
pcall(function()
	if getgenv then
		genv = getgenv()
	end
end)

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- Palette
local P = {
	Glass = Color3.fromRGB(22, 22, 32),
	Panel = Color3.fromRGB(28, 28, 40),
	PanelSoft = Color3.fromRGB(36, 36, 52),
	Text = Color3.fromRGB(245, 245, 250),
	TextDim = Color3.fromRGB(160, 160, 180),
	TextMute = Color3.fromRGB(110, 110, 130),
	Accent = Color3.fromRGB(139, 92, 246),
	AccentSoft = Color3.fromRGB(167, 139, 250),
	Success = Color3.fromRGB(52, 211, 153),
	Warning = Color3.fromRGB(251, 191, 36),
	Amber = Color3.fromRGB(245, 185, 60),
	AmberSoft = Color3.fromRGB(252, 211, 120),
	White = Color3.fromRGB(255, 255, 255),
}

-- Helpers
local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(parent, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return new("UIStroke", { Color = color, Thickness = thickness, Transparency = transparency }, parent)
end

local function tw(obj, props, t, style, dir)
	local info = TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local tween = TweenService:Create(obj, info, props)
	tween:Play()
	return tween
end

local function copyText(text)
	local fn = setclipboard or toclipboard
	if not fn then
		return false
	end
	return (pcall(fn, text))
end

local function PlaySFX(kind, volume)
	if not CONFIG.Options.SoundEffects or not Sounds[kind] then
		return
	end
	pcall(function()
		local s = new("Sound", { SoundId = Sounds[kind], Volume = volume or 0.35 })
		s.Parent = LocalPlayer:FindFirstChild("PlayerGui") or workspace
		s:Play()
		task.delay(3, function()
			s:Destroy()
		end)
	end)
end

local function parentGui(gui)
	pcall(function()
		gui.DisplayOrder = 1002
	end)
	local hidden
	pcall(function()
		hidden = (gethui and gethui()) or (get_hidden_gui and get_hidden_gui())
	end)
	if hidden then
		gui.Parent = hidden
		return
	end
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(gui)
		end
	end)
	local ok = pcall(function()
		gui.Parent = CoreGui
	end)
	if not ok then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end

-- UI bootstrap
local Maintenance = {}
local destroyed = false
local connections = {}

if genv.BunnyMaintenance and genv.BunnyMaintenance.Destroy then
	pcall(genv.BunnyMaintenance.Destroy)
end
genv.BunnyMaintenance = Maintenance

task.spawn(function()
	local list = {}
	for _, id in pairs(Icons) do
		table.insert(list, id)
	end
	pcall(function()
		ContentProvider:PreloadAsync(list)
	end)
end)

local Gui = new("ScreenGui", {
	Name = "BunnyMaintenance",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
})
parentGui(Gui)

local Blur
if CONFIG.Options.Blur then
	Blur = new("BlurEffect", { Name = "BunnyMaintenanceBlur", Size = 0 }, Lighting)
end

local function shellWidth()
	if IsMobile then
		local cam = workspace.CurrentCamera
		local vx = cam and cam.ViewportSize.X or 400
		return math.floor(math.clamp(vx * 0.9, 290, 360))
	end
	return 380
end

local Shell = new("CanvasGroup", {
	Name = "Shell",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 14),
	Size = UDim2.fromOffset(shellWidth(), 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = P.Glass,
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	GroupTransparency = 1,
}, Gui)
corner(Shell, 22)
stroke(Shell, P.White, 1.2, 0.88)
new("UIPadding", {
	PaddingTop = UDim.new(0, 16),
	PaddingBottom = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16),
	PaddingRight = UDim.new(0, 16),
}, Shell)
new("UIListLayout", {
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, Shell)

-- Header
local Header = new("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 }, Shell)

local Logo = new("ImageLabel", {
	Size = UDim2.fromOffset(34, 34),
	Position = UDim2.fromOffset(0, 1),
	BackgroundColor3 = P.Accent,
	BackgroundTransparency = 0.15,
	Image = Icons.Logo,
	ScaleType = Enum.ScaleType.Fit,
}, Header)
corner(Logo, 10)

new("TextLabel", {
	Size = UDim2.new(1, -90, 0, 18),
	Position = UDim2.fromOffset(44, 2),
	BackgroundTransparency = 1,
	Text = string.upper(CONFIG.Title),
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = P.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

new("TextLabel", {
	Size = UDim2.new(1, -90, 0, 14),
	Position = UDim2.fromOffset(44, 20),
	BackgroundTransparency = 1,
	Text = CONFIG.Subtitle,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = P.TextMute,
	TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local CloseBtn = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 0, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = P.Panel,
	BackgroundTransparency = 0.25,
	Text = "",
	AutoButtonColor = false,
}, Header)
corner(CloseBtn, 9)

-- Drawn 'X' icon
local cross1 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 12, 0, 2),
	BackgroundColor3 = P.TextDim,
	BorderSizePixel = 0,
	Rotation = 45,
}, CloseBtn)
corner(cross1, 2)

local cross2 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 12, 0, 2),
	BackgroundColor3 = P.TextDim,
	BorderSizePixel = 0,
	Rotation = -45,
}, CloseBtn)
corner(cross2, 2)

CloseBtn.MouseEnter:Connect(function()
	if not IsMobile then
		tw(CloseBtn, { BackgroundTransparency = 0.05 }, 0.15)
	end
end)
CloseBtn.MouseLeave:Connect(function()
	tw(CloseBtn, { BackgroundTransparency = 0.25 }, 0.15)
end)

-- Hero (wrench badge + pulsing halo)
local Hero = new("Frame", { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1 }, Shell)

local Pulse = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(60, 60),
	BackgroundTransparency = 1,
	ZIndex = 0,
}, Hero)
corner(Pulse, 30)
local pulseStroke = stroke(Pulse, P.AmberSoft, 1.5, 0.55)

local Badge = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(60, 60),
	BackgroundColor3 = P.Amber,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 1,
}, Hero)
corner(Badge, 30)
stroke(Badge, P.Amber, 1.4, 0.55)
new("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(28, 28),
	BackgroundTransparency = 1,
	Image = Icons.Wrench,
	ImageColor3 = P.Amber,
	ScaleType = Enum.ScaleType.Fit,
}, Badge)

task.spawn(function()
	while not destroyed and Pulse.Parent do
		pcall(function()
			Pulse.Size = UDim2.fromOffset(60, 60)
			pulseStroke.Transparency = 0.55
			tw(Pulse, { Size = UDim2.fromOffset(82, 82) }, 1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(pulseStroke, { Transparency = 1 }, 1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end)
		task.wait(2.0)
	end
end)

new("TextLabel", {
	LayoutOrder = 3,
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Text = CONFIG.Heading,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = P.Text,
}, Shell)

new("TextLabel", {
	LayoutOrder = 4,
	Size = UDim2.new(1, -8, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = CONFIG.Message,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = P.TextDim,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, Shell)

-- ETA chip
local ETARow = new("Frame", { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, Shell)
ETARow.Visible = (CONFIG.ETA ~= nil and CONFIG.ETA ~= "")
local ETAChip = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 28),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = P.PanelSoft,
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
}, ETARow)
corner(ETAChip, 14)
stroke(ETAChip, P.White, 1, 0.9)
new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14) }, ETAChip)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 7),
}, ETAChip)
new("ImageLabel", {
	LayoutOrder = 1,
	Size = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1,
	Image = Icons.Clock,
	ImageColor3 = P.TextDim,
	ScaleType = Enum.ScaleType.Fit,
}, ETAChip)
new("TextLabel", {
	LayoutOrder = 2,
	Size = UDim2.fromOffset(0, 18),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	Text = "ETA  " .. tostring(CONFIG.ETA or ""),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = P.TextDim,
}, ETAChip)

-- Status row
local StatusRow = new("Frame", {
	LayoutOrder = 6,
	Size = UDim2.new(1, 0, 0, 18),
	BackgroundTransparency = 1,
	Visible = false,
}, Shell)
local StatusIcon = new("ImageLabel", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 2, 0.5, 0),
	Size = UDim2.fromOffset(16, 16),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, StatusRow)
local StatusLabel = new("TextLabel", {
	Size = UDim2.new(1, -4, 1, 0),
	Position = UDim2.fromOffset(2, 0),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.GothamMedium,
	TextSize = 12,
	TextColor3 = P.TextMute,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, StatusRow)

local function setStatus(kind, text)
	if destroyed then
		return
	end
	local color, icon = P.TextMute, nil
	if kind == "success" then
		color, icon = P.Success, Icons.Check
	elseif kind == "warning" then
		color, icon = P.Warning, Icons.Warning
	end
	StatusRow.Visible = true
	StatusLabel.Text = text or ""
	StatusLabel.TextColor3 = color
	StatusLabel.TextXAlignment = icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
	StatusLabel.Position = UDim2.fromOffset(icon and 24 or 2, 0)
	StatusLabel.Size = UDim2.new(1, icon and -26 or -4, 1, 0)
	StatusIcon.Visible = icon ~= nil
	if icon then
		StatusIcon.Image = icon
		StatusIcon.ImageColor3 = color
	end
	StatusLabel.TextTransparency = 1
	tw(StatusLabel, { TextTransparency = 0 }, 0.2)
end

-- Buttons
local function makeButton(o)
	local btn = new("TextButton", {
		LayoutOrder = o.order,
		Size = o.size,
		BackgroundColor3 = o.bg,
		BackgroundTransparency = o.bgT or 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
	}, Shell)
	corner(btn, o.radius or 12)
	if o.stroke then
		stroke(btn, P.White, 1, 0.9)
	end
	
	-- Perfected Centering Frame
	local row = new("Frame", { 
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1, 
		ZIndex = 1 
	}, btn)
	
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}, row)
	
	if o.icon then
		new("ImageLabel", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Image = o.icon,
			ImageColor3 = o.iconColor or P.White,
			ScaleType = Enum.ScaleType.Fit,
		}, row)
	end
	new("TextLabel", {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = o.text,
		Font = Enum.Font.GothamBold,
		TextSize = o.textSize or 13,
		TextColor3 = o.textColor or P.White,
	}, row)
	
	btn.MouseEnter:Connect(function()
		if not IsMobile then
			tw(btn, { BackgroundColor3 = o.hover or o.bg, BackgroundTransparency = o.hoverT or (o.bgT or 0) }, 0.15)
		end
	end)
	btn.MouseLeave:Connect(function()
		tw(btn, { BackgroundColor3 = o.bg, BackgroundTransparency = o.bgT or 0 }, 0.15)
	end)
	return btn
end

local DiscordBtn = makeButton({
	order = 7,
	size = UDim2.new(1, 0, 0, 42),
	bg = P.Accent,
	hover = P.AccentSoft,
	text = "Join Discord",
	textSize = 14,
	icon = Icons.Discord,
})

local btnScale = new("UIScale", { Scale = 1 }, DiscordBtn)

-- Shimmer sweep
local shimmer = new("Frame", {
	Size = UDim2.new(0, 34, 1, 0),
	Position = UDim2.new(0, -80, 0, 0),
	BackgroundColor3 = P.White,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 5,
	Rotation = 18,
}, DiscordBtn)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, shimmer)

task.spawn(function()
	task.wait(1.5)
	while not destroyed and DiscordBtn.Parent do
		pcall(function()
			shimmer.Position = UDim2.new(0, -80, 0, 0)
		end)
		local ok, tween = pcall(tw, shimmer, { Position = UDim2.new(1, 80, 0, 0) }, 1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		if ok and tween then
			pcall(function()
				tween.Completed:Wait()
			end)
		else
			task.wait(1.4)
		end
		task.wait(3.5)
	end
end)

if CONFIG.Tagline ~= "" then
	new("TextLabel", {
		LayoutOrder = 8,
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = CONFIG.Tagline,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = P.TextMute,
	}, Shell)
end

-- Lifecycle
local function teardown(animated)
	if destroyed then
		return
	end
	destroyed = true
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	local function finish()
		pcall(function()
			Gui:Destroy()
		end)
		if Blur then
			pcall(function()
				Blur:Destroy()
			end)
		end
		if genv.BunnyMaintenance == Maintenance then
			genv.BunnyMaintenance = nil
		end
	end
	if animated and Shell.Parent then
		tw(Shell, { GroupTransparency = 1, Position = Shell.Position + UDim2.fromOffset(0, 10) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if Blur then
			tw(Blur, { Size = 0 }, 0.3)
		end
		task.delay(0.35, finish)
	else
		finish()
	end
end
Maintenance.Destroy = function()
	teardown(false)
end
Maintenance.Config = CONFIG

local function closeByUser()
	PlaySFX("Close", 0.3)
	teardown(true)
	if CONFIG.Callbacks.OnClose then
		pcall(CONFIG.Callbacks.OnClose)
	end
end
CloseBtn.MouseButton1Click:Connect(closeByUser)

DiscordBtn.MouseButton1Click:Connect(function()
	PlaySFX("Click", 0.25)
	-- Non-yielding bounce
	btnScale.Scale = 0.96
	task.delay(0.08, function()
		if not destroyed and btnScale.Parent then
			tw(btnScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	if copyText(CONFIG.Links.Discord) then
		setStatus("success", "Discord invite copied.")
	else
		setStatus("idle", CONFIG.Links.Discord)
	end
end)

-- Drag by header
do
	local dragging, startPos, startShell
	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			startShell = Shell.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	connections[#connections + 1] = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startPos
			Shell.Position = UDim2.new(startShell.X.Scale, startShell.X.Offset + d.X, startShell.Y.Scale, startShell.Y.Offset + d.Y)
		end
	end)
end

-- Launch
PlaySFX("Open", 0.4)
tw(Shell, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
if Blur then
	tw(Blur, { Size = 18 }, 0.4)
end

return Maintenance
