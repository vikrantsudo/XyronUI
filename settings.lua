--========================================================
-- CREEPER HUB | UNIVERSAL SETTINGS MODULE (settings.lua)
-- Imports cleanly into any script via Window:LoadSettings()
-- Includes: WalkSpeed, JumpPower, NoClip, Infinite Jump,
--           Low Graphics, Anti-AFK, Live Chat Log w/ Avatars
--========================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local TextChatService = game:GetService("TextChatService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local SettingsModule = {}

-- Cache avatar headshot thumbnails so repeated messages load instantly
local avatarCache = {}
local function getAvatarAsync(userId, imgLabel)
	if not userId or userId <= 0 then return end
	if avatarCache[userId] then
		imgLabel.Image = avatarCache[userId]
		return
	end
	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size48x48
			)
		end)
		if ok and content then
			avatarCache[userId] = content
			if imgLabel.Parent then
				imgLabel.Image = content
			end
		end
	end)
end

-- Save original lighting/material settings for Low Graphics toggle
local function captureOriginalGraphics()
	local saved = {
		GlobalShadows = Lighting.GlobalShadows,
		FogEnd = Lighting.FogEnd,
		Brightness = Lighting.Brightness,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		PartMaterials = {},
		Effects = {},
	}
	for _, eff in ipairs(Lighting:GetChildren()) do
		if eff:IsA("PostEffect") or eff:IsA("Atmosphere") then
			saved.Effects[eff] = eff.Enabled
		end
	end
	return saved
end

