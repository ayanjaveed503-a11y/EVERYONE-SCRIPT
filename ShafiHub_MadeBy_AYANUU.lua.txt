-- SHAFI HUB Glassmorphism GUI (Luau / Roblox) - Bubble Glass & Compact Edition
-- Merged: Replaced "Other" tab with "Spammer" tab (zm-spammer Normal + Aggressive spammer logic)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("ShafiHubGUI") then
	PlayerGui:FindFirstChild("ShafiHubGUI"):Destroy()
end

-- Replace this with your actual GitHub raw script link
local GITHUB_SCRIPT_URL = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/CrypticHub.lua"))()'

local SETTINGS_FILE = "ShafiHub_Settings.json"

-- Shared Settings State
local HubSettings = {
	AntiLagV2 = false,
	SmartAntiLag = false,
	LockUIPosition = false,
	MouseUnlocker = false,
	AutoExecute = false,
	GlassOpacity = 0.30,
	ShortcutKey = Enum.KeyCode.RightShift,
}

local DefaultSettings = {
	AntiLagV2 = false,
	SmartAntiLag = false,
	LockUIPosition = false,
	MouseUnlocker = false,
	AutoExecute = false,
	GlassOpacity = 0.30,
	ShortcutKey = Enum.KeyCode.RightShift,
}

local function getRootPart()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- UI Helpers
local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 18)
	corner.Parent = instance
	return corner
end

local function addStroke(instance, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Color3.fromRGB(255, 255, 255)
	stroke.Thickness = thickness or 1.2
	stroke.Transparency = transparency or 0.72
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

local function PlayClickSound()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://6042053626"
		s.Volume = 0.45
		s.Parent = SoundService
		s:Play()
		game:GetService("Debris"):AddItem(s, 1.5)
	end)
end

local Toggles = {
	AntiSit = false,
	AntiAFK = false,
}

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ShafiHubGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Main Compact Bubble Glass Frame (580 x 360)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 580, 0, 360)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
MainFrame.BackgroundTransparency = HubSettings.GlassOpacity
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 24)
addStroke(MainFrame, Color3.fromRGB(255, 255, 255), 1.5, 0.68)

local GlassSheen = Instance.new("UIGradient")
GlassSheen.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(160, 185, 220)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 24, 34)),
})
GlassSheen.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.80),
	NumberSequenceKeypoint.new(0.4, 0.90),
	NumberSequenceKeypoint.new(1, 0.85),
})
GlassSheen.Rotation = 125
GlassSheen.Parent = MainFrame

-- Toast Notification
local ToastLabel = Instance.new("TextLabel")
ToastLabel.Size = UDim2.new(0, 260, 0, 32)
ToastLabel.Position = UDim2.new(0.5, -130, 0, 12)
ToastLabel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
ToastLabel.BackgroundTransparency = 0.14
ToastLabel.TextColor3 = Color3.fromRGB(0, 245, 155)
ToastLabel.Font = Enum.Font.GothamMedium
ToastLabel.TextSize = 12
ToastLabel.Text = ""
ToastLabel.Visible = false
ToastLabel.ZIndex = 50
ToastLabel.Parent = ScreenGui
addCorner(ToastLabel, 16)
addStroke(ToastLabel, Color3.fromRGB(0, 245, 155), 1, 0.45)

local function notify(msg)
	ToastLabel.Text = tostring(msg)
	ToastLabel.Visible = true
	task.delay(2.2, function()
		if ToastLabel.Text == tostring(msg) then
			ToastLabel.Visible = false
		end
	end)
end

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, -16, 0, 48)
TopBar.Position = UDim2.new(0, 8, 0, 8)
TopBar.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
TopBar.BackgroundTransparency = math.clamp(HubSettings.GlassOpacity + 0.08, 0.05, 0.92)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
addCorner(TopBar, 20)
addStroke(TopBar, Color3.fromRGB(255, 255, 255), 1, 0.78)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 32, 0, 32)
LogoBadge.Position = UDim2.new(0, 10, 0.5, -16)
LogoBadge.BackgroundColor3 = Color3.fromRGB(18, 24, 34)
LogoBadge.BackgroundTransparency = 0.2
LogoBadge.Parent = TopBar
addCorner(LogoBadge, 16)
addStroke(LogoBadge, Color3.fromRGB(0, 245, 155), 1.2, 0.4)

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.new(1, 0, 1, 0)
LogoText.BackgroundTransparency = 1
LogoText.Text = "S"
LogoText.Font = Enum.Font.GothamBold
LogoText.TextSize = 17
LogoText.TextColor3 = Color3.fromRGB(0, 245, 155)
LogoText.Parent = LogoBadge

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 310, 0, 18)
TitleLabel.Position = UDim2.new(0, 50, 0, 7)
TitleLabel.BackgroundTransparency = 1
TitleLabel.RichText = true
TitleLabel.Text = '<font color="#00F59B"><b>SHAFI HUB</b></font>  <font color="#7A828E">/</font>  <font color="#4EA8FF">discord.gg/QSvQJs7BdP</font>'
TitleLabel.Font = Enum.Font.GothamMedium
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(0, 260, 0, 14)
SubTitle.Position = UDim2.new(0, 50, 0, 26)
SubTitle.BackgroundTransparency = 1
SubTitle.RichText = true
SubTitle.Text = 'Bubble Glass  •  Made by <font color="#00F59B">AYANUU</font>'
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 11
SubTitle.TextColor3 = Color3.fromRGB(170, 178, 192)
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Parent = TopBar

local LangBtn = Instance.new("TextButton")
LangBtn.Size = UDim2.new(0, 78, 0, 28)
LangBtn.Position = UDim2.new(1, -158, 0.5, -14)
LangBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 66)
LangBtn.BackgroundTransparency = 0.25
LangBtn.Text = "English"
LangBtn.Font = Enum.Font.GothamMedium
LangBtn.TextSize = 11
LangBtn.TextColor3 = Color3.fromRGB(235, 240, 245)
LangBtn.Parent = TopBar
addCorner(LangBtn, 14)
addStroke(LangBtn, Color3.fromRGB(255, 255, 255), 1, 0.80)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -72, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 66)
MinBtn.BackgroundTransparency = 0.25
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 12
MinBtn.TextColor3 = Color3.fromRGB(220, 225, 232)
MinBtn.Parent = TopBar
addCorner(MinBtn, 14)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 66)
CloseBtn.BackgroundTransparency = 0.25
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(220, 225, 232)
CloseBtn.Parent = TopBar
addCorner(CloseBtn, 14)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 162, 1, -72)
Sidebar.Position = UDim2.new(0, 8, 0, 64)
Sidebar.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
Sidebar.BackgroundTransparency = math.clamp(HubSettings.GlassOpacity + 0.14, 0.08, 0.94)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
addCorner(Sidebar, 18)
addStroke(Sidebar, Color3.fromRGB(255, 255, 255), 1, 0.84)

local TabScroll = Instance.new("ScrollingFrame")
TabScroll.Size = UDim2.new(1, 0, 1, -64)
TabScroll.Position = UDim2.new(0, 0, 0, 8)
TabScroll.BackgroundTransparency = 1
TabScroll.ScrollBarThickness = 2
TabScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 245, 155)
TabScroll.CanvasSize = UDim2.new(0, 0, 0, 320)
TabScroll.Parent = Sidebar

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Padding = UDim.new(0, 4)
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Parent = TabScroll

-- Profile Card
local ProfileCard = Instance.new("Frame")
ProfileCard.Size = UDim2.new(1, -12, 0, 48)
ProfileCard.Position = UDim2.new(0, 6, 1, -54)
ProfileCard.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
ProfileCard.BackgroundTransparency = 0.25
ProfileCard.Parent = Sidebar
addCorner(ProfileCard, 16)
addStroke(ProfileCard, Color3.fromRGB(255, 255, 255), 1, 0.82)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 32, 0, 32)
AvatarImg.Position = UDim2.new(0, 8, 0.5, -16)
AvatarImg.BackgroundColor3 = Color3.fromRGB(40, 46, 58)
AvatarImg.Parent = ProfileCard
addCorner(AvatarImg, 16)

task.spawn(function()
	local ok, thumb = pcall(function()
		return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and thumb then AvatarImg.Image = thumb end
end)

local DisplayNameLabel = Instance.new("TextLabel")
DisplayNameLabel.Size = UDim2.new(1, -48, 0, 16)
DisplayNameLabel.Position = UDim2.new(0, 46, 0, 9)
DisplayNameLabel.BackgroundTransparency = 1
DisplayNameLabel.Text = LocalPlayer.DisplayName
DisplayNameLabel.Font = Enum.Font.GothamBold
DisplayNameLabel.TextSize = 11
DisplayNameLabel.TextColor3 = Color3.fromRGB(240, 245, 250)
DisplayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLabel.Parent = ProfileCard

local UsernameLabel = Instance.new("TextLabel")
UsernameLabel.Size = UDim2.new(1, -48, 0, 13)
UsernameLabel.Position = UDim2.new(0, 46, 0, 25)
UsernameLabel.BackgroundTransparency = 1
UsernameLabel.Text = "@" .. LocalPlayer.Name
UsernameLabel.Font = Enum.Font.Gotham
UsernameLabel.TextSize = 10
UsernameLabel.TextColor3 = Color3.fromRGB(150, 160, 175)
UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
UsernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
UsernameLabel.Parent = ProfileCard

-- Content Holder
local ContentHolder = Instance.new("Frame")
ContentHolder.Name = "ContentHolder"
ContentHolder.Size = UDim2.new(1, -184, 1, -72)
ContentHolder.Position = UDim2.new(0, 176, 0, 64)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame

local function applyGlassOpacity(alpha)
	alpha = math.clamp(alpha, 0.0, 0.85)
	HubSettings.GlassOpacity = alpha
	MainFrame.BackgroundTransparency = alpha
	TopBar.BackgroundTransparency = math.clamp(alpha + 0.08, 0.05, 0.92)
	Sidebar.BackgroundTransparency = math.clamp(alpha + 0.14, 0.08, 0.94)
end

-- Runtime Settings Appliers (AntiLagV2, SmartAntiLag, MouseUnlocker, AutoExecute)
local antiLagV2Conn = nil
local smartAntiLagConn = nil
local mouseUnlockerConn = nil

local function applyAntiLagV2(enabled)
	HubSettings.AntiLagV2 = enabled
	if antiLagV2Conn then
		antiLagV2Conn:Disconnect()
		antiLagV2Conn = nil
	end
	if enabled then
		pcall(function()
			Lighting.GlobalShadows = false
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			for _, obj in ipairs(Workspace:GetDescendants()) do
				if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
					obj.Enabled = false
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					obj.Transparency = 1
				end
			end
		end)
		antiLagV2Conn = Workspace.DescendantAdded:Connect(function(obj)
			if not HubSettings.AntiLagV2 then return end
			pcall(function()
				if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
					obj.Enabled = false
				end
			end)
		end)
	end
end

local function applySmartAntiLag(enabled)
	HubSettings.SmartAntiLag = enabled
	if smartAntiLagConn then
		smartAntiLagConn:Disconnect()
		smartAntiLagConn = nil
	end
	if enabled then
		pcall(function()
			Lighting.GlobalShadows = false
			for _, inst in ipairs(Lighting:GetChildren()) do
				if inst:IsA("PostEffect") or inst:IsA("Atmosphere") then
					inst.Enabled = false
				end
			end
		end)
		local accum = 0
		smartAntiLagConn = RunService.Heartbeat:Connect(function(dt)
			if not HubSettings.SmartAntiLag then return end
			accum = accum + dt
			if accum < 3 then return end
			accum = 0
			local fps = 1 / math.max(dt, 1/60)
			if fps < 35 then
				pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
			end
		end)
	end
end

local function applyMouseUnlocker(enabled)
	HubSettings.MouseUnlocker = enabled
	if mouseUnlockerConn then
		mouseUnlockerConn:Disconnect()
		mouseUnlockerConn = nil
	end
	if enabled then
		mouseUnlockerConn = RunService.RenderStepped:Connect(function()
			if not HubSettings.MouseUnlocker then return end
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				UserInputService.MouseIconEnabled = true
			end)
		end)
	end
end

local function applyAutoExecute(enabled)
	HubSettings.AutoExecute = enabled
	if not enabled then return end
	local queueFn = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
	if queueFn then
		pcall(function() queueFn(GITHUB_SCRIPT_URL) end)
	end
end

local function saveSettingsToDisk()
	local payload = {
		AntiLagV2 = HubSettings.AntiLagV2,
		SmartAntiLag = HubSettings.SmartAntiLag,
		LockUIPosition = HubSettings.LockUIPosition,
		MouseUnlocker = HubSettings.MouseUnlocker,
		AutoExecute = HubSettings.AutoExecute,
		GlassOpacity = HubSettings.GlassOpacity,
		ShortcutKey = HubSettings.ShortcutKey and HubSettings.ShortcutKey.Name or "RightShift",
	}
	local ok, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
	if not ok then
		notify("Failed to encode settings.")
		return
	end
	if writefile then
		local wOk = pcall(function() writefile(SETTINGS_FILE, encoded) end)
		if wOk then
			notify("Settings saved!")
			return
		end
	end
	if setclipboard then
		pcall(function() setclipboard(encoded) end)
		notify("Settings copied to clipboard!")
	else
		notify("Settings stored in memory.")
	end
end

local function loadSettingsFromDisk(glassSlider, antiLagToggle, smartAntiLagToggle, lockUIToggle, keybindCtrl, mouseUnlockerToggle, autoExecToggle)
	if not (isfile and readfile and isfile(SETTINGS_FILE)) then return end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(readfile(SETTINGS_FILE))
	end)
	if not ok or type(decoded) ~= "table" then return end

	if type(decoded.GlassOpacity) == "number" then
		HubSettings.GlassOpacity = math.clamp(decoded.GlassOpacity, 0.0, 0.85)
		if glassSlider then glassSlider.Set(HubSettings.GlassOpacity) else applyGlassOpacity(HubSettings.GlassOpacity) end
	end
	if type(decoded.AntiLagV2) == "boolean" then
		applyAntiLagV2(decoded.AntiLagV2)
		if antiLagToggle then antiLagToggle.Set(decoded.AntiLagV2, false) end
	end
	if type(decoded.SmartAntiLag) == "boolean" then
		applySmartAntiLag(decoded.SmartAntiLag)
		if smartAntiLagToggle then smartAntiLagToggle.Set(decoded.SmartAntiLag, false) end
	end
	if type(decoded.LockUIPosition) == "boolean" then
		HubSettings.LockUIPosition = decoded.LockUIPosition
		if lockUIToggle then lockUIToggle.Set(decoded.LockUIPosition, false) end
	end
	if type(decoded.MouseUnlocker) == "boolean" then
		applyMouseUnlocker(decoded.MouseUnlocker)
		if mouseUnlockerToggle then mouseUnlockerToggle.Set(decoded.MouseUnlocker, false) end
	end
	if type(decoded.AutoExecute) == "boolean" then
		applyAutoExecute(decoded.AutoExecute)
		if autoExecToggle then autoExecToggle.Set(decoded.AutoExecute, false) end
	end
	if type(decoded.ShortcutKey) == "string" then
		local kc = Enum.KeyCode[decoded.ShortcutKey]
		if kc then
			HubSettings.ShortcutKey = kc
			if keybindCtrl then keybindCtrl.SetKey(kc) end
		end
	end
