--[[
    Doors-Mode-Hub - Complete Merged Version
    - Execute confirmation popup (VI/EN) with Confirm & Cancel/Hủy buttons
    - Favorite filter button ("⭐Yêu thích" in VI / "⭐Favorite" in EN) + per-mode star toggle + persistence
    - Removed Hub float position reset option
    - Top-right date display (DD/MM/YYYY for VI, MM/DD/YYYY for EN)
    - Top rainbow clock at 20px with dedicated toggle in Settings (DoorsModeHub_TopClock.txt)
    - Removed "-" and "+" controls, kept "x" delete confirmation
    - Hub color themes (DoorsModeHub_Theme.txt) + cross-tab search with (n) count & auto-jump
    - Real-time Misc stats (tabs • modes • cached) + sessionScriptCache + safeLoadUrl
    - 420x420 rbxthumb thumbnails + anti-overlap loop tokens & busy guard
]]--

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer

local CaptionModule = nil
pcall(function()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui", 5)
	local mainUI = playerGui and playerGui:FindFirstChild("MainUI")
	local initiator = mainUI and mainUI:FindFirstChild("Initiator")
	local mainGame = initiator and initiator:FindFirstChild("Main_Game")
	if mainGame then
		CaptionModule = require(mainGame)
	end
end)

local function safeCaption(text, isImportant)

	if CaptionModule and type(CaptionModule.caption) == "function" then
		pcall(function()
			if isImportant ~= nil then
				CaptionModule.caption(text, isImportant)
			else
				CaptionModule.caption(text)
			end
		end)
	end
end

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

local ALL_GUI_NAMES = {
	"Doors-Mode-Hub",
	"Doors-Mode-HubFloatingGUI",
	"Doors-Mode-HubRainbowFPS",
	"Voorpr0DiscordServerScript",
	"Voorpr0DiscordServerScriptFloatingGUI",
	"DoorsModeHub",
	"DoorsModeFloatingGUI"
}

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

local function cleanupExistingGuis()
	for _, guiName in ipairs(ALL_GUI_NAMES) do
		local existingGui = CoreGui:FindFirstChild(guiName)
		if existingGui then
			existingGui:Destroy()
		end
	end
end

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(0.6)

cleanupExistingGuis()

-- ==================== NGÔN NGỮ, CHỦ ĐỀ & LƯU CẤU HÌNH ====================
local LANG_CONFIG_FILE = "DoorsModeHub_Lang.txt"
local RAINBOW_HUD_CONFIG_FILE = "DoorsModeHub_RainbowHUD.txt"
local TOP_CLOCK_CONFIG_FILE = "DoorsModeHub_TopClock.txt"
local FLOAT_POS_CONFIG_FILE = "DoorsModeHub_FloatPos.txt"
local GLOW_EFFECT_CONFIG_FILE = "DoorsModeHub_GlowEffect.txt"
local EDGE_SNAP_CONFIG_FILE = "DoorsModeHub_EdgeSnap.txt"
local HUB_THEME_CONFIG_FILE = "DoorsModeHub_Theme.txt"
local FAVORITES_CONFIG_FILE = "DoorsModeHub_Favorites.txt"

local FLOAT_BUTTON_SIZE = 50
local SCREEN_EDGE_MARGIN = 6
local THUMB_SIZE = 420

local function makeRbxThumb(assetId, sizePx)
	local s = tostring(sizePx or THUMB_SIZE)
	return string.format("rbxthumb://type=Asset&id=%s&w=%s&h=%s", tostring(assetId), s, s)
end

local PRIMARY_FLOAT_ID = "100125835889437"
local FALLBACK_FLOAT_ID = "6556477120"
local PRIMARY_FLOAT_IMAGE = makeRbxThumb(PRIMARY_FLOAT_ID, THUMB_SIZE)
local FALLBACK_FLOAT_IMAGE = makeRbxThumb(FALLBACK_FLOAT_ID, THUMB_SIZE)

local HEADER_ICON_ID = "100125835889437"
local HEADER_ICON_FALLBACK_ID = "6556477120"
local HEADER_THUMB_SIZE = THUMB_SIZE

local HUB_THEMES = {
	{
		id = "rainbow",
		name_vi = "🌈 Cầu vồng",
		name_en = "🌈 Rainbow",
		primary = Color3.fromRGB(150, 64, 214),
		accentBg = Color3.fromRGB(40, 28, 55),
		btnBg = Color3.fromRGB(35, 24, 52),
		panelBg = Color3.fromRGB(18, 18, 22)
	},
	{
		id = "abyss_purple",
		name_vi = "🔮 Tím Abyss",
		name_en = "🔮 Abyss Purple",
		primary = Color3.fromRGB(150, 64, 214),
		accentBg = Color3.fromRGB(42, 24, 62),
		btnBg = Color3.fromRGB(32, 20, 48),
		panelBg = Color3.fromRGB(16, 14, 24)
	},
	{
		id = "crimson_red",
		name_vi = "🩸 Đỏ Crimson",
		name_en = "🩸 Crimson Red",
		primary = Color3.fromRGB(235, 65, 95),
		accentBg = Color3.fromRGB(58, 22, 30),
		btnBg = Color3.fromRGB(44, 18, 26),
		panelBg = Color3.fromRGB(20, 14, 18)
	},
	{
		id = "emerald_neon",
		name_vi = "☢️ Ngọc Bích",
		name_en = "☢️ Emerald Neon",
		primary = Color3.fromRGB(0, 225, 115),
		accentBg = Color3.fromRGB(20, 50, 38),
		btnBg = Color3.fromRGB(18, 38, 30),
		panelBg = Color3.fromRGB(14, 20, 18)
	},
	{
		id = "ice_cyan",
		name_vi = "❄️ Xanh Băng",
		name_en = "❄️ Ice Cyan",
		primary = Color3.fromRGB(55, 195, 255),
		accentBg = Color3.fromRGB(22, 42, 60),
		btnBg = Color3.fromRGB(18, 32, 46),
		panelBg = Color3.fromRGB(14, 18, 24)
	}
}

