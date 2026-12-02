local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Mobile = table.find({ Enum.Platform.IOS, Enum.Platform.Android }, UserInputService:GetPlatform()) ~= nil

--// Bảo vệ môi trường & dọn dẹp UI cũ
local ALL_GUI_NAMES = {
	"Doors-Mode-Hub",
	"Doors-Mode-HubFloatingGUI",
	"Doors-Mode-HubRainbowFPS",
	"Voorpr0DiscordServerScript",
	"Voorpr0DiscordServerScriptFloatingGUI",
	"DoorsModeHub",
	"DoorsModeFloatingGUI",
	"MJ_UI_Screen"
}

local function GetGuiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	return CoreGui
end

local function CleanupExistingGuis()
	local parent = GetGuiParent()
	for _, guiName in ipairs(ALL_GUI_NAMES) do
		local existing = parent:FindFirstChild(guiName)
		if existing then
			pcall(function() existing:Destroy() end)
		end
		if parent ~= CoreGui then
			local coreExisting = CoreGui:FindFirstChild(guiName)
			if coreExisting then
				pcall(function() coreExisting:Destroy() end)
			end
		end
	end
end

--// Tích hợp Caption gốc của DOORS
local CaptionModule = nil
pcall(function()
	local playerGui = LocalPlayer and LocalPlayer:WaitForChild("PlayerGui", 5)
	local mainUI = playerGui and playerGui:FindFirstChild("MainUI")
	local initiator = mainUI and mainUI:FindFirstChild("Initiator")
	local mainGame = initiator and initiator:FindFirstChild("Main_Game")
	if mainGame then
		CaptionModule = require(mainGame)
	end
end)

--// Hệ thống quản lý file cấu hình (Safe File System)
local ConfigFiles = {
	Lang = "DoorsModeHub_Lang.txt",
	RainbowHUD = "DoorsModeHub_RainbowHUD.txt",
	TopClock = "DoorsModeHub_TopClock.txt",
	FloatPos = "DoorsModeHub_FloatPos.txt",
	GlowEffect = "DoorsModeHub_GlowEffect.txt",
	EdgeSnap = "DoorsModeHub_EdgeSnap.txt",
	Theme = "DoorsModeHub_Theme.txt",
	Favorites = "DoorsModeHub_Favorites.txt"
}

local function SafeRead(fileName)
	if type(isfile) == "function" and type(readfile) == "function" then
		local ok, data = pcall(function()
			return isfile(fileName) and tostring(readfile(fileName)) or nil
		end)
		if ok then return data end
	end
	return nil
end

local function SafeWrite(fileName, content)
	if type(writefile) == "function" then
		pcall(function()
			writefile(fileName, tostring(content))
		end)
	end
end

local function ParseBooleanConfig(fileName, defaultValue)
	local raw = SafeRead(fileName)
	local cleaned = raw and string.lower(string.gsub(raw, "%s+", "")) or ""
	if cleaned == "false" or cleaned == "0" or cleaned == "off" then return false end
	if cleaned == "true" or cleaned == "1" or cleaned == "on" then return true end
	return defaultValue
end

local function NormalizeAssetId(rawId)
	local str = tostring(rawId or "")
	return string.match(str, "(%d+)") or "100125835889437"
end

local function MakeRbxThumb(assetId, sizePx)
	local s = tostring(sizePx or 420)
	return string.format("rbxthumb://type=Asset&id=%s&w=%s&h=%s", NormalizeAssetId(assetId), s, s)
end

local function MakeRbxAssetId(assetId)
	return "rbxassetid://" .. NormalizeAssetId(assetId)
end

--// Danh sách bảng màu Theme (Theo cấu trúc Themes của Fluent Plus)
local Themes = {
	Names = {
		"Rainbow",
		"Abyss Purple",
		"Crimson Red",
		"Emerald Neon",
		"Ice Cyan"
	},
	["Rainbow"] = {
		Id = "rainbow",
		NameVi = "🌈 Cầu vồng",
		NameEn = "🌈 Rainbow",
		Accent = Color3.fromRGB(150, 64, 214),
		AccentBg = Color3.fromRGB(40, 28, 55),
		Element = Color3.fromRGB(35, 24, 52),
		Background = Color3.fromRGB(18, 18, 22),
		Sidebar = Color3.fromRGB(24, 24, 30),
		Text = Color3.fromRGB(240, 240, 245),
		SubText = Color3.fromRGB(150, 155, 170)
	},
	["Abyss Purple"] = {
		Id = "abyss_purple",
		NameVi = "🔮 Tím Abyss",
		NameEn = "🔮 Abyss Purple",
		Accent = Color3.fromRGB(150, 64, 214),
		AccentBg = Color3.fromRGB(42, 24, 62),
		Element = Color3.fromRGB(32, 20, 48),
		Background = Color3.fromRGB(16, 14, 24),
		Sidebar = Color3.fromRGB(22, 18, 32),
		Text = Color3.fromRGB(240, 240, 245),
		SubText = Color3.fromRGB(155, 145, 175)
	},
	["Crimson Red"] = {
		Id = "crimson_red",
		NameVi = "🩸 Đỏ Crimson",
		NameEn = "🩸 Crimson Red",
		Accent = Color3.fromRGB(235, 65, 95),
		AccentBg = Color3.fromRGB(58, 22, 30),
		Element = Color3.fromRGB(44, 18, 26),
		Background = Color3.fromRGB(20, 14, 18),
		Sidebar = Color3.fromRGB(28, 18, 22),
		Text = Color3.fromRGB(245, 235, 238),
		SubText = Color3.fromRGB(175, 145, 155)
	},
	["Emerald Neon"] = {
		Id = "emerald_neon",
		NameVi = "☢️ Ngọc Bích",
		NameEn = "☢️ Emerald Neon",
		Accent = Color3.fromRGB(0, 225, 115),
		AccentBg = Color3.fromRGB(20, 50, 38),
		Element = Color3.fromRGB(18, 38, 30),
		Background = Color3.fromRGB(14, 20, 18),
		Sidebar = Color3.fromRGB(18, 28, 24),
		Text = Color3.fromRGB(235, 245, 240),
		SubText = Color3.fromRGB(145, 175, 160)
	},
	["Ice Cyan"] = {
		Id = "ice_cyan",
		NameVi = "❄️ Xanh Băng",
		NameEn = "❄️ Ice Cyan",
		Accent = Color3.fromRGB(55, 195, 255),
		AccentBg = Color3.fromRGB(22, 42, 60),
		Element = Color3.fromRGB(18, 32, 46),
		Background = Color3.fromRGB(14, 18, 24),
		Sidebar = Color3.fromRGB(18, 24, 34),
		Text = Color3.fromRGB(235, 242, 248),
		SubText = Color3.fromRGB(145, 165, 185)
	}
}

--// Đa ngôn ngữ (Locales)
local Locales = {
	vi = {
		search_placeholder = "🔍 Tìm mode / script...",
		fav_btn = "⭐Yêu thích",
		fav_only_active = "★ Yêu thích",
		stat_loading = "Đang tải...",
		stat_fps = "⚡FPS:",
		stat_ping = "📶 Ping:",
		stat_health = "❤️ Health:",
		stat_speed = "🏃Speed:",
		stat_realtime_summary = "📊 Hệ thống:",
		stat_realtime_val = "%d tab • %d mode • %d cache",
		not_spawned = "Chưa hồi sinh",
		lang_btn = "VI",
		err_run_script = "Lỗi khi chạy script %s: %s",
		err_normal_mode = "Chế độ thường thất bại (%s): %s",
		err_reposted_mode = "Chế độ đăng lại thất bại (%s): %s",
		mini_title = "⚠️ Nhật ký lỗi",
		mini_clear = "Xóa",
		hud_fps_ping = "FPS: %d | Ping: %d ms",
		toggle_rainbow_hud = "🌈 FPS & Ping cầu vồng",
		toggle_top_clock = "🕒 Đồng hồ trên (20px)",
		toggle_glow_effect = "✨ Hiệu ứng GlowEffect",
		toggle_edge_snap = "🧲 Tự động hút dính mép",
		toggle_mini_log = "📋 Bảng nhật ký lỗi mini",
		setting_language = "🌐 Ngôn ngữ (EN / VI)",
		setting_hub_theme = "🎨 Màu chủ đề Hub",
		hud_pos_bottom = "↕ Vị trí FPS & Ping: Dưới (20px)",
		hud_pos_top = "↕ Vị trí FPS & Ping: Trên (20px)",
		hud_size_normal = "🔤 Cỡ chữ FPS & Ping: Vừa (16)",
		hud_size_large = "🔤 Cỡ chữ FPS & Ping: Lớn (22)",
		state_on = "BẬT",
		state_off = "TẮT",
		confirm_title = "⚠️ Xác nhận xóa",
		confirm_msg = "Bạn có chắc muốn xóa toàn bộ Hub không?",
		confirm_yes = "Xóa",
		confirm_no = "Hủy",
		exec_confirm_title = "⚠️ Xác nhận thực thi",
		exec_confirm_msg = 'Bạn có chắc chắn thực thi script "%s" không?',
		exec_confirm_ok = "Confirm",
		exec_confirm_cancel = "Hủy"
	},
	en = {
		search_placeholder = "🔍 Search mode / script...",
		fav_btn = "⭐Favorite",
		fav_only_active = "★ Favorite",
		stat_loading = "Loading...",
		stat_fps = "⚡FPS:",
		stat_ping = "📶 Ping:",
		stat_health = "❤️ Health:",
		stat_speed = "🏃Speed:",
		stat_realtime_summary = "📊 System:",
		stat_realtime_val = "%d tabs • %d modes • %d cached",
		not_spawned = "Not Spawned",
		lang_btn = "EN",
		err_run_script = "Error running script %s: %s",
		err_normal_mode = "Normal Mode failed (%s): %s",
		err_reposted_mode = "Reposted Mode failed (%s): %s",
		mini_title = "⚠️ Error Log",
		mini_clear = "Clear",
		hud_fps_ping = "FPS: %d | Ping: %d ms",
		toggle_rainbow_hud = "🌈 Rainbow FPS & Ping",
		toggle_top_clock = "🕒 Top Clock (20px)",
		toggle_glow_effect = "✨ GlowEffect Lighting",
		toggle_edge_snap = "🧲 Auto Edge Snap",
		toggle_mini_log = "📋 Mini Error Log Popup",
		setting_language = "🌐 Language (EN / VI)",
		setting_hub_theme = "🎨 Hub Color Theme",
		hud_pos_bottom = "↕ FPS & Ping Position: Bottom (20px)",
		hud_pos_top = "↕ FPS & Ping Position: Top (20px)",
		hud_size_normal = "🔤 FPS & Ping Font Size: Normal (16)",
		hud_size_large = "🔤 FPS & Ping Font Size: Large (22)",
		state_on = "ON",
		state_off = "OFF",
		confirm_title = "⚠️ Confirm Delete",
		confirm_msg = "Are you sure you want to completely delete the Hub?",
		confirm_yes = "Delete",
		confirm_no = "Cancel",
		exec_confirm_title = "⚠️ Confirm Execution",
		exec_confirm_msg = 'Are you sure you want to execute script "%s"?',
		exec_confirm_ok = "Confirm",
		exec_confirm_cancel = "Cancel"
	}
}