end

local Pages = {}
local TabButtons = {}

-- UI Builders
local function createToggle(page, labelText, subtitleText, defaultState, callback)
	local hasSub = subtitleText and subtitleText ~= ""
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, hasSub and 56 or 48)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(255, 255, 255), 1, 0.84)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -86, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, hasSub and 10 or 15)
	Title.BackgroundTransparency = 1
	Title.Text = labelText
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(238, 242, 248)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	if hasSub then
		local Sub = Instance.new("TextLabel")
		Sub.Size = UDim2.new(1, -86, 0, 14)
		Sub.Position = UDim2.new(0, 14, 0, 30)
		Sub.BackgroundTransparency = 1
		Sub.Text = subtitleText
		Sub.Font = Enum.Font.Gotham
		Sub.TextSize = 10
		Sub.TextColor3 = Color3.fromRGB(145, 156, 172)
		Sub.TextXAlignment = Enum.TextXAlignment.Left
		Sub.Parent = Card
	end

	local state = defaultState or false
	local Track = Instance.new("TextButton")
	Track.Size = UDim2.new(0, 46, 0, 24)
	Track.Position = UDim2.new(1, -60, 0.5, -12)
	Track.Text = ""
	Track.AutoButtonColor = false
	Track.BackgroundColor3 = state and Color3.fromRGB(0, 245, 155) or Color3.fromRGB(60, 66, 78)
	Track.Parent = Card
	addCorner(Track, 12)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0, 18, 0, 18)
	Knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
	Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Knob.Parent = Track
	addCorner(Knob, 9)

	local function setState(newState, fireCallback)
		state = newState
		TweenService:Create(Track, TweenInfo.new(0.18), {
			BackgroundColor3 = state and Color3.fromRGB(0, 245, 155) or Color3.fromRGB(60, 66, 78),
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.18), {
			Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
		}):Play()
		if fireCallback and callback then callback(state) end
	end

	Track.MouseButton1Click:Connect(function() setState(not state, true) end)
	return { Set = setState, Get = function() return state end }
end

local function createSlider(page, titleText, subText, minVal, maxVal, defaultVal, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 68)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(0, 245, 155), 1, 0.72)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -76, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, 8)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(238, 242, 248)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	local ValLabel = Instance.new("TextLabel")
	ValLabel.Size = UDim2.new(0, 56, 0, 18)
	ValLabel.Position = UDim2.new(1, -68, 0, 8)
	ValLabel.BackgroundTransparency = 1
	ValLabel.Text = tostring(math.floor(defaultVal * 100)) .. "%"
	ValLabel.Font = Enum.Font.GothamBold
	ValLabel.TextSize = 12
	ValLabel.TextColor3 = Color3.fromRGB(0, 245, 155)
	ValLabel.TextXAlignment = Enum.TextXAlignment.Right
	ValLabel.Parent = Card

	if subText and subText ~= "" then
		local Sub = Instance.new("TextLabel")
		Sub.Size = UDim2.new(1, -28, 0, 14)
		Sub.Position = UDim2.new(0, 14, 0, 25)
		Sub.BackgroundTransparency = 1
		Sub.Text = subText
		Sub.Font = Enum.Font.Gotham
		Sub.TextSize = 10
		Sub.TextColor3 = Color3.fromRGB(145, 156, 172)
		Sub.TextXAlignment = Enum.TextXAlignment.Left
		Sub.Parent = Card
	end

	local Track = Instance.new("Frame")
	Track.Size = UDim2.new(1, -28, 0, 8)
	Track.Position = UDim2.new(0, 14, 0, 48)
	Track.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
	Track.Parent = Card
	addCorner(Track, 4)

	local initRatio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local Fill = Instance.new("Frame")
	Fill.Size = UDim2.new(initRatio, 0, 1, 0)
	Fill.BackgroundColor3 = Color3.fromRGB(0, 245, 155)
	Fill.BorderSizePixel = 0
	Fill.Parent = Track
	addCorner(Fill, 4)

	local Thumb = Instance.new("Frame")
	Thumb.Size = UDim2.new(0, 16, 0, 16)
	Thumb.Position = UDim2.new(initRatio, -8, 0.5, -8)
	Thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Thumb.Parent = Track
	addCorner(Thumb, 8)

	local draggingSlider = false
	local function updateFromInput(inputPos)
		local relX = math.clamp((inputPos.X - Track.AbsolutePosition.X) / math.max(1, Track.AbsoluteSize.X), 0, 1)
		local val = minVal + (maxVal - minVal) * relX
		Fill.Size = UDim2.new(relX, 0, 1, 0)
		Thumb.Position = UDim2.new(relX, -8, 0.5, -8)
		ValLabel.Text = tostring(math.floor(val * 100)) .. "%"
		if callback then callback(val) end
	end

	Track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			updateFromInput(input.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position)
		end
	end)

	return {
		Set = function(val)
			local ratio = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
			Fill.Size = UDim2.new(ratio, 0, 1, 0)
			Thumb.Position = UDim2.new(ratio, -8, 0.5, -8)
			ValLabel.Text = tostring(math.floor(val * 100)) .. "%"
			if callback then callback(val) end
		end,
	}
end

local function createActionCard(page, titleText, subText, accentColor, callback)
	local Card = Instance.new("TextButton")
	Card.Size = UDim2.new(1, -12, 0, 52)
	Card.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	Card.BackgroundTransparency = 0.24
	Card.Text = ""
	Card.AutoButtonColor = true
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, accentColor or Color3.fromRGB(255, 255, 255), 1, 0.72)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -50, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, 9)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(240, 245, 250)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	local Sub = Instance.new("TextLabel")
	Sub.Size = UDim2.new(1, -50, 0, 14)
	Sub.Position = UDim2.new(0, 14, 0, 28)
	Sub.BackgroundTransparency = 1
	Sub.Text = subText or ""
	Sub.Font = Enum.Font.Gotham
	Sub.TextSize = 10
	Sub.TextColor3 = Color3.fromRGB(155, 165, 180)
	Sub.TextXAlignment = Enum.TextXAlignment.Left
	Sub.TextTruncate = Enum.TextTruncate.AtEnd
	Sub.Parent = Card

	local Arrow = Instance.new("TextLabel")
	Arrow.Size = UDim2.new(0, 22, 1, 0)
	Arrow.Position = UDim2.new(1, -28, 0, 0)
	Arrow.BackgroundTransparency = 1
	Arrow.Text = "›"
	Arrow.Font = Enum.Font.GothamBold
	Arrow.TextSize = 20
	Arrow.TextColor3 = accentColor or Color3.fromRGB(120, 175, 255)
	Arrow.Parent = Card

	Card.MouseButton1Click:Connect(function() if callback then callback() end end)
end

local function createKeybindCard(page, titleText, subText, initialKey, onChanged)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 54)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(255, 255, 255), 1, 0.84)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -120, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, 9)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(240, 245, 250)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	local Sub = Instance.new("TextLabel")
	Sub.Size = UDim2.new(1, -120, 0, 14)
	Sub.Position = UDim2.new(0, 14, 0, 29)
	Sub.BackgroundTransparency = 1
	Sub.Text = subText or "Tap — to set a key"
	Sub.Font = Enum.Font.Gotham
	Sub.TextSize = 10
	Sub.TextColor3 = Color3.fromRGB(145, 156, 172)
	Sub.TextXAlignment = Enum.TextXAlignment.Left
	Sub.Parent = Card

	local listening = false
	local KeyBtn = Instance.new("TextButton")
	KeyBtn.Size = UDim2.new(0, 84, 0, 28)
	KeyBtn.Position = UDim2.new(1, -98, 0.5, -14)
	KeyBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 66)
	KeyBtn.Text = initialKey and initialKey.Name or "—"
	KeyBtn.Font = Enum.Font.GothamBold
	KeyBtn.TextSize = 11
	KeyBtn.TextColor3 = Color3.fromRGB(0, 245, 155)
	KeyBtn.Parent = Card
	addCorner(KeyBtn, 12)

	KeyBtn.MouseButton1Click:Connect(function()
		listening = true
		KeyBtn.Text = "..."
	end)

	UserInputService.InputBegan:Connect(function(input, gp)
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			HubSettings.ShortcutKey = input.KeyCode
			KeyBtn.Text = input.KeyCode.Name
			notify("Shortcut set to: " .. input.KeyCode.Name)
			if onChanged then onChanged(input.KeyCode) end
		elseif not gp and input.KeyCode == HubSettings.ShortcutKey then
			MainFrame.Visible = not MainFrame.Visible
		end
	end)

	return {
		SetKey = function(kc)
			HubSettings.ShortcutKey = kc
			KeyBtn.Text = kc and kc.Name or "—"
		end,
	}
end

local function createSuggestionBox(page)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 168)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(0, 245, 155), 1, 0.68)

	local Header = Instance.new("TextLabel")
	Header.Size = UDim2.new(1, -24, 0, 18)
	Header.Position = UDim2.new(0, 14, 0, 10)
	Header.BackgroundTransparency = 1
	Header.Text = "Send a Suggestion"
	Header.Font = Enum.Font.GothamBold
	Header.TextSize = 13
	Header.TextColor3 = Color3.fromRGB(0, 245, 155)
	Header.TextXAlignment = Enum.TextXAlignment.Left
	Header.Parent = Card

	local Counter = Instance.new("TextLabel")
	Counter.Size = UDim2.new(0, 70, 0, 16)
	Counter.Position = UDim2.new(1, -84, 0, 12)
	Counter.BackgroundTransparency = 1
	Counter.Text = "0 / 500"
	Counter.Font = Enum.Font.Gotham
	Counter.TextSize = 10
	Counter.TextColor3 = Color3.fromRGB(145, 156, 172)
	Counter.TextXAlignment = Enum.TextXAlignment.Right
	Counter.Parent = Card

	local Box = Instance.new("TextBox")
	Box.Size = UDim2.new(1, -28, 0, 82)
	Box.Position = UDim2.new(0, 14, 0, 36)
	Box.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
	Box.BackgroundTransparency = 0.25
	Box.Text = ""
	Box.PlaceholderText = "Write your idea or bug here..."
	Box.MultiLine = true
	Box.ClearTextOnFocus = false
	Box.Font = Enum.Font.Gotham
	Box.TextSize = 11
	Box.TextColor3 = Color3.fromRGB(240, 245, 250)
	Box.TextXAlignment = Enum.TextXAlignment.Left
	Box.TextYAlignment = Enum.TextYAlignment.Top
	Box.Parent = Card
	addCorner(Box, 12)

	Box:GetPropertyChangedSignal("Text"):Connect(function()
		if #Box.Text > 500 then Box.Text = string.sub(Box.Text, 1, 500) end
		Counter.Text = #Box.Text .. " / 500"
	end)

	local SendBtn = Instance.new("TextButton")
	SendBtn.Size = UDim2.new(1, -28, 0, 32)
	SendBtn.Position = UDim2.new(0, 14, 0, 126)
	SendBtn.BackgroundColor3 = Color3.fromRGB(0, 195, 125)
	SendBtn.Text = "Send"
	SendBtn.Font = Enum.Font.GothamBold
	SendBtn.TextSize = 12
	SendBtn.TextColor3 = Color3.fromRGB(10, 18, 14)
	SendBtn.Parent = Card
	addCorner(SendBtn, 14)

	SendBtn.MouseButton1Click:Connect(function()
		local trimmed = Box.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			notify("Please write a suggestion first.")
			return
		end
		print("[SHAFI HUB Suggestion]:", trimmed)
		if writefile then
			pcall(function()
				appendfile("ShafiHub_Suggestions.txt", os.date("%Y-%m-%d %H:%M:%S") .. " | " .. trimmed .. "\n")
			end)
		end
		Box.Text = ""
		Counter.Text = "0 / 500"
		notify("Suggestion sent!")
	end)
end

local function createNumSlider(page, titleText, subText, minVal, maxVal, defaultVal, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 64)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(255, 255, 255), 1, 0.80)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -86, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, 8)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(240, 245, 250)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	local ValLabel = Instance.new("TextLabel")
	ValLabel.Size = UDim2.new(0, 64, 0, 18)
	ValLabel.Position = UDim2.new(1, -78, 0, 8)
	ValLabel.BackgroundTransparency = 1
	ValLabel.Text = tostring(defaultVal)
	ValLabel.Font = Enum.Font.GothamBold
	ValLabel.TextSize = 12
	ValLabel.TextColor3 = Color3.fromRGB(0, 245, 155)
	ValLabel.TextXAlignment = Enum.TextXAlignment.Right
	ValLabel.Parent = Card

	local Track = Instance.new("Frame")
	Track.Size = UDim2.new(1, -28, 0, 8)
	Track.Position = UDim2.new(0, 14, 0, 40)
	Track.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
	Track.Parent = Card
	addCorner(Track, 4)

	local initRatio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local Fill = Instance.new("Frame")
	Fill.Size = UDim2.new(initRatio, 0, 1, 0)
	Fill.BackgroundColor3 = Color3.fromRGB(0, 245, 155)
	Fill.BorderSizePixel = 0
	Fill.Parent = Track
	addCorner(Fill, 4)

	local Thumb = Instance.new("Frame")
	Thumb.Size = UDim2.new(0, 14, 0, 14)
	Thumb.Position = UDim2.new(initRatio, -7, 0.5, -7)
	Thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Thumb.Parent = Track
	addCorner(Thumb, 7)

	local draggingS = false
	local function setRatio(ratio)
		ratio = math.clamp(ratio, 0, 1)
		local val = math.floor(minVal + (maxVal - minVal) * ratio + 0.5)
		Fill.Size = UDim2.new(ratio, 0, 1, 0)
		Thumb.Position = UDim2.new(ratio, -7, 0.5, -7)
		ValLabel.Text = tostring(val)
		if callback then callback(val) end
	end

	Track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingS = true
			setRatio((input.Position.X - Track.AbsolutePosition.X) / math.max(1, Track.AbsoluteSize.X))
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingS = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if draggingS and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setRatio((input.Position.X - Track.AbsolutePosition.X) / math.max(1, Track.AbsoluteSize.X))
		end
	end)

	return {
		Set = function(val)
			local r = (math.clamp(val, minVal, maxVal) - minVal) / math.max(1, (maxVal - minVal))
			setRatio(r)
		end,
	}