local Locales = {
	vi = {
		tab_doors = "Voorpr0DiscordServerScript",
		tab_discord = "ScriptIFoundItInDiscord",
		tab_unknown = "Unknown Doors Script",
		tab_rebound = "ReboundDoorsModeScript",
		tab_extra = "Extra",
		tab_misc = "Misc",
		tab_settings = "Settings",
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
		tab_doors = "Voorpr0DiscordServerScript",
		tab_discord = "ScriptIFoundItInDiscord",
		tab_unknown = "Unknown Doors Script",
		tab_rebound = "ReboundDoorsModeScript",
		tab_extra = "Extra",
		tab_misc = "Misc",
		tab_settings = "Settings",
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

local function safeRead(fileName)
	if type(isfile) == "function" and type(readfile) == "function" then
		local ok, data = pcall(function()
			return isfile(fileName) and tostring(readfile(fileName)) or nil
		end)
		if ok then
			return data
		end
	end
	return nil
end

local function safeWrite(fileName, content)
	if type(writefile) == "function" then
		pcall(function()
			writefile(fileName, tostring(content))
		end)
	end
end

local function parseBooleanConfig(fileName, defaultValue)
	local raw = safeRead(fileName)
	local cleaned = raw and string.lower(string.gsub(raw, "%s+", "")) or ""
	if cleaned == "false" or cleaned == "0" or cleaned == "off" then
		return false
	end
	if cleaned == "true" or cleaned == "1" or cleaned == "on" then
		return true
	end
	return defaultValue
end

local function detectLanguage()
	local localeCode = ""
	pcall(function()
		localeCode = string.lower(tostring(LocalPlayer.LocaleId or ""))
	end)
	return string.sub(localeCode, 1, 2) == "vi" and "vi" or "en"
end

local currentLang = (function()
	local raw = safeRead(LANG_CONFIG_FILE)
	local cleaned = raw and string.lower(string.gsub(raw, "%s+", "")) or ""
	if cleaned == "vi" or cleaned == "en" then
		return cleaned
	end
	return detectLanguage()
end)()

local rainbowHudEnabled = parseBooleanConfig(RAINBOW_HUD_CONFIG_FILE, true)
local topClockEnabled = parseBooleanConfig(TOP_CLOCK_CONFIG_FILE, true)
local glowEffectEnabled = parseBooleanConfig(GLOW_EFFECT_CONFIG_FILE, true)
local edgeSnapEnabled = parseBooleanConfig(EDGE_SNAP_CONFIG_FILE, true)

local function getThemeById(themeId)
	for _, item in ipairs(HUB_THEMES) do
		if item.id == themeId then
			return item
		end
	end
	return HUB_THEMES[1]
end

local currentThemeId = (function()
	local raw = safeRead(HUB_THEME_CONFIG_FILE)
	local cleaned = raw and string.gsub(raw, "%s+", "") or ""
	if cleaned ~= "" then
		return getThemeById(cleaned).id
	end
	return "rainbow"
end)()
local currentTheme = getThemeById(currentThemeId)

local favoriteItems = {}
local onlyShowFavorites = false

local function loadFavorites()
	local raw = safeRead(FAVORITES_CONFIG_FILE)
	if not raw or raw == "" then
		return
	end
	for entry in string.gmatch(raw, "[^\r\n]+") do
		local cleaned = string.match(entry, "^%s*(.-)%s*$")
		if cleaned and cleaned ~= "" then
			favoriteItems[cleaned] = true
		end
	end
end

local function saveFavorites()
	local list = {}
	for key, isFav in pairs(favoriteItems) do
		if isFav then
			table.insert(list, key)
		end
	end
	table.sort(list)
	safeWrite(FAVORITES_CONFIG_FILE, table.concat(list, "\n"))
end

loadFavorites()

local function tr(key)
	return (Locales[currentLang] and Locales[currentLang][key]) or Locales.en[key] or key
end

local function trFmt(key, ...)
	return string.format(tr(key), ...)
end

local langListeners = {}
local function onLangChanged(listener)
	table.insert(langListeners, listener)
	listener(currentLang)
end

local function setLang(newLang)
	if not Locales[newLang] then
		return
	end
	currentLang = newLang
	safeWrite(LANG_CONFIG_FILE, newLang)
	for _, listener in ipairs(langListeners) do
		pcall(listener, currentLang)
	end
end

local function getViewportSize()
	local camera = workspace.CurrentCamera
	if camera and camera.ViewportSize.X > 0 and camera.ViewportSize.Y > 0 then
		return camera.ViewportSize
	end
	return Vector2.new(1280, 720)
end

local function clampPositionToViewport(udim, itemWidth, itemHeight)
	local viewport = getViewportSize()
	local absX = udim.X.Scale * viewport.X + udim.X.Offset
	local absY = udim.Y.Scale * viewport.Y + udim.Y.Offset
	local maxX = math.max(SCREEN_EDGE_MARGIN, viewport.X - itemWidth - SCREEN_EDGE_MARGIN)
	local maxY = math.max(SCREEN_EDGE_MARGIN, viewport.Y - itemHeight - SCREEN_EDGE_MARGIN)
	local clampedX = math.clamp(math.floor(absX + 0.5), SCREEN_EDGE_MARGIN, maxX)
	local clampedY = math.clamp(math.floor(absY + 0.5), SCREEN_EDGE_MARGIN, maxY)
	return UDim2.fromOffset(clampedX, clampedY)
end

local function applyFloatPositionRules(udim, itemWidth, itemHeight)
	local clamped = clampPositionToViewport(udim, itemWidth, itemHeight)
	if not edgeSnapEnabled then
		return clamped
	end
	local viewport = getViewportSize()
	local centerX = clamped.X.Offset + (itemWidth * 0.5)
	local rightEdgeX = math.max(SCREEN_EDGE_MARGIN, viewport.X - itemWidth - SCREEN_EDGE_MARGIN)
	local targetX = (centerX < viewport.X * 0.5) and SCREEN_EDGE_MARGIN or rightEdgeX
	return UDim2.fromOffset(targetX, clamped.Y.Offset)
end

local function getDefaultFloatPosition()
	return applyFloatPositionRules(UDim2.new(1, -65, 0.5, -25), FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
end

local function saveFloatPosition(udim)
	local clamped = clampPositionToViewport(udim, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
	safeWrite(FLOAT_POS_CONFIG_FILE, string.format(
		"%.6f,%.2f,%.6f,%.2f",
		clamped.X.Scale,
		clamped.X.Offset,
		clamped.Y.Scale,
		clamped.Y.Offset
	))
end

local function loadFloatPosition()
	local raw = safeRead(FLOAT_POS_CONFIG_FILE)
	if raw then
		local xs, xo, ys, yo = string.match(
			raw,
			"^%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*$"
		)
		xs, xo, ys, yo = tonumber(xs), tonumber(xo), tonumber(ys), tonumber(yo)
		if xs and xo and ys and yo then
			return applyFloatPositionRules(UDim2.new(xs, xo, ys, yo), FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
		end
	end
	return getDefaultFloatPosition()
end

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

-- ==================== UI HELPERS & THEME STROKES ====================
local rainbowButtonStrokes = {}
local rainbowFrameStrokes = {}
local rainbowGlowImages = {}

local function addCorner(instance, radiusPx)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = instance
	return corner
end

local function addStroke(instance, color, thickness, strokeBucket)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1.2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	if strokeBucket then
		table.insert(strokeBucket, stroke)
	end
	return stroke
end

local function makeDraggable(handle, target, onDragEnd, clampDimensions)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPosition = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPosition = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and dragging then
					dragging = false
					if onDragEnd then
						onDragEnd(target.Position)
					end
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			local nextPosition = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
			if clampDimensions then
				nextPosition = clampPositionToViewport(nextPosition, clampDimensions.X, clampDimensions.Y)
			end
			target.Position = nextPosition
		end
	end)
end

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

-- ==================== MAIN GUI & MINI ERROR LOG ====================
local MainScreen = Instance.new("ScreenGui")
MainScreen.Name = "Doors-Mode-Hub"
MainScreen.ResetOnSpawn = false
MainScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainScreen.Parent = CoreGui

local MiniFrame = Instance.new("Frame")
MiniFrame.Name = "MiniErrorTab"
MiniFrame.Size = UDim2.fromOffset(300, 155)
MiniFrame.Position = UDim2.fromScale(0.5, 0.5)
MiniFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MiniFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
MiniFrame.BorderSizePixel = 0
MiniFrame.Visible = false
MiniFrame.ZIndex = 50
MiniFrame.Parent = MainScreen
addCorner(MiniFrame, 8)
addStroke(MiniFrame, Color3.fromRGB(235, 80, 110), 1.2)

local MiniHeader = Instance.new("Frame")
MiniHeader.Size = UDim2.new(1, 0, 0, 28)
MiniHeader.BackgroundColor3 = Color3.fromRGB(30, 24, 36)
MiniHeader.BorderSizePixel = 0
MiniHeader.ZIndex = 51
MiniHeader.Parent = MiniFrame
addCorner(MiniHeader, 8)
makeDraggable(MiniHeader, MiniFrame, nil, Vector2.new(300, 155))

local MiniTitle = Instance.new("TextLabel")
MiniTitle.Size = UDim2.new(1, -85, 1, 0)
MiniTitle.Position = UDim2.new(0, 10, 0, 0)
MiniTitle.BackgroundTransparency = 1
MiniTitle.Font = Enum.Font.GothamBold
MiniTitle.TextColor3 = Color3.fromRGB(255, 120, 140)
MiniTitle.TextSize = 12
MiniTitle.TextXAlignment = Enum.TextXAlignment.Left
MiniTitle.ZIndex = 52
MiniTitle.Parent = MiniHeader

local function makeHeaderButton(text, xOffset, bgColor, textColor)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(text == "X" and 20 or 42, 20)
	button.Position = UDim2.new(1, xOffset, 0.5, -10)
	button.BackgroundColor3 = bgColor
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextColor3 = textColor
	button.TextSize = 11
	button.ZIndex = 52
	button.Parent = MiniHeader
	addCorner(button, 5)
	addStroke(button, Color3.fromRGB(150, 64, 214), 1, rainbowButtonStrokes)
	return button
end

local ClearBtn = makeHeaderButton("", -72, Color3.fromRGB(45, 35, 55), Color3.fromRGB(230, 230, 240))
local CloseMiniBtn = makeHeaderButton("X", -25, Color3.fromRGB(235, 80, 110), Color3.fromRGB(255, 255, 255))

local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -12, 1, -34)
LogScroll.Position = UDim2.new(0, 6, 0, 31)
LogScroll.BackgroundTransparency = 1
LogScroll.BorderSizePixel = 0
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.ScrollBarThickness = 2
LogScroll.ZIndex = 51
LogScroll.Parent = MiniFrame

local LogLayout = Instance.new("UIListLayout")
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Padding = UDim.new(0, 4)
LogLayout.Parent = LogScroll

local refreshMiniLogToggleVisual

local function pushMiniError(message)
	MiniFrame.Visible = true
	if refreshMiniLogToggleVisual then
		refreshMiniLogToggleVisual()
	end

	local item = Instance.new("TextLabel")
	item.Size = UDim2.new(1, -4, 0, 0)
	item.AutomaticSize = Enum.AutomaticSize.Y
	item.BackgroundColor3 = Color3.fromRGB(32, 26, 36)
	item.Font = Enum.Font.Gotham
	item.Text = "• " .. tostring(message)
	item.TextColor3 = Color3.fromRGB(255, 190, 200)
	item.TextSize = 11
	item.TextWrapped = true
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.ZIndex = 52
	item.Parent = LogScroll
	addCorner(item, 4)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = item
end

ClearBtn.MouseButton1Click:Connect(function()
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
end)

CloseMiniBtn.MouseButton1Click:Connect(function()
	MiniFrame.Visible = false
	if refreshMiniLogToggleVisual then
		refreshMiniLogToggleVisual()
	end
end)

onLangChanged(function()
	MiniTitle.Text = tr("mini_title")
	ClearBtn.Text = tr("mini_clear")
end)

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(0.6)

-- ==================== SESSION CACHE, SAFE LOADER & LOOP GUARDS ====================
local sessionScriptCache = {}

local function looksLikeHtmlPage(rawText)
	local trimmed = string.lower(string.match(rawText, "^%s*(.-)%s*$") or "")
	if trimmed == "" then
		return true
	end
	if string.sub(trimmed, 1, 9) == "<!doctype"
		or string.sub(trimmed, 1, 5) == "<html"
		or string.sub(trimmed, 1, 5) == "<head"
		or string.sub(trimmed, 1, 5) == "<body"
	then
		return true
	end
	if string.find(trimmed, "<html", 1, true) and string.find(trimmed, "404", 1, true) then
		return true
	end
	return false
end

local function safeLoadUrl(url, label, nocache, customErrKey)
	local displayName = label or url
	local body = sessionScriptCache[url]
	local fromCache = body ~= nil

	if not fromCache then
		local okFetch, fetched = pcall(function()
			return game:HttpGet(url, nocache == true)
		end)

		if not okFetch then
			pushMiniError(trFmt(customErrKey or "err_run_script", displayName, "HttpGet failed: " .. tostring(fetched)))
			return false
		end

		if type(fetched) ~= "string" or string.match(fetched, "^%s*$") then
			pushMiniError(trFmt(customErrKey or "err_run_script", displayName, "Empty response from URL"))
			return false
		end

		if looksLikeHtmlPage(fetched) then
			pushMiniError(trFmt(customErrKey or "err_run_script", displayName, "Received HTML/404 page instead of Lua script"))
			return false
		end

		body = fetched
		sessionScriptCache[url] = body
	end

	local chunk, compileErr = loadstring(body)
	if type(chunk) ~= "function" then
		if fromCache then
			sessionScriptCache[url] = nil
		end
		pushMiniError(trFmt(customErrKey or "err_run_script", displayName, "Compile error: " .. tostring(compileErr)))
		return false
	end

	local okRun, runErr = pcall(chunk)
	if not okRun then
		if fromCache then
			sessionScriptCache[url] = nil
		end
		pushMiniError(trFmt(customErrKey or "err_run_script", displayName, tostring(runErr)))
		return false
	end

	return true
end

local busyActions = {}

local function runOnceBusy(key, fn)
	if busyActions[key] then
		return
	end
	busyActions[key] = true
	task.spawn(function()
		local ok, err = pcall(fn)
		busyActions[key] = nil
		if not ok then
			pushMiniError(trFmt("err_run_script", key, tostring(err)))
		end
	end)
end

local activeModeTokens = {}

local function nextModeToken(modeKey)
	local token = (activeModeTokens[modeKey] or 0) + 1
	activeModeTokens[modeKey] = token
	return token
end

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

-- ==================== MAIN FRAME & TOP BAR ====================
local normalFrameSize = UDim2.fromOffset(600, 340)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(0, 0)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = currentTheme.panelBg
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.ClipsDescendants = true
MainFrame.Parent = MainScreen
addCorner(MainFrame, 10)
addStroke(MainFrame, currentTheme.primary, 1.8, rainbowFrameStrokes)

local GlowFrame = Instance.new("ImageLabel")
GlowFrame.Name = "GlowEffect"
GlowFrame.BackgroundTransparency = 1
GlowFrame.Size = UDim2.new(1, 30, 1, 30)
GlowFrame.Position = UDim2.new(0, -15, 0, -15)
GlowFrame.ZIndex = MainFrame.ZIndex - 1
GlowFrame.Image = "rbxassetid://6014261993"
GlowFrame.ImageColor3 = currentTheme.primary
GlowFrame.ImageTransparency = 0.35
GlowFrame.ScaleType = Enum.ScaleType.Slice
GlowFrame.SliceCenter = Rect.new(49, 49, 450, 450)
GlowFrame.Visible = glowEffectEnabled
GlowFrame.Parent = MainFrame
addCorner(GlowFrame, 14)
addStroke(GlowFrame, currentTheme.primary, 1.5, rainbowFrameStrokes)
table.insert(rainbowGlowImages, GlowFrame)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame
makeDraggable(TopBar, MainFrame)

local HubHeaderIcon = Instance.new("ImageLabel")
HubHeaderIcon.Name = "HubHeaderIcon"
HubHeaderIcon.Size = UDim2.fromOffset(24, 24)
HubHeaderIcon.Position = UDim2.new(0, 12, 0.5, -12)
HubHeaderIcon.BackgroundColor3 = Color3.fromRGB(35, 30, 48)
HubHeaderIcon.Image = makeRbxThumb(HEADER_ICON_ID, HEADER_THUMB_SIZE)
HubHeaderIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
HubHeaderIcon.ScaleType = Enum.ScaleType.Crop
HubHeaderIcon.Parent = TopBar
addCorner(HubHeaderIcon, 12)
addStroke(HubHeaderIcon, currentTheme.primary, 1.2, rainbowButtonStrokes)

task.spawn(function()
	pcall(function()
		ContentProvider:PreloadAsync({ HubHeaderIcon })
	end)
	task.wait(1.5)
	if HubHeaderIcon and HubHeaderIcon.Parent and not HubHeaderIcon.IsLoaded then
		HubHeaderIcon.Image = makeRbxThumb(HEADER_ICON_FALLBACK_ID, HEADER_THUMB_SIZE)
		pcall(function()
			ContentProvider:PreloadAsync({ HubHeaderIcon })
		end)
	end
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -304, 1, 0)
TitleLabel.Position = UDim2.new(0, 42, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "🚪 <font color='#9640d6'>Doors-Mode-Hub</font>"
TitleLabel.RichText = true
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local FavFilterBtn = Instance.new("TextButton")
FavFilterBtn.Name = "FavoriteFilterButton"
FavFilterBtn.Size = UDim2.fromOffset(82, 26)
FavFilterBtn.Position = UDim2.new(1, -258, 0.5, -13)
FavFilterBtn.BackgroundColor3 = currentTheme.accentBg
FavFilterBtn.AutoButtonColor = false
FavFilterBtn.Font = Enum.Font.GothamBold
FavFilterBtn.TextColor3 = Color3.fromRGB(255, 225, 120)
FavFilterBtn.TextSize = 11
FavFilterBtn.Parent = TopBar
addCorner(FavFilterBtn, 6)
addStroke(FavFilterBtn, currentTheme.primary, 1.2, rainbowButtonStrokes)

local HubDateLabel = Instance.new("TextLabel")
HubDateLabel.Name = "HubDateLabel"
HubDateLabel.Size = UDim2.fromOffset(84, 26)
HubDateLabel.Position = UDim2.new(1, -170, 0.5, -13)
HubDateLabel.BackgroundColor3 = Color3.fromRGB(28, 22, 40)
HubDateLabel.Font = Enum.Font.GothamBold
HubDateLabel.TextColor3 = Color3.fromRGB(235, 230, 250)
HubDateLabel.TextSize = 11
HubDateLabel.Parent = TopBar
addCorner(HubDateLabel, 6)
addStroke(HubDateLabel, currentTheme.primary, 1.1, rainbowButtonStrokes)

local function formatHubDateByLang()
	if currentLang == "vi" then
		return os.date("%d/%m/%Y")
	end
	return os.date("%m/%d/%Y")
end

local function refreshHubDateLabel()
	if HubDateLabel and HubDateLabel.Parent then
		HubDateLabel.Text = "📅 " .. formatHubDateByLang()
	end
end

local LangBtn = Instance.new("TextButton")
LangBtn.Name = "LangButton"
LangBtn.Size = UDim2.fromOffset(64, 26)
LangBtn.Position = UDim2.new(1, -78, 0.5, -13)
LangBtn.BackgroundColor3 = currentTheme.accentBg
LangBtn.AutoButtonColor = false
LangBtn.Font = Enum.Font.GothamBold
LangBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
LangBtn.TextSize = 12
LangBtn.Parent = TopBar
addCorner(LangBtn, 6)
addStroke(LangBtn, currentTheme.primary, 1.2, rainbowButtonStrokes)

onLangChanged(function()
	LangBtn.Text = "🌐 " .. tr("lang_btn")
	refreshHubDateLabel()
end)

LangBtn.MouseButton1Click:Connect(function()
	setLang(currentLang == "vi" and "en" or "vi")
end)

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

-- ==================== SIDEBAR, SEARCH, CLOSE (x) & TABS ====================
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 165, 1, -50)
Sidebar.Position = UDim2.new(0, 10, 0, 45)
Sidebar.BackgroundTransparency = 1
Sidebar.BorderSizePixel = 0
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ScrollBarThickness = 0
Sidebar.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.Parent = Sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingLeft = UDim.new(0, 2)
sidePad.PaddingTop = UDim.new(0, 2)
sidePad.PaddingBottom = UDim.new(0, 4)
sidePad.Parent = Sidebar

local ContainerHolder = Instance.new("Frame")
ContainerHolder.Size = UDim2.new(1, -190, 1, -50)
ContainerHolder.Position = UDim2.new(0, 180, 0, 45)
ContainerHolder.BackgroundTransparency = 1
ContainerHolder.Parent = MainFrame

local TabHeaderBar = Instance.new("Frame")
TabHeaderBar.Name = "TabControlsBar"
TabHeaderBar.Size = UDim2.new(1, 0, 0, 26)
TabHeaderBar.BackgroundTransparency = 1
TabHeaderBar.ZIndex = 10
TabHeaderBar.Parent = ContainerHolder

local ctrlLayout = Instance.new("UIListLayout")
ctrlLayout.FillDirection = Enum.FillDirection.Horizontal
ctrlLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ctrlLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ctrlLayout.SortOrder = Enum.SortOrder.LayoutOrder
ctrlLayout.Padding = UDim.new(0, 8)
ctrlLayout.Parent = TabHeaderBar

local SearchContainer = Instance.new("Frame")
SearchContainer.Name = "SearchContainer"
SearchContainer.LayoutOrder = 0
SearchContainer.Size = UDim2.new(1, -36, 0, 24)
SearchContainer.BackgroundColor3 = Color3.fromRGB(26, 22, 34)
SearchContainer.BorderSizePixel = 0
SearchContainer.ZIndex = 11
SearchContainer.Parent = TabHeaderBar
addCorner(SearchContainer, 6)
addStroke(SearchContainer, currentTheme.primary, 1.1, rainbowButtonStrokes)

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(1, -26, 1, 0)
SearchBox.Position = UDim2.new(0, 8, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.ClearTextOnFocus = false
SearchBox.Font = Enum.Font.Gotham
SearchBox.PlaceholderColor3 = Color3.fromRGB(140, 145, 165)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(245, 245, 250)
SearchBox.TextSize = 11
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ZIndex = 12
SearchBox.Parent = SearchContainer

local ClearSearchBtn = Instance.new("TextButton")
ClearSearchBtn.Name = "ClearSearchBtn"
ClearSearchBtn.Size = UDim2.fromOffset(18, 18)
ClearSearchBtn.Position = UDim2.new(1, -21, 0.5, -9)
ClearSearchBtn.BackgroundColor3 = Color3.fromRGB(45, 36, 60)
ClearSearchBtn.AutoButtonColor = false
ClearSearchBtn.Font = Enum.Font.GothamBold
ClearSearchBtn.Text = "✕"
ClearSearchBtn.TextColor3 = Color3.fromRGB(220, 210, 240)
ClearSearchBtn.TextSize = 10
ClearSearchBtn.Visible = false
ClearSearchBtn.ZIndex = 12
ClearSearchBtn.Parent = SearchContainer
addCorner(ClearSearchBtn, 5)

onLangChanged(function()
	SearchBox.PlaceholderText = tr("search_placeholder")
end)

local TabBodyHolder = Instance.new("Frame")
TabBodyHolder.Name = "TabBodyHolder"
TabBodyHolder.Size = UDim2.new(1, 0, 1, -32)
TabBodyHolder.Position = UDim2.new(0, 0, 0, 32)
TabBodyHolder.BackgroundTransparency = 1
TabBodyHolder.Parent = ContainerHolder

local CloseXBtn = Instance.new("TextButton")
CloseXBtn.Name = "Control_x"
CloseXBtn.LayoutOrder = 1
CloseXBtn.Size = UDim2.fromOffset(24, 24)
CloseXBtn.BackgroundColor3 = Color3.fromRGB(32, 26, 44)
CloseXBtn.AutoButtonColor = false
CloseXBtn.Font = Enum.Font.GothamBold
CloseXBtn.Text = "x"
CloseXBtn.TextColor3 = Color3.fromRGB(245, 90, 120)
CloseXBtn.TextSize = 14
CloseXBtn.ZIndex = 11
CloseXBtn.Parent = TabHeaderBar
addCorner(CloseXBtn, 6)
addStroke(CloseXBtn, currentTheme.primary, 1.2, rainbowButtonStrokes)

-- Delete confirmation mini tab
local ConfirmMiniTab = Instance.new("Frame")
ConfirmMiniTab.Name = "DeleteConfirmMiniTab"
ConfirmMiniTab.Size = UDim2.fromOffset(270, 125)
ConfirmMiniTab.Position = UDim2.fromScale(0.5, 0.5)
ConfirmMiniTab.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmMiniTab.BackgroundColor3 = Color3.fromRGB(22, 18, 28)
ConfirmMiniTab.BorderSizePixel = 0
ConfirmMiniTab.Visible = false
ConfirmMiniTab.ZIndex = 100
ConfirmMiniTab.Parent = MainScreen
addCorner(ConfirmMiniTab, 10)
addStroke(ConfirmMiniTab, currentTheme.primary, 1.6, rainbowFrameStrokes)

local ConfirmTitle = Instance.new("TextLabel")
ConfirmTitle.Size = UDim2.new(1, -20, 0, 26)
ConfirmTitle.Position = UDim2.new(0, 10, 0, 8)
ConfirmTitle.BackgroundTransparency = 1
ConfirmTitle.Font = Enum.Font.GothamBold
ConfirmTitle.TextColor3 = Color3.fromRGB(255, 120, 145)
ConfirmTitle.TextSize = 13
ConfirmTitle.TextXAlignment = Enum.TextXAlignment.Left
ConfirmTitle.ZIndex = 101
ConfirmTitle.Parent = ConfirmMiniTab

local ConfirmMsg = Instance.new("TextLabel")
ConfirmMsg.Size = UDim2.new(1, -20, 0, 36)
ConfirmMsg.Position = UDim2.new(0, 10, 0, 36)
ConfirmMsg.BackgroundTransparency = 1
ConfirmMsg.Font = Enum.Font.Gotham
ConfirmMsg.TextColor3 = Color3.fromRGB(225, 225, 235)
ConfirmMsg.TextSize = 12
ConfirmMsg.TextWrapped = true
ConfirmMsg.TextXAlignment = Enum.TextXAlignment.Left
ConfirmMsg.ZIndex = 101
ConfirmMsg.Parent = ConfirmMiniTab

local function makeConfirmButton(xScale, xOffset, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.5, -14, 0, 30)
	btn.Position = UDim2.new(xScale, xOffset, 1, -40)
	btn.BackgroundColor3 = bgColor
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 12
	btn.ZIndex = 101
	btn.Parent = ConfirmMiniTab
	addCorner(btn, 7)
	addStroke(btn, currentTheme.primary, 1.2, rainbowButtonStrokes)
	return btn
end

local YesDeleteBtn = makeConfirmButton(0, 10, Color3.fromRGB(220, 65, 95))
local NoCancelBtn = makeConfirmButton(0.5, 4, Color3.fromRGB(45, 38, 58))

onLangChanged(function()
	ConfirmTitle.Text = tr("confirm_title")
	ConfirmMsg.Text = tr("confirm_msg")
	YesDeleteBtn.Text = tr("confirm_yes")
	NoCancelBtn.Text = tr("confirm_no")
end)

CloseXBtn.MouseButton1Click:Connect(function()
	ConfirmMiniTab.Visible = true
end)

NoCancelBtn.MouseButton1Click:Connect(function()
	ConfirmMiniTab.Visible = false
end)

YesDeleteBtn.MouseButton1Click:Connect(cleanupExistingGuis)

-- Execute confirmation mini tab (Confirm / Hủy or Cancel)
local ExecConfirmMiniTab = Instance.new("Frame")
ExecConfirmMiniTab.Name = "ExecuteConfirmMiniTab"
ExecConfirmMiniTab.Size = UDim2.fromOffset(300, 138)
ExecConfirmMiniTab.Position = UDim2.fromScale(0.5, 0.5)
ExecConfirmMiniTab.AnchorPoint = Vector2.new(0.5, 0.5)
ExecConfirmMiniTab.BackgroundColor3 = Color3.fromRGB(22, 18, 28)
ExecConfirmMiniTab.BorderSizePixel = 0
ExecConfirmMiniTab.Visible = false
ExecConfirmMiniTab.ZIndex = 105
ExecConfirmMiniTab.Parent = MainScreen
addCorner(ExecConfirmMiniTab, 10)
addStroke(ExecConfirmMiniTab, currentTheme.primary, 1.6, rainbowFrameStrokes)

local ExecConfirmTitle = Instance.new("TextLabel")
ExecConfirmTitle.Size = UDim2.new(1, -20, 0, 26)
ExecConfirmTitle.Position = UDim2.new(0, 10, 0, 8)
ExecConfirmTitle.BackgroundTransparency = 1
ExecConfirmTitle.Font = Enum.Font.GothamBold
ExecConfirmTitle.TextColor3 = Color3.fromRGB(255, 200, 95)
ExecConfirmTitle.TextSize = 13
ExecConfirmTitle.TextXAlignment = Enum.TextXAlignment.Left
ExecConfirmTitle.ZIndex = 106
ExecConfirmTitle.Parent = ExecConfirmMiniTab

local ExecConfirmMsg = Instance.new("TextLabel")
ExecConfirmMsg.Size = UDim2.new(1, -20, 0, 46)
ExecConfirmMsg.Position = UDim2.new(0, 10, 0, 34)
ExecConfirmMsg.BackgroundTransparency = 1
ExecConfirmMsg.Font = Enum.Font.Gotham
ExecConfirmMsg.TextColor3 = Color3.fromRGB(230, 230, 240)
ExecConfirmMsg.TextSize = 12
ExecConfirmMsg.TextWrapped = true
ExecConfirmMsg.TextXAlignment = Enum.TextXAlignment.Left
ExecConfirmMsg.ZIndex = 106
ExecConfirmMsg.Parent = ExecConfirmMiniTab

local function makeExecConfirmButton(xScale, xOffset, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.5, -14, 0, 30)
	btn.Position = UDim2.new(xScale, xOffset, 1, -40)
	btn.BackgroundColor3 = bgColor
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 12
	btn.ZIndex = 106
	btn.Parent = ExecConfirmMiniTab
	addCorner(btn, 7)
	addStroke(btn, currentTheme.primary, 1.2, rainbowButtonStrokes)
	return btn
end

local ExecOkBtn = makeExecConfirmButton(0, 10, Color3.fromRGB(70, 155, 95))
local ExecCancelBtn = makeExecConfirmButton(0.5, 4, Color3.fromRGB(52, 42, 66))

local pendingScriptName = ""
local pendingScriptCallback = nil

local function refreshExecConfirmTexts()
	ExecConfirmTitle.Text = tr("exec_confirm_title")
	ExecConfirmMsg.Text = trFmt("exec_confirm_msg", pendingScriptName ~= "" and pendingScriptName or "Script")
	ExecOkBtn.Text = tr("exec_confirm_ok")
	ExecCancelBtn.Text = tr("exec_confirm_cancel")
end

onLangChanged(refreshExecConfirmTexts)

local function promptExecuteScript(scriptName, callback)
	pendingScriptName = tostring(scriptName or "Script")
	pendingScriptCallback = callback
	refreshExecConfirmTexts()
	ExecConfirmMiniTab.Visible = true
end

ExecCancelBtn.MouseButton1Click:Connect(function()
	pendingScriptName = ""
	pendingScriptCallback = nil
	ExecConfirmMiniTab.Visible = false
end)

ExecOkBtn.MouseButton1Click:Connect(function()
	local cb = pendingScriptCallback
	local name = pendingScriptName
	pendingScriptName = ""
	pendingScriptCallback = nil
	ExecConfirmMiniTab.Visible = false

	if type(cb) == "function" then
		local ok, err = pcall(cb)
		if not ok then
			pushMiniError(trFmt("err_run_script", name, tostring(err)))
		end
	end
end)

local tabs = {}
local currentTab = nil

local searchableTabs = {
	tab_doors = true,
	tab_discord = true,
	tab_unknown = true,
	tab_rebound = true,
	tab_extra = true
}

local tabOrder = {
	"tab_doors",
	"tab_discord",
	"tab_unknown",
	"tab_rebound",
	"tab_extra",
	"tab_misc",
	"tab_settings"
}

local function selectTab(tabKey)
	local target = tabs[tabKey]
	if not target then
		return
	end
	for k, t in pairs(tabs) do
		t.content.Visible = false
		TweenService:Create(t.button, TweenInfo.new(0.2), {
			BackgroundColor3 = (k == tabKey) and currentTheme.accentBg or Color3.fromRGB(24, 24, 30),
			TextColor3 = (k == tabKey) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 155, 170)
		}):Play()
		TweenService:Create(t.stroke, TweenInfo.new(0.2), { Transparency = (k == tabKey) and 0 or 0.55 }):Play()
	end
	target.content.Visible = true
	currentTab = tabKey
end

local function applySearchFilter(allowAutoJump)
	local rawQuery = SearchBox.Text or ""
	local query = string.lower(string.match(rawQuery, "^%s*(.-)%s*$") or "")
	ClearSearchBtn.Visible = (rawQuery ~= "")

	local isSearchableCurrent = currentTab and searchableTabs[currentTab] == true
	SearchContainer.Visible = isSearchableCurrent

	local firstMatchedTab = nil
	local currentTabMatchCount = 0

	for _, tabKey in ipairs(tabOrder) do
		local tabEntry = tabs[tabKey]
		if tabEntry then
			if searchableTabs[tabKey] then
				local matchCount = 0
				for _, child in ipairs(tabEntry.content:GetChildren()) do
					if child:IsA("TextButton") then
						local modeName = tostring(child:GetAttribute("ModeName") or child.Text or "")
						local matchesQuery = (query == "") or (string.find(string.lower(modeName), query, 1, true) ~= nil)
						local matchesFav = (not onlyShowFavorites) or (favoriteItems[modeName] == true)
						local matched = matchesQuery and matchesFav
						child.Visible = matched
						if matched then
							matchCount += 1
						end
					end
				end

				if query == "" and not onlyShowFavorites then
					tabEntry.button.Text = tr(tabKey)
				else
					tabEntry.button.Text = string.format("%s (%d)", tr(tabKey), matchCount)
					if matchCount > 0 and not firstMatchedTab then
						firstMatchedTab = tabKey
					end
					if tabKey == currentTab then
						currentTabMatchCount = matchCount
					end
				end
			else
				tabEntry.button.Text = tr(tabKey)
			end
		end
	end

	if allowAutoJump ~= false and (query ~= "" or onlyShowFavorites) and isSearchableCurrent and currentTabMatchCount == 0 and firstMatchedTab then
		selectTab(firstMatchedTab)
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	applySearchFilter(true)
end)

ClearSearchBtn.MouseButton1Click:Connect(function()
	SearchBox.Text = ""
end)

local function refreshFavFilterButton()
	FavFilterBtn.Text = onlyShowFavorites and tr("fav_only_active") or tr("fav_btn")
	FavFilterBtn.BackgroundColor3 = onlyShowFavorites and Color3.fromRGB(115, 78, 20) or currentTheme.accentBg
end

FavFilterBtn.MouseButton1Click:Connect(function()
	onlyShowFavorites = not onlyShowFavorites
	refreshFavFilterButton()
	applySearchFilter(true)
end)

onLangChanged(function()
	refreshFavFilterButton()
	applySearchFilter(false)
end)

local function createTab(tabKey)
	local TabContent = Instance.new("ScrollingFrame")
	TabContent.Name = tr(tabKey) .. "Content"
	TabContent.Size = UDim2.fromScale(1, 1)
	TabContent.BackgroundTransparency = 1
	TabContent.BorderSizePixel = 0
	TabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabContent.ScrollBarThickness = 3
	TabContent.Visible = false
	TabContent.Parent = TabBodyHolder

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = TabContent

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 4)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = TabContent

	local TabBtn = Instance.new("TextButton")
	TabBtn.Size = UDim2.new(1, -4, 0, 34)
	TabBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
	TabBtn.AutoButtonColor = false
	TabBtn.Font = Enum.Font.GothamMedium
	TabBtn.Text = tr(tabKey)
	TabBtn.TextColor3 = Color3.fromRGB(150, 155, 170)
	TabBtn.TextSize = 12
	TabBtn.TextWrapped = true
	TabBtn.Parent = Sidebar
	addCorner(TabBtn, 8)

	local tabStroke = addStroke(TabBtn, currentTheme.primary, 1.3, rainbowButtonStrokes)
	tabStroke.Transparency = 0.55

	if searchableTabs[tabKey] then
		TabContent.ChildAdded:Connect(function(child)
			if child:IsA("TextButton") then
				child.BackgroundColor3 = currentTheme.btnBg
				applySearchFilter(false)
			end
		end)
	end

	TabBtn.MouseButton1Click:Connect(function()
		selectTab(tabKey)
		applySearchFilter(false)
	end)

	tabs[tabKey] = { button = TabBtn, content = TabContent, stroke = tabStroke }

	if not currentTab then
		selectTab(tabKey)
	end

	applySearchFilter(false)
	return TabContent
end

local function createButton(targetTab, text, callback)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 36)
	Btn.BackgroundColor3 = currentTheme.btnBg
	Btn.Font = Enum.Font.GothamBold
	Btn.Text = text
	Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	Btn.TextSize = 13
	Btn.TextXAlignment = Enum.TextXAlignment.Left
	Btn.Parent = targetTab
	Btn:SetAttribute("ModeName", text)
	addCorner(Btn, 8)
	addStroke(Btn, currentTheme.primary, 1.3, rainbowButtonStrokes)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.Parent = Btn

	local StarBtn = Instance.new("TextButton")
	StarBtn.Name = "StarToggle"
	StarBtn.Size = UDim2.fromOffset(26, 26)
	StarBtn.Position = UDim2.new(1, -32, 0.5, -13)
	StarBtn.BackgroundColor3 = Color3.fromRGB(24, 18, 36)
	StarBtn.AutoButtonColor = false
	StarBtn.Font = Enum.Font.GothamBold
	StarBtn.TextSize = 14
	StarBtn.ZIndex = Btn.ZIndex + 1
	StarBtn.Parent = Btn
	addCorner(StarBtn, 6)

	local function syncStar()
		local isFav = favoriteItems[text] == true
		StarBtn.Text = isFav and "★" or "☆"
		StarBtn.TextColor3 = isFav and Color3.fromRGB(255, 215, 65) or Color3.fromRGB(165, 165, 185)
	end

	syncStar()

	StarBtn.MouseButton1Click:Connect(function()
		if favoriteItems[text] then
			favoriteItems[text] = nil
		else
			favoriteItems[text] = true
		end
		saveFavorites()
		syncStar()
		applySearchFilter(false)
	end)

	Btn.MouseButton1Click:Connect(function()
		promptExecuteScript(text, callback)
	end)