--// Khởi tạo bảng Library chuẩn Fluent Plus
local Library = {
	Version = "1.2.2",
	Themes = Themes,
	Window = nil,
	Minimizer = nil,
	ToggleKeybind = Enum.KeyCode.LeftControl,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	Theme = "Rainbow",
	MinimizeKey = Enum.KeyCode.LeftControl,
	Mobile = Mobile,
	Locales = Locales
}

--// Tiện ích tạo Instance & Hiệu ứng
local Creator = {}

function Creator.New(className, properties, children)
	local inst = Instance.new(className)
	for prop, val in pairs(properties or {}) do
		if prop ~= "Parent" then
			inst[prop] = val
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if properties and properties.Parent then
		inst.Parent = properties.Parent
	end
	return inst
end

function Creator.AddCorner(instance, radiusPx)
	return Creator.New("UICorner", {
		CornerRadius = UDim.new(0, radiusPx or 8),
		Parent = instance
	})
end

function Creator.AddStroke(instance, color, thickness, strokeBucket)
	local stroke = Creator.New("UIStroke", {
		Color = color,
		Thickness = thickness or 1.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = instance
	})
	if strokeBucket then
		table.insert(strokeBucket, stroke)
	end
	return stroke
end

--// Hàm toàn cục của Library
function Library:SafeCallback(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Doors-Mode-Hub Callback Error]:", err)
		if self.Window and self.Window.LogError then
			self.Window:LogError(tostring(err))
		end
	end
end

function Library:Caption(text, isImportant)
	if CaptionModule and type(CaptionModule.caption) == "function" then
		pcall(function()
			if isImportant ~= nil then
				CaptionModule.caption(tostring(text), isImportant)
			else
				CaptionModule.caption(tostring(text))
			end
		end)
	end
end

function Library:Notify(config)
	if type(config) == "string" then
		config = { Title = "Doors-Mode-Hub", Content = config, Duration = 4 }
	end
	config = config or {}
	local msg = config.Content or config.Title or ""
	self:Caption(msg, true)
end