end

local function createInputRow(page, titleText, placeholderText, defaultText, buttonText, onSubmit)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 74)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = page
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(255, 255, 255), 1, 0.80)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -24, 0, 18)
	Title.Position = UDim2.new(0, 14, 0, 8)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 12
	Title.TextColor3 = Color3.fromRGB(240, 245, 250)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Card

	local Box = Instance.new("TextBox")
	Box.Size = UDim2.new(1, -118, 0, 32)
	Box.Position = UDim2.new(0, 14, 0, 32)
	Box.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
	Box.Text = defaultText or ""
	Box.PlaceholderText = placeholderText or ""
	Box.Font = Enum.Font.Gotham
	Box.TextSize = 11
	Box.TextColor3 = Color3.fromRGB(240, 245, 250)
	Box.Parent = Card
	addCorner(Box, 10)

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 92, 0, 32)
	Btn.Position = UDim2.new(1, -104, 0, 32)
	Btn.BackgroundColor3 = Color3.fromRGB(0, 195, 125)
	Btn.Text = buttonText or "Apply"
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 11
	Btn.TextColor3 = Color3.fromRGB(10, 18, 14)
	Btn.Parent = Card
	addCorner(Btn, 10)

	Btn.MouseButton1Click:Connect(function() if onSubmit then onSubmit(Box.Text) end end)
	return Box
end

-- Tabs
local function createTab(tabName, isDefault)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, -12, 0, 34)
	Btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Btn.BackgroundTransparency = isDefault and 0.88 or 1
	Btn.Text = "   " .. tabName
	Btn.Font = Enum.Font.GothamMedium
	Btn.TextSize = 13
	Btn.TextColor3 = isDefault and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 182, 196)
	Btn.TextXAlignment = Enum.TextXAlignment.Left
	Btn.Parent = TabScroll
	addCorner(Btn, 14)

	local Indicator = Instance.new("Frame")
	Indicator.Size = UDim2.new(0, 4, 0, 20)
	Indicator.Position = UDim2.new(0, 2, 0.5, -10)
	Indicator.BackgroundColor3 = Color3.fromRGB(0, 245, 155)
	Indicator.Visible = isDefault or false
	Indicator.BorderSizePixel = 0
	Indicator.Parent = Btn
	addCorner(Indicator, 2)

	local Page = Instance.new("ScrollingFrame")
	Page.Size = UDim2.new(1, -4, 1, -4)
	Page.Position = UDim2.new(0, 2, 0, 2)
	Page.BackgroundTransparency = 1
	Page.ScrollBarThickness = 3
	Page.ScrollBarImageColor3 = Color3.fromRGB(0, 245, 155)
	Page.CanvasSize = UDim2.new(0, 0, 0, 820)
	Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Page.Visible = isDefault or false
	Page.Parent = ContentHolder

	local List = Instance.new("UIListLayout")
	List.Padding = UDim.new(0, 8)
	List.HorizontalAlignment = Enum.HorizontalAlignment.Center
	List.SortOrder = Enum.SortOrder.LayoutOrder
	List.Parent = Page

	TabButtons[tabName] = { Button = Btn, Indicator = Indicator }
	Pages[tabName] = Page

	Btn.MouseButton1Click:Connect(function()
		for name, p in pairs(Pages) do
			p.Visible = (name == tabName)
			TabButtons[name].Indicator.Visible = (name == tabName)
			TabButtons[name].Button.BackgroundTransparency = (name == tabName) and 0.88 or 1
			TabButtons[name].Button.TextColor3 = (name == tabName) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 182, 196)
		end
	end)

	return Page
end

local PlayerPage = createTab("👤  Player", false)
local ShieldPage = createTab("🛡️  Shield", false)
local ToolsPage = createTab("🔧  Tools", false)
local TargetPage = createTab("🎯  Target", true)
local SpammerPage = createTab("💣  Spammer", false)
local TeleportPage = createTab("📍  Teleport", false)
local ServerPage = createTab("🌐  Server", false)
local SettingsPage = createTab("⚙️  Settings", false)

local function hasDrawing()
	return typeof(Drawing) == "table" and type(Drawing.new) == "function"
end

local function IsR15Character(plr)
	local char = plr and plr.Character
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	return hum and hum.RigType == Enum.HumanoidRigType.R15
end

--// =========================================================================
--// TARGET TAB (Select Target + Spy + Fun + Tricks)
--// =========================================================================
local SelectedTargetPlayer = nil
local TargetState = {
	Spectate = false, TP = false, Follow = false, ESP = false, RevealOutfits = false, InfoPanel = false,
	Bang = false, BangFace = false, Jerk = false, Hug = false, Sit = false, Backpack = false, Carry = false, Whip = false, Punch = false, Poop = false,
	Fling = false, BringParts = false, ChatMimic = false, CopyWalk = false, Aimbot = false, Emotes = false,
}

local targetSetters, targetConns, targetChatConns = {}, {}, {}
local targetAnimTrack = nil
local targetEspBox, targetEspTag = nil, nil
local targetInfoGui = nil
local savedOutfitsFolder = nil
local savedPlayerCollision = {}
local flingReturnCFrame = nil

local function clearTargetConn(key)
	if targetConns[key] then targetConns[key]:Disconnect() targetConns[key] = nil end
end

local function clearAllTargetConns()
	for k, conn in pairs(targetConns) do conn:Disconnect() targetConns[k] = nil end
	if targetAnimTrack then pcall(function() targetAnimTrack:Stop() end) targetAnimTrack = nil end
end

local function setPlayerCollisions(enabled)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, part in ipairs(plr.Character:GetDescendants()) do
				if part:IsA("BasePart") then
					if not enabled then
						if savedPlayerCollision[part] == nil then savedPlayerCollision[part] = part.CanCollide end
						part.CanCollide = false
					elseif savedPlayerCollision[part] ~= nil then
						part.CanCollide = savedPlayerCollision[part]
					end
				end
			end
		end
	end
	if enabled then table.clear(savedPlayerCollision) end
end

local function restoreLocalPhysics()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		for _, name in ipairs({ "ShafiTargetGyro", "ShafiTargetVel", "ShafiTargetWeld" }) do
			local obj = root:FindFirstChild(name)
			if obj then obj:Destroy() end
		end
		root.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = false
		hum.Sit = false
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	end
end

local function stopTargetEsp()
	clearTargetConn("ESP")
	if targetEspBox then pcall(function() targetEspBox:Remove() end) targetEspBox = nil end
	if targetEspTag then pcall(function() targetEspTag:Remove() end) targetEspTag = nil end
end

local function stopTargetInfoPanel()
	clearTargetConn("InfoPanel")
	if targetInfoGui then targetInfoGui:Destroy() targetInfoGui = nil end
end

local function cleanupTargetVisuals()
	stopTargetEsp()
	stopTargetInfoPanel()
	if savedOutfitsFolder then savedOutfitsFolder:Destroy() savedOutfitsFolder = nil end
	for _, c in ipairs(targetChatConns) do c:Disconnect() end
	table.clear(targetChatConns)
end

local function disableAllTargetFeatures(exceptKey)
	for key, setter in pairs(targetSetters) do
		if key ~= exceptKey and TargetState[key] then
			TargetState[key] = false
			setter(false, false)
		end
	end
	clearAllTargetConns()
	restoreLocalPhysics()
end

local function getTargetRoot(plr)
	local char = plr and plr.Character
	if not char then return nil, nil, nil end
	return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

local function playTargetAnim(animId, speed)
	if targetAnimTrack then pcall(function() targetAnimTrack:Stop() end) targetAnimTrack = nil end
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	local ok, track = pcall(function() return hum:LoadAnimation(anim) end)
	if ok and track then
		track.Looped = true
		track:Play()
		track:AdjustSpeed(speed or 1)
		targetAnimTrack = track
	end
end

local function attachToTarget(key, offsetFn, opts)
	opts = opts or {}
	clearTargetConn(key)
	if opts.disableCollision then setPlayerCollisions(false) end
	if opts.animId then playTargetAnim(opts.animId, opts.animSpeed or 1) end
	targetConns[key] = RunService.Heartbeat:Connect(function()
		if not TargetState[key] then return end
		local target = SelectedTargetPlayer
		if not target or not target.Parent then return end
		local _, tRoot = getTargetRoot(target)
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if not (tRoot and myRoot) then return end
		if opts.platformStand and myHum then myHum.PlatformStand = true end
		if opts.sit and myHum then myHum.Sit = true end
		local cf = offsetFn(tRoot, os.clock())
		if cf then
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
			myRoot.CFrame = cf
		end
	end)
end

local function createCollapsibleSection(page, titleText, emoji, accentColor, defaultExpanded)
	local expanded = defaultExpanded or false
	local Section = Instance.new("Frame")
	Section.Size = UDim2.new(1, -12, 0, 44)
	Section.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Section.BackgroundTransparency = 0.22
	Section.ClipsDescendants = true
	Section.Parent = page
	addCorner(Section, 16)
	addStroke(Section, accentColor or Color3.fromRGB(0, 245, 155), 1, 0.65)

	local Header = Instance.new("TextButton")
	Header.Size = UDim2.new(1, 0, 0, 44)
	Header.BackgroundTransparency = 1
	Header.Text = ""
	Header.Parent = Section

	local Badge = Instance.new("Frame")
	Badge.Size = UDim2.new(0, 26, 0, 26)
	Badge.Position = UDim2.new(0, 12, 0.5, -13)
	Badge.BackgroundColor3 = Color3.fromRGB(24, 34, 38)
	Badge.Parent = Header
	addCorner(Badge, 8)

	local BadgeText = Instance.new("TextLabel")
	BadgeText.Size = UDim2.new(1, 0, 1, 0)
	BadgeText.BackgroundTransparency = 1
	BadgeText.Text = emoji
	BadgeText.TextSize = 13
	BadgeText.Parent = Badge

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -80, 1, 0)
	Title.Position = UDim2.new(0, 46, 0, 0)
	Title.BackgroundTransparency = 1
	Title.Text = titleText
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 13
	Title.TextColor3 = Color3.fromRGB(242, 246, 252)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Header

	local Chevron = Instance.new("TextLabel")
	Chevron.Size = UDim2.new(0, 24, 1, 0)
	Chevron.Position = UDim2.new(1, -30, 0, 0)
	Chevron.BackgroundTransparency = 1
	Chevron.Text = expanded and "⌃" or "⌄"
	Chevron.Font = Enum.Font.GothamBold
	Chevron.TextSize = 15
	Chevron.TextColor3 = Color3.fromRGB(180, 190, 205)
	Chevron.Parent = Header

	local Body = Instance.new("Frame")
	Body.Size = UDim2.new(1, -16, 0, 0)
	Body.Position = UDim2.new(0, 8, 0, 48)
	Body.BackgroundTransparency = 1
	Body.Parent = Section

	local Layout = Instance.new("UIListLayout")
	Layout.Padding = UDim.new(0, 6)
	Layout.SortOrder = Enum.SortOrder.LayoutOrder
	Layout.Parent = Body

	local function resize()
		Section.Size = UDim2.new(1, -12, 0, expanded and (54 + Layout.AbsoluteContentSize.Y + 6) or 44)
	end

	Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
	Header.MouseButton1Click:Connect(function()
		PlayClickSound()
		expanded = not expanded
		Chevron.Text = expanded and "⌃" or "⌄"
		resize()
	end)

	local function addSectionToggle(key, labelText, subText, callback)
		local hasSub = subText and subText ~= ""
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, hasSub and 52 or 44)
		Row.BackgroundColor3 = Color3.fromRGB(22, 27, 38)
		Row.BackgroundTransparency = 0.25
		Row.Parent = Body
		addCorner(Row, 12)
		addStroke(Row, Color3.fromRGB(255, 255, 255), 1, 0.86)

		local Lbl = Instance.new("TextLabel")
		Lbl.Size = UDim2.new(1, -76, 0, 18)
		Lbl.Position = UDim2.new(0, 12, 0, hasSub and 8 or 13)
		Lbl.BackgroundTransparency = 1
		Lbl.Text = labelText
		Lbl.Font = Enum.Font.GothamMedium
		Lbl.TextSize = 12
		Lbl.TextColor3 = Color3.fromRGB(238, 242, 248)
		Lbl.TextXAlignment = Enum.TextXAlignment.Left
		Lbl.Parent = Row

		if hasSub then
			local Sub = Instance.new("TextLabel")
			Sub.Size = UDim2.new(1, -76, 0, 14)
			Sub.Position = UDim2.new(0, 12, 0, 28)
			Sub.BackgroundTransparency = 1
			Sub.Text = subText
			Sub.Font = Enum.Font.Gotham
			Sub.TextSize = 9
			Sub.TextColor3 = Color3.fromRGB(145, 156, 172)
			Sub.TextXAlignment = Enum.TextXAlignment.Left
			Sub.Parent = Row
		end

		local state = false
		local Track = Instance.new("TextButton")
		Track.Size = UDim2.new(0, 44, 0, 22)
		Track.Position = UDim2.new(1, -56, 0.5, -11)
		Track.Text = ""
		Track.AutoButtonColor = false
		Track.BackgroundColor3 = Color3.fromRGB(60, 66, 78)
		Track.Parent = Row
		addCorner(Track, 11)

		local Knob = Instance.new("Frame")
		Knob.Size = UDim2.new(0, 16, 0, 16)
		Knob.Position = UDim2.new(0, 3, 0.5, -8)
		Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Knob.Parent = Track
		addCorner(Knob, 8)

		local function setState(newState, fireCallback)
			state = newState
			TargetState[key] = state
			TweenService:Create(Track, TweenInfo.new(0.16), {
				BackgroundColor3 = state and Color3.fromRGB(0, 245, 155) or Color3.fromRGB(60, 66, 78),
			}):Play()
			TweenService:Create(Knob, TweenInfo.new(0.16), {
				Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
			}):Play()
			if fireCallback and callback then callback(state) end
		end

		targetSetters[key] = setState
		Track.MouseButton1Click:Connect(function()
			PlayClickSound()
			setState(not state, true)
		end)
		resize()
	end

	return { AddToggle = addSectionToggle }
