--========================================================
-- CREEPER HUB UI LIBRARY v2.8 | FREE & KEYLESS
-- Standalone Modular Control Panel Library
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local ContentProvider = game:GetService("ContentProvider")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CreeperHub = {}

-- Separate Icon Keyword Registry (use keywords like "Home", "Settings", "Combat" or custom URLs)
CreeperHub.Icons = {
	Creeper  = "rbxthumb://type=Asset&id=129577312920218&w=150&h=150",
	Combat   = "rbxthumb://type=Asset&id=106261096887604&w=150&h=150",
	Settings = "rbxthumb://type=Asset&id=115070751643411&w=150&h=150",
	Home     = "rbxthumb://type=Asset&id=82169681704864&w=150&h=150",
	Visuals  = "rbxthumb://type=Asset&id=125470611914082&w=150&h=150",
	Player   = "rbxthumb://type=Asset&id=111889253520306&w=150&h=150",
 Egg      = "rbxthumb://type=Asset&id=138680189887279&w=150&h=150",
}

local function resolveIcon(iconKeyOrUrl)
	if not iconKeyOrUrl or iconKeyOrUrl == "" then
		return ""
	end
	if CreeperHub.Icons[iconKeyOrUrl] then
		return CreeperHub.Icons[iconKeyOrUrl]
	end
	return tostring(iconKeyOrUrl)
end

local CONFIG = {
	WindowWidth = 516,
	WindowHeight = 342,
	SidebarWidth = 136,
	HeaderHeight = 54,
	FooterHeight = 20,
	StudTexture = "rbxassetid://6927295847",
	Font = Enum.Font.Arcade,
}

local Theme = {
	BG = Color3.fromRGB(11, 12, 14),
	Panel = Color3.fromRGB(17, 19, 22),
	Card = Color3.fromRGB(25, 27, 31),
	CardAlt = Color3.fromRGB(34, 37, 42),
	Section = Color3.fromRGB(38, 41, 47),
	TabIdle = Color3.fromRGB(22, 24, 28),
	TabActive = Color3.fromRGB(64, 68, 76),
	White = Color3.fromRGB(246, 247, 250),
	Silver = Color3.fromRGB(182, 188, 196),
	Muted = Color3.fromRGB(118, 124, 134),
	Stroke = Color3.fromRGB(0, 0, 0),
	StrokeMid = Color3.fromRGB(64, 68, 76),
	CubeOff = Color3.fromRGB(42, 45, 51),
	CubeOn = Color3.fromRGB(232, 236, 242),
	KnobOff = Color3.fromRGB(122, 128, 138),
	KnobOn = Color3.fromRGB(20, 22, 26),
	Ok = Color3.fromRGB(215, 225, 235),
	Err = Color3.fromRGB(95, 99, 106),
}

local function addCorner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = obj
	return c
end

local function addStroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Stroke
	s.Thickness = thickness or 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function addStuds(parent, transparency, tileSize)
	local img = Instance.new("ImageLabel")
	img.Name = "StudOverlay"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Position = UDim2.fromScale(0, 0)
	img.Image = CONFIG.StudTexture
	img.ImageTransparency = transparency or 0.90
	img.ImageColor3 = Theme.Silver
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = UDim2.fromOffset(tileSize or 20, tileSize or 20)
	img.ZIndex = parent.ZIndex
	img.Parent = parent

	local parentCorner = parent:FindFirstChildOfClass("UICorner")
	if parentCorner then
		addCorner(img, parentCorner.CornerRadius.Offset)
	end
	return img
end

local function makeLabel(parent, text, size, pos, textSize, color, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.Text = text
	l.Font = CONFIG.Font
	l.TextSize = textSize or 14
	l.TextColor3 = color or Theme.White
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.ZIndex = parent.ZIndex + 2
	l.Parent = parent
	return l
end

local function bindIconFallback(imgObj, fallbackLabel, assetUrl)
	local hasIcon = (assetUrl ~= nil and assetUrl ~= "")
	imgObj.Image = assetUrl or ""
	imgObj.Visible = hasIcon
	if fallbackLabel then
		fallbackLabel.Visible = not hasIcon
	end

	if hasIcon then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ imgObj })
			end)
			if imgObj.Parent and not imgObj.IsLoaded then
				imgObj.Visible = false
				if fallbackLabel and fallbackLabel.Parent then
					fallbackLabel.Visible = true
				end
			end
		end)
	end
end

local function tween(obj, props, duration)
	local t = TweenService:Create(obj, TweenInfo.new(duration or 0.14, Enum.EasingStyle.Quad), props)
	t:Play()
	return t
end

local function styleTextBox(tb, placeholder, textSize)
	tb.BackgroundColor3 = Theme.BG
	tb.PlaceholderText = placeholder or "ENTER VALUE..."
	tb.PlaceholderColor3 = Theme.Muted
	tb.Text = ""
	tb.ClearTextOnFocus = false
	tb.ClipsDescendants = true
	tb.TextWrapped = false
	tb.TextTruncate = Enum.TextTruncate.AtEnd
	tb.Font = CONFIG.Font
	tb.TextSize = textSize or 12
	tb.TextColor3 = Theme.White
	tb.TextXAlignment = Enum.TextXAlignment.Left

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = tb

	tb.FocusLost:Connect(function()
		tb.CursorPosition = 1
	end)
end

local function attachDrag(target, handle)
	local attached = false
	pcall(function()
		local detector = Instance.new("UIDragDetector")
		detector.Parent = target
		attached = true
	end)
	if attached then return end

	local dragging = false
	local dragStart, startPos
	local dragHandle = handle or target

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