--// Khởi tạo cửa sổ chính (Fluent Plus API: Library:CreateWindow)
function Library:CreateWindow(Config)
	assert(Config.Title, "Window - Missing Title")
	CleanupExistingGuis()

	local guiParent = GetGuiParent()
	local titlePlain = tostring(Config.Title or "Doors-Mode-Hub")
	local titleRich = Config.RichTitle or Config.SubTitle or ('🔥 <font color="#9640d6">' .. titlePlain .. "</font>")
	local normalFrameSize = Config.Size or UDim2.fromOffset(600, 340)
	local acrylicEnabled = Config.Acrylic == true

	local primaryFloatId = NormalizeAssetId(Config.Icon or Config.FloatIcon or "100125835889437")
	local fallbackFloatId = NormalizeAssetId(Config.FallbackIcon or "6556477120")
	local headerIconId = NormalizeAssetId(Config.HeaderIcon or primaryFloatId)
	local headerFallbackId = NormalizeAssetId(Config.HeaderFallbackIcon or fallbackFloatId)

	if Config.MinimizeKey then
		Library.MinimizeKey = Config.MinimizeKey
	end

	--// Trạng thái ngôn ngữ
	local function DetectLanguage()
		local localeCode = ""
		pcall(function()
			localeCode = string.lower(tostring(LocalPlayer and LocalPlayer.LocaleId or ""))
		end)
		return string.sub(localeCode, 1, 2) == "vi" and "vi" or "en"
	end

	local currentLang = (function()
		if Config.Lang == "vi" or Config.Lang == "en" then return Config.Lang end
		local raw = SafeRead(ConfigFiles.Lang)
		local cleaned = raw and string.lower(string.gsub(raw, "%s+", "")) or ""
		if cleaned == "vi" or cleaned == "en" then return cleaned end
		return DetectLanguage()
	end)()

	local rainbowHudEnabled = (Config.RainbowHUD ~= nil) and Config.RainbowHUD or ParseBooleanConfig(ConfigFiles.RainbowHUD, true)
	local topClockEnabled = (Config.TopClock ~= nil) and Config.TopClock or ParseBooleanConfig(ConfigFiles.TopClock, true)
	local glowEffectEnabled = (Config.GlowEffect ~= nil) and Config.GlowEffect or ParseBooleanConfig(ConfigFiles.GlowEffect, true)
	local edgeSnapEnabled = (Config.EdgeSnap ~= nil) and Config.EdgeSnap or ParseBooleanConfig(ConfigFiles.EdgeSnap, true)

	local function ResolveTheme(themeInput)
		if Themes[themeInput] then return themeInput, Themes[themeInput] end
		for name, data in pairs(Themes) do
			if type(data) == "table" and data.Id == themeInput then
				return name, data
			end
		end
		return "Rainbow", Themes["Rainbow"]
	end

	local initialThemeKey = Config.Theme or SafeRead(ConfigFiles.Theme) or "Rainbow"
	local currentThemeName, currentTheme = ResolveTheme(string.gsub(tostring(initialThemeKey), "^%s*(.-)%s*$", "%1"))
	Library.Theme = currentThemeName

	--// Yêu thích (Favorites)
	local favoriteItems = {}
	local onlyShowFavorites = false

	local function LoadFavorites()
		local raw = SafeRead(ConfigFiles.Favorites)
		if not raw or raw == "" then return end
		for entry in string.gmatch(raw, "[^\r\n]+") do
			local cleaned = string.match(entry, "^%s*(.-)%s*$")
			if cleaned and cleaned ~= "" then
				favoriteItems[cleaned] = true
			end
		end
	end

	local function SaveFavorites()
		local list = {}
		for key, isFav in pairs(favoriteItems) do
			if isFav then table.insert(list, key) end
		end
		table.sort(list)
		SafeWrite(ConfigFiles.Favorites, table.concat(list, "\n"))
	end
	LoadFavorites()

	local function Tr(key)
		return (Locales[currentLang] and Locales[currentLang][key]) or Locales.en[key] or key
	end

	local function TrFmt(key, ...)
		return string.format(Tr(key), ...)
	end

	local langListeners = {}
	local function OnLangChanged(listener)
		table.insert(langListeners, listener)
		listener(currentLang)
	end

	local function SetLang(newLang)
		if not Locales[newLang] then return end
		currentLang = newLang
		SafeWrite(ConfigFiles.Lang, newLang)
		for _, listener in ipairs(langListeners) do
			pcall(listener, currentLang)
		end
	end

	--// Quản lý vị trí & giới hạn màn hình
	local FLOAT_BUTTON_SIZE = 50
	local SCREEN_EDGE_MARGIN = 6
	local THUMB_SIZE = 420

	local function GetViewportSize()
		local camera = workspace.CurrentCamera
		if camera and camera.ViewportSize.X > 0 and camera.ViewportSize.Y > 0 then
			return camera.ViewportSize
		end
		return Vector2.new(1280, 720)
	end

	local function ClampPositionToViewport(udim, itemWidth, itemHeight)
		local viewport = GetViewportSize()
		local absX = udim.X.Scale * viewport.X + udim.X.Offset
		local absY = udim.Y.Scale * viewport.Y + udim.Y.Offset
		local maxX = math.max(SCREEN_EDGE_MARGIN, viewport.X - itemWidth - SCREEN_EDGE_MARGIN)
		local maxY = math.max(SCREEN_EDGE_MARGIN, viewport.Y - itemHeight - SCREEN_EDGE_MARGIN)
		local clampedX = math.clamp(math.floor(absX + 0.5), SCREEN_EDGE_MARGIN, maxX)
		local clampedY = math.clamp(math.floor(absY + 0.5), SCREEN_EDGE_MARGIN, maxY)
		return UDim2.fromOffset(clampedX, clampedY)
	end

	local function ApplyFloatPositionRules(udim, itemWidth, itemHeight)
		local clamped = ClampPositionToViewport(udim, itemWidth, itemHeight)
		if not edgeSnapEnabled then return clamped end
		local viewport = GetViewportSize()
		local centerX = clamped.X.Offset + (itemWidth * 0.5)
		local rightEdgeX = math.max(SCREEN_EDGE_MARGIN, viewport.X - itemWidth - SCREEN_EDGE_MARGIN)
		local targetX = (centerX < viewport.X * 0.5) and SCREEN_EDGE_MARGIN or rightEdgeX
		return UDim2.fromOffset(targetX, clamped.Y.Offset)
	end

	local function SaveFloatPosition(udim)
		local clamped = ClampPositionToViewport(udim, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
		SafeWrite(ConfigFiles.FloatPos, string.format(
			"%.6f,%.2f,%.6f,%.2f",
			clamped.X.Scale, clamped.X.Offset, clamped.Y.Scale, clamped.Y.Offset
		))
	end

	local function LoadFloatPosition()
		local raw = SafeRead(ConfigFiles.FloatPos)
		if raw then
			local xs, xo, ys, yo = string.match(raw, "^%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*$")
			xs, xo, ys, yo = tonumber(xs), tonumber(xo), tonumber(ys), tonumber(yo)
			if xs and xo and ys and yo then
				return ApplyFloatPositionRules(UDim2.new(xs, xo, ys, yo), FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
			end
		end
		return ApplyFloatPositionRules(UDim2.new(1, -65, 0.5, -25), FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
	end

	local rainbowButtonStrokes = {}
	local rainbowFrameStrokes = {}
	local rainbowGlowImages = {}
	local connections = {}

	local function TrackConn(conn)
		table.insert(connections, conn)
		return conn
	end

	local function MakeDraggable(handle, target, onDragEnd, clampDimensions)
		local dragging, dragInput, dragStart, startPosition = false, nil, nil, nil

		TrackConn(handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPosition = target.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End and dragging then
						dragging = false
						if onDragEnd then onDragEnd(target.Position) end
					end
				end)
			end
		end))

		TrackConn(handle.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end))

		TrackConn(UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				local nextPosition = UDim2.new(
					startPosition.X.Scale, startPosition.X.Offset + delta.X,
					startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
				)
				if clampDimensions then
					nextPosition = ClampPositionToViewport(nextPosition, clampDimensions.X, clampDimensions.Y)
				end
				target.Position = nextPosition
			end
		end))
	end

	--// ScreenGuis
	local MainScreen = Creator.New("ScreenGui", {
		Name = "Doors-Mode-Hub",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = guiParent
	})

	local FloatGui = Creator.New("ScreenGui", {
		Name = "Doors-Mode-HubFloatingGUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1001,
		Parent = guiParent
	})

	local FpsHudGui = Creator.New("ScreenGui", {
		Name = "Doors-Mode-HubRainbowFPS",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1002,
		Enabled = rainbowHudEnabled,
		Parent = guiParent
	})

	local isDestroyed = false

	local function DestroyAllHubGuis()
		if isDestroyed then return end
		isDestroyed = true
		for _, conn in ipairs(connections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(connections)
		pcall(function() MainScreen:Destroy() end)
		pcall(function() FloatGui:Destroy() end)
		pcall(function() FpsHudGui:Destroy() end)
	end

	--// Popup Nhật ký lỗi Mini
	local MiniFrame = Creator.New("Frame", {
		Name = "MiniErrorTab",
		Size = UDim2.fromOffset(300, 155),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(20, 20, 26),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 50,
		Parent = MainScreen
	})
	Creator.AddCorner(MiniFrame, 8)
	Creator.AddStroke(MiniFrame, Color3.fromRGB(235, 80, 110), 1.2)

	local MiniHeader = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = Color3.fromRGB(30, 24, 36),
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = MiniFrame
	})
	Creator.AddCorner(MiniHeader, 8)
	MakeDraggable(MiniHeader, MiniFrame, nil, Vector2.new(300, 155))

	local MiniTitle = Creator.New("TextLabel", {
		Size = UDim2.new(1, -85, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 120, 140),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 52,
		Parent = MiniHeader
	})

	local function MakeHeaderButton(text, xOffset, bgColor, textColor)
		local btn = Creator.New("TextButton", {
			Size = UDim2.fromOffset(text == "X" and 20 or 42, 20),
			Position = UDim2.new(1, xOffset, 0.5, -10),
			BackgroundColor3 = bgColor,
			Font = Enum.Font.GothamBold,
			Text = text,
			TextColor3 = textColor,
			TextSize = 11,
			ZIndex = 52,
			Parent = MiniHeader
		})
		Creator.AddCorner(btn, 5)
		Creator.AddStroke(btn, currentTheme.Accent, 1, rainbowButtonStrokes)
		return btn
	end

	local ClearBtn = MakeHeaderButton("", -72, Color3.fromRGB(45, 35, 55), Color3.fromRGB(230, 230, 240))
	local CloseMiniBtn = MakeHeaderButton("X", -25, Color3.fromRGB(235, 80, 110), Color3.fromRGB(255, 255, 255))

	local LogScroll = Creator.New("ScrollingFrame", {
		Size = UDim2.new(1, -12, 1, -34),
		Position = UDim2.new(0, 6, 0, 31),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ZIndex = 51,
		Parent = MiniFrame
	})
	Creator.New("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = LogScroll
	})

	local refreshMiniLogToggleVisual

	local function PushMiniError(message)
		if isDestroyed then return end
		MiniFrame.Visible = true
		if refreshMiniLogToggleVisual then refreshMiniLogToggleVisual() end

		local item = Creator.New("TextLabel", {
			Size = UDim2.new(1, -4, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(32, 26, 36),
			Font = Enum.Font.Gotham,
			Text = "• " .. tostring(message),
			TextColor3 = Color3.fromRGB(255, 190, 200),
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 52,
			Parent = LogScroll
		})
		Creator.AddCorner(item, 4)
		Creator.New("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			Parent = item
		})
	end

	local function ClearMiniErrors()
		for _, child in ipairs(LogScroll:GetChildren()) do
			if child:IsA("TextLabel") then child:Destroy() end
		end
	end

	TrackConn(ClearBtn.MouseButton1Click:Connect(ClearMiniErrors))
	TrackConn(CloseMiniBtn.MouseButton1Click:Connect(function()
		MiniFrame.Visible = false
		if refreshMiniLogToggleVisual then refreshMiniLogToggleVisual() end
	end))

	OnLangChanged(function()
		MiniTitle.Text = Tr("mini_title")
		ClearBtn.Text = Tr("mini_clear")
	end)

	--// Hệ thống Cache & Tải Script an toàn
	local sessionScriptCache = {}
	local busyActions = {}
	local activeModeTokens = {}

	local function LooksLikeHtmlPage(rawText)
		local trimmed = string.lower(string.match(rawText, "^%s*(.-)%s*$") or "")
		if trimmed == "" then return true end
		if string.sub(trimmed, 1, 9) == "<!doctype"
			or string.sub(trimmed, 1, 5) == "<html"
			or string.sub(trimmed, 1, 5) == "<head"
			or string.sub(trimmed, 1, 5) == "<body" then
			return true
		end
		if string.find(trimmed, "<html", 1, true) and string.find(trimmed, "404", 1, true) then
			return true
		end
		return false
	end

	local function SafeLoadUrl(url, label, nocache, customErrKey)
		local displayName = label or url
		local body = sessionScriptCache[url]
		local fromCache = body ~= nil

		if not fromCache then
			local okFetch, fetched = pcall(function()
				return game:HttpGet(url, nocache == true)
			end)
			if not okFetch then
				PushMiniError(TrFmt(customErrKey or "err_run_script", displayName, "HttpGet failed: " .. tostring(fetched)))
				return false
			end
			if type(fetched) ~= "string" or string.match(fetched, "^%s*$") then
				PushMiniError(TrFmt(customErrKey or "err_run_script", displayName, "Empty response from URL"))
				return false
			end
			if LooksLikeHtmlPage(fetched) then
				PushMiniError(TrFmt(customErrKey or "err_run_script", displayName, "Received HTML/404 page instead of Lua script"))
				return false
			end
			body = fetched
			sessionScriptCache[url] = body
		end

		local chunk, compileErr = loadstring(body)
		if type(chunk) ~= "function" then
			if fromCache then sessionScriptCache[url] = nil end
			PushMiniError(TrFmt(customErrKey or "err_run_script", displayName, "Compile error: " .. tostring(compileErr)))
			return false
		end

		local okRun, runErr = pcall(chunk)
		if not okRun then
			if fromCache then sessionScriptCache[url] = nil end
			PushMiniError(TrFmt(customErrKey or "err_run_script", displayName, tostring(runErr)))
			return false
		end
		return true
	end

	--// Khung cửa sổ chính (MainFrame)
	local MainFrame = Creator.New("Frame", {
		Name = "MainFrame",
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = currentTheme.Background,
		BackgroundTransparency = acrylicEnabled and 0.12 or 0,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		Parent = MainScreen
	})
	Creator.AddCorner(MainFrame, 10)
	Creator.AddStroke(MainFrame, currentTheme.Accent, 1.8, rainbowFrameStrokes)

	local GlowFrame = Creator.New("ImageLabel", {
		Name = "GlowEffect",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 30, 1, 30),
		Position = UDim2.new(0, -15, 0, -15),
		ZIndex = MainFrame.ZIndex - 1,
		Image = MakeRbxAssetId("6014261993"),
		ImageColor3 = currentTheme.Accent,
		ImageTransparency = 0.35,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		Visible = glowEffectEnabled,
		Parent = MainFrame
	})
	Creator.AddCorner(GlowFrame, 14)
	Creator.AddStroke(GlowFrame, currentTheme.Accent, 1.5, rainbowFrameStrokes)
	table.insert(rainbowGlowImages, GlowFrame)

	--// Thanh tiêu đề (TopBar)
	local TopBar = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Parent = MainFrame
	})
	MakeDraggable(TopBar, MainFrame)

	local HubHeaderIcon = Creator.New("ImageLabel", {
		Name = "HubHeaderIcon",
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(0, 12, 0.5, -12),
		BackgroundColor3 = Color3.fromRGB(35, 30, 48),
		Image = MakeRbxThumb(headerIconId, THUMB_SIZE),
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Crop,
		Parent = TopBar
	})
	Creator.AddCorner(HubHeaderIcon, 12)
	Creator.AddStroke(HubHeaderIcon, currentTheme.Accent, 1.2, rainbowButtonStrokes)

	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ HubHeaderIcon }) end)
		task.wait(1.5)
		if HubHeaderIcon and HubHeaderIcon.Parent and not HubHeaderIcon.IsLoaded then
			HubHeaderIcon.Image = MakeRbxThumb(headerFallbackId, THUMB_SIZE)
			pcall(function() ContentProvider:PreloadAsync({ HubHeaderIcon }) end)
		end
	end)

	local TitleLabel = Creator.New("TextLabel", {
		Size = UDim2.new(1, -304, 1, 0),
		Position = UDim2.new(0, 42, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = titleRich,
		RichText = true,
		TextColor3 = currentTheme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = TopBar
	})

	local FavFilterBtn = Creator.New("TextButton", {
		Name = "FavoriteFilterButton",
		Size = UDim2.fromOffset(82, 26),
		Position = UDim2.new(1, -258, 0.5, -13),
		BackgroundColor3 = currentTheme.AccentBg,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 225, 120),
		TextSize = 11,
		Parent = TopBar
	})
	Creator.AddCorner(FavFilterBtn, 6)
	Creator.AddStroke(FavFilterBtn, currentTheme.Accent, 1.2, rainbowButtonStrokes)

	local HubDateLabel = Creator.New("TextLabel", {
		Name = "HubDateLabel",
		Size = UDim2.fromOffset(84, 26),
		Position = UDim2.new(1, -170, 0.5, -13),
		BackgroundColor3 = Color3.fromRGB(28, 22, 40),
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(235, 230, 250),
		TextSize = 11,
		Parent = TopBar
	})
	Creator.AddCorner(HubDateLabel, 6)
	Creator.AddStroke(HubDateLabel, currentTheme.Accent, 1.1, rainbowButtonStrokes)

	local function RefreshHubDateLabel()
		if HubDateLabel and HubDateLabel.Parent then
			local fmt = (currentLang == "vi") and "%d/%m/%Y" or "%m/%d/%Y"
			HubDateLabel.Text = "📅 " .. os.date(fmt)
		end
	end

	local LangBtn = Creator.New("TextButton", {
		Name = "LangButton",
		Size = UDim2.fromOffset(64, 26),
		Position = UDim2.new(1, -78, 0.5, -13),
		BackgroundColor3 = currentTheme.AccentBg,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 12,
		Parent = TopBar
	})
	Creator.AddCorner(LangBtn, 6)
	Creator.AddStroke(LangBtn, currentTheme.Accent, 1.2, rainbowButtonStrokes)

	OnLangChanged(function()
		LangBtn.Text = "🌐 " .. Tr("lang_btn")
		RefreshHubDateLabel()
	end)

	TrackConn(LangBtn.MouseButton1Click:Connect(function()
		SetLang(currentLang == "vi" and "en" or "vi")
	end))

	--// Thanh Tab bên trái (Sidebar)
	local tabWidth = Config.TabWidth or 165
	local Sidebar = Creator.New("ScrollingFrame", {
		Size = UDim2.new(0, tabWidth, 1, -50),
		Position = UDim2.new(0, 10, 0, 45),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		Parent = MainFrame
	})
	Creator.New("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = Sidebar
	})
	Creator.New("UIPadding", {
		PaddingLeft = UDim.new(0, 2),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 4),
		Parent = Sidebar
	})

	--// Khu vực nội dung chính (ContainerHolder)
	local ContainerHolder = Creator.New("Frame", {
		Size = UDim2.new(1, -(tabWidth + 25), 1, -50),
		Position = UDim2.new(0, tabWidth + 15, 0, 45),
		BackgroundTransparency = 1,
		Parent = MainFrame
	})

	local TabHeaderBar = Creator.New("Frame", {
		Name = "TabControlsBar",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = ContainerHolder
	})
	Creator.New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = TabHeaderBar
	})

	local SearchContainer = Creator.New("Frame", {
		Name = "SearchContainer",
		LayoutOrder = 0,
		Size = UDim2.new(1, -36, 0, 24),
		BackgroundColor3 = Color3.fromRGB(26, 22, 34),
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = TabHeaderBar
	})
	Creator.AddCorner(SearchContainer, 6)
	Creator.AddStroke(SearchContainer, currentTheme.Accent, 1.1, rainbowButtonStrokes)

	local SearchBox = Creator.New("TextBox", {
		Name = "SearchBox",
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderColor3 = Color3.fromRGB(140, 145, 165),
		Text = "",
		TextColor3 = Color3.fromRGB(245, 245, 250),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
		Parent = SearchContainer
	})

	local ClearSearchBtn = Creator.New("TextButton", {
		Name = "ClearSearchBtn",
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(1, -21, 0.5, -9),
		BackgroundColor3 = Color3.fromRGB(45, 36, 60),
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		Text = "✕",
		TextColor3 = Color3.fromRGB(220, 210, 240),
		TextSize = 10,
		Visible = false,
		ZIndex = 12,
		Parent = SearchContainer
	})
	Creator.AddCorner(ClearSearchBtn, 5)

	OnLangChanged(function()
		SearchBox.PlaceholderText = Tr("search_placeholder")
	end)

	local CloseXBtn = Creator.New("TextButton", {
		Name = "Control_x",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.fromRGB(32, 26, 44),
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		Text = "x",
		TextColor3 = Color3.fromRGB(245, 90, 120),
		TextSize = 14,
		ZIndex = 11,
		Parent = TabHeaderBar
	})
	Creator.AddCorner(CloseXBtn, 6)
	Creator.AddStroke(CloseXBtn, currentTheme.Accent, 1.2, rainbowButtonStrokes)

	local TabBodyHolder = Creator.New("Frame", {
		Name = "TabBodyHolder",
		Size = UDim2.new(1, 0, 1, -32),
		Position = UDim2.new(0, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = ContainerHolder
	})

	--// Dialog Xác nhận xóa Hub
	local ConfirmMiniTab = Creator.New("Frame", {
		Name = "DeleteConfirmMiniTab",
		Size = UDim2.fromOffset(270, 125),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(22, 18, 28),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 100,
		Parent = MainScreen
	})
	Creator.AddCorner(ConfirmMiniTab, 10)
	Creator.AddStroke(ConfirmMiniTab, currentTheme.Accent, 1.6, rainbowFrameStrokes)

	local ConfirmTitle = Creator.New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 26),
		Position = UDim2.new(0, 10, 0, 8),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 120, 145),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 101,
		Parent = ConfirmMiniTab
	})

	local ConfirmMsg = Creator.New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 0, 36),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromRGB(225, 225, 235),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 101,
		Parent = ConfirmMiniTab
	})

	local function MakeDialogBtn(parentFrame, xScale, xOffset, bgColor, zIndex)
		local btn = Creator.New("TextButton", {
			Size = UDim2.new(0.5, -14, 0, 30),
			Position = UDim2.new(xScale, xOffset, 1, -40),
			BackgroundColor3 = bgColor,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			ZIndex = zIndex,
			Parent = parentFrame
		})
		Creator.AddCorner(btn, 7)
		Creator.AddStroke(btn, currentTheme.Accent, 1.2, rainbowButtonStrokes)
		return btn
	end

	local YesDeleteBtn = MakeDialogBtn(ConfirmMiniTab, 0, 10, Color3.fromRGB(220, 65, 95), 101)
	local NoCancelBtn = MakeDialogBtn(ConfirmMiniTab, 0.5, 4, Color3.fromRGB(45, 38, 58), 101)

	OnLangChanged(function()
		ConfirmTitle.Text = Tr("confirm_title")
		ConfirmMsg.Text = Tr("confirm_msg")
		YesDeleteBtn.Text = Tr("confirm_yes")
		NoCancelBtn.Text = Tr("confirm_no")
	end)

	TrackConn(CloseXBtn.MouseButton1Click:Connect(function() ConfirmMiniTab.Visible = true end))
	TrackConn(NoCancelBtn.MouseButton1Click:Connect(function() ConfirmMiniTab.Visible = false end))
	TrackConn(YesDeleteBtn.MouseButton1Click:Connect(DestroyAllHubGuis))

	--// Dialog Xác nhận thực thi Script
	local ExecConfirmMiniTab = Creator.New("Frame", {
		Name = "ExecuteConfirmMiniTab",
		Size = UDim2.fromOffset(300, 138),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(22, 18, 28),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 105,
		Parent = MainScreen
	})
	Creator.AddCorner(ExecConfirmMiniTab, 10)
	Creator.AddStroke(ExecConfirmMiniTab, currentTheme.Accent, 1.6, rainbowFrameStrokes)

	local ExecConfirmTitle = Creator.New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 26),
		Position = UDim2.new(0, 10, 0, 8),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 200, 95),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 106,
		Parent = ExecConfirmMiniTab
	})

	local ExecConfirmMsg = Creator.New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 46),
		Position = UDim2.new(0, 10, 0, 34),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromRGB(230, 230, 240),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 106,
		Parent = ExecConfirmMiniTab
	})

	local ExecOkBtn = MakeDialogBtn(ExecConfirmMiniTab, 0, 10, Color3.fromRGB(70, 155, 95), 106)
	local ExecCancelBtn = MakeDialogBtn(ExecConfirmMiniTab, 0.5, 4, Color3.fromRGB(52, 42, 66), 106)

	local pendingScriptName = ""
	local pendingScriptCallback = nil

	local function RefreshExecConfirmTexts()
		ExecConfirmTitle.Text = Tr("exec_confirm_title")
		ExecConfirmMsg.Text = TrFmt("exec_confirm_msg", pendingScriptName ~= "" and pendingScriptName or "Script")
		ExecOkBtn.Text = Tr("exec_confirm_ok")
		ExecCancelBtn.Text = Tr("exec_confirm_cancel")
	end
	OnLangChanged(RefreshExecConfirmTexts)

	local function PromptExecuteScript(scriptName, callback)
		pendingScriptName = tostring(scriptName or "Script")
		pendingScriptCallback = callback
		RefreshExecConfirmTexts()
		ExecConfirmMiniTab.Visible = true
	end

	TrackConn(ExecCancelBtn.MouseButton1Click:Connect(function()
		pendingScriptName = ""
		pendingScriptCallback = nil
		ExecConfirmMiniTab.Visible = false
	end))

	TrackConn(ExecOkBtn.MouseButton1Click:Connect(function()
		local cb = pendingScriptCallback
		local name = pendingScriptName
		pendingScriptName = ""
		pendingScriptCallback = nil
		ExecConfirmMiniTab.Visible = false

		if type(cb) == "function" then
			local ok, err = pcall(cb)
			if not ok then
				PushMiniError(TrFmt("err_run_script", name, tostring(err)))
			end
		end
	end))

	--// Quản lý Tab & Tìm kiếm
	local tabs = {}
	local tabOrder = {}
	local currentTab = nil

	local function GetTabLabel(entry)
		if entry.customTitle then return tostring(entry.customTitle) end
		return Tr(entry.key)
	end

	local function SelectTab(tabId)
		local target = tabs[tabId]
		if not target then return end
		for k, t in pairs(tabs) do
			t.content.Visible = false
			TweenService:Create(t.button, TweenInfo.new(0.2), {
				BackgroundColor3 = (k == tabId) and currentTheme.AccentBg or currentTheme.Sidebar,
				TextColor3 = (k == tabId) and Color3.fromRGB(255, 255, 255) or currentTheme.SubText
			}):Play()
			TweenService:Create(t.stroke, TweenInfo.new(0.2), { Transparency = (k == tabId) and 0 or 0.55 }):Play()
		end
		target.content.Visible = true
		currentTab = tabId
	end

	local function ApplySearchFilter(allowAutoJump)
		local rawQuery = SearchBox.Text or ""
		local query = string.lower(string.match(rawQuery, "^%s*(.-)%s*$") or "")
		ClearSearchBtn.Visible = (rawQuery ~= "")

		local currentEntry = currentTab and tabs[currentTab]
		local isSearchableCurrent = currentEntry and currentEntry.searchable == true
		SearchContainer.Visible = isSearchableCurrent

		local firstMatchedTab = nil
		local currentTabMatchCount = 0

		for _, tabId in ipairs(tabOrder) do
			local tabEntry = tabs[tabId]
			if tabEntry then
				local baseText = GetTabLabel(tabEntry)
				if tabEntry.searchable then
					local matchCount = 0
					for _, child in ipairs(tabEntry.content:GetChildren()) do
						if child:GetAttribute("SearchableItem") == true then
							local modeName = tostring(child:GetAttribute("ModeName") or "")
							local modeDesc = tostring(child:GetAttribute("ModeDesc") or "")
							local matchesQuery = (query == "")
								or (string.find(string.lower(modeName), query, 1, true) ~= nil)
								or (modeDesc ~= "" and string.find(string.lower(modeDesc), query, 1, true) ~= nil)
							local matchesFav = (not onlyShowFavorites) or (favoriteItems[modeName] == true)
							local matched = matchesQuery and matchesFav
							child.Visible = matched
							if matched then matchCount += 1 end
						end
					end

					if query == "" and not onlyShowFavorites then
						tabEntry.button.Text = baseText
					else
						tabEntry.button.Text = string.format("%s (%d)", baseText, matchCount)
						if matchCount > 0 and not firstMatchedTab then firstMatchedTab = tabId end
						if tabId == currentTab then currentTabMatchCount = matchCount end
					end
				else
					tabEntry.button.Text = baseText
				end
			end
		end

		if allowAutoJump ~= false and (query ~= "" or onlyShowFavorites) and isSearchableCurrent and currentTabMatchCount == 0 and firstMatchedTab then
			SelectTab(firstMatchedTab)
		end
	end

	TrackConn(SearchBox:GetPropertyChangedSignal("Text"):Connect(function() ApplySearchFilter(true) end))
	TrackConn(ClearSearchBtn.MouseButton1Click:Connect(function() SearchBox.Text = "" end))

	local function RefreshFavFilterButton()
		FavFilterBtn.Text = onlyShowFavorites and Tr("fav_only_active") or Tr("fav_btn")
		FavFilterBtn.BackgroundColor3 = onlyShowFavorites and Color3.fromRGB(115, 78, 20) or currentTheme.AccentBg
	end

	TrackConn(FavFilterBtn.MouseButton1Click:Connect(function()
		onlyShowFavorites = not onlyShowFavorites
		RefreshFavFilterButton()
		ApplySearchFilter(true)
	end))

	OnLangChanged(function()
		RefreshFavFilterButton()
		ApplySearchFilter(false)
	end)

	--// Nút nổi thu nhỏ (Minimizer - Phong cách Fluent Plus + Kéo thả & Hút dính mép)
	local FloatBtn = Creator.New("ImageButton", {
		Name = "FloatButton",
		Size = UDim2.fromOffset(FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE),
		Position = LoadFloatPosition(),
		BackgroundColor3 = Color3.fromRGB(35, 30, 48),
		AutoButtonColor = false,
		Image = MakeRbxThumb(primaryFloatId, THUMB_SIZE),
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Crop,
		Parent = FloatGui
	})
	Creator.AddCorner(FloatBtn, 25)
	Creator.AddStroke(FloatBtn, currentTheme.Accent, 2.4, rainbowButtonStrokes)

	local function PreloadFloatImage(primaryAsset, fallbackAsset)
		FloatBtn.Image = primaryAsset
		task.spawn(function()
			pcall(function() ContentProvider:PreloadAsync({ FloatBtn }) end)
			task.wait(1.5)
			if FloatBtn and FloatBtn.Parent and FloatBtn.Image == primaryAsset and not FloatBtn.IsLoaded and fallbackAsset then
				FloatBtn.Image = fallbackAsset
				pcall(function() ContentProvider:PreloadAsync({ FloatBtn }) end)
			end
		end)
	end
	PreloadFloatImage(MakeRbxThumb(primaryFloatId, THUMB_SIZE), MakeRbxThumb(fallbackFloatId, THUMB_SIZE))

	local function MoveAndSaveFloatPosition(targetPos)
		TweenService:Create(FloatBtn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = targetPos
		}):Play()
		SaveFloatPosition(targetPos)
	end

	MakeDraggable(FloatBtn, FloatBtn, function(currentPos)
		MoveAndSaveFloatPosition(ApplyFloatPositionRules(currentPos, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE))
	end, Vector2.new(FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE))

	local function BindViewportBoundary()
		local camera = workspace.CurrentCamera
		if camera then
			TrackConn(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if FloatBtn and FloatBtn.Parent then
					FloatBtn.Position = ApplyFloatPositionRules(FloatBtn.Position, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
				end
			end))
		end
	end
	BindViewportBoundary()
	TrackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindViewportBoundary))

	local hubVisible = false
	local function SetHubVisible(visibleState)
		hubVisible = (visibleState == true)
		if hubVisible then
			MainFrame.Visible = true
			MainFrame.Size = UDim2.fromOffset(0, 0)
			TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = normalFrameSize
			}):Play()
			TweenService:Create(FloatBtn, TweenInfo.new(0.2), {
				BackgroundColor3 = currentTheme.Accent
			}):Play()
		else
			ConfirmMiniTab.Visible = false
			ExecConfirmMiniTab.Visible = false
			local tweenOut = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = UDim2.fromOffset(0, 0)
			})
			tweenOut:Play()
			tweenOut.Completed:Once(function()
				if not hubVisible then MainFrame.Visible = false end
			end)
			TweenService:Create(FloatBtn, TweenInfo.new(0.2), {
				BackgroundColor3 = Color3.fromRGB(35, 30, 48)
			}):Play()
		end
	end

	TrackConn(FloatBtn.MouseButton1Click:Connect(function() SetHubVisible(not hubVisible) end))

	--// Hỗ trợ phím tắt thu mở UI (MinimizeKey)
	TrackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Library.MinimizeKey then
			SetHubVisible(not hubVisible)
		end
	end))

	--// HUD FPS & Ping + Đồng hồ
	local RainbowHudLabel = Creator.New("TextLabel", {
		Name = "RainbowHudLabel",
		Size = UDim2.fromOffset(300, 30),
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		Text = string.format(Tr("hud_fps_ping"), 60, 0),
		TextSize = 16,
		TextStrokeTransparency = 0.25,
		TextStrokeColor3 = Color3.fromRGB(10, 10, 14),
		Parent = FpsHudGui
	})

	local RainbowClockLabel = Creator.New("TextLabel", {
		Name = "RainbowClockLabel",
		Size = UDim2.fromOffset(220, 30),
		Position = UDim2.new(0.5, 0, 0, 20),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		Text = os.date("%H:%M:%S"),
		TextSize = 20,
		TextStrokeTransparency = 0.25,
		TextStrokeColor3 = Color3.fromRGB(10, 10, 14),
		Visible = topClockEnabled,
		Parent = FpsHudGui
	})

	local function ApplyPaletteColor(color)
		for idx = #rainbowButtonStrokes, 1, -1 do
			local item = rainbowButtonStrokes[idx]
			if item and item.Parent then item.Color = color else table.remove(rainbowButtonStrokes, idx) end
		end
		for idx = #rainbowFrameStrokes, 1, -1 do
			local item = rainbowFrameStrokes[idx]
			if item and item.Parent then item.Color = color else table.remove(rainbowFrameStrokes, idx) end
		end
		if glowEffectEnabled then
			for idx = #rainbowGlowImages, 1, -1 do
				local item = rainbowGlowImages[idx]
				if item and item.Parent then item.ImageColor3 = color else table.remove(rainbowGlowImages, idx) end
			end
		end
		if rainbowHudEnabled and FpsHudGui.Enabled then RainbowHudLabel.TextColor3 = color end
		if topClockEnabled then RainbowClockLabel.TextColor3 = color end
	end

	local rainbowHue = 0

	local function SetTheme(themeInput, fallbackColor)
		local resolvedName, resolvedData = ResolveTheme(themeInput)
		currentThemeName = resolvedName
		currentTheme = resolvedData
		Library.Theme = resolvedName
		SafeWrite(ConfigFiles.Theme, currentThemeName)

		MainFrame.BackgroundColor3 = currentTheme.Background
		TitleLabel.TextColor3 = currentTheme.Text

		for tabId, tabEntry in pairs(tabs) do
			if tabId == currentTab then
				tabEntry.button.BackgroundColor3 = currentTheme.AccentBg
			else
				tabEntry.button.BackgroundColor3 = currentTheme.Sidebar
			end
			for _, child in ipairs(tabEntry.content:GetChildren()) do
				if child:GetAttribute("SearchableItem") == true then
					child.BackgroundColor3 = currentTheme.Element
				end
			end
		end

		if currentTheme.Id ~= "rainbow" then
			ApplyPaletteColor(currentTheme.Accent)
		elseif fallbackColor then
			ApplyPaletteColor(fallbackColor)
		end
	end

	--// Đối tượng Window (Cung cấp cả API chuẩn Fluent Plus lẫn API mở rộng cho Doors-Mode-Hub)
	local Window = {
		Minimized = false,
		Maximized = false,
		Size = normalFrameSize,
		CurrentPos = 0,
		TabWidth = tabWidth,
		Position = MainFrame.Position,
		Tabs = tabs,
		Elements = {}
	}
	Library.Window = Window

	local realtimeStatListeners = {}
	local function GetRealtimeHubStats()
		local tabCount, modeCount, cacheCount = 0, 0, 0
		for _ in pairs(tabs) do tabCount += 1 end
		for _, entry in pairs(tabs) do
			if entry.searchable then
				for _, child in ipairs(entry.content:GetChildren()) do
					if child:GetAttribute("SearchableItem") == true then modeCount += 1 end
				end
			end
		end
		for _ in pairs(sessionScriptCache) do cacheCount += 1 end
		return tabCount, modeCount, cacheCount
	end

	local function NotifyRealtimeStats()
		local tCount, mCount, cCount = GetRealtimeHubStats()
		for _, fn in ipairs(realtimeStatListeners) do
			pcall(fn, tCount, mCount, cCount)
		end
	end

	--// Hỗ trợ thêm Elements (Button, Toggle, Dropdown, Input, Paragraph, Section) vào bất kỳ Container nào
	local function AttachContainerElements(containerObj, targetScrollingFrame, isSearchable)
		function containerObj:AddButton(ConfigOrLabel, CallbackArg)
			local cfg = (type(ConfigOrLabel) == "table") and ConfigOrLabel or {
				Title = tostring(ConfigOrLabel),
				Callback = CallbackArg
			}
			local text = tostring(cfg.Title or cfg.Name or cfg.Text or "Button")
			local desc = cfg.Description and tostring(cfg.Description) or nil
			local callback = cfg.Callback or function() end
			local requireConfirm = (cfg.Confirm ~= nil) and (cfg.Confirm == true) or true
			local showFavoriteStar = (cfg.Favorite ~= nil) and (cfg.Favorite == true) or isSearchable

			local Btn = Creator.New("TextButton", {
				Size = UDim2.new(1, 0, 0, desc and 48 or 36),
				BackgroundColor3 = currentTheme.Element,
				AutoButtonColor = false,
				Text = "",
				Parent = targetScrollingFrame
			})
			Btn:SetAttribute("ModeName", text)
			Btn:SetAttribute("ModeDesc", desc or "")
			Btn:SetAttribute("SearchableItem", isSearchable)
			Creator.AddCorner(Btn, 8)
			Creator.AddStroke(Btn, currentTheme.Accent, 1.3, rainbowButtonStrokes)

			Creator.New("TextLabel", {
				Size = UDim2.new(1, showFavoriteStar and -44 or -16, 0, desc and 22 or 36),
				Position = UDim2.new(0, 10, 0, desc and 4 or 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = Btn
			})

			if desc then
				Creator.New("TextLabel", {
					Size = UDim2.new(1, showFavoriteStar and -44 or -16, 0, 18),
					Position = UDim2.new(0, 10, 0, 25),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = desc,
					TextColor3 = currentTheme.SubText,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = Btn
				})
			end

			if showFavoriteStar then
				local StarBtn = Creator.New("TextButton", {
					Name = "StarToggle",
					Size = UDim2.fromOffset(26, 26),
					Position = UDim2.new(1, -32, 0.5, -13),
					BackgroundColor3 = Color3.fromRGB(24, 18, 36),
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					TextSize = 14,
					ZIndex = Btn.ZIndex + 1,
					Parent = Btn
				})
				Creator.AddCorner(StarBtn, 6)

				local function SyncStar()
					local isFav = favoriteItems[text] == true
					StarBtn.Text = isFav and "★" or "☆"
					StarBtn.TextColor3 = isFav and Color3.fromRGB(255, 215, 65) or Color3.fromRGB(165, 165, 185)
				end
				SyncStar()

				TrackConn(StarBtn.MouseButton1Click:Connect(function()
					favoriteItems[text] = not favoriteItems[text] and true or nil
					SaveFavorites()
					SyncStar()
					ApplySearchFilter(false)
				end))
			end

			TrackConn(Btn.MouseButton1Click:Connect(function()
				TweenService:Create(Btn, TweenInfo.new(0.1), { BackgroundColor3 = currentTheme.AccentBg }):Play()
				task.delay(0.12, function()
					if Btn and Btn.Parent then
						TweenService:Create(Btn, TweenInfo.new(0.15), { BackgroundColor3 = currentTheme.Element }):Play()
					end
				end)

				if requireConfirm then
					PromptExecuteScript(text, callback)
				else
					Library:SafeCallback(callback)
				end
			end))

			return Btn
		end
		containerObj.CreateButton = containerObj.AddButton

		function containerObj:AddUrlButton(labelText, url, nocache, customErrKey)
			return self:AddButton({
				Title = labelText,
				Confirm = true,
				Callback = function()
					SafeLoadUrl(url, labelText, nocache, customErrKey)
					NotifyRealtimeStats()
				end
			})
		end
		containerObj.CreateUrlButton = containerObj.AddUrlButton

		function containerObj:AddToggle(IdxOrLabel, ConfigOrDefault, OnChangedArg)
			local cfg = (type(ConfigOrDefault) == "table") and ConfigOrDefault or {
				Title = tostring(IdxOrLabel),
				Default = ConfigOrDefault == true,
				Callback = OnChangedArg
			}
			local labelText = tostring(cfg.Title or IdxOrLabel)
			local state = cfg.Default == true
			local callback = cfg.Callback

			local row = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, cfg.Description and 48 or 38),
				BackgroundColor3 = Color3.fromRGB(28, 28, 35),
				BorderSizePixel = 0,
				Parent = targetScrollingFrame
			})
			Creator.AddCorner(row, 8)

			Creator.New("TextLabel", {
				Size = UDim2.new(0.7, -12, 0, cfg.Description and 22 or 38),
				Position = UDim2.new(0, 12, 0, cfg.Description and 4 or 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = labelText,
				TextColor3 = Color3.fromRGB(210, 215, 230),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row
			})

			if cfg.Description then
				Creator.New("TextLabel", {
					Size = UDim2.new(0.7, -12, 0, 18),
					Position = UDim2.new(0, 12, 0, 25),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = tostring(cfg.Description),
					TextColor3 = currentTheme.SubText,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = row
				})
			end

			local btn = Creator.New("TextButton", {
				Size = UDim2.fromOffset(56, 24),
				Position = UDim2.new(1, -68, 0.5, -12),
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 11,
				Parent = row
			})
			Creator.AddCorner(btn, 6)
			Creator.AddStroke(btn, currentTheme.Accent, 1.2, rainbowButtonStrokes)

			local ToggleObj = {
				Value = state,
				Type = "Toggle"
			}

			local function RefreshToggle()
				btn.Text = ToggleObj.Value and Tr("state_on") or Tr("state_off")
				btn.BackgroundColor3 = ToggleObj.Value and currentTheme.Accent or Color3.fromRGB(55, 48, 68)
			end
			OnLangChanged(RefreshToggle)

			function ToggleObj:SetValue(newVal)
				self.Value = (newVal == true)
				RefreshToggle()
				Library:SafeCallback(callback, self.Value)
			end
			ToggleObj.Set = ToggleObj.SetValue

			function ToggleObj:Get()
				return self.Value
			end

			function ToggleObj:OnChanged(fn)
				callback = fn
			end

			TrackConn(btn.MouseButton1Click:Connect(function()
				ToggleObj:SetValue(not ToggleObj.Value)
			end))

			if type(IdxOrLabel) == "string" then
				Window.Elements[IdxOrLabel] = ToggleObj
			end
			return ToggleObj
		end
		containerObj.CreateToggle = containerObj.AddToggle

		function containerObj:AddSection(TitleText)
			local SectionHeader = Creator.New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "— " .. tostring(TitleText) .. " —",
				TextColor3 = currentTheme.Accent,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = targetScrollingFrame
			})
			local SectionObj = {}
			AttachContainerElements(SectionObj, targetScrollingFrame, isSearchable)
			return SectionObj, SectionHeader
		end

		function containerObj:AddParagraph(Cfg)
			Cfg = Cfg or {}
			local box = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(26, 26, 33),
				BorderSizePixel = 0,
				Parent = targetScrollingFrame
			})
			Creator.AddCorner(box, 8)
			Creator.New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
				Parent = box
			})
			Creator.New("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				Parent = box
			})

			local pTitle = Creator.New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = tostring(Cfg.Title or "Info"),
				TextColor3 = Color3.fromRGB(245, 245, 250),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = box
			})

			local pDesc = Creator.New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = tostring(Cfg.Content or ""),
				TextColor3 = currentTheme.SubText,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = box
			})

			return {
				SetTitle = function(_, t) pTitle.Text = tostring(t) end,
				SetDesc = function(_, d) pDesc.Text = tostring(d) end
			}
		end

		function containerObj:AddStat(titleOrKey, initialValue)
			local isKey = Locales.vi[titleOrKey] ~= nil
			local box = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = Color3.fromRGB(28, 28, 35),
				BorderSizePixel = 0,
				Parent = targetScrollingFrame
			})
			Creator.AddCorner(box, 8)

			local titleLabel = Creator.New("TextLabel", {
				Size = UDim2.new(0.52, -12, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = isKey and Tr(titleOrKey) or tostring(titleOrKey),
				TextColor3 = Color3.fromRGB(210, 215, 230),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = box
			})

			local valueLabel = Creator.New("TextLabel", {
				Size = UDim2.new(0.48, -12, 1, 0),
				Position = UDim2.new(0.52, 0, 0, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = initialValue and tostring(initialValue) or Tr("stat_loading"),
				TextColor3 = currentTheme.Accent,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = box
			})

			OnLangChanged(function()
				if isKey then titleLabel.Text = Tr(titleOrKey) end
				if valueLabel.Text == Locales.vi.stat_loading or valueLabel.Text == Locales.en.stat_loading then
					valueLabel.Text = Tr("stat_loading")
				end
			end)

			return valueLabel
		end
		containerObj.CreateStat = containerObj.AddStat
	end

	--// Tạo Tab (Hỗ trợ cả cú pháp Fluent Plus Window:AddTab({ Title = ..., Icon = ... }) và cú pháp cũ Window:CreateTab)
	function Window:AddTab(TabConfigOrName, IconArg, TabOptionsArg)
		local cfg = (type(TabConfigOrName) == "table") and TabConfigOrName or {
			Title = tostring(TabConfigOrName),
			Icon = IconArg,
			Options = TabOptionsArg
		}
		local tabNameOrKey = cfg.Title or cfg.Name or "Tab"
		local iconAssetId = cfg.Icon
		local tabOptions = cfg.Options or cfg

		local isLocaleKey = (Locales.vi[tabNameOrKey] ~= nil) and (tabOptions.CustomTitle ~= true)
		local tabId = tabOptions.Id or tostring(tabNameOrKey)
		local isSearchable = (tabOptions.Searchable ~= nil) and (tabOptions.Searchable == true) or (not isLocaleKey)

		local TabContent = Creator.New("ScrollingFrame", {
			Name = tostring(tabNameOrKey) .. "Content",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			Visible = false,
			Parent = TabBodyHolder
		})
		Creator.New("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			Parent = TabContent
		})
		Creator.New("UIPadding", {
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 4),
			Parent = TabContent
		})

		local TabBtn = Creator.New("TextButton", {
			Size = UDim2.new(1, -4, 0, 34),
			BackgroundColor3 = currentTheme.Sidebar,
			AutoButtonColor = false,
			Font = Enum.Font.GothamMedium,
			Text = isLocaleKey and Tr(tabNameOrKey) or tostring(tabNameOrKey),
			TextColor3 = currentTheme.SubText,
			TextSize = 12,
			TextWrapped = true,
			Parent = Sidebar
		})
		Creator.AddCorner(TabBtn, 8)

		if iconAssetId then
			Creator.New("ImageLabel", {
				Name = "TabIcon",
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.new(0, 8, 0.5, -8),
				BackgroundTransparency = 1,
				Image = string.find(tostring(iconAssetId), "://", 1, true) and tostring(iconAssetId) or MakeRbxAssetId(iconAssetId),
				Parent = TabBtn
			})
		end

		local tabStroke = Creator.AddStroke(TabBtn, currentTheme.Accent, 1.3, rainbowButtonStrokes)
		tabStroke.Transparency = 0.55

		tabs[tabId] = {
			key = isLocaleKey and tabNameOrKey or nil,
			customTitle = isLocaleKey and nil or tostring(tabNameOrKey),
			searchable = isSearchable,
			button = TabBtn,
			content = TabContent,
			stroke = tabStroke
		}
		table.insert(tabOrder, tabId)

		if isSearchable then
			TrackConn(TabContent.ChildAdded:Connect(function(child)
				if child:GetAttribute("SearchableItem") == true then
					child.BackgroundColor3 = currentTheme.Element
					ApplySearchFilter(false)
					NotifyRealtimeStats()
				end
			end))
		end

		TrackConn(TabBtn.MouseButton1Click:Connect(function()
			SelectTab(tabId)
			ApplySearchFilter(false)
		end))

		if not currentTab then
			SelectTab(tabId)
		end

		ApplySearchFilter(false)
		NotifyRealtimeStats()

		local TabObj = {
			Container = TabContent
		}
		AttachContainerElements(TabObj, TabContent, isSearchable)
		return TabObj
	end
	Window.CreateTab = Window.AddTab

	function Window:SelectTab(IndexOrId)
		if type(IndexOrId) == "number" then
			local id = tabOrder[IndexOrId]
			if id then SelectTab(id) end
		else
			SelectTab(IndexOrId)
		end
	end

	--// Xây dựng Tab Thống kê (Misc)
	local FpsVal, PingVal, HealthVal, SpeedVal, RealtimeVal

	function Window:BuildMiscTab(tabNameOrKey)
		local miscTab = self:AddTab({ Title = tabNameOrKey or "tab_misc", Searchable = false })
		FpsVal = miscTab:AddStat("stat_fps")
		PingVal = miscTab:AddStat("stat_ping")
		HealthVal = miscTab:AddStat("stat_health")
		SpeedVal = miscTab:AddStat("stat_speed")
		RealtimeVal = miscTab:AddStat("stat_realtime_summary")

		local function RefreshRealtimeStatLabel(tCount, mCount, cCount)
			if RealtimeVal and RealtimeVal.Parent then
				if not tCount then tCount, mCount, cCount = GetRealtimeHubStats() end
				RealtimeVal.Text = TrFmt("stat_realtime_val", tCount, mCount, cCount)
			end
		end

		table.insert(realtimeStatListeners, RefreshRealtimeStatLabel)
		OnLangChanged(function() RefreshRealtimeStatLabel() end)
		RefreshRealtimeStatLabel()
		return miscTab
	end

	--// Xây dựng Tab Cài đặt (Settings)
	function Window:BuildSettingsTab(tabNameOrKey)
		local settingsTab = self:AddTab({ Title = tabNameOrKey or "tab_settings", Searchable = false })

		local function CreateSettingRow(labelWidthScale, buttonText, buttonBg, onClick, refreshFn)
			local row = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = Color3.fromRGB(28, 28, 35),
				BorderSizePixel = 0,
				Parent = settingsTab.Container
			})
			Creator.AddCorner(row, 8)

			local label = Creator.New("TextLabel", {
				Size = UDim2.new(labelWidthScale, -12, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				TextColor3 = Color3.fromRGB(210, 215, 230),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row
			})

			local button = Creator.New("TextButton", {
				Size = UDim2.fromOffset(56, 24),
				Position = UDim2.new(1, -68, 0.5, -12),
				BackgroundColor3 = buttonBg,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				Text = buttonText,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 11,
				Parent = row
			})
			Creator.AddCorner(button, 6)
			Creator.AddStroke(button, currentTheme.Accent, 1.2, rainbowButtonStrokes)

			local function RefreshRow() refreshFn(label, button) end
			OnLangChanged(RefreshRow)
			TrackConn(button.MouseButton1Click:Connect(function()
				onClick()
				RefreshRow()
			end))
			return RefreshRow
		end

		CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			rainbowHudEnabled = not rainbowHudEnabled
			FpsHudGui.Enabled = rainbowHudEnabled
			SafeWrite(ConfigFiles.RainbowHUD, tostring(rainbowHudEnabled))
		end, function(label, button)
			label.Text = Tr("toggle_rainbow_hud")
			button.Text = rainbowHudEnabled and Tr("state_on") or Tr("state_off")
			button.BackgroundColor3 = rainbowHudEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
		end)

		CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			topClockEnabled = not topClockEnabled
			RainbowClockLabel.Visible = topClockEnabled
			SafeWrite(ConfigFiles.TopClock, tostring(topClockEnabled))
		end, function(label, button)
			label.Text = Tr("toggle_top_clock")
			button.Text = topClockEnabled and Tr("state_on") or Tr("state_off")
			button.BackgroundColor3 = topClockEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
		end)

		CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			glowEffectEnabled = not glowEffectEnabled
			GlowFrame.Visible = glowEffectEnabled
			SafeWrite(ConfigFiles.GlowEffect, tostring(glowEffectEnabled))
		end, function(label, button)
			label.Text = Tr("toggle_glow_effect")
			button.Text = glowEffectEnabled and Tr("state_on") or Tr("state_off")
			button.BackgroundColor3 = glowEffectEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
		end)

		CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			edgeSnapEnabled = not edgeSnapEnabled
			SafeWrite(ConfigFiles.EdgeSnap, tostring(edgeSnapEnabled))
			if edgeSnapEnabled then
				MoveAndSaveFloatPosition(ApplyFloatPositionRules(FloatBtn.Position, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE))
			end
		end, function(label, button)
			label.Text = Tr("toggle_edge_snap")
			button.Text = edgeSnapEnabled and Tr("state_on") or Tr("state_off")
			button.BackgroundColor3 = edgeSnapEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
		end)

		local rainbowAtBottom = true
		CreateSettingRow(0.72, "↕", Color3.fromRGB(150, 64, 214), function()
			rainbowAtBottom = not rainbowAtBottom
			if rainbowAtBottom then
				RainbowHudLabel.Position = UDim2.new(0.5, 0, 1, -20)
				RainbowHudLabel.AnchorPoint = Vector2.new(0.5, 1)
			else
				RainbowHudLabel.Position = UDim2.new(0.5, 0, 0, 20)
				RainbowHudLabel.AnchorPoint = Vector2.new(0.5, 0)
			end
		end, function(label)
			label.Text = rainbowAtBottom and Tr("hud_pos_bottom") or Tr("hud_pos_top")
		end)

		local rainbowLargeFont = false
		CreateSettingRow(0.72, "A+", Color3.fromRGB(150, 64, 214), function()
			rainbowLargeFont = not rainbowLargeFont
			RainbowHudLabel.TextSize = rainbowLargeFont and 22 or 16
		end, function(label)
			label.Text = rainbowLargeFont and Tr("hud_size_large") or Tr("hud_size_normal")
		end)

		refreshMiniLogToggleVisual = CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			MiniFrame.Visible = not MiniFrame.Visible
		end, function(label, button)
			label.Text = Tr("toggle_mini_log")
			button.Text = MiniFrame.Visible and Tr("state_on") or Tr("state_off")
			button.BackgroundColor3 = MiniFrame.Visible and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
		end)

		CreateSettingRow(0.58, "", currentTheme.Accent, function()
			local nextIndex = 1
			for idx, name in ipairs(Themes.Names) do
				if name == currentThemeName then
					nextIndex = (idx % #Themes.Names) + 1
					break
				end
			end
			SetTheme(Themes.Names[nextIndex], Color3.fromHSV(rainbowHue, 0.85, 1))
		end, function(label, button)
			label.Text = Tr("setting_hub_theme")
			button.Text = (currentLang == "vi") and currentTheme.NameVi or currentTheme.NameEn
			button.Size = UDim2.fromOffset(118, 24)
			button.Position = UDim2.new(1, -130, 0.5, -12)
			button.BackgroundColor3 = currentTheme.AccentBg
		end)

		CreateSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
			SetLang(currentLang == "vi" and "en" or "vi")
		end, function(label, button)
			label.Text = Tr("setting_language")
			button.Text = Tr("lang_btn")
		end)

		return settingsTab
	end

	--// Các phương thức điều khiển Window
	function Window:SetVisible(state) SetHubVisible(state) end
	function Window:Minimize() SetHubVisible(not hubVisible) end
	function Window:SetLanguage(langCode) SetLang(langCode) end
	function Window:SetTheme(themeName) SetTheme(themeName, Color3.fromHSV(rainbowHue, 0.85, 1)) end

	function Window:SafeLoadUrl(url, label, nocache, customErrKey)
		local ok = SafeLoadUrl(url, label, nocache, customErrKey)
		NotifyRealtimeStats()
		return ok
	end

	function Window:RunOnceBusy(key, fn)
		if busyActions[key] then return end
		busyActions[key] = true
		task.spawn(function()
			local ok, err = pcall(fn)
			busyActions[key] = nil
			if not ok then
				PushMiniError(TrFmt("err_run_script", key, tostring(err)))
			end
		end)
	end

	function Window:NextModeToken(modeKey)
		local token = (activeModeTokens[modeKey] or 0) + 1
		activeModeTokens[modeKey] = token
		return token
	end

	function Window:IsModeTokenValid(modeKey, token)
		return (not isDestroyed) and (activeModeTokens[modeKey] == token)
	end

	function Window:LogError(message) PushMiniError(message) end
	function Window:ClearLogs() ClearMiniErrors() end
	function Window:Caption(text, isImportant) Library:Caption(text, isImportant) end

	function Window:StartRoomWatchdog(messages)
		local list = messages or {
			"Loading Perfectly!",
			"Good luck for you play mode in this hub, and items"
		}
		task.spawn(function()
			local gameData = ReplicatedStorage:FindFirstChild("GameData")
			local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
			if latestRoom then
				repeat
					task.wait()
				until isDestroyed or latestRoom.Value >= 1
				if isDestroyed then return end
				for idx, msg in ipairs(list) do
					Library:Caption(msg, true)
					if idx < #list then task.wait(2) end
				end
			end
		end)
	end

	function Window:Destroy() DestroyAllHubGuis() end

	--// Vòng lặp cập nhật Rainbow & Thông số Realtime
	local colorAccumulator = 0
	local statsAccumulator = 0
	local frameCounter = 0
	local currentFps = 60
	local currentPing = 0

	local dataPingItem = Stats
		and Stats:FindFirstChild("Network")
		and Stats.Network:FindFirstChild("ServerStatsItem")
		and Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")

	TrackConn(RunService.RenderStepped:Connect(function(dt)
		if isDestroyed then return end

		colorAccumulator += dt
		if colorAccumulator >= 0.05 then
			colorAccumulator = 0
			if currentTheme.Id == "rainbow" then
				rainbowHue = (rainbowHue + dt * 0.28) % 1
				ApplyPaletteColor(Color3.fromHSV(rainbowHue, 0.85, 1))
			else
				ApplyPaletteColor(currentTheme.Accent)
			end
		end

		frameCounter += 1
		statsAccumulator += dt
		if statsAccumulator >= 0.4 then
			currentFps = math.floor(frameCounter / statsAccumulator + 0.5)
			frameCounter = 0
			statsAccumulator = 0

			if dataPingItem then
				pcall(function() currentPing = math.floor(dataPingItem:GetValue()) end)
			end

			if FpsVal and FpsVal.Parent then FpsVal.Text = currentFps .. " FPS" end
			if PingVal and PingVal.Parent then PingVal.Text = currentPing .. " ms" end
			if rainbowHudEnabled then
				RainbowHudLabel.Text = TrFmt("hud_fps_ping", currentFps, currentPing)
			end
			if topClockEnabled then
				RainbowClockLabel.Text = os.date("%H:%M:%S")
			end
			RefreshHubDateLabel()

			local character = LocalPlayer and LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if HealthVal and HealthVal.Parent and SpeedVal and SpeedVal.Parent then
				if humanoid then
					HealthVal.Text = math.floor(humanoid.Health) .. " / " .. math.floor(humanoid.MaxHealth)
					SpeedVal.Text = tostring(math.floor(humanoid.WalkSpeed))
				elseif character then
					HealthVal.Text = "N/A"
					SpeedVal.Text = "N/A"
				else
					HealthVal.Text = Tr("not_spawned")
					SpeedVal.Text = "0"
				end
			end

			NotifyRealtimeStats()
		end
	end))

	return Window