end

-- Select Target Card
do
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -12, 0, 146)
	Card.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	Card.BackgroundTransparency = 0.22
	Card.Parent = TargetPage
	addCorner(Card, 16)
	addStroke(Card, Color3.fromRGB(0, 245, 155), 1, 0.72)

	local Header = Instance.new("TextLabel")
	Header.Size = UDim2.new(1, -76, 0, 20)
	Header.Position = UDim2.new(0, 14, 0, 10)
	Header.BackgroundTransparency = 1
	Header.Text = "🎯  Select Target"
	Header.Font = Enum.Font.GothamBold
	Header.TextSize = 13
	Header.TextColor3 = Color3.fromRGB(242, 246, 252)
	Header.TextXAlignment = Enum.TextXAlignment.Left
	Header.Parent = Card

	local CountBadge = Instance.new("TextLabel")
	CountBadge.Size = UDim2.new(0, 52, 0, 20)
	CountBadge.Position = UDim2.new(1, -64, 0, 10)
	CountBadge.BackgroundColor3 = Color3.fromRGB(24, 34, 44)
	CountBadge.Text = "👤 0"
	CountBadge.Font = Enum.Font.GothamBold
	CountBadge.TextSize = 11
	CountBadge.TextColor3 = Color3.fromRGB(0, 245, 155)
	CountBadge.Parent = Card
	addCorner(CountBadge, 10)

	local SearchBox = Instance.new("TextBox")
	SearchBox.Size = UDim2.new(1, -28, 0, 32)
	SearchBox.Position = UDim2.new(0, 14, 0, 36)
	SearchBox.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
	SearchBox.BackgroundTransparency = 0.2
	SearchBox.Text = ""
	SearchBox.PlaceholderText = "Type the start of target's username..."
	SearchBox.ClearTextOnFocus = false
	SearchBox.Font = Enum.Font.Gotham
	SearchBox.TextSize = 11
	SearchBox.TextColor3 = Color3.fromRGB(240, 245, 250)
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left
	SearchBox.Parent = Card
	addCorner(SearchBox, 10)

	local ShowPlayersRow = Instance.new("Frame")
	ShowPlayersRow.Size = UDim2.new(1, -28, 0, 30)
	ShowPlayersRow.Position = UDim2.new(0, 14, 0, 74)
	ShowPlayersRow.BackgroundColor3 = Color3.fromRGB(22, 27, 38)
	ShowPlayersRow.BackgroundTransparency = 0.25
	ShowPlayersRow.Parent = Card
	addCorner(ShowPlayersRow, 10)

	local ShowLbl = Instance.new("TextLabel")
	ShowLbl.Size = UDim2.new(1, -66, 1, 0)
	ShowLbl.Position = UDim2.new(0, 10, 0, 0)
	ShowLbl.BackgroundTransparency = 1
	ShowLbl.Text = "Show players (0)"
	ShowLbl.Font = Enum.Font.GothamMedium
	ShowLbl.TextSize = 11
	ShowLbl.TextColor3 = Color3.fromRGB(225, 232, 242)
	ShowLbl.TextXAlignment = Enum.TextXAlignment.Left
	ShowLbl.Parent = ShowPlayersRow

	local showList = false
	local ShowTrack = Instance.new("TextButton")
	ShowTrack.Size = UDim2.new(0, 42, 0, 20)
	ShowTrack.Position = UDim2.new(1, -50, 0.5, -10)
	ShowTrack.Text = ""
	ShowTrack.AutoButtonColor = false
	ShowTrack.BackgroundColor3 = Color3.fromRGB(60, 66, 78)
	ShowTrack.Parent = ShowPlayersRow
	addCorner(ShowTrack, 10)

	local ShowKnob = Instance.new("Frame")
	ShowKnob.Size = UDim2.new(0, 14, 0, 14)
	ShowKnob.Position = UDim2.new(0, 3, 0.5, -7)
	ShowKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ShowKnob.Parent = ShowTrack
	addCorner(ShowKnob, 7)

	local StatusLbl = Instance.new("TextLabel")
	StatusLbl.Size = UDim2.new(1, -28, 0, 24)
	StatusLbl.Position = UDim2.new(0, 14, 0, 112)
	StatusLbl.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	StatusLbl.BackgroundTransparency = 0.35
	StatusLbl.Text = "No players found"
	StatusLbl.Font = Enum.Font.GothamMedium
	StatusLbl.TextSize = 11
	StatusLbl.TextColor3 = Color3.fromRGB(165, 175, 190)
	StatusLbl.Parent = Card
	addCorner(StatusLbl, 8)

	local PickerFrame = Instance.new("ScrollingFrame")
	PickerFrame.Size = UDim2.new(1, -12, 0, 96)
	PickerFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	PickerFrame.BackgroundTransparency = 0.22
	PickerFrame.ScrollBarThickness = 2
	PickerFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 245, 155)
	PickerFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	PickerFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	PickerFrame.Visible = false
	PickerFrame.Parent = TargetPage
	addCorner(PickerFrame, 14)
	addStroke(PickerFrame, Color3.fromRGB(78, 168, 255), 1, 0.65)

	local PickerLayout = Instance.new("UIListLayout")
	PickerLayout.Padding = UDim.new(0, 4)
	PickerLayout.Parent = PickerFrame

	local function refreshTargetList()
		local query = SearchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
		local matches = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local u = plr.Name:lower()
				local d = plr.DisplayName:lower()
				if query == "" or u:sub(1, #query) == query or d:sub(1, #query) == query or u:find(query, 1, true) then
					table.insert(matches, plr)
				end
			end
		end
		CountBadge.Text = "👤 " .. tostring(#matches)
		ShowLbl.Text = "Show players (" .. tostring(#matches) .. ")"

		for _, child in ipairs(PickerFrame:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end

		if #matches == 0 then
			StatusLbl.Text = SelectedTargetPlayer and ("Selected: " .. SelectedTargetPlayer.DisplayName .. " (@" .. SelectedTargetPlayer.Name .. ")") or "No players found"
		else
			StatusLbl.Text = (SelectedTargetPlayer and SelectedTargetPlayer.Parent)
				and ("Target: " .. SelectedTargetPlayer.DisplayName .. " (@" .. SelectedTargetPlayer.Name .. ")")
				or "Tap 'Show players' or type a username"
			for _, plr in ipairs(matches) do
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, -8, 0, 28)
				btn.BackgroundColor3 = (SelectedTargetPlayer == plr) and Color3.fromRGB(0, 155, 105) or Color3.fromRGB(28, 35, 48)
				btn.Text = "  " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
				btn.Font = Enum.Font.GothamBold
				btn.TextSize = 11
				btn.TextColor3 = Color3.fromRGB(242, 246, 252)
				btn.TextXAlignment = Enum.TextXAlignment.Left
				btn.Parent = PickerFrame
				addCorner(btn, 8)
				btn.MouseButton1Click:Connect(function()
					PlayClickSound()
					SelectedTargetPlayer = plr
					SearchBox.Text = plr.Name
					notify("Target locked: " .. plr.Name)
					refreshTargetList()
				end)
			end
		end
	end

	ShowTrack.MouseButton1Click:Connect(function()
		PlayClickSound()
		showList = not showList
		PickerFrame.Visible = showList
		ShowTrack.BackgroundColor3 = showList and Color3.fromRGB(0, 245, 155) or Color3.fromRGB(60, 66, 78)
		ShowKnob.Position = showList and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		refreshTargetList()
	end)

	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = SearchBox.Text:lower():gsub("%s+", "")
		if q ~= "" then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Name:lower():sub(1, #q) == q then
					SelectedTargetPlayer = plr
					break
				end
			end
		end
		refreshTargetList()
	end)

	Players.PlayerAdded:Connect(refreshTargetList)
	Players.PlayerRemoving:Connect(function(plr)
		if SelectedTargetPlayer == plr then
			SelectedTargetPlayer = nil
			disableAllTargetFeatures()
			cleanupTargetVisuals()
		end
		refreshTargetList()
	end)
	refreshTargetList()
end

-- Spy Section
local SpySec = createCollapsibleSection(TargetPage, "Spy", "👁️", Color3.fromRGB(0, 245, 155), true)

SpySec.AddToggle("Spectate", "Spectate Target", "Lock camera onto selected target", function(v)
	clearTargetConn("Spectate")
	local cam = Workspace.CurrentCamera
	if v then
		if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.Spectate(false, false) return end
		targetConns.Spectate = RunService.RenderStepped:Connect(function()
			local _, _, tHum = getTargetRoot(SelectedTargetPlayer)
			if tHum and cam then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = tHum
			end
		end)
		notify("Spectating " .. SelectedTargetPlayer.Name)
	elseif cam then
		cam.CameraType = Enum.CameraType.Custom
		local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if myHum then cam.CameraSubject = myHum end
	end
end)

SpySec.AddToggle("TP", "TP to Target", "Teleport behind target once", function(v)
	if not v then return end
	local _, tRoot = getTargetRoot(SelectedTargetPlayer)
	local myRoot = getRootPart()
	if tRoot and myRoot then
		myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3.5)
		notify("Teleported to " .. SelectedTargetPlayer.Name)
	else
		notify("Target not found.")
	end
	task.defer(function() targetSetters.TP(false, false) end)
end)

SpySec.AddToggle("Follow", "Follow Target", "Stay behind target continuously", function(v)
	if v then
		if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.Follow(false, false) return end
		attachToTarget("Follow", function(tRoot) return tRoot.CFrame * CFrame.new(0, 0, 4) end, { disableCollision = true })
		notify("Following " .. SelectedTargetPlayer.Name)
	else
		clearTargetConn("Follow")
		setPlayerCollisions(true)
	end
end)

SpySec.AddToggle("ESP", "Target ESP", "Highlight box & distance for target", function(v)
	stopTargetEsp()
	if not v then return end
	if not SelectedTargetPlayer or not hasDrawing() then
		notify(not hasDrawing() and "Drawing API unavailable." or "Select a target first.")
		targetSetters.ESP(false, false)
		return
	end
	targetEspBox = Drawing.new("Square")
	targetEspBox.Thickness = 2
	targetEspBox.Filled = false
	targetEspBox.Color = Color3.fromRGB(0, 245, 155)
	targetEspTag = Drawing.new("Text")
	targetEspTag.Size = 14
	targetEspTag.Center = true
	targetEspTag.Outline = true
	targetEspTag.Color = Color3.fromRGB(255, 255, 255)
	targetConns.ESP = RunService.RenderStepped:Connect(function()
		local cam = Workspace.CurrentCamera
		local tChar, tRoot = getTargetRoot(SelectedTargetPlayer)
		if not (cam and tChar and tRoot) then targetEspBox.Visible = false targetEspTag.Visible = false return end
		local pos, onScreen = cam:WorldToViewportPoint(tRoot.Position)
		if not onScreen then targetEspBox.Visible = false targetEspTag.Visible = false return end
		local head = tChar:FindFirstChild("Head")
		local top = head and cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0)) or Vector3.new(pos.X, pos.Y - 35, 0)
		local bot = cam:WorldToViewportPoint(tRoot.Position - Vector3.new(0, 3, 0))
		local h = math.max(16, math.abs(top.Y - bot.Y))
		local w = h * 0.65
		targetEspBox.Size = Vector2.new(w, h)
		targetEspBox.Position = Vector2.new(pos.X - w / 2, top.Y)
		targetEspBox.Visible = true
		local myRoot = getRootPart()
		local dist = myRoot and math.floor((myRoot.Position - tRoot.Position).Magnitude) or 0
		targetEspTag.Text = SelectedTargetPlayer.DisplayName .. " [" .. dist .. "m]"
		targetEspTag.Position = Vector2.new(pos.X, top.Y - 16)
		targetEspTag.Visible = true
	end)
end)

SpySec.AddToggle("RevealOutfits", "Reveal Saved Outfits", "Clone target accessories/clothing locally", function(v)
	if savedOutfitsFolder then savedOutfitsFolder:Destroy() savedOutfitsFolder = nil end
	if not v then return end
	local tChar = SelectedTargetPlayer and SelectedTargetPlayer.Character
	local myChar = LocalPlayer.Character
	if not (tChar and myChar) then notify("Target character not ready.") targetSetters.RevealOutfits(false, false) return end
	savedOutfitsFolder = Instance.new("Folder")
	savedOutfitsFolder.Name = "ShafiTargetOutfit"
	savedOutfitsFolder.Parent = myChar
	for _, item in ipairs(tChar:GetChildren()) do
		if item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
			pcall(function() item:Clone().Parent = savedOutfitsFolder end)
		end
	end
	notify("Outfit revealed locally.")
end)

SpySec.AddToggle("InfoPanel", "Target Info Panel", "Floating stats card for target", function(v)
	stopTargetInfoPanel()
	if not v then return end
	if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.InfoPanel(false, false) return end
	targetInfoGui = Instance.new("ScreenGui")
	targetInfoGui.Name = "ShafiTargetInfoGui"
	targetInfoGui.ResetOnSpawn = false
	targetInfoGui.Parent = PlayerGui
	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(0, 220, 0, 108)
	panel.Position = UDim2.new(0.72, 0, 0.14, 0)
	panel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	panel.BackgroundTransparency = 0.15
	panel.Active = true
	panel.Draggable = true
	panel.Parent = targetInfoGui
	addCorner(panel, 14)
	addStroke(panel, Color3.fromRGB(0, 245, 155), 1.2, 0.45)
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -16, 1, -12)
	txt.Position = UDim2.new(0, 8, 0, 6)
	txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamMedium
	txt.TextSize = 11
	txt.TextColor3 = Color3.fromRGB(240, 245, 250)
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextYAlignment = Enum.TextYAlignment.Top
	txt.Parent = panel
	targetConns.InfoPanel = RunService.RenderStepped:Connect(function()
		local plr = SelectedTargetPlayer
		if not plr then return end
		local _, tRoot, tHum = getTargetRoot(plr)
		local myRoot = getRootPart()
		local hp = tHum and (math.floor(tHum.Health) .. "/" .. math.floor(tHum.MaxHealth)) or "N/A"
		local dist = (tRoot and myRoot) and (math.floor((tRoot.Position - myRoot.Position).Magnitude) .. "m") or "N/A"
		txt.Text = string.format("🎯 %s\n@%s  •  ID: %d\n❤️ HP: %s\n📏 Dist: %s", plr.DisplayName, plr.Name, plr.UserId, hp, dist)
	end)