--========================================================
-- WINDOW CREATION
--========================================================
function CreeperHub:CreateWindow(opts)
	opts = opts or {}
	local windowTitle = opts.Title or "CREEPER HUB"
	local windowSubtitle = opts.Subtitle or "Free & Keyless"
	local logoIcon = resolveIcon(opts.Logo or "Creeper")
	local footerLeft = opts.FooterLeft or "CREEPER HUB  |  FREE & KEYLESS"
	local footerRight = opts.FooterRight or "v2.8.0"

	local existing = PlayerGui:FindFirstChild("CreeperHubStudUI")
	if existing then existing:Destroy() end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "CreeperHubStudUI"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.DisplayOrder = 200
	ScreenGui.Parent = PlayerGui

	local Main = Instance.new("Frame")
	Main.Name = "MainWindow"
	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.Size = UDim2.fromOffset(CONFIG.WindowWidth, CONFIG.WindowHeight)
	Main.Position = UDim2.fromScale(0.5, 0.5)
	Main.BackgroundColor3 = Theme.BG
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = true
	Main.ZIndex = 2
	Main.Parent = ScreenGui
	addCorner(Main, 10)
	addStroke(Main, Theme.Stroke, 3)
	addStuds(Main, 0.95, 26)

	local UIScale = Instance.new("UIScale")
	UIScale.Parent = Main
	local function refreshScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local sx = (vp.X - 12) / CONFIG.WindowWidth
		local sy = (vp.Y - 12) / CONFIG.WindowHeight
		UIScale.Scale = math.clamp(math.min(sx, sy, 1), 0.55, 1)
	end
	refreshScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)
	end

	-- Header
	local Header = Instance.new("Frame")
	Header.Name = "Header"
	Header.Size = UDim2.new(1, -16, 0, CONFIG.HeaderHeight)
	Header.Position = UDim2.fromOffset(8, 8)
	Header.BackgroundColor3 = Theme.Panel
	Header.BorderSizePixel = 0
	Header.ZIndex = 4
	Header.Parent = Main
	addCorner(Header, 7)
	addStroke(Header, Theme.Stroke, 2)
	addStuds(Header, 0.92, 20)

	local Logo = Instance.new("Frame")
	Logo.Size = UDim2.fromOffset(36, 36)
	Logo.Position = UDim2.fromOffset(9, 9)
	Logo.BackgroundColor3 = Theme.CardAlt
	Logo.BorderSizePixel = 0
	Logo.ZIndex = 6
	Logo.Parent = Header
	addCorner(Logo, 5)
	addStroke(Logo, Theme.Silver, 1.5)

	local LogoImg = Instance.new("ImageLabel")
	LogoImg.Size = UDim2.fromScale(1, 1)
	LogoImg.BackgroundTransparency = 1
	LogoImg.ScaleType = Enum.ScaleType.Fit
	LogoImg.ZIndex = 7
	LogoImg.Parent = Logo
	addCorner(LogoImg, 5)

	local LogoFallback = makeLabel(Logo, "C", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 1), 18, Theme.White, Enum.TextXAlignment.Center)
	bindIconFallback(LogoImg, LogoFallback, logoIcon)

	makeLabel(Header, windowTitle, UDim2.fromOffset(200, 26), UDim2.fromOffset(54, 5), 22, Theme.White)
	makeLabel(Header, windowSubtitle, UDim2.fromOffset(200, 15), UDim2.fromOffset(55, 31), 11, Theme.Silver)

	local StatsBox = Instance.new("Frame")
	StatsBox.Size = UDim2.fromOffset(104, 26)
	StatsBox.Position = UDim2.new(1, -196, 0.5, -13)
	StatsBox.BackgroundColor3 = Theme.Card
	StatsBox.BorderSizePixel = 0
	StatsBox.ZIndex = 6
	StatsBox.Parent = Header
	addCorner(StatsBox, 5)
	addStroke(StatsBox, Theme.StrokeMid, 1.3)
	local StatsText = makeLabel(StatsBox, "60 FPS | 0ms", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 1), 11, Theme.Silver, Enum.TextXAlignment.Center)

	local function makeHeaderBtn(name, offsetX, text)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = UDim2.fromOffset(34, 34)
		b.Position = UDim2.new(1, offsetX, 0.5, -17)
		b.BackgroundColor3 = Theme.CardAlt
		b.Text = text
		b.Font = CONFIG.Font
		b.TextSize = 20
		b.TextColor3 = Theme.White
		b.AutoButtonColor = false
		b.ZIndex = 8
		b.Parent = Header
		addCorner(b, 5)
		addStroke(b, Theme.StrokeMid, 1.6)
		return b
	end

	local MinBtn = makeHeaderBtn("MinimizeBtn", -80, "-")
	local CloseBtn = makeHeaderBtn("CloseBtn", -41, "X")

	-- Body Geometry
	local BodyTop = CONFIG.HeaderHeight + 14
	local BodyHeight = CONFIG.WindowHeight - BodyTop - CONFIG.FooterHeight - 16
	local GapBetweenSections = 12
	local ContentX = 8 + CONFIG.SidebarWidth + GapBetweenSections
	local ContentWidth = CONFIG.WindowWidth - ContentX - 8

	-- Sidebar
	local Sidebar = Instance.new("ScrollingFrame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.fromOffset(CONFIG.SidebarWidth, BodyHeight)
	Sidebar.Position = UDim2.fromOffset(8, BodyTop)
	Sidebar.BackgroundColor3 = Theme.Panel
	Sidebar.BorderSizePixel = 0
	Sidebar.ScrollBarThickness = 4
	Sidebar.ScrollBarImageColor3 = Theme.Silver
	Sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
	Sidebar.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	Sidebar.ClipsDescendants = true
	Sidebar.ZIndex = 4
	Sidebar.Parent = Main
	addCorner(Sidebar, 8)
	addStroke(Sidebar, Theme.Stroke, 2)

	local SidebarPad = Instance.new("UIPadding")
	SidebarPad.PaddingTop = UDim.new(0, 7)
	SidebarPad.PaddingBottom = UDim.new(0, 14)
	SidebarPad.PaddingLeft = UDim.new(0, 7)
	SidebarPad.PaddingRight = UDim.new(0, 7)
	SidebarPad.Parent = Sidebar

	local SidebarLayout = Instance.new("UIListLayout")
	SidebarLayout.FillDirection = Enum.FillDirection.Vertical
	SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	SidebarLayout.Padding = UDim.new(0, 6)
	SidebarLayout.Parent = Sidebar

	local function syncSidebarCanvas()
		local contentHeight = SidebarLayout.AbsoluteContentSize.Y + SidebarPad.PaddingTop.Offset + SidebarPad.PaddingBottom.Offset
		Sidebar.CanvasSize = UDim2.fromOffset(0, math.max(contentHeight, BodyHeight + 1))
	end
	SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncSidebarCanvas)

	-- Content Frame
	local Content = Instance.new("Frame")
	Content.Name = "Content"
	Content.Size = UDim2.fromOffset(ContentWidth, BodyHeight)
	Content.Position = UDim2.fromOffset(ContentX, BodyTop)
	Content.BackgroundColor3 = Theme.Panel
	Content.BorderSizePixel = 0
	Content.ClipsDescendants = true
	Content.ZIndex = 4
	Content.Parent = Main
	addCorner(Content, 8)
	addStroke(Content, Theme.Stroke, 2)
	addStuds(Content, 0.95, 24)

	-- Footer
	local Footer = Instance.new("Frame")
	Footer.Size = UDim2.new(1, -16, 0, CONFIG.FooterHeight)
	Footer.Position = UDim2.new(0, 8, 1, -24)
	Footer.BackgroundTransparency = 1
	Footer.ZIndex = 5
	Footer.Parent = Main

	makeLabel(Footer, footerLeft, UDim2.new(0.75, 0, 1, 0), UDim2.fromOffset(0, 0), 11, Theme.Silver)
	makeLabel(Footer, footerRight, UDim2.new(0.25, 0, 1, 0), UDim2.new(0.75, 0, 0, 0), 11, Theme.Silver, Enum.TextXAlignment.Right)

	-- Minimized Control Panel
	local ControlPanel = Instance.new("Frame")
	ControlPanel.Name = "MinimizedControlPanel"
	ControlPanel.AnchorPoint = Vector2.new(0, 0.5)
	ControlPanel.Size = UDim2.fromOffset(296, 78)
	ControlPanel.Position = UDim2.new(0, 16, 0.5, 0)
	ControlPanel.BackgroundColor3 = Theme.Panel
	ControlPanel.BorderSizePixel = 0
	ControlPanel.ClipsDescendants = true
	ControlPanel.Visible = false
	ControlPanel.ZIndex = 30
	ControlPanel.Parent = ScreenGui
	addCorner(ControlPanel, 9)
	addStroke(ControlPanel, Theme.Stroke, 2.5)
	addStuds(ControlPanel, 0.92, 18)

	local AvatarFrame = Instance.new("Frame")
	AvatarFrame.Size = UDim2.fromOffset(56, 56)
	AvatarFrame.Position = UDim2.fromOffset(10, 11)
	AvatarFrame.BackgroundColor3 = Theme.CardAlt
	AvatarFrame.BorderSizePixel = 0
	AvatarFrame.ZIndex = 32
	AvatarFrame.Parent = ControlPanel
	addCorner(AvatarFrame, 7)
	addStroke(AvatarFrame, Theme.Silver, 1.5)

	local AvatarImg = Instance.new("ImageLabel")
	AvatarImg.Size = UDim2.fromScale(1, 1)
	AvatarImg.BackgroundTransparency = 1
	AvatarImg.Image = ""
	AvatarImg.ZIndex = 33
	AvatarImg.Parent = AvatarFrame
	addCorner(AvatarImg, 7)

	local DisplayNameLbl = makeLabel(ControlPanel, Player.DisplayName, UDim2.fromOffset(172, 18), UDim2.fromOffset(74, 9), 14, Theme.White)
	DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local UserNameLbl = makeLabel(ControlPanel, "@" .. Player.Name, UDim2.fromOffset(172, 14), UDim2.fromOffset(74, 26), 11, Theme.Silver)
	UserNameLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local GameNameLbl = makeLabel(ControlPanel, "Loading Game...", UDim2.fromOffset(172, 14), UDim2.fromOffset(74, 41), 11, Theme.Silver)
	GameNameLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local PanelFpsLbl = makeLabel(ControlPanel, "60 FPS", UDim2.fromOffset(140, 14), UDim2.fromOffset(74, 56), 11, Theme.White)

	local MaximizeBtn = Instance.new("TextButton")
	MaximizeBtn.Name = "MaximizeBtn"
	MaximizeBtn.Size = UDim2.fromOffset(32, 32)
	MaximizeBtn.Position = UDim2.new(1, -42, 0.5, -16)
	MaximizeBtn.BackgroundColor3 = Theme.CardAlt
	MaximizeBtn.Text = "[ ]"
	MaximizeBtn.Font = CONFIG.Font
	MaximizeBtn.TextSize = 13
	MaximizeBtn.TextColor3 = Theme.White
	MaximizeBtn.AutoButtonColor = false
	MaximizeBtn.ZIndex = 35
	MaximizeBtn.Parent = ControlPanel
	addCorner(MaximizeBtn, 6)
	addStroke(MaximizeBtn, Theme.White, 1.5)

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and content and AvatarImg.Parent then
			AvatarImg.Image = content
		end
	end)

	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		if ok and info and info.Name and GameNameLbl.Parent then
			GameNameLbl.Text = tostring(info.Name)
		elseif GameNameLbl.Parent then
			GameNameLbl.Text = "Place " .. tostring(game.PlaceId)
		end
	end)

	attachDrag(Main, Header)
	attachDrag(ControlPanel, ControlPanel)

	local frames, elapsed = 0, 0
	local statsConn = RunService.RenderStepped:Connect(function(dt)
		frames += 1
		elapsed += dt
		if elapsed >= 0.6 then
			local fps = math.floor(frames / elapsed + 0.5)
			local ping = 0
			pcall(function()
				ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
			end)
			StatsText.Text = string.format("%d FPS | %dms", fps, ping)
			PanelFpsLbl.Text = string.format("%d FPS", fps)
			frames, elapsed = 0, 0
		end
	end)

	local keybindRegistry = {}
	local inputConn = UIS.InputBegan:Connect(function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		for _, entry in ipairs(keybindRegistry) do
			if entry.isListening() then
				entry.setListening(false)
				entry.setKey(input.KeyCode)
				return
			end
		end
		if not processed then
			for _, entry in ipairs(keybindRegistry) do
				if input.KeyCode == entry.getKey() and entry.fire then
					entry.fire(input.KeyCode)
				end
			end
		end
	end)

	MinBtn.Activated:Connect(function()
		Main.Visible = false
		ControlPanel.Visible = true
	end)

	MaximizeBtn.Activated:Connect(function()
		ControlPanel.Visible = false
		Main.Visible = true
	end)

	local cleanupCallbacks = {}
	local function destroy()
		for _, fn in ipairs(cleanupCallbacks) do
			pcall(fn)
		end
		if statsConn then statsConn:Disconnect() end
		if inputConn then inputConn:Disconnect() end
		ScreenGui:Destroy()
	end
	CloseBtn.Activated:Connect(destroy)

	local TabData = {}
	local tabCount = 0

	local Window = {}

	function Window:OnClose(fn)
		if type(fn) == "function" then
			table.insert(cleanupCallbacks, fn)
		end
	end

	function Window:SelectTab(name)
		for tabName, data in pairs(TabData) do
			local active = (tabName == name)
			data.Page.Visible = active
			tween(data.Button, { BackgroundColor3 = active and Theme.TabActive or Theme.TabIdle })
			tween(data.Stroke, { Color = active and Theme.White or Theme.StrokeMid, Thickness = active and 2.4 or 1.5 })
			data.IconLabel.TextColor3 = active and Theme.White or Theme.Silver
			data.TitleLabel.TextColor3 = active and Theme.White or Theme.Silver
		end
	end

	function Window:Destroy()
		destroy()
	end

	-- Component attachment helper (usable on Tab pages or nested Expandable frames)
	local function attachBuilders(containerObj, targetParent)
		local function createCard(parent, height)
			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -4, 0, height)
			card.BackgroundColor3 = Theme.Card
			card.BorderSizePixel = 0
			card.ZIndex = 7
			card.Parent = parent
			addCorner(card, 6)
			addStroke(card, Theme.StrokeMid, 1.5)
			return card
		end

		function containerObj:CreateCustomCard(height)
			return createCard(targetParent, height or 140)
		end

		function containerObj:CreateSection(title)
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, -4, 0, 30)
			bar.BackgroundColor3 = Theme.Section
			bar.BorderSizePixel = 0
			bar.ZIndex = 7
			bar.Parent = targetParent
			addCorner(bar, 5)
			addStroke(bar, Theme.StrokeMid, 1.3)
			makeLabel(bar, ">>  " .. string.upper(title), UDim2.new(1, -12, 1, 0), UDim2.fromOffset(10, 1), 13, Theme.White)
			return bar
		end

		function containerObj:CreateDivider(text)
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -4, 0, 20)
			row.BackgroundTransparency = 1
			row.ZIndex = 7
			row.Parent = targetParent

			local line = Instance.new("Frame")
			line.Size = UDim2.new(1, 0, 0, 2)
			line.Position = UDim2.new(0, 0, 0.5, -1)
			line.BackgroundColor3 = Theme.StrokeMid
			line.BorderSizePixel = 0
			line.ZIndex = 7
			line.Parent = row

			if text and text ~= "" then
				local pill = Instance.new("Frame")
				pill.AutomaticSize = Enum.AutomaticSize.X
				pill.Size = UDim2.fromOffset(0, 18)
				pill.Position = UDim2.fromOffset(10, 1)
				pill.BackgroundColor3 = Theme.Panel
				pill.BorderSizePixel = 0
				pill.ZIndex = 8
				pill.Parent = row
				addCorner(pill, 4)
				local pPad = Instance.new("UIPadding")
				pPad.PaddingLeft = UDim.new(0, 6)
				pPad.PaddingRight = UDim.new(0, 6)
				pPad.Parent = pill
				local lbl = makeLabel(pill, string.upper(text), UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 11, Theme.Silver)
				lbl.AutomaticSize = Enum.AutomaticSize.X
			end
			return row
		end

		function containerObj:CreateLabel(title, desc)
			local h = desc and 52 or 34
			local card = createCard(targetParent, h)
			makeLabel(card, string.upper(title), UDim2.new(1, -16, 0, 20), UDim2.fromOffset(11, 5), 13, Theme.White)
			if desc then
				makeLabel(card, desc, UDim2.new(1, -16, 0, 18), UDim2.fromOffset(11, 26), 11, Theme.Silver)
			end
			return card
		end

		function containerObj:CreateToggle(labelText, defaultState, callback)
			local state = defaultState == true
			local card = createCard(targetParent, 42)
			makeLabel(card, labelText, UDim2.new(1, -106, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)
			local status = makeLabel(card, state and "ON" or "OFF", UDim2.fromOffset(36, 42), UDim2.new(1, -100, 0, 0), 12, state and Theme.White or Theme.Muted, Enum.TextXAlignment.Right)

			local track = Instance.new("Frame")
			track.Size = UDim2.fromOffset(48, 24)
			track.Position = UDim2.new(1, -56, 0.5, -12)
			track.BackgroundColor3 = state and Theme.CubeOn or Theme.CubeOff
			track.BorderSizePixel = 0
			track.ZIndex = 8
			track.Parent = card
			addCorner(track, 5)
			addStroke(track, Theme.Stroke, 1.5)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(16, 16)
			knob.Position = state and UDim2.fromOffset(28, 4) or UDim2.fromOffset(4, 4)
			knob.BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff
			knob.BorderSizePixel = 0
			knob.ZIndex = 9
			knob.Parent = track
			addCorner(knob, 4)
			addStroke(knob, Theme.Stroke, 1.2)

			local hit = Instance.new("TextButton")
			hit.Size = UDim2.fromScale(1, 1)
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.ZIndex = 12
			hit.Parent = card

			local function setState(v, fireCallback)
				state = (v == true)
				status.Text = state and "ON" or "OFF"
				status.TextColor3 = state and Theme.White or Theme.Muted
				tween(track, { BackgroundColor3 = state and Theme.CubeOn or Theme.CubeOff })
				tween(knob, {
					Position = state and UDim2.fromOffset(28, 4) or UDim2.fromOffset(4, 4),
					BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff,
				})
				if fireCallback and callback then callback(state) end
			end

			hit.Activated:Connect(function()
				setState(not state, true)
			end)

			return {
				Set = function(_, v) setState(v, true) end,
				Get = function() return state end,
			}
		end

		function containerObj:CreateButton(labelText, badgeText, callback)
			local card = createCard(targetParent, 42)
			makeLabel(card, labelText, UDim2.new(1, -102, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)

			local badge = Instance.new("Frame")
			badge.Size = UDim2.fromOffset(74, 24)
			badge.Position = UDim2.new(1, -82, 0.5, -12)
			badge.BackgroundColor3 = Theme.TabIdle
			badge.BorderSizePixel = 0
			badge.ZIndex = 8
			badge.Parent = card
			addCorner(badge, 5)
			addStroke(badge, Theme.Silver, 1.2)
			makeLabel(badge, badgeText or "RUN", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 1), 12, Theme.White, Enum.TextXAlignment.Center)

			local hit = Instance.new("TextButton")
			hit.Size = UDim2.fromScale(1, 1)
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.ZIndex = 12
			hit.Parent = card

			hit.Activated:Connect(function()
				tween(badge, { BackgroundColor3 = Theme.TabActive }, 0.08)
				task.delay(0.14, function()
					if badge.Parent then tween(badge, { BackgroundColor3 = Theme.TabIdle }) end
				end)
				if callback then callback() end
			end)
			return card
		end

		function containerObj:CreateActionButton(labelText, opts, callback)
			-- Allow calling as CreateActionButton("Text", callback)
			if type(opts) == "function" then
				callback = opts
				opts = {}
			end
			opts = opts or {}

			local isPrimary = opts.Style == "primary" -- "primary" (light) or default (dark stud)
			local isDisabled = opts.Disabled == true
			local iconUrl = resolveIcon(opts.Icon)

			local btn = Instance.new("TextButton")
			btn.Name = "ActionButton"
			btn.Size = UDim2.new(1, -4, 0, opts.Height or 40)
			btn.BackgroundColor3 = isPrimary and Theme.CubeOn or Theme.CardAlt
			btn.BorderSizePixel = 0
			btn.Text = ""
			btn.AutoButtonColor = false
			btn.ClipsDescendants = true
			btn.ZIndex = 7
			btn.Parent = targetParent
			addCorner(btn, 6)

			local idleStrokeColor = isPrimary and Theme.Stroke or Theme.Silver
			local stroke = addStroke(btn, isDisabled and Theme.StrokeMid or idleStrokeColor, isPrimary and 2 or 1.5)
			local studs = addStuds(btn, isPrimary and 0.94 or 0.90, 18)
			studs.ImageColor3 = isPrimary and Theme.KnobOn or Theme.Silver

			local hasIcon = (iconUrl ~= "")
			if hasIcon then
				local iconImg = Instance.new("ImageLabel")
				iconImg.Size = UDim2.fromOffset(20, 20)
				iconImg.Position = UDim2.new(0, 12, 0.5, -10)
				iconImg.BackgroundTransparency = 1
				iconImg.ScaleType = Enum.ScaleType.Fit
				iconImg.ImageColor3 = isPrimary and Theme.KnobOn or Theme.White
				iconImg.ZIndex = 9
				iconImg.Parent = btn
				bindIconFallback(iconImg, nil, iconUrl)
			end

			local textColor = isPrimary and Theme.KnobOn or Theme.White
			local lbl = makeLabel(
				btn,
				string.upper(labelText or "BUTTON"),
				UDim2.new(1, hasIcon and -44 or -20, 1, 0),
				UDim2.fromOffset(hasIcon and 38 or 10, 1),
				13,
				isDisabled and Theme.Muted or textColor,
				Enum.TextXAlignment.Center
			)

			local function refreshVisual(hover)
				if isDisabled then
					btn.BackgroundColor3 = Theme.TabIdle
					stroke.Color = Theme.StrokeMid
					lbl.TextColor3 = Theme.Muted
					return
				end
				if isPrimary then
					tween(btn, { BackgroundColor3 = hover and Theme.White or Theme.CubeOn }, 0.1)
					tween(stroke, { Color = Theme.Stroke }, 0.1)
				else
					tween(btn, { BackgroundColor3 = hover and Theme.TabActive or Theme.CardAlt }, 0.1)
					tween(stroke, { Color = hover and Theme.White or Theme.Silver }, 0.1)
				end
				lbl.TextColor3 = textColor
			end

			btn.MouseEnter:Connect(function() refreshVisual(true) end)
			btn.MouseLeave:Connect(function() refreshVisual(false) end)

			btn.Activated:Connect(function()
				if isDisabled then return end
				tween(btn, { BackgroundColor3 = isPrimary and Theme.Silver or Theme.TabIdle }, 0.06)
				task.delay(0.12, function()
					if btn.Parent then refreshVisual(false) end
				end)
				if callback then callback() end
			end)

			return {
				Button = btn,
				SetText = function(_, newText)
					lbl.Text = string.upper(tostring(newText))
				end,
				SetDisabled = function(_, state)
					isDisabled = (state == true)
					refreshVisual(false)
				end,
			}
		end

		function containerObj:CreateButtonGroup(buttons)
			-- buttons = { { Text = "START", Style = "primary", Callback = fn }, { Text = "STOP", Callback = fn } }
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -4, 0, 38)
			row.BackgroundTransparency = 1
			row.ZIndex = 7
			row.Parent = targetParent

			local layout = Instance.new("UIListLayout")
			layout.FillDirection = Enum.FillDirection.Horizontal
			layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			layout.Padding = UDim.new(0, 6)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = row

			local count = math.max(#buttons, 1)
			local refs = {}

			for i, info in ipairs(buttons) do
				local isPrimary = info.Style == "primary"
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1 / count, -math.floor((6 * (count - 1)) / count), 1, 0)
				b.BackgroundColor3 = isPrimary and Theme.CubeOn or Theme.CardAlt
				b.Text = ""
				b.AutoButtonColor = false
				b.LayoutOrder = i
				b.ClipsDescendants = true
				b.ZIndex = 8
				b.Parent = row
				addCorner(b, 6)
				local s = addStroke(b, isPrimary and Theme.Stroke or Theme.Silver, isPrimary and 2 or 1.4)
				local st = addStuds(b, isPrimary and 0.94 or 0.90, 18)
				st.ImageColor3 = isPrimary and Theme.KnobOn or Theme.Silver

				local lbl = makeLabel(
					b,
					string.upper(info.Text or ("BTN " .. i)),
					UDim2.fromScale(1, 1),
					UDim2.fromOffset(0, 1),
					12,
					isPrimary and Theme.KnobOn or Theme.White,
					Enum.TextXAlignment.Center
				)

				b.MouseEnter:Connect(function()
					tween(b, { BackgroundColor3 = isPrimary and Theme.White or Theme.TabActive }, 0.1)
					if not isPrimary then tween(s, { Color = Theme.White }, 0.1) end
				end)
				b.MouseLeave:Connect(function()
					tween(b, { BackgroundColor3 = isPrimary and Theme.CubeOn or Theme.CardAlt }, 0.1)
					if not isPrimary then tween(s, { Color = Theme.Silver }, 0.1) end
				end)
				b.Activated:Connect(function()
					tween(b, { BackgroundColor3 = isPrimary and Theme.Silver or Theme.TabIdle }, 0.06)
					task.delay(0.12, function()
						if b.Parent then
							tween(b, { BackgroundColor3 = isPrimary and Theme.CubeOn or Theme.CardAlt }, 0.12)
						end
					end)
					if info.Callback then info.Callback() end
				end)

				refs[i] = { Button = b, Label = lbl }
			end

			return refs
		end

		function containerObj:CreateSlider(labelText, minVal, maxVal, defaultVal, callback)
			local val = math.clamp(defaultVal or minVal, minVal, maxVal)
			local card = createCard(targetParent, 54)
			makeLabel(card, labelText, UDim2.new(0.65, 0, 0, 22), UDim2.fromOffset(11, 3), 13, Theme.White)
			local valLbl = makeLabel(card, tostring(val), UDim2.new(0.3, -10, 0, 22), UDim2.new(0.7, 0, 0, 3), 12, Theme.Silver, Enum.TextXAlignment.Right)

			local track = Instance.new("Frame")
			track.Size = UDim2.new(1, -26, 0, 11)
			track.Position = UDim2.fromOffset(13, 33)
			track.BackgroundColor3 = Theme.CubeOff
			track.BorderSizePixel = 0
			track.ZIndex = 8
			track.Parent = card
			addCorner(track, 4)
			addStroke(track, Theme.Stroke, 1.2)

			local pct = (val - minVal) / math.max(maxVal - minVal, 1)
			local fill = Instance.new("Frame")
			fill.Size = UDim2.new(pct, 0, 1, 0)
			fill.BackgroundColor3 = Theme.Silver
			fill.BorderSizePixel = 0
			fill.ZIndex = 9
			fill.Parent = track
			addCorner(fill, 4)

			local sliding = false
			local function setFromX(x)
				local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				val = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
				fill.Size = UDim2.new((val - minVal) / math.max(maxVal - minVal, 1), 0, 1, 0)
				valLbl.Text = tostring(val)
				if callback then callback(val) end
			end

			local hit = Instance.new("TextButton")
			hit.Size = UDim2.fromScale(1, 1)
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.ZIndex = 12
			hit.Parent = track

			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					setFromX(input.Position.X)
				end
			end)
			UIS.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					setFromX(input.Position.X)
				end
			end)
			UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end)

			return {
				Set = function(_, newVal)
					val = math.clamp(newVal, minVal, maxVal)
					fill.Size = UDim2.new((val - minVal) / math.max(maxVal - minVal, 1), 0, 1, 0)
					valLbl.Text = tostring(val)
					if callback then callback(val) end
				end,
				Get = function() return val end,
			}
		end

		function containerObj:CreateDropdown(labelText, options, defaultOption, callback)
			local selected = defaultOption or options[1] or "None"
			local open = false
			local closedH, listH = 42, 104
			local openH = closedH + listH + 8

			local card = createCard(targetParent, closedH)
			card.ClipsDescendants = true

			local header = Instance.new("TextButton")
			header.Size = UDim2.new(1, 0, 0, closedH)
			header.BackgroundTransparency = 1; header.Text = ""; header.AutoButtonColor = false; header.ZIndex = 10
			header.Parent = card

			makeLabel(card, labelText, UDim2.new(0.46, 0, 0, closedH), UDim2.fromOffset(11, 1), 13, Theme.White)

			local valueBox = Instance.new("Frame")
			valueBox.Size = UDim2.new(0.5, -12, 0, 26)
			valueBox.Position = UDim2.new(0.5, 0, 0, 8)
			valueBox.BackgroundColor3 = Theme.CardAlt; valueBox.BorderSizePixel = 0; valueBox.ClipsDescendants = true; valueBox.ZIndex = 8
			valueBox.Parent = card
			addCorner(valueBox, 5); addStroke(valueBox, Theme.StrokeMid, 1.3)

			local valueLbl = makeLabel(valueBox, tostring(selected), UDim2.new(1, -24, 1, 0), UDim2.fromOffset(8, 1), 11, Theme.Silver)
			valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
			local arrowLbl = makeLabel(valueBox, "v", UDim2.fromOffset(18, 26), UDim2.new(1, -20, 0, 1), 11, Theme.White, Enum.TextXAlignment.Center)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Size = UDim2.new(1, -16, 0, listH); listFrame.Position = UDim2.fromOffset(8, closedH)
			listFrame.BackgroundColor3 = Theme.TabIdle; listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 4; listFrame.ScrollBarImageColor3 = Theme.Silver
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y; listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
			listFrame.ZIndex = 9; listFrame.Parent = card
			addCorner(listFrame, 5); addStroke(listFrame, Theme.StrokeMid, 1.2)

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 6)
			pad.Parent = listFrame

			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 4); layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = listFrame

			local btns = {}
			local function refresh()
				for opt, info in pairs(btns) do
					local active = (opt == selected)
					info.Button.BackgroundColor3 = active and Theme.TabActive or Theme.Card
					info.Stroke.Color = active and Theme.White or Theme.StrokeMid
					info.Label.TextColor3 = active and Theme.White or Theme.Silver
				end
			end

			local function setOpen(v)
				open = v
				arrowLbl.Text = open and "^" or "v"
				tween(card, { Size = UDim2.new(1, -4, 0, open and openH or closedH) }, 0.15)
			end

			for i, opt in ipairs(options) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = Theme.Card
				b.Text = ""; b.AutoButtonColor = false; b.LayoutOrder = i; b.ZIndex = 10
				b.Parent = listFrame
				addCorner(b, 4)
				local s = addStroke(b, Theme.StrokeMid, 1.2)
				local l = makeLabel(b, tostring(opt), UDim2.new(1, -12, 1, 0), UDim2.fromOffset(8, 1), 12, Theme.Silver)
				btns[opt] = { Button = b, Stroke = s, Label = l }
				b.Activated:Connect(function()
					selected = opt
					valueLbl.Text = tostring(selected)
					refresh()
					setOpen(false)
					if callback then callback(selected) end
				end)
			end

			refresh()
			header.Activated:Connect(function() setOpen(not open) end)
			return { Get = function() return selected end }
		end

		function containerObj:CreateMultiDropdown(labelText, options, defaultSelected, callback)
			local selectedMap = {}
			if type(defaultSelected) == "table" then
				for _, v in ipairs(defaultSelected) do selectedMap[v] = true end
			end
			local open = false
			local closedH, listH, doneH = 42, 104, 26
			local openH = closedH + listH + doneH + 14

			local card = createCard(targetParent, closedH)
			card.ClipsDescendants = true

			local header = Instance.new("TextButton")
			header.Size = UDim2.new(1, 0, 0, closedH)
			header.BackgroundTransparency = 1; header.Text = ""; header.AutoButtonColor = false; header.ZIndex = 10
			header.Parent = card

			makeLabel(card, labelText, UDim2.new(0.46, 0, 0, closedH), UDim2.fromOffset(11, 1), 13, Theme.White)

			local valueBox = Instance.new("Frame")
			valueBox.Size = UDim2.new(0.5, -12, 0, 26); valueBox.Position = UDim2.new(0.5, 0, 0, 8)
			valueBox.BackgroundColor3 = Theme.CardAlt; valueBox.BorderSizePixel = 0; valueBox.ClipsDescendants = true; valueBox.ZIndex = 8
			valueBox.Parent = card
			addCorner(valueBox, 5); addStroke(valueBox, Theme.StrokeMid, 1.3)

			local valueLbl = makeLabel(valueBox, "None", UDim2.new(1, -24, 1, 0), UDim2.fromOffset(8, 1), 11, Theme.Silver)
			valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
			local arrowLbl = makeLabel(valueBox, "v", UDim2.fromOffset(18, 26), UDim2.new(1, -20, 0, 1), 11, Theme.White, Enum.TextXAlignment.Center)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Size = UDim2.new(1, -16, 0, listH); listFrame.Position = UDim2.fromOffset(8, closedH)
			listFrame.BackgroundColor3 = Theme.TabIdle; listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 4; listFrame.ScrollBarImageColor3 = Theme.Silver
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y; listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
			listFrame.ZIndex = 9; listFrame.Parent = card
			addCorner(listFrame, 5); addStroke(listFrame, Theme.StrokeMid, 1.2)

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 6)
			pad.Parent = listFrame

			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 4); layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = listFrame

			local function getSelectedList()
				local out = {}
				for _, opt in ipairs(options) do
					if selectedMap[opt] then table.insert(out, opt) end
				end
				return out
			end

			local function updateSummary()
				local list = getSelectedList()
				if #list == 0 then valueLbl.Text = "None"
				elseif #list <= 2 then valueLbl.Text = table.concat(list, ", ")
				else valueLbl.Text = tostring(#list) .. " Selected" end
			end

			local function setOpen(v)
				open = v
				arrowLbl.Text = open and "^" or "v"
				tween(card, { Size = UDim2.new(1, -4, 0, open and openH or closedH) }, 0.15)
			end

			for i, opt in ipairs(options) do
				local isOn = selectedMap[opt] == true
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = isOn and Theme.TabActive or Theme.Card
				b.Text = ""; b.AutoButtonColor = false; b.LayoutOrder = i; b.ZIndex = 10
				b.Parent = listFrame
				addCorner(b, 4)
				local s = addStroke(b, isOn and Theme.White or Theme.StrokeMid, 1.2)

				local cb = Instance.new("Frame")
				cb.Size = UDim2.fromOffset(15, 15); cb.Position = UDim2.new(0, 7, 0.5, -7)
				cb.BackgroundColor3 = isOn and Theme.CubeOn or Theme.CubeOff; cb.BorderSizePixel = 0; cb.ZIndex = 11
				cb.Parent = b
				addCorner(cb, 3); addStroke(cb, Theme.Stroke, 1.1)

				local mark = makeLabel(cb, isOn and "X" or "", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 10, Theme.KnobOn, Enum.TextXAlignment.Center)
				local l = makeLabel(b, tostring(opt), UDim2.new(1, -32, 1, 0), UDim2.fromOffset(28, 1), 12, isOn and Theme.White or Theme.Silver)

				b.Activated:Connect(function()
					selectedMap[opt] = not selectedMap[opt]
					local active = selectedMap[opt] == true
					b.BackgroundColor3 = active and Theme.TabActive or Theme.Card
					s.Color = active and Theme.White or Theme.StrokeMid
					cb.BackgroundColor3 = active and Theme.CubeOn or Theme.CubeOff
					mark.Text = active and "X" or ""
					l.TextColor3 = active and Theme.White or Theme.Silver
					updateSummary()
					if callback then callback(getSelectedList()) end
				end)
			end

			local doneBtn = Instance.new("TextButton")
			doneBtn.Size = UDim2.new(1, -16, 0, doneH); doneBtn.Position = UDim2.fromOffset(8, closedH + listH + 6)
			doneBtn.BackgroundColor3 = Theme.CubeOn; doneBtn.Text = "DONE"; doneBtn.Font = CONFIG.Font
			doneBtn.TextSize = 12; doneBtn.TextColor3 = Theme.KnobOn; doneBtn.AutoButtonColor = false; doneBtn.ZIndex = 10
			doneBtn.Parent = card
			addCorner(doneBtn, 5); addStroke(doneBtn, Theme.Stroke, 1.4)
			doneBtn.Activated:Connect(function()
				setOpen(false)
				if callback then callback(getSelectedList()) end
			end)

			updateSummary()
			header.Activated:Connect(function() setOpen(not open) end)
			return { Get = getSelectedList }
		end

		function containerObj:CreateSearchDropdown(labelText, options, defaultOption, callback)
			local selected = defaultOption or options[1] or "None"
			local open = false
			local closedH, searchH, listH = 42, 26, 104
			local openH = closedH + searchH + listH + 14

			local card = createCard(targetParent, closedH)
			card.ClipsDescendants = true

			local header = Instance.new("TextButton")
			header.Size = UDim2.new(1, 0, 0, closedH)
			header.BackgroundTransparency = 1; header.Text = ""; header.AutoButtonColor = false; header.ZIndex = 10
			header.Parent = card

			makeLabel(card, labelText, UDim2.new(0.46, 0, 0, closedH), UDim2.fromOffset(11, 1), 13, Theme.White)

			local valueBox = Instance.new("Frame")
			valueBox.Size = UDim2.new(0.5, -12, 0, 26); valueBox.Position = UDim2.new(0.5, 0, 0, 8)
			valueBox.BackgroundColor3 = Theme.CardAlt; valueBox.BorderSizePixel = 0; valueBox.ClipsDescendants = true; valueBox.ZIndex = 8
			valueBox.Parent = card
			addCorner(valueBox, 5); addStroke(valueBox, Theme.StrokeMid, 1.3)

			local valueLbl = makeLabel(valueBox, tostring(selected), UDim2.new(1, -24, 1, 0), UDim2.fromOffset(8, 1), 11, Theme.Silver)
			valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
			local arrowLbl = makeLabel(valueBox, "v", UDim2.fromOffset(18, 26), UDim2.new(1, -20, 0, 1), 11, Theme.White, Enum.TextXAlignment.Center)

			local searchBox = Instance.new("TextBox")
			searchBox.Size = UDim2.new(1, -16, 0, searchH); searchBox.Position = UDim2.fromOffset(8, closedH); searchBox.ZIndex = 10
			searchBox.Parent = card
			styleTextBox(searchBox, "SEARCH...", 12)
			addCorner(searchBox, 5); addStroke(searchBox, Theme.Silver, 1.2)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Size = UDim2.new(1, -16, 0, listH); listFrame.Position = UDim2.fromOffset(8, closedH + searchH + 4)
			listFrame.BackgroundColor3 = Theme.TabIdle; listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 4; listFrame.ScrollBarImageColor3 = Theme.Silver
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y; listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
			listFrame.ZIndex = 9; listFrame.Parent = card
			addCorner(listFrame, 5); addStroke(listFrame, Theme.StrokeMid, 1.2)

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 6)
			pad.Parent = listFrame

			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 4); layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = listFrame

			local rows = {}
			local function applyFilter()
				local q = string.lower(searchBox.Text)
				for _, r in ipairs(rows) do
					local match = (q == "") or (string.find(string.lower(r.Option), q, 1, true) ~= nil)
					r.Button.Visible = match
					local active = (r.Option == selected)
					r.Button.BackgroundColor3 = active and Theme.TabActive or Theme.Card
					r.Stroke.Color = active and Theme.White or Theme.StrokeMid
					r.Label.TextColor3 = active and Theme.White or Theme.Silver
				end
			end

			local function setOpen(v)
				open = v
				arrowLbl.Text = open and "^" or "v"
				if not open then searchBox.Text = ""; applyFilter() end
				tween(card, { Size = UDim2.new(1, -4, 0, open and openH or closedH) }, 0.15)
			end

			for i, opt in ipairs(options) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = Theme.Card
				b.Text = ""; b.AutoButtonColor = false; b.LayoutOrder = i; b.ZIndex = 10
				b.Parent = listFrame
				addCorner(b, 4)
				local s = addStroke(b, Theme.StrokeMid, 1.2)
				local l = makeLabel(b, tostring(opt), UDim2.new(1, -12, 1, 0), UDim2.fromOffset(8, 1), 12, Theme.Silver)
				table.insert(rows, { Option = opt, Button = b, Stroke = s, Label = l })
				b.Activated:Connect(function()
					selected = opt
					valueLbl.Text = tostring(selected)
					setOpen(false)
					if callback then callback(selected) end
				end)
			end

			searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
			applyFilter()
			header.Activated:Connect(function() setOpen(not open) end)
			return { Get = function() return selected end }
		end

		function containerObj:CreateSearchMultiDropdown(labelText, options, defaultSelected, callback)
			local selectedMap = {}
			if type(defaultSelected) == "table" then
				for _, v in ipairs(defaultSelected) do selectedMap[v] = true end
			end
			local open = false
			local closedH, searchH, listH, doneH = 42, 26, 104, 26
			local openH = closedH + searchH + listH + doneH + 20

			local card = createCard(targetParent, closedH)
			card.ClipsDescendants = true

			local header = Instance.new("TextButton")
			header.Size = UDim2.new(1, 0, 0, closedH)
			header.BackgroundTransparency = 1; header.Text = ""; header.AutoButtonColor = false; header.ZIndex = 10
			header.Parent = card

			makeLabel(card, labelText, UDim2.new(0.46, 0, 0, closedH), UDim2.fromOffset(11, 1), 13, Theme.White)

			local valueBox = Instance.new("Frame")
			valueBox.Size = UDim2.new(0.5, -12, 0, 26); valueBox.Position = UDim2.new(0.5, 0, 0, 8)
			valueBox.BackgroundColor3 = Theme.CardAlt; valueBox.BorderSizePixel = 0; valueBox.ClipsDescendants = true; valueBox.ZIndex = 8
			valueBox.Parent = card
			addCorner(valueBox, 5); addStroke(valueBox, Theme.StrokeMid, 1.3)

			local valueLbl = makeLabel(valueBox, "None", UDim2.new(1, -24, 1, 0), UDim2.fromOffset(8, 1), 11, Theme.Silver)
			valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
			local arrowLbl = makeLabel(valueBox, "v", UDim2.fromOffset(18, 26), UDim2.new(1, -20, 0, 1), 11, Theme.White, Enum.TextXAlignment.Center)

			local searchBox = Instance.new("TextBox")
			searchBox.Size = UDim2.new(1, -16, 0, searchH); searchBox.Position = UDim2.fromOffset(8, closedH); searchBox.ZIndex = 10
			searchBox.Parent = card
			styleTextBox(searchBox, "SEARCH...", 12)
			addCorner(searchBox, 5); addStroke(searchBox, Theme.Silver, 1.2)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Size = UDim2.new(1, -16, 0, listH); listFrame.Position = UDim2.fromOffset(8, closedH + searchH + 4)
			listFrame.BackgroundColor3 = Theme.TabIdle; listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 4; listFrame.ScrollBarImageColor3 = Theme.Silver
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y; listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
			listFrame.ZIndex = 9; listFrame.Parent = card
			addCorner(listFrame, 5); addStroke(listFrame, Theme.StrokeMid, 1.2)

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 6)
			pad.Parent = listFrame

			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 4); layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = listFrame

			local function getSelectedList()
				local out = {}
				for _, opt in ipairs(options) do
					if selectedMap[opt] then table.insert(out, opt) end
				end
				return out
			end

			local function updateSummary()
				local list = getSelectedList()
				if #list == 0 then valueLbl.Text = "None"
				elseif #list <= 2 then valueLbl.Text = table.concat(list, ", ")
				else valueLbl.Text = tostring(#list) .. " Selected" end
			end

			local rows = {}
			local function applyFilter()
				local q = string.lower(searchBox.Text)
				for _, r in ipairs(rows) do
					r.Button.Visible = (q == "") or (string.find(string.lower(r.Option), q, 1, true) ~= nil)
				end
			end

			local function setOpen(v)
				open = v
				arrowLbl.Text = open and "^" or "v"
				if not open then searchBox.Text = ""; applyFilter() end
				tween(card, { Size = UDim2.new(1, -4, 0, open and openH or closedH) }, 0.15)
			end

			for i, opt in ipairs(options) do
				local isOn = selectedMap[opt] == true
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = isOn and Theme.TabActive or Theme.Card
				b.Text = ""; b.AutoButtonColor = false; b.LayoutOrder = i; b.ZIndex = 10
				b.Parent = listFrame
				addCorner(b, 4)
				local s = addStroke(b, isOn and Theme.White or Theme.StrokeMid, 1.2)

				local cb = Instance.new("Frame")
				cb.Size = UDim2.fromOffset(15, 15); cb.Position = UDim2.new(0, 7, 0.5, -7)
				cb.BackgroundColor3 = isOn and Theme.CubeOn or Theme.CubeOff; cb.BorderSizePixel = 0; cb.ZIndex = 11
				cb.Parent = b
				addCorner(cb, 3); addStroke(cb, Theme.Stroke, 1.1)

				local mark = makeLabel(cb, isOn and "X" or "", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 10, Theme.KnobOn, Enum.TextXAlignment.Center)
				local l = makeLabel(b, tostring(opt), UDim2.new(1, -32, 1, 0), UDim2.fromOffset(28, 1), 12, isOn and Theme.White or Theme.Silver)

				table.insert(rows, { Option = opt, Button = b })
				b.Activated:Connect(function()
					selectedMap[opt] = not selectedMap[opt]
					local active = selectedMap[opt] == true
					b.BackgroundColor3 = active and Theme.TabActive or Theme.Card
					s.Color = active and Theme.White or Theme.StrokeMid
					cb.BackgroundColor3 = active and Theme.CubeOn or Theme.CubeOff
					mark.Text = active and "X" or ""
					l.TextColor3 = active and Theme.White or Theme.Silver
					updateSummary()
					if callback then callback(getSelectedList()) end
				end)
			end

			local doneBtn = Instance.new("TextButton")
			doneBtn.Size = UDim2.new(1, -16, 0, doneH); doneBtn.Position = UDim2.fromOffset(8, closedH + searchH + listH + 10)
			doneBtn.BackgroundColor3 = Theme.CubeOn; doneBtn.Text = "DONE"; doneBtn.Font = CONFIG.Font
			doneBtn.TextSize = 12; doneBtn.TextColor3 = Theme.KnobOn; doneBtn.AutoButtonColor = false; doneBtn.ZIndex = 10
			doneBtn.Parent = card
			addCorner(doneBtn, 5); addStroke(doneBtn, Theme.Stroke, 1.4)
			doneBtn.Activated:Connect(function()
				setOpen(false)
				if callback then callback(getSelectedList()) end
			end)

			searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
			updateSummary()
			header.Activated:Connect(function() setOpen(not open) end)
			return { Get = getSelectedList }
		end

		function containerObj:CreateKeybind(labelText, defaultKey, callback)
			local currentKey = defaultKey or Enum.KeyCode.F
			local listening = false
			local card = createCard(targetParent, 42)
			makeLabel(card, labelText, UDim2.new(1, -116, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)

			local box = Instance.new("Frame")
			box.Size = UDim2.fromOffset(92, 26); box.Position = UDim2.new(1, -100, 0.5, -13)
			box.BackgroundColor3 = Theme.TabIdle; box.BorderSizePixel = 0; box.ClipsDescendants = true; box.ZIndex = 8
			box.Parent = card
			addCorner(box, 5); addStroke(box, Theme.Silver, 1.2)
			local keyLbl = makeLabel(box, currentKey.Name, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 1), 11, Theme.White, Enum.TextXAlignment.Center)

			local hit = Instance.new("TextButton")
			hit.Size = UDim2.fromScale(1, 1); hit.BackgroundTransparency = 1; hit.Text = ""; hit.ZIndex = 12; hit.Parent = card
			hit.Activated:Connect(function()
				listening = true
				keyLbl.Text = "PRESS"
			end)

			table.insert(keybindRegistry, {
				getKey = function() return currentKey end,
				setKey = function(k) currentKey = k; keyLbl.Text = k.Name end,
				isListening = function() return listening end,
				setListening = function(v) listening = v end,
				fire = callback,
			})
			return card
		end

		function containerObj:CreateColorPicker(labelText, palette, defaultColor, callback)
			local chosen = defaultColor or palette[1]
			local card = createCard(targetParent, 48)
			makeLabel(card, labelText, UDim2.new(0.45, 0, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)

			local preview = Instance.new("Frame")
			preview.Size = UDim2.fromOffset(22, 22); preview.Position = UDim2.new(0.45, 0, 0.5, -11)
			preview.BackgroundColor3 = chosen; preview.BorderSizePixel = 0; preview.ZIndex = 8
			preview.Parent = card
			addCorner(preview, 4); addStroke(preview, Theme.White, 1.4)

			local row = Instance.new("Frame")
			row.Size = UDim2.new(0.52, -32, 0, 24); row.Position = UDim2.new(0.48, 24, 0.5, -12)
			row.BackgroundTransparency = 1; row.ZIndex = 8; row.Parent = card

			local l = Instance.new("UIListLayout"); l.FillDirection = Enum.FillDirection.Horizontal; l.Padding = UDim.new(0, 4); l.Parent = row
			for _, col in ipairs(palette) do
				local sw = Instance.new("TextButton")
				sw.Size = UDim2.fromOffset(22, 22); sw.BackgroundColor3 = col
				sw.Text = ""; sw.AutoButtonColor = false; sw.ZIndex = 9; sw.Parent = row
				addCorner(sw, 4); addStroke(sw, Theme.Stroke, 1.3)
				sw.Activated:Connect(function()
					chosen = col
					preview.BackgroundColor3 = col
					if callback then callback(col) end
				end)
			end
			return { Get = function() return chosen end }
		end

		function containerObj:CreateTextboxButton(placeholder, btnText, callback)
			local card = createCard(targetParent, 44)
			card.ClipsDescendants = true

			local tb = Instance.new("TextBox")
			tb.Size = UDim2.new(1, -104, 0, 28); tb.Position = UDim2.fromOffset(8, 8); tb.ZIndex = 8; tb.Parent = card
			styleTextBox(tb, placeholder, 12)
			addCorner(tb, 5); addStroke(tb, Theme.StrokeMid, 1.2)

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(82, 28); btn.Position = UDim2.new(1, -90, 0.5, -14)
			btn.BackgroundColor3 = Theme.CubeOn; btn.Text = btnText or "APPLY"; btn.Font = CONFIG.Font
			btn.TextSize = 12; btn.TextColor3 = Theme.KnobOn; btn.AutoButtonColor = false; btn.ZIndex = 9
			btn.Parent = card
			addCorner(btn, 5); addStroke(btn, Theme.Stroke, 1.3)
			btn.Activated:Connect(function()
				if callback then callback(tb.Text) end
			end)
			return tb
		end

		function containerObj:CreateProgressBar(labelText, initialPct)
			local pct = math.clamp(initialPct or 0, 0, 1)
			local card = createCard(targetParent, 48)
			makeLabel(card, labelText, UDim2.new(0.7, 0, 0, 20), UDim2.fromOffset(11, 3), 13, Theme.White)
			local pctLbl = makeLabel(card, tostring(math.floor(pct * 100)) .. "%", UDim2.new(0.3, -12, 0, 20), UDim2.new(0.7, 0, 0, 3), 12, Theme.Silver, Enum.TextXAlignment.Right)

			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, -22, 0, 12); bar.Position = UDim2.fromOffset(11, 28)
			bar.BackgroundColor3 = Theme.CubeOff; bar.BorderSizePixel = 0; bar.ZIndex = 8
			bar.Parent = card
			addCorner(bar, 4); addStroke(bar, Theme.Stroke, 1.2)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new(pct, 0, 1, 0); fill.BackgroundColor3 = Theme.White; fill.BorderSizePixel = 0; fill.ZIndex = 9
			fill.Parent = bar
			addCorner(fill, 4)

			return {
				Set = function(_, newPct)
					local c = math.clamp(newPct, 0, 1)
					tween(fill, { Size = UDim2.new(c, 0, 1, 0) }, 0.2)
					pctLbl.Text = tostring(math.floor(c * 100)) .. "%"
				end,
			}
		end

		function containerObj:CreateStatusIndicator(labelText, initialState)
			local states = { "ONLINE", "OFFLINE", "RUNNING" }
			local idx = 1
			for i, s in ipairs(states) do if s == initialState then idx = i end end

			local card = createCard(targetParent, 42)
			makeLabel(card, labelText, UDim2.new(1, -124, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)

			local pill = Instance.new("TextButton")
			pill.Size = UDim2.fromOffset(102, 26); pill.Position = UDim2.new(1, -110, 0.5, -13)
			pill.BackgroundColor3 = Theme.CardAlt; pill.Font = CONFIG.Font; pill.TextSize = 11
			pill.TextColor3 = Theme.White; pill.AutoButtonColor = false; pill.ZIndex = 9
			pill.Parent = card
			addCorner(pill, 5)
			local s = addStroke(pill, Theme.Silver, 1.3)

			local function refresh()
				local st = states[idx]
				pill.Text = st
				s.Color = (st == "ONLINE" and Theme.Ok) or (st == "RUNNING" and Theme.White) or Theme.Err
			end
			refresh()

			pill.Activated:Connect(function()
				idx = (idx % #states) + 1
				refresh()
			end)
			return card
		end

		function containerObj:CreateInlineAlert(title, message, kind)
			local card = createCard(targetParent, 50)
			local accent = (kind == "error" and Theme.Err) or Theme.Ok
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 5, 1, -10); bar.Position = UDim2.fromOffset(6, 5)
			bar.BackgroundColor3 = accent; bar.BorderSizePixel = 0; bar.ZIndex = 8; bar.Parent = card
			addCorner(bar, 3)

			makeLabel(card, string.upper(title), UDim2.new(1, -24, 0, 18), UDim2.fromOffset(18, 5), 12, Theme.White)
			makeLabel(card, message, UDim2.new(1, -24, 0, 18), UDim2.fromOffset(18, 25), 11, Theme.Silver)
			return card
		end

		function containerObj:CreateConfirmRow(labelText, onConfirm)
			local armed = false
			local card = createCard(targetParent, 42)
			makeLabel(card, labelText, UDim2.new(1, -124, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(102, 26); btn.Position = UDim2.new(1, -110, 0.5, -13)
			btn.BackgroundColor3 = Theme.TabIdle; btn.Text = "CONFIRM"; btn.Font = CONFIG.Font
			btn.TextSize = 11; btn.TextColor3 = Theme.White; btn.AutoButtonColor = false; btn.ZIndex = 9
			btn.Parent = card
			addCorner(btn, 5)
			local s = addStroke(btn, Theme.Silver, 1.3)

			btn.Activated:Connect(function()
				if not armed then
					armed = true
					btn.Text = "SURE?"
					btn.BackgroundColor3 = Theme.TabActive
					s.Color = Theme.White
					task.delay(2.5, function()
						if armed and btn.Parent then
							armed = false
							btn.Text = "CONFIRM"
							btn.BackgroundColor3 = Theme.TabIdle
							s.Color = Theme.Silver
						end
					end)
				else
					armed = false
					btn.Text = "CONFIRM"
					btn.BackgroundColor3 = Theme.TabIdle
					s.Color = Theme.Silver
					if onConfirm then onConfirm() end
				end
			end)
			return card
		end

		function containerObj:CreateExpandable(title, buildChildren)
			local open = false
			local headerH = 38
			local card = createCard(targetParent, headerH)
			card.ClipsDescendants = true

			local hdr = Instance.new("TextButton")
			hdr.Size = UDim2.new(1, 0, 0, headerH)
			hdr.BackgroundTransparency = 1; hdr.Text = ""; hdr.AutoButtonColor = false; hdr.ZIndex = 10
			hdr.Parent = card

			makeLabel(hdr, string.upper(title), UDim2.new(1, -40, 1, 0), UDim2.fromOffset(11, 1), 13, Theme.White)
			local arrow = makeLabel(hdr, "+", UDim2.fromOffset(24, headerH), UDim2.new(1, -30, 0, 1), 16, Theme.Silver, Enum.TextXAlignment.Center)

			local body = Instance.new("Frame")
			body.Size = UDim2.new(1, -14, 0, 0); body.Position = UDim2.fromOffset(7, headerH + 2)
			body.BackgroundTransparency = 1; body.ZIndex = 8; body.Parent = card

			local l = Instance.new("UIListLayout"); l.Padding = UDim.new(0, 5); l.SortOrder = Enum.SortOrder.LayoutOrder; l.Parent = body

			local nested = {}
			attachBuilders(nested, body)
			if buildChildren then buildChildren(nested) end

			local function refreshSize()
				local innerH = l.AbsoluteContentSize.Y
				body.Size = UDim2.new(1, -14, 0, innerH)
				tween(card, { Size = UDim2.new(1, -4, 0, open and (headerH + innerH + 12) or headerH) }, 0.16)
			end
			l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				if open then refreshSize() end
			end)

			hdr.Activated:Connect(function()
				open = not open
				arrow.Text = open and "-" or "+"
				refreshSize()
			end)
			return nested
		end

		function containerObj:CreateTooltipRow(labelText, tipText)
			local shown = false
			local card = createCard(targetParent, 42)
			card.ClipsDescendants = true
			makeLabel(card, labelText, UDim2.new(1, -46, 0, 42), UDim2.fromOffset(11, 0), 13, Theme.White)

			local infoBtn = Instance.new("TextButton")
			infoBtn.Size = UDim2.fromOffset(26, 26); infoBtn.Position = UDim2.new(1, -34, 0, 8)
			infoBtn.BackgroundColor3 = Theme.CardAlt; infoBtn.Text = "i"; infoBtn.Font = CONFIG.Font
			infoBtn.TextSize = 13; infoBtn.TextColor3 = Theme.White; infoBtn.AutoButtonColor = false; infoBtn.ZIndex = 10
			infoBtn.Parent = card
			addCorner(infoBtn, 5); addStroke(infoBtn, Theme.Silver, 1.2)

			makeLabel(card, tipText, UDim2.new(1, -20, 0, 26), UDim2.fromOffset(11, 42), 11, Theme.Silver)
			infoBtn.Activated:Connect(function()
				shown = not shown
				tween(card, { Size = UDim2.new(1, -4, 0, shown and 74 or 42) }, 0.14)
			end)
			return card
		end
	end

	function Window:CreateTab(name, iconKeywordOrUrl)
		tabCount += 1
		local btn = Instance.new("TextButton")
		btn.Name = name .. "Tab"
		btn.Size = UDim2.new(1, -4, 0, 40)
		btn.BackgroundColor3 = Theme.TabIdle
		btn.Text = ""; btn.AutoButtonColor = false; btn.LayoutOrder = tabCount; btn.ZIndex = 6
		btn.Parent = Sidebar
		addCorner(btn, 6)
		local tabStroke = addStroke(btn, Theme.StrokeMid, 1.5)

		local iconBox = Instance.new("Frame")
		iconBox.Size = UDim2.fromOffset(24, 24); iconBox.Position = UDim2.new(0, 7, 0.5, -12)
		iconBox.BackgroundColor3 = Theme.CardAlt; iconBox.BorderSizePixel = 0; iconBox.ZIndex = 8
		iconBox.Parent = btn
		addCorner(iconBox, 4); addStroke(iconBox, Theme.StrokeMid, 1)

		local iconImg = Instance.new("ImageLabel")
		iconImg.Size = UDim2.fromScale(1, 1); iconImg.BackgroundTransparency = 1
		iconImg.ImageColor3 = Theme.White; iconImg.ScaleType = Enum.ScaleType.Fit; iconImg.ZIndex = 9
		iconImg.Parent = iconBox

		local iconLabel = makeLabel(iconBox, string.sub(string.upper(name), 1, 1), UDim2.fromScale(1, 1), UDim2.fromOffset(0, 1), 13, Theme.Silver, Enum.TextXAlignment.Center)
		bindIconFallback(iconImg, iconLabel, resolveIcon(iconKeywordOrUrl))

		local titleLabel = makeLabel(btn, string.upper(name), UDim2.new(1, -38, 1, 0), UDim2.fromOffset(37, 1), 12, Theme.Silver)
		titleLabel.TextTruncate = Enum.TextTruncate.AtEnd

		local page = Instance.new("ScrollingFrame")
		page.Name = name .. "Page"
		page.Size = UDim2.new(1, -10, 1, -10); page.Position = UDim2.fromOffset(5, 5)
		page.BackgroundTransparency = 1; page.BorderSizePixel = 0
		page.ScrollBarThickness = 4; page.ScrollBarImageColor3 = Theme.Silver
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.Visible = false; page.ClipsDescendants = true; page.ZIndex = 6
		page.Parent = Content

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 12)
		pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 8)
		pad.Parent = page

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		TabData[name] = {
			Button = btn,
			Page = page,
			Stroke = tabStroke,
			IconLabel = iconLabel,
			TitleLabel = titleLabel,
		}

		btn.Activated:Connect(function()
			Window:SelectTab(name)
		end)

		local Tab = {}
		attachBuilders(Tab, page)

		task.defer(syncSidebarCanvas)
		if tabCount == 1 then
			Window:SelectTab(name)
		end
		return Tab
	end

	-- Import and attach universal settings.lua tab
	-- Accepts either a raw GitHub URL string or a table/function module
	function Window:LoadSettings(source)
		local url = source
			or opts.SettingsUrl
			or "https://raw.githubusercontent.com/vikrantsudo/XyronUI/main/settings.lua"

		local ok, mod = pcall(function()
			if type(url) == "string" then
				return loadstring(game:HttpGet(url))()
			elseif type(url) == "table" or type(url) == "function" then
				return url
			end
		end)

		if not ok or not mod then
			warn("[CreeperHub] Failed to load settings module:", mod)
			return nil
		end

		if type(mod) == "function" then
			return mod(Window, CreeperHub)
		elseif type(mod) == "table" and type(mod.Attach) == "function" then
			return mod.Attach(Window, CreeperHub)
		end
		return nil
	end

	-- Auto-load Settings tab if opts.AutoSettings or opts.SettingsUrl is provided
	if opts.AutoSettings or opts.SettingsUrl then
		task.defer(function()
			Window:LoadSettings(opts.SettingsUrl)
		end)
	end

	return Window
end

return CreeperHub