end

--// Hàm CreateMinimizer chuẩn Fluent Plus (Tùy chỉnh nút nổi sau khi tạo Window)
function Library:CreateMinimizer(Config)
	Config = Config or {}
	local floatGui = GetGuiParent():FindFirstChild("Doors-Mode-HubFloatingGUI")
	local floatBtn = floatGui and floatGui:FindFirstChild("FloatButton")
	if not floatBtn then return nil end

	if Config.Icon then
		floatBtn.Image = MakeRbxThumb(Config.Icon, 420)
	end
	if Config.Size then
		floatBtn.Size = Config.Size
	end
	if Config.Position then
		floatBtn.Position = Config.Position
	end
	if Config.Transparency ~= nil then
		floatBtn.ImageTransparency = Config.Transparency
		floatBtn.BackgroundTransparency = Config.Transparency
	end
	if Config.Corner then
		local corner = floatBtn:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0, Config.Corner)
		end
	end

	Library.Minimizer = floatBtn
	return floatBtn
end

--// SaveManager & InterfaceManager chuẩn Fluent Plus
local SaveManager = {
	Folder = "DoorsModeHubSettings",
	Ignore = {},
	Library = Library
}

function SaveManager:SetLibrary(lib)
	self.Library = lib
end

function SaveManager:IgnoreThemeSettings()
	self.Ignore["InterfaceTheme"] = true
	self.Ignore["AcrylicToggle"] = true
	self.Ignore["TransparentToggle"] = true
	self.Ignore["MenuKeybind"] = true
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
	if type(makefolder) == "function" and type(isfolder) == "function" then
		if not isfolder(folder) then
			pcall(makefolder, folder)
		end
	end