end)

-- Fun Section
local FunSec = createCollapsibleSection(TargetPage, "Fun", "😁", Color3.fromRGB(78, 168, 255), false)
FunSec.AddToggle("Bang", "Bang", "Loop motion behind target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Bang(false, false) return end
		attachToTarget("Bang", function(tRoot, t) return tRoot.CFrame * CFrame.new(0, 0, 1.6 + math.sin(t * 14) * 1.4) end, { disableCollision = true })
	else clearTargetConn("Bang") setPlayerCollisions(true) end
end)
FunSec.AddToggle("BangFace", "Bang Target Face", "Loop motion in front of target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.BangFace(false, false) return end
		attachToTarget("BangFace", function(tRoot, t) return tRoot.CFrame * CFrame.new(0, 0.4, -1.6 - math.sin(t * 14) * 1.2) * CFrame.Angles(0, math.pi, 0) end, { disableCollision = true })
	else clearTargetConn("BangFace") setPlayerCollisions(true) end
end)
FunSec.AddToggle("Jerk", "Jerk on Target", "Animate & stay near target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Jerk(false, false) return end
		local animId = IsR15Character(LocalPlayer) and "rbxassetid://698251653" or "rbxassetid://72042024"
		attachToTarget("Jerk", function(tRoot) return tRoot.CFrame * CFrame.new(0, 0, 2.2) end, { disableCollision = true, animId = animId, animSpeed = 0.7 })
	else clearTargetConn("Jerk") if targetAnimTrack then pcall(function() targetAnimTrack:Stop() end) targetAnimTrack = nil end setPlayerCollisions(true) end
end)
FunSec.AddToggle("Hug", "Hug Target", "Wrap & hold onto target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Hug(false, false) return end
		attachToTarget("Hug", function(tRoot) return tRoot.CFrame * CFrame.new(0, 0, -1.1) * CFrame.Angles(0, math.pi, 0) end, { disableCollision = true, platformStand = true })
	else clearTargetConn("Hug") restoreLocalPhysics() setPlayerCollisions(true) end
end)
FunSec.AddToggle("Sit", "Sit on Target", "Sit on target's head/shoulders", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Sit(false, false) return end
		attachToTarget("Sit", function(tRoot) return tRoot.CFrame * CFrame.new(0, 2.4, 0) end, { disableCollision = true, sit = true })
	else clearTargetConn("Sit") restoreLocalPhysics() setPlayerCollisions(true) end
end)
FunSec.AddToggle("Backpack", "Backpack", "Ride on target's back", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Backpack(false, false) return end
		attachToTarget("Backpack", function(tRoot) return tRoot.CFrame * CFrame.new(0, 0.4, 1.35) end, { disableCollision = true, platformStand = true })
	else clearTargetConn("Backpack") restoreLocalPhysics() setPlayerCollisions(true) end
end)
FunSec.AddToggle("Carry", "Carry", "Map disables player collision", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Carry(false, false) return end
		attachToTarget("Carry", function(tRoot) return tRoot.CFrame * CFrame.new(0, 1.2, -1.6) * CFrame.Angles(0, math.pi, 0) end, { disableCollision = true })
	else clearTargetConn("Carry") setPlayerCollisions(true) end
end)
FunSec.AddToggle("Whip", "Whip Target", "Orbit whip motion around target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Whip(false, false) return end
		attachToTarget("Whip", function(tRoot, t) local a = t * 5 return CFrame.new(tRoot.Position + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4), tRoot.Position) end, { disableCollision = true })
	else clearTargetConn("Whip") setPlayerCollisions(true) end
end)
FunSec.AddToggle("Punch", "Punch Target", "Rapid lunge punch toward target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Punch(false, false) return end
		attachToTarget("Punch", function(tRoot, t) local d = 3.2 - math.abs(math.sin(t * 10)) * 2.1 return CFrame.new(tRoot.Position - tRoot.CFrame.LookVector * d, tRoot.Position) end, { disableCollision = true })
	else clearTargetConn("Punch") setPlayerCollisions(true) end
end)
FunSec.AddToggle("Poop", "Poop-on Target", "Hover above target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Poop(false, false) return end
		attachToTarget("Poop", function(tRoot) return tRoot.CFrame * CFrame.new(0, 3.6, 0) end, { disableCollision = true, platformStand = true })
	else clearTargetConn("Poop") restoreLocalPhysics() setPlayerCollisions(true) end
end)

-- Tricks Section
local TricksSec = createCollapsibleSection(TargetPage, "Tricks", "⚡", Color3.fromRGB(255, 190, 60), false)
TricksSec.AddToggle("Fling", "Target Fling", "Map disables player collision", function(v)
	clearTargetConn("Fling")
	if v then
		if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.Fling(false, false) return end
		local myRoot = getRootPart()
		if myRoot then flingReturnCFrame = myRoot.CFrame end
		setPlayerCollisions(false)
		targetConns.Fling = RunService.Heartbeat:Connect(function()
			if not TargetState.Fling then return end
			local _, tRoot = getTargetRoot(SelectedTargetPlayer)
			local r = getRootPart()
			if tRoot and r then
				r.CFrame = tRoot.CFrame
				local oldV = r.Velocity
				r.Velocity = Vector3.new(95000, 95000, 95000)
				RunService.RenderStepped:Wait()
				if r and r.Parent then r.Velocity = oldV end
			end
		end)
	else
		setPlayerCollisions(true)
		local r = getRootPart()
		if r then r.AssemblyLinearVelocity = Vector3.zero r.AssemblyAngularVelocity = Vector3.zero if flingReturnCFrame then r.CFrame = flingReturnCFrame flingReturnCFrame = nil end end
	end
end)
TricksSec.AddToggle("BringParts", "Bring Parts to Target", "Pull unanchored parts to target", function(v)
	clearTargetConn("BringParts")
	if not v then return end
	if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.BringParts(false, false) return end
	targetConns.BringParts = RunService.Heartbeat:Connect(function()
		local _, tRoot = getTargetRoot(SelectedTargetPlayer)
		if not tRoot then return end
		for _, part in ipairs(Workspace:GetDescendants()) do
			if part:IsA("BasePart") and not part.Anchored and not part:IsDescendantOf(LocalPlayer.Character) then
				if (part.Position - tRoot.Position).Magnitude < 120 then
					pcall(function() part.CFrame = tRoot.CFrame * CFrame.new(math.random(-3, 3), math.random(0, 3), math.random(-3, 3)) end)
				end
			end
		end
	end)
end)
TricksSec.AddToggle("ChatMimic", "Target Chat Mimic", "Copy target's chat messages", function(v)
	for _, c in ipairs(targetChatConns) do c:Disconnect() end
	table.clear(targetChatConns)
	if not v then return end
	if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.ChatMimic(false, false) return end
	table.insert(targetChatConns, SelectedTargetPlayer.Chatted:Connect(function(msg)
		if TargetState.ChatMimic then
			pcall(function()
				local ch = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
				if ch then ch:SendAsync(msg)
				else ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All") end
			end)
		end
	end))
end)
TricksSec.AddToggle("CopyWalk", "Copy Walk", "Mirror target's movement direction", function(v)
	clearTargetConn("CopyWalk")
	if not v then return end
	if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.CopyWalk(false, false) return end
	targetConns.CopyWalk = RunService.Heartbeat:Connect(function()
		local _, _, tHum = getTargetRoot(SelectedTargetPlayer)
		local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if tHum and myHum then myHum:Move(tHum.MoveDirection, false) if tHum.Jump then myHum.Jump = true end end
	end)
end)
TricksSec.AddToggle("Aimbot", "Aimbot", "Point camera toward target", function(v)
	clearTargetConn("Aimbot")
	if not v then return end
	if not SelectedTargetPlayer then notify("Select a target first.") targetSetters.Aimbot(false, false) return end
	targetConns.Aimbot = RunService.RenderStepped:Connect(function()
		local tChar = SelectedTargetPlayer.Character
		local part = tChar and (tChar:FindFirstChild("Head") or tChar:FindFirstChild("HumanoidRootPart"))
		local cam = Workspace.CurrentCamera
		if part and cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position) end
	end)
end)
TricksSec.AddToggle("Emotes", "Target Emotes", "Play dance emote near target", function(v)
	if v then
		if not SelectedTargetPlayer then targetSetters.Emotes(false, false) return end
		attachToTarget("Emotes", function(tRoot) return tRoot.CFrame * CFrame.new(0, 0, 4.5) end, { disableCollision = true, animId = "rbxassetid://507771019", animSpeed = 1 })
	else clearTargetConn("Emotes") if targetAnimTrack then pcall(function() targetAnimTrack:Stop() end) targetAnimTrack = nil end setPlayerCollisions(true) end
end)