function SettingsModule.Attach(Window, CreeperHub)
	local SettingsTab = Window:CreateTab("Settings", "Settings")

	-- Connections tracked for clean disconnect on Window:Destroy()
	local connections = {}
	local function track(conn)
		if conn then table.insert(connections, conn) end
		return conn
	end

	--========================================================
	-- MOVEMENT & PLAYER
	--========================================================
	SettingsTab:CreateSection("Player & Movement")

	local walkSpeedValue = 16
	local walkSpeedEnabled = false
	local jumpPowerValue = 50
	local noclipEnabled = false
	local infJumpEnabled = false

	local function getHumanoid()
		local char = LocalPlayer.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	SettingsTab:CreateToggle("Lock WalkSpeed", false, function(state)
		walkSpeedEnabled = state
		local hum = getHumanoid()
		if hum and state then
			hum.WalkSpeed = walkSpeedValue
		end
	end)

	local speedSlider = SettingsTab:CreateSlider("WalkSpeed", 16, 150, 16, function(v)
		walkSpeedValue = v
		local hum = getHumanoid()
		if hum then hum.WalkSpeed = v end
	end)

	local jumpSlider = SettingsTab:CreateSlider("JumpPower", 50, 200, 50, function(v)
		jumpPowerValue = v
		local hum = getHumanoid()
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = v
		end
	end)

	SettingsTab:CreateToggle("NoClip", false, function(state)
		noclipEnabled = state
	end)

	SettingsTab:CreateToggle("Infinite Jump", false, function(state)
		infJumpEnabled = state
	end)

	SettingsTab:CreateButton("Reset Movement", "RESET", function()
		walkSpeedValue = 16
		jumpPowerValue = 50
		speedSlider:Set(16)
		jumpSlider:Set(50)
		local hum = getHumanoid()
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
		end
	end)

	-- Stepped loop for NoClip + locked WalkSpeed
	track(RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if not char then return end

		if noclipEnabled then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end

		if walkSpeedEnabled then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.WalkSpeed ~= walkSpeedValue then
				hum.WalkSpeed = walkSpeedValue
			end
		end
	end))

	-- Infinite Jump listener
	track(UIS.JumpRequest:Connect(function()
		if infJumpEnabled then
			local hum = getHumanoid()
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end))

	--========================================================
	-- GRAPHICS & PERFORMANCE
	--========================================================
	SettingsTab:CreateSection("Graphics & Misc")

	local savedGfx = captureOriginalGraphics()
	local lowGfxEnabled = false

	SettingsTab:CreateToggle("Low Graphics (FPS Boost)", false, function(state)
		lowGfxEnabled = state
		if state then
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e9
			for eff, _ in pairs(savedGfx.Effects) do
				if eff and eff.Parent then
					pcall(function() eff.Enabled = false end)
				end
			end
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") then
					if savedGfx.PartMaterials[obj] == nil then
						savedGfx.PartMaterials[obj] = obj.Material
					end
					obj.Material = Enum.Material.SmoothPlastic
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					obj.Transparency = math.max(obj.Transparency, 1)
				elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
					obj.Enabled = false
				end
			end
		else
			Lighting.GlobalShadows = savedGfx.GlobalShadows
			Lighting.FogEnd = savedGfx.FogEnd
			for eff, wasEnabled in pairs(savedGfx.Effects) do
				if eff and eff.Parent then
					pcall(function() eff.Enabled = wasEnabled end)
				end
			end
			for part, mat in pairs(savedGfx.PartMaterials) do
				if part and part.Parent then
					part.Material = mat
				end
			end
		end
	end)

	local antiAfkEnabled = false
	SettingsTab:CreateToggle("Anti-AFK", false, function(state)
		antiAfkEnabled = state
	end)

	track(LocalPlayer.Idled:Connect(function()
		if antiAfkEnabled then
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end
	end))

	SettingsTab:CreateConfirmRow("Rejoin Server", function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)

	--========================================================
	-- LIVE CHAT LOG WINDOW (Sender Icon + Name + Message)
	--========================================================
	SettingsTab:CreateSection("Live Chat Log")

	local chatCard
	if type(SettingsTab.CreateCustomCard) == "function" then
		chatCard = SettingsTab:CreateCustomCard(168)
	else
		-- Fallback if CreateCustomCard isn't added yet
		chatCard = Instance.new("Frame")
		chatCard.Size = UDim2.new(1, -4, 0, 168)
		chatCard.BackgroundColor3 = Color3.fromRGB(25, 27, 31)
		chatCard.BorderSizePixel = 0
		chatCard.ZIndex = 7
		local p = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("CreeperHubStudUI")
		local page = p and p:FindFirstChild("SettingsPage", true)
		chatCard.Parent = page
	end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ChatLogScroll"
	scroll.Size = UDim2.new(1, -12, 1, -12)
	scroll.Position = UDim2.fromOffset(6, 6)
	scroll.BackgroundColor3 = Color3.fromRGB(17, 19, 22)
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = Color3.fromRGB(182, 188, 196)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ZIndex = 8
	scroll.Parent = chatCard

	local scCorner = Instance.new("UICorner")
	scCorner.CornerRadius = UDim.new(0, 5)
	scCorner.Parent = scroll

	local scPad = Instance.new("UIPadding")
	scPad.PaddingTop = UDim.new(0, 5)
	scPad.PaddingBottom = UDim.new(0, 5)
	scPad.PaddingLeft = UDim.new(0, 6)
	scPad.PaddingRight = UDim.new(0, 8)
	scPad.Parent = scroll

	local scLayout = Instance.new("UIListLayout")
	scLayout.Padding = UDim.new(0, 5)
	scLayout.SortOrder = Enum.SortOrder.LayoutOrder
	scLayout.Parent = scroll

	local maxMessages = 40
	local msgOrder = 0
	local msgCount = 0

	local function addChatMessage(userId, displayName, userName, text)
		if not scroll.Parent then return end
		msgOrder += 1
		msgCount += 1

		-- Trim oldest messages to keep UI fast
		if msgCount > maxMessages then
			for _, child in ipairs(scroll:GetChildren()) do
				if child:IsA("Frame") then
					child:Destroy()
					msgCount -= 1
					break
				end
			end
		end

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 0)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.BackgroundColor3 = Color3.fromRGB(28, 31, 36)
		row.BorderSizePixel = 0
		row.LayoutOrder = msgOrder
		row.ZIndex = 9
		row.Parent = scroll

		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 4)
		rc.Parent = row

		local rp = Instance.new("UIPadding")
		rp.PaddingTop = UDim.new(0, 4)
		rp.PaddingBottom = UDim.new(0, 4)
		rp.PaddingLeft = UDim.new(0, 4)
		rp.PaddingRight = UDim.new(0, 6)
		rp.Parent = row

		local avatar = Instance.new("ImageLabel")
		avatar.Size = UDim2.fromOffset(26, 26)
		avatar.Position = UDim2.fromOffset(0, 1)
		avatar.BackgroundColor3 = Color3.fromRGB(38, 41, 47)
		avatar.BorderSizePixel = 0
		avatar.ZIndex = 10
		avatar.Parent = row
		local ac = Instance.new("UICorner")
		ac.CornerRadius = UDim.new(1, 0)
		ac.Parent = avatar
		getAvatarAsync(userId, avatar)

		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, -34, 0, 13)
		header.Position = UDim2.fromOffset(32, 0)
		header.BackgroundTransparency = 1
		header.Font = Enum.Font.Arcade
		header.TextSize = 11
		header.TextColor3 = Color3.fromRGB(246, 247, 250)
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.TextTruncate = Enum.TextTruncate.AtEnd
		header.Text = string.format("%s (@%s)", tostring(displayName), tostring(userName))
		header.ZIndex = 10
		header.Parent = row

		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, -34, 0, 0)
		body.AutomaticSize = Enum.AutomaticSize.Y
		body.Position = UDim2.fromOffset(32, 13)
		body.BackgroundTransparency = 1
		body.Font = Enum.Font.Arcade
		body.TextSize = 11
		body.TextColor3 = Color3.fromRGB(182, 188, 196)
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextWrapped = true
		body.Text = tostring(text)
		body.ZIndex = 10
		body.Parent = row

		-- Auto-scroll to latest message
		task.defer(function()
			if scroll.Parent then
				scroll.CanvasPosition = Vector2.new(0, math.max(0, scLayout.AbsoluteContentSize.Y))
			end
		end)
	end

	-- Clear chat button
	SettingsTab:CreateButton("Clear Chat Log", "CLEAR", function()
		for _, child in ipairs(scroll:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end
		msgCount = 0
	end)

	-- Hook modern TextChatService
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		track(TextChatService.MessageReceived:Connect(function(msg)
			local src = msg.TextSource
			if not src then return end
			local plr = Players:GetPlayerByUserId(src.UserId)
			local dName = plr and plr.DisplayName or msg.PrefixText or "Player"
			local uName = plr and plr.Name or "unknown"
			addChatMessage(src.UserId, dName, uName, msg.Text)
		end))
	else
		-- Fallback for legacy chat
		local function hookPlayer(plr)
			track(plr.Chatted:Connect(function(text)
				addChatMessage(plr.UserId, plr.DisplayName, plr.Name, text)
			end))
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			hookPlayer(plr)
		end
		track(Players.PlayerAdded:Connect(hookPlayer))
	end

	-- Cleanup when window closes
	if type(Window.OnClose) == "function" then
		Window:OnClose(function()
			for _, conn in ipairs(connections) do
				pcall(function() conn:Disconnect() end)
			end
		end)
	end

	return SettingsTab
end

return SettingsModule