end

function SaveManager:Save(name)
	if not self.Library or not self.Library.Window then return false end
	local data = {}
	for idx, element in pairs(self.Library.Window.Elements) do
		if not self.Ignore[idx] and element.Value ~= nil then
			data[idx] = tostring(element.Value)
		end
	end
	local encoded = ""
	for k, v in pairs(data) do
		encoded ..= k .. "=" .. v .. "\n"
	end
	SafeWrite(self.Folder .. "/" .. tostring(name or "default") .. ".txt", encoded)
	return true
end

function SaveManager:Load(name)
	if not self.Library or not self.Library.Window then return false end
	local raw = SafeRead(self.Folder .. "/" .. tostring(name or "default") .. ".txt")
	if not raw then return false end
	for line in string.gmatch(raw, "[^\r\n]+") do
		local k, v = string.match(line, "^(.-)=(.*)$")
		if k and self.Library.Window.Elements[k] then
			local el = self.Library.Window.Elements[k]
			if el.Type == "Toggle" then
				el:SetValue(v == "true")
			end
		end
	end
	return true
end

local InterfaceManager = {
	Folder = "DoorsModeHubSettings",
	Library = Library
}

function InterfaceManager:SetLibrary(lib)
	self.Library = lib
end

function InterfaceManager:SetFolder(folder)
	self.Folder = folder
end

function InterfaceManager:BuildInterfaceSection(tab)
	assert(self.Library, "Must set InterfaceManager.Library")
	if tab and tab.AddParagraph then
		tab:AddParagraph({
			Title = "Interface Manager",
			Content = "Quản lý giao diện, ngôn ngữ và chủ đề màu sắc của Doors-Mode-Hub."
		})
	end
end

return Library, SaveManager, InterfaceManager, Mobile

warn("✔️Perfect load UI👍")
print("✔️Perfect load UI👍")