--// =========================================================================
--// SPAMMER TAB (Merged from zm-spammer.txt)
--// =========================================================================
do
	local RE = ReplicatedStorage:FindFirstChild("RE")
	local NameRemote = RE and RE:FindFirstChild("1RPNam1eTex1t") or nil
	local ColorRemote = RE and RE:FindFirstChild("1RPNam1eColo1r") or nil

	local spamMode = "Normal"
	local spamRunning = false

	local normalWords = {
		"TMX KUDAI Dining Table", "Bed Sheet ", "TMX MEI Keyboard ", "TMX KUDAI Notebook ",
		"TMX MEI Running Shoes ", "TMX MARE Running Shoes ", "TMX MARE Ceiling Fan ",
		"TMX MEI Desk Lamp ", "TMX KUDAI Ceiling Fan ", "TMX KUDAI CHIPS✌🏻",
		"TMX MEI Bicycle ", "TMX KUDAI Bed Sheet ", "TMX KUDAI Wall Clock ",
		"TMX MARE Smart Phone ", "TMX MEI Headphones ", "TMX KUDAI Coffee Mug ",
		"Dining Table ", "TMX MARE Water Bottle ", "TMX MARE Umbrella ",
		"TMX MARE Wooden Door ", "TMX MARE Backpack ", "TMX MEI Toothbrush ",
		"TMX INFINITE MEGA ULTRA BRAZILIAN SIGMA DESTROYER METEOR ULTIMATE PUNCH ACTIVATED ACROSS ALL DIMENSIONS AT 999999999999% POWER 😎😈",
		"TMX HYPER ULTRA MEGA COSMIC BRAZILIAN KING KONG THUNDER PUNCH LAUNCHED AT 999 UNIVERSES 🌎👊⚡",
		"SUPER DUPER OMEGA FINAL FORM GODZILLA TORNADO SMASH SENT THE ENTIRE GALAXY INTO THE SHADOW REALM 🦖🌪️💥",
		"Tmx SUPER MEGA ULTIMATE BRAZILIAN GODZILLA PUNCH LUNCHED THROUGHOUT THE WORLD 👽😜"
	}

	local aggWords = {
		"TNT", "HSY", "END", "GM", "DJ", "RR", "CTX", "FAW", "ROW",
		"DED", "OC3", "CQ", "H8?", "FED", "KIT", "BOX", "LDC", "GNG"
	}

	local function sendSpamChat(msg)
		local ch = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
		if ch then
			pcall(function() ch:SendAsync(msg) end)
		else
			local legacyChat = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			if legacyChat and legacyChat:FindFirstChild("SayMessageRequest") then
				pcall(function() legacyChat.SayMessageRequest:FireServer(msg, "All") end)
			end
		end
	end

	local function applySpamIdentity()
		if NameRemote then
			pcall(function()
				NameRemote:FireServer("RolePlayName", "* ZM X MONK SPAMMER *")
				NameRemote:FireServer("RolePlayBio", "* ZERO MERCY // SHAFI HUB *")
			end)
		end
		if ColorRemote then
			pcall(function()
				local c = (spamMode == "Aggressive") and Color3.fromRGB(255, 0, 50) or Color3.fromRGB(0, 245, 155)
				ColorRemote:FireServer("PickingRPNameColor", c)
				ColorRemote:FireServer("PickingRPBioColor", c)
			end)
		end
	end

	-- Mode Selector Card
	local ModeCard = Instance.new("Frame")
	ModeCard.Size = UDim2.new(1, -12, 0, 56)
	ModeCard.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	ModeCard.BackgroundTransparency = 0.22
	ModeCard.Parent = SpammerPage
	addCorner(ModeCard, 16)
	addStroke(ModeCard, Color3.fromRGB(0, 245, 155), 1, 0.72)

	local NormalModeBtn = Instance.new("TextButton")
	NormalModeBtn.Size = UDim2.new(0.5, -14, 0, 36)
	NormalModeBtn.Position = UDim2.new(0, 10, 0.5, -18)
	NormalModeBtn.BackgroundColor3 = Color3.fromRGB(0, 195, 125)
	NormalModeBtn.Text = "NORMAL SPAM"
	NormalModeBtn.Font = Enum.Font.GothamBold
	NormalModeBtn.TextSize = 11
	NormalModeBtn.TextColor3 = Color3.fromRGB(10, 18, 14)
	NormalModeBtn.Parent = ModeCard
	addCorner(NormalModeBtn, 10)

	local AggModeBtn = Instance.new("TextButton")
	AggModeBtn.Size = UDim2.new(0.5, -14, 0, 36)
	AggModeBtn.Position = UDim2.new(0.5, 4, 0.5, -18)
	AggModeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 54)
	AggModeBtn.Text = "AGGRESSIVE 💣"
	AggModeBtn.Font = Enum.Font.GothamBold
	AggModeBtn.TextSize = 11
	AggModeBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
	AggModeBtn.Parent = ModeCard
	addCorner(AggModeBtn, 10)

	-- 4 Target Boxes Card
	local TargetsCard = Instance.new("Frame")
	TargetsCard.Size = UDim2.new(1, -12, 0, 106)
	TargetsCard.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	TargetsCard.BackgroundTransparency = 0.22
	TargetsCard.Parent = SpammerPage
	addCorner(TargetsCard, 16)
	addStroke(TargetsCard, Color3.fromRGB(255, 255, 255), 1, 0.80)

	local spamTargets = {}
	for i = 1, 4 do
		local box = Instance.new("TextBox")
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		box.Size = UDim2.new(0.5, -14, 0, 38)
		box.Position = UDim2.new(col * 0.5, col == 0 and 10 or 4, 0, 10 + row * 48)
		box.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
		box.PlaceholderText = "TARGET " .. i
		box.PlaceholderColor3 = Color3.fromRGB(140, 155, 175)
		box.Text = ""
		box.ClearTextOnFocus = false
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.TextColor3 = Color3.fromRGB(240, 245, 250)
		box.Parent = TargetsCard
		addCorner(box, 10)
		spamTargets[i] = box
	end

	-- Delay Row
	local delayBox = createInputRow(SpammerPage, "Runtime Delay (seconds)", "0.8", "0.8", "Save Delay", function(txt)
		local n = tonumber(txt)
		if not n or n < 0.2 then
			notify("Minimum delay is 0.2s")
		else
			notify("Spam delay set to " .. tostring(n) .. "s")
		end
	end)

	-- Identity Button
	createActionCard(SpammerPage, "Apply RP Identity (ZM x MONK)", "Sets RolePlayName/Bio & RP color remotes", Color3.fromRGB(78, 168, 255), function()
		PlayClickSound()
		applySpamIdentity()
		notify("RP Identity applied!")
	end)

	-- Start / Stop Button
	local StartSpamBtn = Instance.new("TextButton")
	StartSpamBtn.Size = UDim2.new(1, -12, 0, 44)
	StartSpamBtn.BackgroundColor3 = Color3.fromRGB(220, 35, 65)
	StartSpamBtn.Text = "START ZM SPAMMER"
	StartSpamBtn.Font = Enum.Font.GothamBlack
	StartSpamBtn.TextSize = 13
	StartSpamBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	StartSpamBtn.Parent = SpammerPage
	addCorner(StartSpamBtn, 14)

	local function refreshSpamModeUI()
		if spamMode == "Normal" then
			NormalModeBtn.BackgroundColor3 = Color3.fromRGB(0, 195, 125)
			NormalModeBtn.TextColor3 = Color3.fromRGB(10, 18, 14)
			AggModeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 54)
			AggModeBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
		else
			AggModeBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 50)
			AggModeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			NormalModeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 54)
			NormalModeBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
		end
	end

	NormalModeBtn.MouseButton1Click:Connect(function()
		PlayClickSound()
		spamMode = "Normal"
		refreshSpamModeUI()
		notify("Spam Mode: Normal")
	end)

	AggModeBtn.MouseButton1Click:Connect(function()
		PlayClickSound()
		spamMode = "Aggressive"
		refreshSpamModeUI()
		notify("Spam Mode: Aggressive")
	end)

	StartSpamBtn.MouseButton1Click:Connect(function()
		PlayClickSound()
		spamRunning = not spamRunning
		StartSpamBtn.Text = spamRunning and "TERMINATE SPAMMER" or "START ZM SPAMMER"
		StartSpamBtn.BackgroundColor3 = spamRunning and Color3.fromRGB(35, 35, 45) or Color3.fromRGB(220, 35, 65)

		if not spamRunning then
			notify("Spammer stopped.")
			return
		end

		applySpamIdentity()
		notify("Spammer started (" .. spamMode .. ")")

		task.spawn(function()
			while spamRunning do
				local sp = math.max(tonumber(delayBox.Text) or 0.8, 0.2)
				for _, box in ipairs(spamTargets) do
					if not spamRunning then break end
					local trimmed = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
					if trimmed ~= "" then
						local targetDisplay = trimmed:upper()
						local selectedPattern = ""

						if spamMode == "Normal" then
							local w = {}
							for idx = 1, 7 do
								w[idx] = normalWords[math.random(#normalWords)] .. " "
							end
							local patterns = {
								"@@@@@@@@@@@@@@@@@@@@\n@@@@@@@@ [" .. targetDisplay .. "] " .. w[1] .. "[" .. targetDisplay .. "] " .. w[2] .. "[" .. targetDisplay .. "] " .. w[3] .. "\n@@@@@@@@@@@@@@@@@@@@",
								"[" .. targetDisplay .. "] " .. w[1] .. "[" .. targetDisplay .. "] " .. w[2] .. "\n-_-_-_-_-_-_-_-_-_-_-_-_-_-",
								"----------------------------------------\n[" .. targetDisplay .. "] " .. w[1] .. "[" .. targetDisplay .. "] " .. w[2],
								"========================================\n[" .. targetDisplay .. "] " .. w[1] .. "[" .. targetDisplay .. "] " .. w[3]
							}
							selectedPattern = patterns[math.random(1, #patterns)]
						else
							local aggWord = aggWords[math.random(#aggWords)]
							local aggPatterns = {
								"@@@@@@@@@@@@@@ @@@@@@@@@@@@@@ @@@@@@@@@@@@@@ [" .. targetDisplay .. "] > TMX " .. aggWord,
								"@@@@@@@@@@@@@@ @@@@@@@@@@@@@@ @@@@@@@ [" .. targetDisplay .. "] > TMX " .. aggWord,
								"@@@@@@@@@@@@@@ @@@@@@@@@@@@@@ @[" .. targetDisplay .. "] > TMX " .. aggWord
							}
							selectedPattern = aggPatterns[math.random(1, #aggPatterns)]
						end

						sendSpamChat(selectedPattern)
						task.wait(sp)
					end
				end
				task.wait(0.1)
			end
		end)
	end)
end

--// =========================================================================
--// TOOLS TAB
--// =========================================================================
local ToolState = {
	LightingLevel = 3, FreeCamSpeed = 80, SpinToolSpeed = 5,
	LightingBoost = false, FullBrightness = false, NoFog = false, NoCameraClip = false,
	InfiniteZoom = false, FreeCam = false, TpTool = false, F3xHideTool = false,
	JerkTool = false, ShiftLock = false, Invisibility = false, SpinTool = false,
}
local SavedFogStart, SavedFogEnd = Lighting.FogStart, Lighting.FogEnd
local SavedBrightness, SavedGlobalShadows = Lighting.Brightness, Lighting.GlobalShadows
local SavedAmbient, SavedOutdoorAmbient = Lighting.Ambient, Lighting.OutdoorAmbient
local SavedClockTime, SavedGeographicLatitude = Lighting.ClockTime, Lighting.GeographicLatitude
local DefaultMaxZoom = LocalPlayer.CameraMaxZoomDistance or 400
local DefaultMinZoom = LocalPlayer.CameraMinZoomDistance or 0.5
local FreeCamConn, FreeCamInputConn, SpinToolConn, NoCamClipConn = nil, nil, nil, nil
local ShiftLockRenderConn, InvisibleHeartbeatConn, JerkRespawnConn = nil, nil, nil
local FreeCamYaw, FreeCamPitch = 0, 0
local InvisibleParts, F3xTrackedGuis = {}, {}
local F3xLoaded = false

local function ApplyLightingState(enabled)
	pcall(function()
		if enabled then
			Lighting.Brightness = math.clamp(ToolState.LightingLevel * 1.2, 0.5, 10)
			Lighting.GlobalShadows = false
			Lighting.Ambient = Color3.fromRGB(190, 190, 190)
			Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
		elseif ToolState.FullBrightness then
			Lighting.Brightness = 5 Lighting.GlobalShadows = false Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		else
			Lighting.Brightness = SavedBrightness Lighting.GlobalShadows = SavedGlobalShadows Lighting.Ambient = SavedAmbient Lighting.OutdoorAmbient = SavedOutdoorAmbient
		end
	end)
end

local function SetFullBrightness(state)
	ToolState.FullBrightness = state
	pcall(function()
		if state then Lighting.Brightness = 5 Lighting.GlobalShadows = false Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1) Lighting.ClockTime = 14
		elseif ToolState.LightingBoost then ApplyLightingState(true)
		else Lighting.Brightness = SavedBrightness Lighting.GlobalShadows = SavedGlobalShadows Lighting.Ambient = SavedAmbient Lighting.OutdoorAmbient = SavedOutdoorAmbient Lighting.ClockTime = SavedClockTime Lighting.GeographicLatitude = SavedGeographicLatitude end
	end)
end

local function ApplyNoFogState(enabled)
	pcall(function()
		if enabled then
			Lighting.FogStart = 1e6 Lighting.FogEnd = 1e6
			for _, inst in ipairs(Lighting:GetDescendants()) do if inst:IsA("Atmosphere") then inst:SetAttribute("SavedDensity", inst.Density) inst.Density = 0 end end
		else
			Lighting.FogStart = SavedFogStart Lighting.FogEnd = SavedFogEnd
			for _, inst in ipairs(Lighting:GetDescendants()) do if inst:IsA("Atmosphere") then local d = inst:GetAttribute("SavedDensity") if d ~= nil then inst.Density = d end end end
		end
	end)
end

local function SetNoCameraClip(state)
	ToolState.NoCameraClip = state
	if NoCamClipConn then NoCamClipConn:Disconnect() NoCamClipConn = nil end
	if state then
		pcall(function() LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam end)
		NoCamClipConn = RunService.RenderStepped:Connect(function()
			if not ToolState.NoCameraClip then return end
			pcall(function()
				LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local cam = Workspace.CurrentCamera
				if hrp and cam then cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = char:FindFirstChildOfClass("Humanoid") or hrp end
			end)
		end)
	else
		pcall(function() LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom end)
	end
end

local function SetInfiniteZoom(state)
	ToolState.InfiniteZoom = state
	LocalPlayer.CameraMaxZoomDistance = state and math.huge or DefaultMaxZoom
	LocalPlayer.CameraMinZoomDistance = state and 0.5 or DefaultMinZoom
end

local function SetFreeCam(state)
	ToolState.FreeCam = state
	if FreeCamConn then FreeCamConn:Disconnect() FreeCamConn = nil end
	if FreeCamInputConn then FreeCamInputConn:Disconnect() FreeCamInputConn = nil end
	local cam = Workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if state then
		if hum then hum.PlatformStand = true end
		if hrp then hrp.Anchored = true end
		if cam then local _, yRot, xRot = cam.CFrame:ToEulerAnglesYXZ() FreeCamYaw, FreeCamPitch = yRot, xRot cam.CameraType = Enum.CameraType.Scriptable end
		FreeCamInputConn = UserInputService.InputChanged:Connect(function(input)
			if not ToolState.FreeCam then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local s = (input.UserInputType == Enum.UserInputType.Touch) and 0.005 or 0.0035
				FreeCamYaw = FreeCamYaw - input.Delta.X * s
				FreeCamPitch = math.clamp(FreeCamPitch - input.Delta.Y * s, math.rad(-89), math.rad(89))
			end
		end)
		FreeCamConn = RunService.RenderStepped:Connect(function(dt)
			if not ToolState.FreeCam then return end
			cam = Workspace.CurrentCamera
			if not cam then return end
			local rotCF = CFrame.fromEulerAnglesYXZ(FreeCamPitch, FreeCamYaw, 0)
			local spd = math.max(10, tonumber(ToolState.FreeCamSpeed) or 80)
			local mv = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv = mv + rotCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv = mv - rotCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv = mv + rotCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv = mv - rotCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0, 1, 0) end
			local pos = cam.CFrame.Position + (mv.Magnitude > 0 and mv.Unit * spd * dt or Vector3.zero)
			cam.CFrame = CFrame.new(pos) * rotCF
		end)
	else
		if cam then cam.CameraType = Enum.CameraType.Custom if hum then cam.CameraSubject = hum end end
		if hrp then hrp.Anchored = false end
		if hum then hum.PlatformStand = false end
	end
end

local function SetTpTool(state)
	ToolState.TpTool = state
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local ex = bp and bp:FindFirstChild("TP Tool")
	if ex then ex:Destroy() end
	if not state or not bp then return end
	local t = Instance.new("Tool")
	t.Name = "TP Tool"
	t.RequiresHandle = false
	t.Activated:Connect(function()
		local m = LocalPlayer:GetMouse()
		local hrp = getRootPart()
		if m and m.Hit and hrp then hrp.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3, 0)) end
	end)
	t.Parent = bp
end

local function SetF3xHideTool(state)
	ToolState.F3xHideTool = state
	if state and not F3xLoaded then
		local ok, err = pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/f3x.lua"))()
		end)
		if ok then F3xLoaded = true else notify("F3X Error: " .. tostring(err)) end
	end
	for g in pairs(F3xTrackedGuis) do if g and g.Parent then pcall(function() g.Enabled = state end) end end
end

local function SetJerkTool(state)
	ToolState.JerkTool = state
	if JerkRespawnConn then JerkRespawnConn:Disconnect() JerkRespawnConn = nil end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local ex = bp and bp:FindFirstChild("Jerk")
	if ex then ex:Destroy() end
	if not state or not bp then return end
	local t = Instance.new("Tool")
	t.Name = "Jerk"
	t.RequiresHandle = false
	t.Parent = bp
	local active = false
	t.Equipped:Connect(function() active = true end)
	t.Unequipped:Connect(function() active = false end)
	task.spawn(function()
		while ToolState.JerkTool and t.Parent and task.wait(0.25) do
			if active then playTargetAnim(IsR15Character(LocalPlayer) and "rbxassetid://698251653" or "rbxassetid://72042024", 0.7) end
		end
	end)
end

local function SetShiftLock(state)
	ToolState.ShiftLock = state
	if ShiftLockRenderConn then ShiftLockRenderConn:Disconnect() ShiftLockRenderConn = nil end
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.CameraOffset = state and Vector3.new(1.7, 0.5, 0) or Vector3.zero hum.AutoRotate = not state end
	if state then
		ShiftLockRenderConn = RunService.RenderStepped:Connect(function()
			local hrp = getRootPart()
			local cam = Workspace.CurrentCamera
			if hrp and cam then local _, y = cam.CFrame:ToEulerAnglesYXZ() hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, y, 0) end
		end)
	end
end

local function SetInvisibility(state)
	ToolState.Invisibility = state
	if InvisibleHeartbeatConn then InvisibleHeartbeatConn:Disconnect() InvisibleHeartbeatConn = nil end
	local char = LocalPlayer.Character
	if not char then return end
	if state then
		InvisibleParts = {}
		for _, obj in ipairs(char:GetDescendants()) do if obj:IsA("BasePart") and obj.Transparency == 0 then table.insert(InvisibleParts, obj) obj.Transparency = 0.5 end end
		InvisibleHeartbeatConn = RunService.Heartbeat:Connect(function()
			if not ToolState.Invisibility then return end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			local rootPart = getRootPart()
			if hum and rootPart then
				local cf = rootPart.CFrame
				local hidden = cf * CFrame.new(0, -200000, 0)
				rootPart.CFrame = hidden
				RunService.RenderStepped:Wait()
				if ToolState.Invisibility and rootPart.Parent then rootPart.CFrame = cf end
			end
		end)
	else
		for _, p in ipairs(InvisibleParts) do if p and p.Parent then pcall(function() p.Transparency = 0 end) end end
		table.clear(InvisibleParts)
	end
end

local function SetSpinTool(state)
	ToolState.SpinTool = state
	if SpinToolConn then SpinToolConn:Disconnect() SpinToolConn = nil end
	if state then
		SpinToolConn = RunService.RenderStepped:Connect(function(dt)
			local hrp = getRootPart()
			if hrp then hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.max(1, ToolState.SpinToolSpeed) * 3.5 * dt, 0) end
		end)
	end
end

createNumSlider(ToolsPage, "Lighting Value", "Brightness level (1 - 10)", 1, 10, 3, function(v) ToolState.LightingLevel = v if ToolState.LightingBoost then ApplyLightingState(true) end end)
createToggle(ToolsPage, "Lighting", "Apply lighting brightness & remove shadows", false, function(v) PlayClickSound() ToolState.LightingBoost = v ApplyLightingState(v) end)
createToggle(ToolsPage, "Full Brightness", "Max brightness & full map visibility", false, function(v) PlayClickSound() SetFullBrightness(v) end)
createToggle(ToolsPage, "No Fog", "Remove map fog & atmosphere haze", false, function(v) PlayClickSound() ToolState.NoFog = v ApplyNoFogState(v) end)
createToggle(ToolsPage, "No Camera Clip", "See through walls with camera", false, function(v) PlayClickSound() SetNoCameraClip(v) end)
createToggle(ToolsPage, "Infinite Zoom", "Unlock camera zoom distance", false, function(v) PlayClickSound() SetInfiniteZoom(v) end)
createNumSlider(ToolsPage, "FreeCam Speed", "Camera fly speed (10 - 250)", 10, 250, 80, function(v) ToolState.FreeCamSpeed = v end)
createToggle(ToolsPage, "FreeCam", "Free fly camera (WASD + E/Q)", false, function(v) PlayClickSound() SetFreeCam(v) end)
createToggle(ToolsPage, "TP Tool", "Give TP Tool to teleport where you tap", false, function(v) PlayClickSound() SetTpTool(v) end)
createToggle(ToolsPage, "F3X Hide Tool", "Show/Hide F3X building tool UI", false, function(v) PlayClickSound() SetF3xHideTool(v) end)
createToggle(ToolsPage, "Jerk Tool", "Give Jerk animation tool (R6 & R15)", false, function(v) PlayClickSound() SetJerkTool(v) end)
createToggle(ToolsPage, "Shift Lock", "Toggle Shift Lock camera alignment", false, function(v) PlayClickSound() SetShiftLock(v) end)
createToggle(ToolsPage, "Invisibility", "Toggle FE Invisibility (No extra GUI)", false, function(v) PlayClickSound() SetInvisibility(v) end)
createNumSlider(ToolsPage, "Spin Tool Speed", "Character rotation speed (1 - 50)", 1, 50, 5, function(v) ToolState.SpinToolSpeed = v end)
createToggle(ToolsPage, "Spin Tool", "Spin character continuously", false, function(v) PlayClickSound() SetSpinTool(v) end)

--// =========================================================================
--// PLAYER TAB
--// =========================================================================
local customSpeed, customJumpPower, fovPlayer, customFlySpeed = 16, 50, 70, 52
local infJumpConn, noclipConn, swimConn, freezeConn, espAllConn, walkLoopConn = nil, nil, nil, nil, nil, nil
local freezeAnchor = nil
local espAllDrawings = {}
local traceAllEnabled, espAllEnabled, flyGuiVisible, flyActive = false, false, false, false
local flyGui, flyConn, flyGyro, flyVel = nil, nil, nil, nil

local function clearEspAllDrawings()
	for plr, objs in pairs(espAllDrawings) do
		pcall(function() objs.Box:Remove() objs.Tag:Remove() objs.Tracer:Remove() end)
		espAllDrawings[plr] = nil
	end
end

local function updateEspTraceAll()
	if espAllConn then espAllConn:Disconnect() espAllConn = nil end
	if not (espAllEnabled or traceAllEnabled) then clearEspAllDrawings() return end
	if not hasDrawing() then notify("Drawing API unavailable.") return end
	espAllConn = RunService.RenderStepped:Connect(function()
		local cam = Workspace.CurrentCamera
		local myRoot = getRootPart()
		if not cam then return end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local objs = espAllDrawings[plr]
				if not objs then
					objs = { Box = Drawing.new("Square"), Tag = Drawing.new("Text"), Tracer = Drawing.new("Line") }
					objs.Box.Thickness = 1.6 objs.Box.Filled = false objs.Tag.Size = 13 objs.Tag.Center = true objs.Tag.Outline = true objs.Tracer.Thickness = 1.4
					espAllDrawings[plr] = objs
				end
				local char = plr.Character
				local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
				if not root then objs.Box.Visible = false objs.Tag.Visible = false objs.Tracer.Visible = false
				else
					local pos, onScreen = cam:WorldToViewportPoint(root.Position)
					if not onScreen then objs.Box.Visible = false objs.Tag.Visible = false objs.Tracer.Visible = false
					else
						objs.Box.Size = Vector2.new(28, 46)
						objs.Box.Position = Vector2.new(pos.X - 14, pos.Y - 23)
						objs.Box.Color = Color3.fromRGB(0, 245, 155)
						objs.Box.Visible = espAllEnabled
						local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
						objs.Tag.Text = plr.DisplayName .. " (" .. dist .. "m)"
						objs.Tag.Position = Vector2.new(pos.X, pos.Y - 34)
						objs.Tag.Color = Color3.fromRGB(255, 255, 255)
						objs.Tag.Visible = espAllEnabled
						objs.Tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
						objs.Tracer.To = Vector2.new(pos.X, pos.Y)
						objs.Tracer.Color = Color3.fromRGB(78, 168, 255)
						objs.Tracer.Visible = traceAllEnabled
					end
				end
			end
		end
	end)
end

local function stopFlightPhysics()
	flyActive = false
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if flyGyro then flyGyro:Destroy() flyGyro = nil end
	if flyVel then flyVel:Destroy() flyVel = nil end
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function setFlyGui(enabled)
	flyGuiVisible = enabled and true or false
	stopFlightPhysics()
	if flyGui then flyGui:Destroy() flyGui = nil end
	if not flyGuiVisible then return end
	flyGui = Instance.new("ScreenGui")
	flyGui.Name = "ShafiFlyGui"
	flyGui.ResetOnSpawn = false
	flyGui.Parent = PlayerGui
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 122, 0, 40)
	btn.Position = UDim2.new(0.80, 0, 0.28, 0)
	btn.BackgroundColor3 = Color3.fromRGB(16, 22, 32)
	btn.Text = "✈️ Fly: OFF"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(240, 245, 250)
	btn.Active = true btn.Draggable = true
	btn.Parent = flyGui
	addCorner(btn, 12)
	btn.MouseButton1Click:Connect(function()
		flyActive = not flyActive
		local root = getRootPart()
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if flyActive and root then
			if hum then hum.PlatformStand = true end
			flyGyro = Instance.new("BodyGyro") flyGyro.P = 9e4 flyGyro.D = 1200 flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9) flyGyro.Parent = root
			flyVel = Instance.new("BodyVelocity") flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9) flyVel.Parent = root
			btn.Text = "✈️ Fly: ON"
			flyConn = RunService.RenderStepped:Connect(function()
				local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				local r = getRootPart()
				local cam = Workspace.CurrentCamera
				if not (h and r and cam and flyVel and flyGyro) then return end
				local vel = h.MoveDirection.Magnitude > 0 and (cam.CFrame.LookVector * h.MoveDirection:Dot(cam.CFrame.LookVector) + cam.CFrame.RightVector * h.MoveDirection:Dot(cam.CFrame.RightVector)).Unit * customFlySpeed or Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) or h.Jump then vel = vel + Vector3.new(0, customFlySpeed * 0.75, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, customFlySpeed * 0.75, 0) end
				flyVel.Velocity = vel
				flyGyro.CFrame = CFrame.lookAt(r.Position, r.Position + cam.CFrame.LookVector)
			end)
		else stopFlightPhysics() btn.Text = "✈️ Fly: OFF" end
	end)