end

local function createUrlButton(targetTab, labelText, url, nocache)
	createButton(targetTab, labelText, function()
		safeLoadUrl(url, labelText, nocache)
	end)
end

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(0.6)

-- ==================== TAB 1: VOORPR0DISCORD SERVERSCRIPT ====================
local DoorsModeTab = createTab("tab_doors")

createUrlButton(DoorsModeTab, "Hardcore Reignited", "https://raw.githubusercontent.com/Outernal/Doors/refs/heads/main/Hardcore-Reignited-Recreated", false)
createUrlButton(DoorsModeTab, "Doors Mode Script Hub", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/GUESTLY-DOORS-MODE-HUB", false)
createUrlButton(DoorsModeTab, "Voidness Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Voidness-Mode-Made-By-Guestly-Vuivuiviu2-And-Voorpr0", true)
createUrlButton(DoorsModeTab, "Fragmented Mode", "https://raw.githubusercontent.com/kethuacuoc190/fragemented/refs/heads/main/fullscript", false)
createUrlButton(DoorsModeTab, "Mayhem mode", "https://raw.githubusercontent.com/localplayerr/Doors-stuff/refs/heads/main/Mayhem%20mode%20recreate/Code", false)
createUrlButton(DoorsModeTab, "Cataclysmic mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Cataclysmic-Mode-Made-by-Guestly-and-Vuivuiviu4", true)
createUrlButton(DoorsModeTab, "Dreamcore mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Dreamcore-Mode-Made-by-Guestly-and-Voorpr0", true)
createUrlButton(DoorsModeTab, "Impossible mode Re-Degenerate", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Dreamcore-Mode-Made-by-Guestly-and-Voorpr0", true)
createUrlButton(DoorsModeTab, "Ambush Mode", "https://pastefy.app/kuLssvSU/raw", false)
createUrlButton(DoorsModeTab, "Fog mode", "https://raw.githubusercontent.com/Ganyu06112/Fog-Mode/refs/heads/main/Fog-Mode.lua", false)
createUrlButton(DoorsModeTab, "Arctic mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Arctic-Mode-(Beta)-By-Guestly-And-Vuivuiviu2", false)
createUrlButton(DoorsModeTab, "Bissastant mode", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Bissastant-Mode", false)

createButton(DoorsModeTab, "Degenerate mode", function()
	runOnceBusy("Degenerate mode", function()
		safeLoadUrl(
			"https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Degenerate-Mode-Made-By-Guestly",
			"Degenerate mode",
			true,
			"err_normal_mode"
		)
		task.wait(0.2)
		safeLoadUrl(
			"https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Degenerate-Mode-Reposted",
			"Degenerate mode",
			false,
			"err_reposted_mode"
		)
	end)
end)

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

-- ==================== TAB 2: SCRIPT I FOUND IN DISCORD ====================
local DiscordTab = createTab("tab_discord")

createUrlButton(DiscordTab, "God is here", "https://pastefy.app/lAn7TCVE/raw", false)
createUrlButton(DiscordTab, "Meme Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/meme-mode-m-p/refs/heads/main/Meme-mode-ma-hoa", true)
createUrlButton(DiscordTab, "Hardcore Mode Legacy", "https://raw.githubusercontent.com/NTTTTTTTT/upload/refs/heads/main/content/4937605c2f674748b008d2fced112c3b_obf.lua", true)
createUrlButton(DiscordTab, "Confusion mode", "https://raw.githubusercontent.com/UnknownRetrunz23/Question-mode-new/refs/heads/main/Yes%20this%20is%20my%20mode", false)
createUrlButton(DiscordTab, "Rocket Launcher", "https://raw.githubusercontent.com/persopoiu/scripts/refs/heads/main/RocketLauncher/script.lua", false)
createUrlButton(DiscordTab, "Trail Maniac Mode", "https://raw.githubusercontent.com/gonzalezmarrufoalexandersasuke-commits/Trail-Maniac-Mode/refs/heads/main/Maniac%20Mode", false)
createUrlButton(DiscordTab, "Moon Jug", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/MoonJug", false)
createUrlButton(DiscordTab, "Spiral Jug", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Spiral-Jug", false)
createUrlButton(DiscordTab, "Viridis Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Viridis-Rift", false)
createUrlButton(DiscordTab, "Mischievous Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Mischievous-Rift", false)
createUrlButton(DiscordTab, "Glitch Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Glitch-Rift", false)
createUrlButton(DiscordTab, "Viridislight Jug", "https://raw.githubusercontent.com/Not-Guestly/Scripts/refs/heads/main/Viridislight-Jug", false)
createUrlButton(DiscordTab, "Viridislight Bottle", "https://raw.githubusercontent.com/Not-Guestly/Scripts/refs/heads/main/Viridislight-Bottle", false)
createUrlButton(DiscordTab, "ChuBeTeLiet Mode", "https://raw.githubusercontent.com/NTTTTTTTT/upload/refs/heads/main/content/23043260e1ef4fd9978fab5b422273c3_obf.lua", true)
createUrlButton(DiscordTab, "Mega Hard Mode", "https://pastefy.app/jGU3jxSe/raw", false)
createUrlButton(DiscordTab, "Madness Mode(Beta)", "https://pastefy.app/9jWIjfE6/raw", false)
createUrlButton(DiscordTab, "Madness Mode v1.1", "https://pastefy.app/tD7aBKLf/raw", false)
createUrlButton(DiscordTab, "Madness Mode v1.2", "https://pastefy.app/VOny4364/raw", false)
createUrlButton(DiscordTab, "Threat Mode", "https://pastefy.app/HLvpvnAO/raw", false)
createUrlButton(DiscordTab, "Schizophrenia Mode", "https://raw.githubusercontent.com/tranthienhao872-ship-it/Schizophrenia-mode/refs/heads/main/Schizophrenia%20mode", false)
createUrlButton(DiscordTab, "Zombie Mode", "https://raw.githubusercontent.com/GrampyMods/ZombieMode/refs/heads/main/mode", false)
createUrlButton(DiscordTab, "Hard Mode", "https://pastefy.app/kLRWKtZN/raw", false)
createUrlButton(DiscordTab, "Maxwell Tool", "https://raw.githubusercontent.com/CastiSeek/Maxwell-the-cat-script/refs/heads/main/main.lua", false)
createUrlButton(DiscordTab, "Glitched Scanner", "https://raw.githubusercontent.com/Agadigas/Doors/refs/heads/main/Glitched%20Scanner%20by%20Custom%20Doors", false)
createUrlButton(DiscordTab, "Magic Runner", "https://raw.githubusercontent.com/skkenrgjt/HAHAHAH/refs/heads/main/MagicRunner", false)
createUrlButton(DiscordTab, "Purple Shake Light", "https://raw.githubusercontent.com/thelostw3r/Scripts/refs/heads/main/PurpleFlashlight.lua", false)
createUrlButton(DiscordTab, "Golden Shake Light", "https://raw.githubusercontent.com/aadyian9000/the-thing/main/GoldenGummyFlashlight.lua", true)
createUrlButton(DiscordTab, "Coffee Script", "https://pastefy.app/d61ZlCc1/raw", false)
createUrlButton(DiscordTab, "Guilding Light Candle", "https://raw.githubusercontent.com/Junbbinopro/Guiding-light-candle/refs/heads/main/Candle", false)

createButton(DiscordTab, "Egg", function()
	runOnceBusy("Egg", function()
		local objects = game:GetObjects("rbxassetid://74933357788345")
		local tool = objects and objects[1]
		if not tool then
			error("Egg tool object not found")
		end
		tool.Parent = LocalPlayer:WaitForChild("Backpack", 10)

		local animationId = "rbxassetid://6516424098"
		local animTrack

		tool.Equipped:Connect(function()
			local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
			local humanoid = character:WaitForChild("Humanoid", 10)
			if not humanoid then
				return
			end
			local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)

			if animTrack then
				animTrack:Stop(0)
				animTrack:Destroy()
				animTrack = nil
			end

			local animation = Instance.new("Animation")
			animation.AnimationId = animationId
			animTrack = animator:LoadAnimation(animation)
			animTrack.Priority = Enum.AnimationPriority.Action4
			animTrack.Looped = true
			animTrack:Play(0, 1, 1)
			animTrack:AdjustWeight(1)
		end)

		tool.Unequipped:Connect(function()
			if animTrack then
				animTrack:Stop(0)
				animTrack:Destroy()
				animTrack = nil
			end
		end)
	end)
end)

createButton(DiscordTab, "Radioactive Doors☢️", function()
	local myToken = nextModeToken("radioactive_doors")

	local function makeEmeraldDoor(door)
		if not door or not door:IsA("Model") then
			return
		end

		for _, obj in ipairs(door:GetDescendants()) do
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.Neon
				obj.Color = Color3.fromRGB(0, 255, 100)
			end

			if obj:IsA("TextLabel") or obj:IsA("TextButton") then
				obj.Visible = false
			elseif obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") then
				obj.Enabled = false
			elseif obj:IsA("Decal") then
				local name = obj.Name:lower()
				if name:find("number") or name:find("text") then
					obj.Transparency = 1
				end
			end
		end
	end

	local function scan()
		local searchRoot = workspace:FindFirstChild("CurrentRooms") or workspace
		for _, obj in ipairs(searchRoot:GetDescendants()) do
			if obj:IsA("Model") then
				local name = obj.Name:lower()
				if name == "door" or name:find("door") then
					makeEmeraldDoor(obj)
				end
			end
		end
	end

	scan()

	task.spawn(function()
		while activeModeTokens["radioactive_doors"] == myToken do
			task.wait(3)
			if activeModeTokens["radioactive_doors"] ~= myToken then
				break
			end
			scan()
		end
	end)
end)

createButton(DiscordTab, "Rainbow Hotel🌈", function()
	local myToken = nextModeToken("rainbow_hotel")
	local rooms = workspace:WaitForChild("CurrentRooms", 10)
	if not rooms then
		return
	end

	local colors = {
		Color3.fromRGB(255, 0, 0),
		Color3.fromRGB(255, 127, 0),
		Color3.fromRGB(255, 255, 0),
		Color3.fromRGB(0, 255, 0),
		Color3.fromRGB(0, 255, 255),
		Color3.fromRGB(0, 0, 255),
		Color3.fromRGB(170, 0, 255)
	}

	task.spawn(function()
		local i = 1
		while activeModeTokens["rainbow_hotel"] == myToken do
			for _, room in ipairs(rooms:GetChildren()) do
				if activeModeTokens["rainbow_hotel"] ~= myToken then
					break
				end
				for _, obj in ipairs(room:GetDescendants()) do
					if obj:IsA("BasePart") then
						obj.Color = colors[i]
					end
				end
			end

			i += 1
			if i > #colors then
				i = 1
			end

			task.wait(1.2)
		end
	end)
end)

createButton(DiscordTab, "Doors Cave Mode", function()
	local myToken = nextModeToken("cave_mode")
	local Lighting = game:GetService("Lighting")
	local SoundService = game:GetService("SoundService")

	Lighting.FogColor = Color3.fromHex("#161c33")
	Lighting.FogStart = 0
	Lighting.FogEnd = 35
	Lighting.GlobalShadows = true
	Lighting.Brightness = 0.5
	Lighting.TimeOfDay = "00:00:00"

	local ambienceSound = SoundService:FindFirstChild("SpookyAmbience")
	if not ambienceSound then
		ambienceSound = Instance.new("Sound")
		ambienceSound.Name = "SpookyAmbience"
		ambienceSound.SoundId = "rbxassetid://9065315388"
		ambienceSound.Volume = 0.4
		ambienceSound.Parent = SoundService
	end

	local canPlaySound = true

	task.spawn(function()
		if canPlaySound and activeModeTokens["cave_mode"] == myToken then
			ambienceSound:Play()
		end

		while activeModeTokens["cave_mode"] == myToken do
			local waitTime = math.random(120, 250)
			task.wait(waitTime)
			if activeModeTokens["cave_mode"] ~= myToken then
				break
			end
			if canPlaySound and not ambienceSound.IsPlaying then
				ambienceSound:Play()
			end
		end
	end)

	local function isCharacterPart(obj)
		local parent = obj.Parent
		if parent and parent:FindFirstChild("Humanoid") then
			return true
		end
		if parent and parent.Parent and parent.Parent:FindFirstChild("Humanoid") then
			return true
		end
		return false
	end

	local baseStoneColor = Color3.fromRGB(100, 100, 100)

	local function processObject(object)
		if object:IsA("BasePart") then
			if object.Material ~= Enum.Material.Neon
				and not isCharacterPart(object)
				and not object:GetAttribute("IsConverted") then

				object:SetAttribute("IsConverted", true)
				object.Material = Enum.Material.Slate
				object.Color = baseStoneColor:Lerp(object.Color, 0.1)
				object.Reflectance = 0
			end
		end

		if object:IsA("Light") and not object:GetAttribute("LightDimmed") then
			if not isCharacterPart(object) then
				object:SetAttribute("LightDimmed", true)
				object.Brightness = object.Brightness * 0.75
			end
		end
	end

	task.spawn(function()
		while activeModeTokens["cave_mode"] == myToken do
			local root = workspace:FindFirstChild("CurrentRooms") or workspace
			for _, object in ipairs(root:GetDescendants()) do
				if activeModeTokens["cave_mode"] ~= myToken then
					break
				end
				processObject(object)
			end
			task.wait(3)
		end
	end)
end)

createUrlButton(DiscordTab, "Forgotten Mode", "https://pastebin.com/raw/Wy7PSxjz", false)
createUrlButton(DiscordTab, "Creepy Mode", "https://raw.githubusercontent.com/DripCapybara/Doors-Modes/refs/heads/main/CreepyMode/ObfuscatedMain.lua", false)
createUrlButton(DiscordTab, "Combined Mode", "https://pastebin.com/raw/g4nvj2EP", false)
createUrlButton(DiscordTab, "Hazy Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hazy-Mode-Recreated-made-by-Guestly-(Celestian)-on-Discord", false)
createUrlButton(DiscordTab, "Void Mode", "https://raw.githubusercontent.com/minh-scripter/doors_void/refs/heads/main/Doors_Void_Mode.txt", false)
createUrlButton(DiscordTab, "Null Mode", "https://raw.githubusercontent.com/rrealblueyt-oss/Null-mode/refs/heads/main/Null%20mode%20alpha%20by%20RealblueYT%20and%20LDLT_legacy", false)
createUrlButton(DiscordTab, "Hallucination Mode(Easy)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hallucination-Mode-(Easy-Version)-Made-by-Celestian-on-Discord", false)
createUrlButton(DiscordTab, "Water Rises Mode", "https://pastefy.app/mrM9vA2L/raw", false)
createUrlButton(DiscordTab, "Insanitas Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Insanitas-Mode-Made-By-Guestly-And-Vuivuiviu2", false)
createUrlButton(DiscordTab, "😜Crazy Mode😜", "https://raw.githubusercontent.com/FenzerPlayerPressure/Recreates/refs/heads/main/Crazy%20Mode.Lua", false)
createUrlButton(DiscordTab, "Roomy Mode", "https://raw.githubusercontent.com/FenzerPlayerPressure/SubVersions/refs/heads/main/Roomy%20Mode.lua", false)
createUrlButton(DiscordTab, "😨Scary Mode😨", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Scary%20Mode", false)
createUrlButton(DiscordTab, "🐉Draco Mode🐉", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Draco%20Mode", true)
createUrlButton(DiscordTab, "🏐Baller Mode⚽", "https://raw.githubusercontent.com/Junbbinopro/Baller-mode/refs/heads/main/Mode", false)
createUrlButton(DiscordTab, "Critazy Mode", "https://raw.githubusercontent.com/rrealblueyt-oss/Critazy-mode-/refs/heads/main/Critazy%20mode.LocalPlayer", false)
createUrlButton(DiscordTab, "😈Devil Mode😈", "https://raw.githubusercontent.com/datdoors/Devilmodefixed.main/refs/heads/main/Devilmodefixed", false)
createUrlButton(DiscordTab, "Anarchy Mode", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Anarchy%20Release", false)
createUrlButton(DiscordTab, "Chaos Recall Mode", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Chaos%20Recall%20V1.0", false)
createUrlButton(DiscordTab, "Insane Mode", "https://raw.githubusercontent.com/TheDarkMan1334/Insane-mode/refs/heads/main/Insane%20Mode", false)
createUrlButton(DiscordTab, "Voidness Mode ...", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Voidness-Mode-Made-By-Guestly-Vuivuiviu2-And-Voorpr0", false)
createUrlButton(DiscordTab, "Forbidden Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Forbidden-Mode-recreated-by-Guestly", false)
createUrlButton(DiscordTab, "Lunacy Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Lunacy-Mode-Made-By-Guestly-Vuivuiviu2-Nowhywhat-And-Voorpr0", false)
createUrlButton(DiscordTab, "Fragmented Mode V5", "https://raw.githubusercontent.com/talales/Nhankg/refs/heads/main/fragmented%20v5", false)
createUrlButton(DiscordTab, "Hardcore Mode (Fixed)", "https://raw.githubusercontent.com/thelostw3r/Mods/main/HardcoreMode.lua", false)
createUrlButton(DiscordTab, "Hardcore Mode(Re-Remasted)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/main/Hardcore-Mode-Re-Remastered-Made-By-Guestly-Vuivuiviu2-Nowhywhat-Voorpr0", true)
createUrlButton(DiscordTab, "Chaos Mode V1", "https://raw.githubusercontent.com/Tunder8401/Doors-Modes/refs/heads/main/Chaos%20Mode", false)
createUrlButton(DiscordTab, "Plamen6789's Hardcore Mode (Remake)", "https://raw.githubusercontent.com/Junbbinopro/Hardcore-mode/refs/heads/main/hardcore.lua", false)
createUrlButton(DiscordTab, "Insanity Mode (Reworked)", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Insanity%20Reworked%201.3", false)
createUrlButton(DiscordTab, "Fear Mode (Remake)", "https://raw.githubusercontent.com/rrealblueyt-oss/Fearmode-/refs/heads/main/Fearmodereamake.txt", false)
createUrlButton(DiscordTab, "Hardcore Mode V4 (Old Version)", "https://raw.githubusercontent.com/localplayerr/Doors-stuff/refs/heads/main/Hardcore%20v4%20recreate/main%20code", false)
createUrlButton(DiscordTab, "Fragmented Mode V4 (Remake)", "https://raw.githubusercontent.com/rrealblueyt-oss/fragmented-v4-fixe/refs/heads/main/fragmentedv4fixed.lua", false)
createUrlButton(DiscordTab, "Impossible Mode (Re-Degenerate)", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Impossible-Mode-Re-Degenerate-Made-By-Guestly", false)
createUrlButton(DiscordTab, "Gab's Hardcore Mode", "https://raw.githubusercontent.com/idkman60093/Gabs-Hardcore-Mode/refs/heads/main/Gab's%20Hardcore%20Mode", false)
createUrlButton(DiscordTab, "Silence Mode V3", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Silence%20Mode", false)
createUrlButton(DiscordTab, "Degenerate Mode (Darkness Version)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Darkness-Degenerate-Mode-Made-By-Guestly", false)
createUrlButton(DiscordTab, "Suggestion Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Suggestions-Mode", false)
createUrlButton(DiscordTab, "Cataclysm Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Cataclysm-Mode-made-by-Guestly-and-Vuivuiviu3", false)
createUrlButton(DiscordTab, "Sadness Mode", "https://raw.githubusercontent.com/LLGCAllIWantIsYou/urban-broccoli/refs/heads/main/SadnessMode.lua", false)
createUrlButton(DiscordTab, "Hazy Mode + Extreme Mode (Combined)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hazy%2BExtreme-Mode-made-by-Guestly-on-Discord", false)
createUrlButton(DiscordTab, "Terror Mode", "https://raw.githubusercontent.com/Teilsthebfdifan/Modhub-assets/refs/heads/main/TerrorModeOBF.lua", false)
createUrlButton(DiscordTab, "Endless Mode (Remake)", "https://raw.githubusercontent.com/binhlforsaken156-sys/Enless-mode-remake/refs/heads/main/Endless-remake-by-chubeteliet.txt", true)
createUrlButton(DiscordTab, "Fear Mode (Re-Remastered)", "https://raw.githubusercontent.com/rrealblueyt-oss/Fear-mode-re_remastere/refs/heads/main/obfuscated_script-1769600892332.lua.txt", false)
createUrlButton(DiscordTab, "Hallucination Mode (Hard Version)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hallucination-Mode-(Hard-Version)-Made-by-Celestian-On-Discord", false)
createUrlButton(DiscordTab, "White Haze Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/White%20Haze%20Mode", false)
createUrlButton(DiscordTab, "Chaos Mode V1 (Hardcore Version)", "https://raw.githubusercontent.com/idkman60093/Chaos-Mode-Hardcore-Version/refs/heads/main/Chaos%20Mode%20V1%20(Hardcore%20Version)", false)
createUrlButton(DiscordTab, "Psychotic Mode", "https://raw.githubusercontent.com/Drop56796/Psychotic-mode/main/monste%20and%20Door%20Sounds.lua", false)
createUrlButton(DiscordTab, "Darkness Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/Darkness-mode/refs/heads/main/Darkness%20mode%20rework", true)
createUrlButton(DiscordTab, "Stryker Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Stryker-Mode-(Fully-Completed)", false)
createUrlButton(DiscordTab, "Fragmented Mode (Recreation??)", "https://raw.githubusercontent.com/thelostw3r/Mods/refs/heads/main/FragmentedModeRemake.lua", false)
createUrlButton(DiscordTab, "Broken Mode(Made by TheDarkMan)", "https://raw.githubusercontent.com/TheDarkMan1334/Broken-mode/refs/heads/main/BrokenMode%20Version%201.8%20Fix", false)
createUrlButton(DiscordTab, "Super Crazy Mode", "https://raw.githubusercontent.com/eoyoustme2/dm123/refs/heads/main/super%20crazy%20mode", false)
createUrlButton(DiscordTab, "Mental Mode", "https://raw.githubusercontent.com/TheLastOne5778/Read/refs/heads/main/Mental%20Mode", false)
createUrlButton(DiscordTab, "Super Packed Mode", "https://raw.githubusercontent.com/Junbbinopro/Doors-sieu-don-mode/refs/heads/main/Modeee", false)
createUrlButton(DiscordTab, "Hallucination Mode (IMPOSSIBLE VERSION⚠️⚠️⚠️)", "https://raw.githubusercontent.com/idkman60093/Hallucination-Mode-SUPER-IMPOSSIBLE-/refs/heads/main/Hallucination%20Mode%20(IMPOSSIBLE)", false)
createUrlButton(DiscordTab, "Improbable Mode Final Version (IMPOSSIBLE⚠️⚠️⚠️)", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Improbable-Mode-Final-Version", false)

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

-- ==================== TAB 3: UNKNOWN DOORS SCRIPT ====================
local UnknownDoorsTab = createTab("tab_unknown")

createUrlButton(UnknownDoorsTab, "Grace Entities Script", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/GraceEntitiesScript", false)
createUrlButton(UnknownDoorsTab, "Retro+ mode", "https://rscripts.net/raw/brohax-for-door-retro_1756101656871_ygTRZ0NhO6.txt", true)
createUrlButton(UnknownDoorsTab, "Creepy Mode", "https://raw.githubusercontent.com/DripCapybara/Doors-Modes/refs/heads/main/CreepyMode/ObfuscatedMain.lua", false)
createUrlButton(UnknownDoorsTab, "Fragment Mode Remake", "https://raw.githubusercontent.com/thelostw3r/Mods/main/FragmentedModeRemake.lua", false)
createUrlButton(UnknownDoorsTab, "Overdoors", "https://raw.githubusercontent.com/chubeteliet-cpu/OVERDOORS-rework-ver/refs/heads/main/OVERDOORS%20entity%20finale%20upd", true)
createUrlButton(UnknownDoorsTab, "Ringer Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/Ringer-doors/refs/heads/main/RINGER-DOORS-NEW!", true)
createUrlButton(UnknownDoorsTab, "Generator Hard Mode", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/HardGenIThinkReupload", false)
createUrlButton(UnknownDoorsTab, "Psychotic Mode", "https://raw.githubusercontent.com/realbluedeptrai/Psychoti/refs/heads/main/Psychotic-remake.lua", true)
createUrlButton(UnknownDoorsTab, "Hollow Mode", "https://raw.githubusercontent.com/CastiSeek/Doors-Hollow-Mode/refs/heads/main/main.lua", false)
createUrlButton(UnknownDoorsTab, "Horror Mode", "https://raw.githubusercontent.com/thelostw3r/Mods/main/HorrorMode.lua", false)
createUrlButton(UnknownDoorsTab, "Room Low Detailed Mode", "https://raw.githubusercontent.com/eliazbp92-collab/Rooms-low-detailed-mode-doors/refs/heads/main/Script", false)
createUrlButton(UnknownDoorsTab, "Hardcore Reiginited Recreate Mode (by @OG HUNGER(Femboy) ", "https://raw.githubusercontent.com/eoyoustme/Hardcore/refs/heads/main/Hardcore%20Reiginited%20Recreate", false)
createUrlButton(UnknownDoorsTab, "Christmas Hardcore Mode", "https://pastefy.app/SJVcyyrV/raw", false)
createUrlButton(UnknownDoorsTab, "Broken Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Broken-Mode-V1.8-Fixed-Version", false)
createUrlButton(UnknownDoorsTab, "Snuffer Mode", "https://raw.githubusercontent.com/Anctarus7105/My-Modes/refs/heads/main/SnufferV1.lua", false)
createUrlButton(UnknownDoorsTab, "Hardcore Mode Remastered", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Hardmode.lua", false)
createUrlButton(UnknownDoorsTab, "Inferno Mode", "https://raw.githubusercontent.com/Anctarus7105/My-Modes/refs/heads/main/Inferno.lua", false)
createUrlButton(UnknownDoorsTab, "Mayhem Mode Remake", "https://raw.githubusercontent.com/eoyoustme/Mayhem-Remake/refs/heads/main/Mayhem%20Remake", false)
createUrlButton(UnknownDoorsTab, "Ultra Hard Mode", "https://raw.githubusercontent.com/Junxd-03/UltraHardModeUpdate/refs/heads/main/UltraHardMode.lua", false)
createUrlButton(UnknownDoorsTab, "Older Hardcore Mode", "https://raw.githubusercontent.com/eliazbp92-collab/Oldest-hardcore-mode/refs/heads/main/Script", false)
createUrlButton(UnknownDoorsTab, "Hardcore Reiginited Recreate Mode (by @outernal)", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Hardcore-Reignited-(Recreated)", false)
createUrlButton(UnknownDoorsTab, "Particulate Mode", "https://rawscripts.net/raw/DOORS-Particulate-Mode-241450", false)
createUrlButton(UnknownDoorsTab, "Terminated Mode", "https://pastefy.app/hT2Q5AKa/raw", false)

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(0.6)

-- ==================== TAB 4: REBOUND DOORS MODE SCRIPT ====================
local ReboundDoorsTab = createTab("tab_rebound")

createUrlButton(ReboundDoorsTab, "Fear Mode", "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/Doors%20Fear%20Mode", false)
createUrlButton(ReboundDoorsTab, "Nightmare Mode", "https://pastebin.com/raw/YbkbZ3fp", false)
createUrlButton(ReboundDoorsTab, "Script Mode", "https://raw.githubusercontent.com/reboundplayz/Doors-Fixed-Modes/refs/heads/main/Script%20Mode", false)
createUrlButton(ReboundDoorsTab, "Impossible OG Mode", "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/Impossible%20OG", false)
createUrlButton(ReboundDoorsTab, "Abyss Mode", "https://raw.githubusercontent.com/GrampyMods/AbyssMode/refs/heads/main/mainfile", false)
createUrlButton(ReboundDoorsTab, "Zombie Mode", "https://raw.githubusercontent.com/GrampyMods/ZombieMode/refs/heads/main/mode", false)

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

-- ==================== TAB 5: EXTRA ====================
local ExtraTab = createTab("tab_extra")

createUrlButton(ExtraTab, "Floor 2 Theme Map", "https://raw.githubusercontent.com/Junxd-03/Floor-2/refs/heads/main/New", false)
createUrlButton(ExtraTab, "Fog Map", "https://raw.githubusercontent.com/Junbbinopro/Fog-doors/refs/heads/main/Fogg", false)
createUrlButton(ExtraTab, "Demon Map (Red Map)", "https://raw.githubusercontent.com/eoyoustme/Monoxide/refs/heads/main/DEMON", false)
createUrlButton(ExtraTab, "Rust Map", "https://raw.githubusercontent.com/rrealblueyt-oss/Rust-maps/refs/heads/main/Rustmapuptdate.txt", false)
createUrlButton(ExtraTab, "Chill Light", "https://pastebin.com/raw/nCYbqkAb", false)
createUrlButton(ExtraTab, "Shaders", "https://raw.githubusercontent.com/randomstring0/pshade-ultimate/refs/heads/main/src/cd.lua", false)
createUrlButton(ExtraTab, "Speedrun Timer", "https://raw.githubusercontent.com/Iliankytb/Iliankytb/main/SpeedrunTimer", false)
createUrlButton(ExtraTab, "c00lkidd Seek Chase", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/c00lkiddSeek", false)
createUrlButton(ExtraTab, "The Lost Mines", "https://raw.githubusercontent.com/viet09544/RepliesGotIt/refs/heads/main/!the%3Flost%3Fmine!.lua", true)
createUrlButton(ExtraTab, "OVERDOORS Rework", "https://raw.githubusercontent.com/chubeteliet-cpu/OVERDOORS-rework-ver/refs/heads/main/OVERDOORS-rework-chubeteliet", false)
createUrlButton(ExtraTab, "Genade", "https://pastebin.com/raw/zeFBYYy9", true)

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

-- ==================== TAB 6: MISC ====================
local MiscTab = createTab("tab_misc")

local function createStatBox(titleKey)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 38)
	box.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	box.BorderSizePixel = 0
	box.Parent = MiscTab
	addCorner(box, 8)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(0.52, -12, 1, 0)
	titleLabel.Position = UDim2.new(0, 12, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamMedium
	titleLabel.Text = tr(titleKey)
	titleLabel.TextColor3 = Color3.fromRGB(210, 215, 230)
	titleLabel.TextSize = 13
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = box

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0.48, -12, 1, 0)
	valueLabel.Position = UDim2.new(0.52, 0, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.Text = tr("stat_loading")
	valueLabel.TextColor3 = currentTheme.primary
	valueLabel.TextSize = 12
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = box

	onLangChanged(function()
		titleLabel.Text = tr(titleKey)
		if valueLabel.Text == Locales.vi.stat_loading or valueLabel.Text == Locales.en.stat_loading then
			valueLabel.Text = tr("stat_loading")
		end
	end)

	return valueLabel
end

local FpsVal = createStatBox("stat_fps")
local PingVal = createStatBox("stat_ping")
local HealthVal = createStatBox("stat_health")
local SpeedVal = createStatBox("stat_speed")
local RealtimeVal = createStatBox("stat_realtime_summary")

local function getRealtimeHubStats()
	local tabCount = 0
	for _ in pairs(tabs) do
		tabCount += 1
	end

	local modeCount = 0
	for tabKey, _ in pairs(searchableTabs) do
		local entry = tabs[tabKey]
		if entry then
			for _, child in ipairs(entry.content:GetChildren()) do
				if child:IsA("TextButton") then
					modeCount += 1
				end
			end
		end
	end

	local cacheCount = 0
	for _ in pairs(sessionScriptCache) do
		cacheCount += 1
	end

	return tabCount, modeCount, cacheCount
end

local function refreshRealtimeStatLabel()
	if RealtimeVal and RealtimeVal.Parent then
		local tCount, mCount, cCount = getRealtimeHubStats()
		RealtimeVal.Text = trFmt("stat_realtime_val", tCount, mCount, cCount)
	end
end

onLangChanged(refreshRealtimeStatLabel)

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(0.6)

-- ==================== FLOATING IMAGE BUTTON ====================
local FloatGui = Instance.new("ScreenGui")
FloatGui.Name = "Doors-Mode-HubFloatingGUI"
FloatGui.ResetOnSpawn = false
FloatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FloatGui.DisplayOrder = 1001
FloatGui.Parent = CoreGui

local FloatBtn = Instance.new("ImageButton")
FloatBtn.Name = "FloatButton"
FloatBtn.Size = UDim2.fromOffset(FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
FloatBtn.Position = loadFloatPosition()
FloatBtn.BackgroundColor3 = Color3.fromRGB(35, 30, 48)
FloatBtn.AutoButtonColor = false
FloatBtn.Image = PRIMARY_FLOAT_IMAGE
FloatBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.ScaleType = Enum.ScaleType.Crop
FloatBtn.Parent = FloatGui
addCorner(FloatBtn, 25)
addStroke(FloatBtn, currentTheme.primary, 2.4, rainbowButtonStrokes)

local function preloadFloatImage(primaryAsset, fallbackAsset)
	FloatBtn.Image = primaryAsset
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ FloatBtn })
		end)
		task.wait(1.5)
		if FloatBtn and FloatBtn.Parent and FloatBtn.Image == primaryAsset and not FloatBtn.IsLoaded and fallbackAsset then
			FloatBtn.Image = fallbackAsset
			pcall(function()
				ContentProvider:PreloadAsync({ FloatBtn })
			end)
		end
	end)
end

preloadFloatImage(PRIMARY_FLOAT_IMAGE, FALLBACK_FLOAT_IMAGE)

local function moveAndSaveFloatPosition(targetPos)
	TweenService:Create(FloatBtn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = targetPos
	}):Play()
	saveFloatPosition(targetPos)
end

local function onFloatDragEnd(currentPos)
	local resolvedPos = applyFloatPositionRules(currentPos, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
	moveAndSaveFloatPosition(resolvedPos)
end

makeDraggable(FloatBtn, FloatBtn, onFloatDragEnd, Vector2.new(FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE))

local function bindViewportBoundary()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if FloatBtn and FloatBtn.Parent then
				FloatBtn.Position = applyFloatPositionRules(FloatBtn.Position, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE)
			end
		end)
	end
end

bindViewportBoundary()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportBoundary)

local hubVisible = false
FloatBtn.MouseButton1Click:Connect(function()
	hubVisible = not hubVisible
	if hubVisible then
		MainFrame.Visible = true
		MainFrame.Size = UDim2.fromOffset(0, 0)
		TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = normalFrameSize
		}):Play()
		TweenService:Create(FloatBtn, TweenInfo.new(0.2), {
			BackgroundColor3 = currentTheme.primary
		}):Play()
	else
		ConfirmMiniTab.Visible = false
		ExecConfirmMiniTab.Visible = false
		local tweenOut = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(0, 0)
		})
		tweenOut:Play()
		tweenOut.Completed:Once(function()
			if not hubVisible then
				MainFrame.Visible = false
			end
		end)
		TweenService:Create(FloatBtn, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(35, 30, 48)
		}):Play()
	end
end)

task.wait(0.6)
safeCaption("Hub is loading.", true)
task.wait(0.6)

-- ==================== TAB 7: SETTINGS, TOP CLOCK & FPS/PING HUD ====================
local SettingsTab = createTab("tab_settings")

local FpsHudGui = Instance.new("ScreenGui")
FpsHudGui.Name = "Doors-Mode-HubRainbowFPS"
FpsHudGui.ResetOnSpawn = false
FpsHudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FpsHudGui.DisplayOrder = 1002
FpsHudGui.Enabled = rainbowHudEnabled
FpsHudGui.Parent = CoreGui

local RainbowHudLabel = Instance.new("TextLabel")
RainbowHudLabel.Name = "RainbowHudLabel"
RainbowHudLabel.Size = UDim2.fromOffset(300, 30)
RainbowHudLabel.Position = UDim2.new(0.5, 0, 1, -20)
RainbowHudLabel.AnchorPoint = Vector2.new(0.5, 1)
RainbowHudLabel.BackgroundTransparency = 1
RainbowHudLabel.Font = Enum.Font.GothamBlack
RainbowHudLabel.Text = string.format(tr("hud_fps_ping"), 60, 0)
RainbowHudLabel.TextSize = 16
RainbowHudLabel.TextStrokeTransparency = 0.25
RainbowHudLabel.TextStrokeColor3 = Color3.fromRGB(10, 10, 14)
RainbowHudLabel.Parent = FpsHudGui

local RainbowClockLabel = Instance.new("TextLabel")
RainbowClockLabel.Name = "RainbowClockLabel"
RainbowClockLabel.Size = UDim2.fromOffset(220, 28)
RainbowClockLabel.Position = UDim2.new(0.5, 0, 0, 20)
RainbowClockLabel.AnchorPoint = Vector2.new(0.5, 0)
RainbowClockLabel.BackgroundTransparency = 1
RainbowClockLabel.Font = Enum.Font.GothamBlack
RainbowClockLabel.Text = os.date("%H:%M:%S")
RainbowClockLabel.TextSize = 20
RainbowClockLabel.TextStrokeTransparency = 0.25
RainbowClockLabel.TextStrokeColor3 = Color3.fromRGB(10, 10, 14)
RainbowClockLabel.Visible = topClockEnabled
RainbowClockLabel.Parent = FpsHudGui

local function applyPaletteColor(color)
	for index = #rainbowButtonStrokes, 1, -1 do
		local strokeItem = rainbowButtonStrokes[index]
		if strokeItem and strokeItem.Parent then
			strokeItem.Color = color
		else
			table.remove(rainbowButtonStrokes, index)
		end
	end

	for index = #rainbowFrameStrokes, 1, -1 do
		local strokeItem = rainbowFrameStrokes[index]
		if strokeItem and strokeItem.Parent then
			strokeItem.Color = color
		else
			table.remove(rainbowFrameStrokes, index)
		end
	end

	if glowEffectEnabled then
		for index = #rainbowGlowImages, 1, -1 do
			local glowItem = rainbowGlowImages[index]
			if glowItem and glowItem.Parent then
				glowItem.ImageColor3 = color
			else
				table.remove(rainbowGlowImages, index)
			end
		end
	end

	if rainbowHudEnabled and FpsHudGui.Enabled then
		RainbowHudLabel.TextColor3 = color
	end

	if topClockEnabled then
		RainbowClockLabel.TextColor3 = color
	end
end

local rainbowHue = 0

local function applyHubTheme(themeId, fallbackColor)
	currentTheme = getThemeById(themeId)
	currentThemeId = currentTheme.id
	safeWrite(HUB_THEME_CONFIG_FILE, currentThemeId)

	MainFrame.BackgroundColor3 = currentTheme.panelBg
	for tabKey, tabEntry in pairs(tabs) do
		if tabKey == currentTab then
			tabEntry.button.BackgroundColor3 = currentTheme.accentBg
		else
			tabEntry.button.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
		end
		for _, child in ipairs(tabEntry.content:GetChildren()) do
			if child:IsA("TextButton") then
				child.BackgroundColor3 = currentTheme.btnBg
			end
		end
	end

	if currentThemeId ~= "rainbow" then
		applyPaletteColor(currentTheme.primary)
	elseif fallbackColor then
		applyPaletteColor(fallbackColor)
	end
end

local function createSettingRow(labelWidthScale, buttonText, buttonBg, onClick, refreshFn)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	row.BorderSizePixel = 0
	row.Parent = SettingsTab
	addCorner(row, 8)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(labelWidthScale, -12, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextColor3 = Color3.fromRGB(210, 215, 230)
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(56, 24)
	button.Position = UDim2.new(1, -68, 0.5, -12)
	button.BackgroundColor3 = buttonBg
	button.AutoButtonColor = false
	button.Font = Enum.Font.GothamBold
	button.Text = buttonText
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextSize = 11
	button.Parent = row
	addCorner(button, 6)
	addStroke(button, currentTheme.primary, 1.2, rainbowButtonStrokes)

	local function refreshRow()
		refreshFn(label, button)
	end

	onLangChanged(refreshRow)
	button.MouseButton1Click:Connect(function()
		onClick()
		refreshRow()
	end)

	return refreshRow
end

-- 1. Toggle Rainbow FPS & Ping
createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	rainbowHudEnabled = not rainbowHudEnabled
	FpsHudGui.Enabled = rainbowHudEnabled
	safeWrite(RAINBOW_HUD_CONFIG_FILE, tostring(rainbowHudEnabled))
end, function(label, button)
	label.Text = tr("toggle_rainbow_hud")
	button.Text = rainbowHudEnabled and tr("state_on") or tr("state_off")
	button.BackgroundColor3 = rainbowHudEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
end)

-- 2. Toggle Top Clock (20px)
createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	topClockEnabled = not topClockEnabled
	RainbowClockLabel.Visible = topClockEnabled
	safeWrite(TOP_CLOCK_CONFIG_FILE, tostring(topClockEnabled))
end, function(label, button)
	label.Text = tr("toggle_top_clock")
	button.Text = topClockEnabled and tr("state_on") or tr("state_off")
	button.BackgroundColor3 = topClockEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
end)

-- 3. Toggle GlowEffect
createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	glowEffectEnabled = not glowEffectEnabled
	GlowFrame.Visible = glowEffectEnabled
	safeWrite(GLOW_EFFECT_CONFIG_FILE, tostring(glowEffectEnabled))
end, function(label, button)
	label.Text = tr("toggle_glow_effect")
	button.Text = glowEffectEnabled and tr("state_on") or tr("state_off")
	button.BackgroundColor3 = glowEffectEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
end)

-- 4. Toggle Auto Edge Snap
createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	edgeSnapEnabled = not edgeSnapEnabled
	safeWrite(EDGE_SNAP_CONFIG_FILE, tostring(edgeSnapEnabled))
	if edgeSnapEnabled then
		moveAndSaveFloatPosition(applyFloatPositionRules(FloatBtn.Position, FLOAT_BUTTON_SIZE, FLOAT_BUTTON_SIZE))
	end
end, function(label, button)
	label.Text = tr("toggle_edge_snap")
	button.Text = edgeSnapEnabled and tr("state_on") or tr("state_off")
	button.BackgroundColor3 = edgeSnapEnabled and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
end)

-- 5. Position (Bottom / Top 20px)
local rainbowAtBottom = true
createSettingRow(0.72, "↕", Color3.fromRGB(150, 64, 214), function()
	rainbowAtBottom = not rainbowAtBottom
	if rainbowAtBottom then
		RainbowHudLabel.Position = UDim2.new(0.5, 0, 1, -20)
		RainbowHudLabel.AnchorPoint = Vector2.new(0.5, 1)
	else
		RainbowHudLabel.Position = UDim2.new(0.5, 0, 0, 20)
		RainbowHudLabel.AnchorPoint = Vector2.new(0.5, 0)
	end
end, function(label)
	label.Text = rainbowAtBottom and tr("hud_pos_bottom") or tr("hud_pos_top")
end)

-- 6. Font Size (16 / 22)
local rainbowLargeFont = false
createSettingRow(0.72, "A+", Color3.fromRGB(150, 64, 214), function()
	rainbowLargeFont = not rainbowLargeFont
	RainbowHudLabel.TextSize = rainbowLargeFont and 22 or 16
end, function(label)
	label.Text = rainbowLargeFont and tr("hud_size_large") or tr("hud_size_normal")
end)

-- 7. Toggle Mini Error Log
refreshMiniLogToggleVisual = createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	MiniFrame.Visible = not MiniFrame.Visible
end, function(label, button)
	label.Text = tr("toggle_mini_log")
	button.Text = MiniFrame.Visible and tr("state_on") or tr("state_off")
	button.BackgroundColor3 = MiniFrame.Visible and Color3.fromRGB(150, 64, 214) or Color3.fromRGB(55, 48, 68)
end)

-- 8. Hub Color Theme
createSettingRow(0.58, "", currentTheme.primary, function()
	local nextIndex = 1
	for idx, item in ipairs(HUB_THEMES) do
		if item.id == currentThemeId then
			nextIndex = (idx % #HUB_THEMES) + 1
			break
		end
	end
	local fallback = Color3.fromHSV(rainbowHue, 0.85, 1)
	applyHubTheme(HUB_THEMES[nextIndex].id, fallback)
end, function(label, button)
	label.Text = tr("setting_hub_theme")
	button.Text = (currentLang == "vi") and currentTheme.name_vi or currentTheme.name_en
	button.Size = UDim2.fromOffset(118, 24)
	button.Position = UDim2.new(1, -130, 0.5, -12)
	button.BackgroundColor3 = currentTheme.accentBg
end)

-- 9. Language Switcher
createSettingRow(0.68, "", Color3.fromRGB(150, 64, 214), function()
	setLang(currentLang == "vi" and "en" or "vi")
end, function(label, button)
	label.Text = tr("setting_language")
	button.Text = tr("lang_btn")
end)

task.wait(0.6)
safeCaption("Hub is loading..", true)
task.wait(0.6)

-- ==================== RENDER LOOP ====================
local colorAccumulator = 0
local statsAccumulator = 0
local frameCounter = 0
local currentFps = 60
local currentPing = 0

local dataPingItem = Stats
	and Stats:FindFirstChild("Network")
	and Stats.Network:FindFirstChild("ServerStatsItem")
	and Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")

RunService.RenderStepped:Connect(function(dt)
	colorAccumulator += dt
	if colorAccumulator >= 0.05 then
		colorAccumulator = 0
		if currentThemeId == "rainbow" then
			rainbowHue = (rainbowHue + dt * 0.28) % 1
			applyPaletteColor(Color3.fromHSV(rainbowHue, 0.85, 1))
		else
			applyPaletteColor(currentTheme.primary)
		end
	end

	frameCounter += 1
	statsAccumulator += dt
	if statsAccumulator >= 0.4 then
		currentFps = math.floor(frameCounter / statsAccumulator + 0.5)
		frameCounter = 0
		statsAccumulator = 0

		if dataPingItem then
			pcall(function()
				currentPing = math.floor(dataPingItem:GetValue())
			end)
		end

		FpsVal.Text = currentFps .. " FPS"
		PingVal.Text = currentPing .. " ms"
		if rainbowHudEnabled then
			RainbowHudLabel.Text = trFmt("hud_fps_ping", currentFps, currentPing)
		end
		if topClockEnabled then
			RainbowClockLabel.Text = os.date("%H:%M:%S")
		end
		refreshHubDateLabel()

		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			HealthVal.Text = math.floor(humanoid.Health) .. " / " .. math.floor(humanoid.MaxHealth)
			SpeedVal.Text = tostring(math.floor(humanoid.WalkSpeed))
		elseif character then
			HealthVal.Text = "N/A"
			SpeedVal.Text = "N/A"
		else
			HealthVal.Text = tr("not_spawned")
			SpeedVal.Text = "0"
		end

		refreshRealtimeStatLabel()
	end
end)

task.wait(0.6)
safeCaption("Hub is loading...", true)
task.wait(2)
print("Load succeed")
warn("Perfect Loaded")
task.wait(2)
safeCaption("Doors Mode Hub V1 is Loaded")
task.wait(2)
safeCaption("Have fun using it!")
task.wait(2)
safeCaption("If you find any bugs in this hub", true)
task.wait(2)
safeCaption("Or need add anything in this msg me", true)
task.wait(2)
safeCaption("discord :viet09544", true)

task.wait(2)
task.spawn(function()
	local replicatedStorage = game:GetService("ReplicatedStorage")
	local gameData = replicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom then
		repeat
			task.wait()
		until latestRoom.Value >= 1
		safeCaption("Loading Perfectly!", true)
	end
end)

task.wait(2)
safeCaption("Good luck for you play mode in this hub, and items", true)