end

createInputRow(PlayerPage, "Custom Speed", "16", "16", "Set Speed", function(txt)
	customSpeed = math.clamp(tonumber(txt) or 16, 1, 500)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = customSpeed end
end)
createInputRow(PlayerPage, "Custom Jump Power", "50", "50", "Set Jump", function(txt)
	customJumpPower = math.clamp(tonumber(txt) or 50, 1, 500)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.UseJumpPower = true hum.JumpPower = customJumpPower end
end)
createInputRow(PlayerPage, "Custom Gravity", "196", "196", "Set Gravity", function(txt)
	Workspace.Gravity = math.clamp(tonumber(txt) or 196, 1, 500)
end)
createToggle(PlayerPage, "Walking", "Custom walk boost", false, function(enabled)
	if walkLoopConn then walkLoopConn:Disconnect() walkLoopConn = nil end
	if enabled then
		walkLoopConn = RunService.Heartbeat:Connect(function()
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			local root = getRootPart()
			if hum and root and hum.MoveDirection.Magnitude > 0 then root.CFrame = root.CFrame + hum.MoveDirection.Unit * math.max(0, (customSpeed - 16) * 0.04) end
		end)
	end
end)
createToggle(PlayerPage, "Infinite Jump", "Toggle infinite jump", false, function(enabled)
	if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
	if enabled then infJumpConn = UserInputService.JumpRequest:Connect(function() local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end end) end
end)
createToggle(PlayerPage, "Noclip", "Walk through walls", false, function(enabled)
	if noclipConn then noclipConn:Disconnect() noclipConn = nil end
	if enabled then noclipConn = RunService.Stepped:Connect(function() local c = LocalPlayer.Character if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end end) end
end)
createToggle(PlayerPage, "Fly", "Show/Hide Fly GUI", false, function(enabled) setFlyGui(enabled) end)
createToggle(PlayerPage, "ESP All", "Box & distance ESP", false, function(enabled) espAllEnabled = enabled updateEspTraceAll() end)
createToggle(PlayerPage, "Trace All", "Tracer lines", false, function(enabled) traceAllEnabled = enabled updateEspTraceAll() end)
createToggle(PlayerPage, "Swim", "Swim freely", false, function(enabled)
	if swimConn then swimConn:Disconnect() swimConn = nil end
	if enabled then swimConn = RunService.RenderStepped:Connect(function() local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Swimming) end end) end
end)
createToggle(PlayerPage, "Freeze", "Freeze at one spot", false, function(enabled)
	if freezeConn then freezeConn:Disconnect() freezeConn = nil end
	local r = getRootPart()
	if enabled and r then freezeAnchor = r.CFrame r.Anchored = true freezeConn = RunService.Heartbeat:Connect(function() if r and freezeAnchor then r.CFrame = freezeAnchor end end)
	elseif r then r.Anchored = false freezeAnchor = nil end
end)
createInputRow(PlayerPage, "FOV Player", "70", "70", "Adjust FOV", function(txt)
	fovPlayer = tonumber(txt) or 70
	if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = fovPlayer end
end)

--// SHIELD TAB
local safeSpotBaseplate, safeSpotGui, savedSafePosition = nil, nil, nil
local antiFlingConn, antiVoidConn, walkFlingConn, antiAfkIdleConn = nil, nil, nil, nil
local lastSafePos = nil
local afkGui, afkRainTask, afkTimerTask = nil, nil, nil
local afkKicksSaved = 0
local afkStartTime = tick()

local function destroyAntiAfkGui()
	if afkGui and afkGui.Parent then
		afkGui:Destroy()
	end
	afkGui = nil
end

local function createAntiAfkGui()
	destroyAntiAfkGui()
	local parentGui = CoreGui
	local ok = pcall(function()
		afkGui = Instance.new("ScreenGui")
		afkGui.Name = "AYANUU_AFK_Timer"
		afkGui.ResetOnSpawn = false
		afkGui.Parent = parentGui
	end)
	if not ok or not afkGui then
		parentGui = PlayerGui
		afkGui = Instance.new("ScreenGui")
		afkGui.Name = "AYANUU_AFK_Timer"
		afkGui.ResetOnSpawn = false
		afkGui.Parent = parentGui
	end

	local MainAFK = Instance.new("Frame")
	MainAFK.Size = UDim2.new(0, 260, 0, 185)
	MainAFK.Position = UDim2.new(0.5, -130, 0.5, -92)
	MainAFK.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	MainAFK.BorderSizePixel = 0
	MainAFK.ClipsDescendants = true
	MainAFK.Active = true
	MainAFK.Draggable = true
	MainAFK.Parent = afkGui
	addCorner(MainAFK, 12)
	addStroke(MainAFK, Color3.fromRGB(100, 15, 15), 1.5, 0)

	local RainContainer = Instance.new("Frame")
	RainContainer.Size = UDim2.new(1, 0, 1, 0)
	RainContainer.BackgroundTransparency = 1
	RainContainer.Parent = MainAFK

	local function spawnRainDrop()
		local drop = Instance.new("Frame")
		local startX = math.random(0, 260)
		local dropLength = math.random(10, 20)
		local dropSpeed = math.random(6, 12) / 10
		drop.Size = UDim2.new(0, 2, 0, dropLength)
		drop.Position = UDim2.new(0, startX, 0, -dropLength)
		drop.BackgroundColor3 = Color3.fromRGB(220, 20, 40)
		drop.BackgroundTransparency = math.random(3, 6) / 10
		drop.BorderSizePixel = 0
		drop.Parent = RainContainer

		local grad = Instance.new("UIGradient")
		grad.Rotation = 90
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 0, 0)),
		})
		grad.Parent = drop

		local tw = TweenService:Create(drop, TweenInfo.new(dropSpeed, Enum.EasingStyle.Linear), {
			Position = UDim2.new(0, startX - math.random(8, 15), 1, dropLength),
		})
		tw:Play()
		tw.Completed:Connect(function() drop:Destroy() end)
	end

	local Header = Instance.new("Frame")
	Header.BackgroundTransparency = 1
	Header.Position = UDim2.new(0, 0, 0, 10)
	Header.Size = UDim2.new(1, 0, 0, 30)
	Header.ZIndex = 2
	Header.Parent = MainAFK

	local UserImage = Instance.new("ImageLabel")
	UserImage.BackgroundTransparency = 1
	UserImage.Position = UDim2.new(0, 12, 0, 0)
	UserImage.Size = UDim2.new(0, 26, 0, 26)
	UserImage.ZIndex = 2
	UserImage.Parent = Header
	addCorner(UserImage, 13)
	pcall(function()
		UserImage.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
	end)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -45, 1, 0)
	TitleLbl.Position = UDim2.new(0, 45, 0, 0)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Text = "SHAFI AFK"
	TitleLbl.TextColor3 = Color3.fromRGB(255, 40, 40)
	TitleLbl.TextSize = 15
	TitleLbl.Font = Enum.Font.FredokaOne
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.ZIndex = 2
	TitleLbl.Parent = Header

	local TimerLbl = Instance.new("TextLabel")
	TimerLbl.Size = UDim2.new(1, 0, 0, 30)
	TimerLbl.Position = UDim2.new(0, 0, 0, 45)
	TimerLbl.BackgroundTransparency = 1
	TimerLbl.Text = "000:00:00"
	TimerLbl.TextColor3 = Color3.fromRGB(255, 60, 60)
	TimerLbl.TextSize = 22
	TimerLbl.Font = Enum.Font.Code
	TimerLbl.ZIndex = 2
	TimerLbl.Parent = MainAFK

	local DayLbl = Instance.new("TextLabel")
	DayLbl.Size = UDim2.new(1, 0, 0, 20)
	DayLbl.Position = UDim2.new(0, 0, 0, 75)
	DayLbl.BackgroundTransparency = 1
	DayLbl.Text = "day : 0"
	DayLbl.TextColor3 = Color3.fromRGB(220, 150, 150)
	DayLbl.TextSize = 14
	DayLbl.Font = Enum.Font.SourceSansBold
	DayLbl.ZIndex = 2
	DayLbl.Parent = MainAFK

	local SavesLbl = Instance.new("TextLabel")
	SavesLbl.Size = UDim2.new(1, 0, 0, 20)
	SavesLbl.Position = UDim2.new(0, 0, 0, 105)
	SavesLbl.BackgroundTransparency = 1
	SavesLbl.Text = "Kicks Prevented: " .. tostring(afkKicksSaved)
	SavesLbl.TextColor3 = Color3.fromRGB(255, 200, 100)
	SavesLbl.TextSize = 13
	SavesLbl.Font = Enum.Font.SourceSansBold
	SavesLbl.ZIndex = 2
	SavesLbl.Parent = MainAFK

	local StatusLbl = Instance.new("TextLabel")
	StatusLbl.Size = UDim2.new(1, 0, 0, 20)
	StatusLbl.Position = UDim2.new(0, 0, 0, 135)
	StatusLbl.BackgroundTransparency = 1
	StatusLbl.Text = "Anti-AFK: Active"
	StatusLbl.TextColor3 = Color3.fromRGB(80, 220, 80)
	StatusLbl.TextSize = 12
	StatusLbl.Font = Enum.Font.SourceSansBold
	StatusLbl.ZIndex = 2
	StatusLbl.Parent = MainAFK

	afkRainTask = task.spawn(function()
		while Toggles.AntiAFK and MainAFK and MainAFK.Parent do
			spawnRainDrop()
			task.wait(0.05)
		end
	end)

	afkTimerTask = task.spawn(function()
		while Toggles.AntiAFK and MainAFK and MainAFK.Parent do
			local elapsedTime = tick() - afkStartTime
			local hours = math.floor(elapsedTime / 3600)
			local minutes = math.floor((elapsedTime % 3600) / 60)
			local seconds = math.floor(elapsedTime % 60)
			local days = math.floor(elapsedTime / 86400)
			TimerLbl.Text = string.format("%03d:%02d:%02d", hours, minutes, seconds)
			DayLbl.Text = "day : " .. days
			SavesLbl.Text = "Kicks Prevented: " .. tostring(afkKicksSaved)
			task.wait(1)
		end
	end)
end

local function setAntiAfk(enabled)
	Toggles.AntiAFK = enabled
	if antiAfkIdleConn then
		antiAfkIdleConn:Disconnect()
		antiAfkIdleConn = nil
	end
	if enabled then
		afkStartTime = tick()
		createAntiAfkGui()
		antiAfkIdleConn = LocalPlayer.Idled:Connect(function()
			if not Toggles.AntiAFK then return end
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
			end)
			afkKicksSaved = afkKicksSaved + 1
		end)
		notify("Anti-AFK ON")
	else
		destroyAntiAfkGui()
		notify("Anti-AFK OFF")
	end
end

createToggle(ShieldPage, "Anti AFK", "Prevent idle kick + SHAFI AFK timer GUI", false, function(v)
	PlayClickSound()
	setAntiAfk(v)
end)
createToggle(ShieldPage, "Safe Spot", "Create safe spot baseplate", false, function(value)
	if safeSpotGui then safeSpotGui:Destroy() safeSpotGui = nil end
	if safeSpotBaseplate then safeSpotBaseplate:Destroy() safeSpotBaseplate = nil end
	if not value then return end
	local pos = Vector3.new(5000, 1000, 5000)
	safeSpotBaseplate = Instance.new("Part") safeSpotBaseplate.Size = Vector3.new(100, 1, 100) safeSpotBaseplate.Position = pos - Vector3.new(0, 5, 0) safeSpotBaseplate.Anchored = true safeSpotBaseplate.Parent = Workspace
	safeSpotGui = Instance.new("ScreenGui") safeSpotGui.Name = "ShafiSafeSpotGui" safeSpotGui.ResetOnSpawn = false safeSpotGui.Parent = PlayerGui
	local tpBtn = Instance.new("TextButton") tpBtn.Size = UDim2.new(0, 66, 0, 42) tpBtn.Position = UDim2.new(0, 150, 0, 10) tpBtn.BackgroundColor3 = Color3.fromRGB(0, 195, 125) tpBtn.Text = "TP" tpBtn.Font = Enum.Font.GothamBold tpBtn.Active = true tpBtn.Draggable = true tpBtn.Parent = safeSpotGui addCorner(tpBtn, 10)
	local atSafe = false
	tpBtn.MouseButton1Click:Connect(function()
		local r = getRootPart()
		if not r then return end
		if not atSafe then savedSafePosition = r.CFrame r.CFrame = CFrame.new(pos) tpBtn.Text = "BACK" atSafe = true
		else if savedSafePosition then r.CFrame = savedSafePosition end tpBtn.Text = "TP" atSafe = false end
	end)
end)
createToggle(ShieldPage, "Anti Fling", "Prevent flinging", false, function(value)
	if antiFlingConn then antiFlingConn:Disconnect() antiFlingConn = nil end
	if value then antiFlingConn = RunService.Stepped:Connect(function() local r = getRootPart() if r then r.AssemblyAngularVelocity = Vector3.zero if r.AssemblyLinearVelocity.Magnitude > 140 then r.AssemblyLinearVelocity = Vector3.zero end end end) end
end)
createToggle(ShieldPage, "Anti Sit", "Disable sitting", false, function(v)
	Toggles.AntiSit = v
	task.spawn(function() while Toggles.AntiSit and task.wait() do pcall(function() LocalPlayer.Character.Humanoid.Sit = false end) end end)
end)
createToggle(ShieldPage, "Anti Void", "Auto TP back on void", false, function(value)
	if antiVoidConn then antiVoidConn:Disconnect() antiVoidConn = nil end
	if value then antiVoidConn = RunService.Heartbeat:Connect(function() local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") local r = getRootPart() if h and r then if h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -40 then lastSafePos = r.CFrame elseif r.Position.Y < -60 and lastSafePos then r.AssemblyLinearVelocity = Vector3.zero r.CFrame = lastSafePos + Vector3.new(0, 3, 0) end end end) end
end)
createToggle(ShieldPage, "Walkfling", "Fling on contact", false, function(value)
	if walkFlingConn then walkFlingConn:Disconnect() walkFlingConn = nil end
	if value then walkFlingConn = RunService.Heartbeat:Connect(function() local r = getRootPart() if r then local oldV = r.Velocity r.Velocity = Vector3.new(100000, 100000, 100000) RunService.RenderStepped:Wait() if r.Parent then r.Velocity = oldV end end end) end
end)

--// TELEPORT & SERVER TABS
local teleportMode = "Smooth Fly"
local savedCheckpointCFrame = nil
local autoRespawnAtCheckpoint = false
local activeFlyTween = nil

local function teleportToCFrame(targetCFrame, labelText)
	local root = getRootPart()
	if not root then notify("❌ Character not ready.") return end
	if activeFlyTween then activeFlyTween:Cancel() activeFlyTween = nil end
	if teleportMode == "Instant" then root.CFrame = targetCFrame notify("⚡ Teleported!")
	else
		local dist = (root.Position - targetCFrame.Position).Magnitude
		activeFlyTween = TweenService:Create(root, TweenInfo.new(math.clamp(dist / 95, 0.25, 2.2), Enum.EasingStyle.Sine), { CFrame = targetCFrame })
		activeFlyTween:Play()
		notify("✈️ Teleporting...")
	end
end

createActionCard(TeleportPage, "⚡ Switch Teleport Mode", "Smooth Fly / Instant", Color3.fromRGB(0, 245, 155), function()
	teleportMode = (teleportMode == "Smooth Fly") and "Instant" or "Smooth Fly"
	notify("Mode: " .. teleportMode)
end)
createActionCard(TeleportPage, "💾 Save Checkpoint", "Save current position", Color3.fromRGB(0, 245, 155), function()
	local r = getRootPart()
	if r then savedCheckpointCFrame = r.CFrame notify("Checkpoint saved!") end
end)
createToggle(TeleportPage, "🔄 Auto Respawn at Checkpoint", "TP on respawn", false, function(v) autoRespawnAtCheckpoint = v end)
LocalPlayer.CharacterAdded:Connect(function(char)
	if autoRespawnAtCheckpoint and savedCheckpointCFrame then
		local r = char:WaitForChild("HumanoidRootPart", 5)
		if r then r.CFrame = savedCheckpointCFrame end
	end
end)

createActionCard(ServerPage, "🔄 Rejoin", "Same server", Color3.fromRGB(0, 245, 155), function()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end)
createActionCard(ServerPage, "📋 Copy JobId", tostring(game.JobId), Color3.fromRGB(0, 220, 175), function()
	if setclipboard then setclipboard(tostring(game.JobId)) notify("JobId copied!") end
end)

--// SETTINGS TAB
local glassSlider = createSlider(SettingsPage, "Background Transparency", "0% = Dark • 85% = Clear", 0.0, 0.85, HubSettings.GlassOpacity, applyGlassOpacity)
local antiLagToggle = createToggle(SettingsPage, "Anti Lag V2", "Live updater", false, function(v) PlayClickSound() applyAntiLagV2(v) notify(v and "Anti Lag V2 ON" or "Anti Lag V2 OFF") end)
local smartAntiLagToggle = createToggle(SettingsPage, "Smart Anti-Lag", "Auto FPS guard & post-FX cleanup", false, function(v) PlayClickSound() applySmartAntiLag(v) notify(v and "Smart Anti-Lag ON" or "Smart Anti-Lag OFF") end)
local lockUIToggle = createToggle(SettingsPage, "Lock UI Position", "Prevent dragging MainFrame", false, function(v) PlayClickSound() HubSettings.LockUIPosition = v notify(v and "UI Locked" or "UI Unlocked") end)
local keybindCtrl = createKeybindCard(SettingsPage, "Script Shortcut Key", "Tap — to set a key", HubSettings.ShortcutKey)
local mouseUnlockerToggle = createToggle(SettingsPage, "Mouse Unlocker", "Keep cursor unlocked & visible", false, function(v) PlayClickSound() applyMouseUnlocker(v) notify(v and "Mouse Unlocker ON" or "Mouse Unlocker OFF") end)
local autoExecToggle = createToggle(SettingsPage, "Auto Execute", "Queue script on teleport", false, function(v) PlayClickSound() applyAutoExecute(v) notify(v and "Auto Execute ON" or "Auto Execute OFF") end)
createActionCard(SettingsPage, "Join our Discord", "discord.gg/QSvQJs7BdP", Color3.fromRGB(88, 101, 242), function()
	PlayClickSound()
	if setclipboard then setclipboard("https://discord.gg/QSvQJs7BdP") notify("Discord copied!") end
end)
createActionCard(SettingsPage, "Copy Script", "Copy GitHub loadstring", Color3.fromRGB(0, 245, 155), function()
	PlayClickSound()
	if setclipboard then
		setclipboard(GITHUB_SCRIPT_URL)
		notify("Script copied!")
	else
		notify("Clipboard unavailable.")
	end
end)
createActionCard(SettingsPage, "Save Settings", "Save your config", Color3.fromRGB(0, 195, 125), function()
	PlayClickSound()
	saveSettingsToDisk()
end)
createActionCard(SettingsPage, "Reset Settings", "Restore defaults", Color3.fromRGB(255, 110, 110), function()
	PlayClickSound()
	HubSettings = table.clone(DefaultSettings)
	applyAntiLagV2(false)
	applySmartAntiLag(false)
	applyMouseUnlocker(false)
	applyAutoExecute(false)
	antiLagToggle.Set(false, false)
	smartAntiLagToggle.Set(false, false)
	lockUIToggle.Set(false, false)
	mouseUnlockerToggle.Set(false, false)
	autoExecToggle.Set(false, false)
	glassSlider.Set(DefaultSettings.GlassOpacity)
	keybindCtrl.SetKey(DefaultSettings.ShortcutKey)
	if delfile and isfile and isfile(SETTINGS_FILE) then
		pcall(function() delfile(SETTINGS_FILE) end)
	end
	notify("Settings reset.")
end)
createSuggestionBox(SettingsPage)

loadSettingsFromDisk(glassSlider, antiLagToggle, smartAntiLagToggle, lockUIToggle, keybindCtrl, mouseUnlockerToggle, autoExecToggle)

-- Dragging
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
	if HubSettings.LockUIPosition then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true dragStart = input.Position startPos = MainFrame.Position
		input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging and not HubSettings.LockUIPosition then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Minimize & Close
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	Sidebar.Visible = not minimized
	ContentHolder.Visible = not minimized
	MainFrame:TweenSize(minimized and UDim2.new(0, 580, 0, 64) or UDim2.new(0, 580, 0, 360), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
end)
CloseBtn.MouseButton1Click:Connect(function()
	setAntiAfk(false)
	applyAntiLagV2(false)
	applySmartAntiLag(false)
	applyMouseUnlocker(false)
	disableAllTargetFeatures()
	cleanupTargetVisuals()
	ScreenGui:Destroy()
end)

notify("SHAFI HUB Loaded!")
