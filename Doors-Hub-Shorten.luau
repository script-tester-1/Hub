local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

local okLib, libChunk = pcall(function()
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/script-tester-1/Hub/refs/heads/main/LibraryHubUI.lua", true))
end)

if not okLib or type(libChunk) ~= "function" then
	warn("[Doors-Mode-Hub] Lỗi tải/biên dịch LibraryHubUI.lua: " .. tostring(libChunk))
	return
end

local okRun, Library = pcall(libChunk)
if not okRun or type(Library) ~= "table" or type(Library.CreateWindow) ~= "function" then
	warn("[Doors-Mode-Hub] LibraryHubUI.lua không trả về bảng UI hợp lệ: " .. tostring(Library))
	return
end

local Window = Library:CreateWindow({
	Title = "Doors-Mode-Hub",
	Icon = "100125835889437",
	FallbackIcon = "6556477120",
	Size = UDim2.fromOffset(600, 340)
})

local function populateUrls(tab, items)
	for _, item in ipairs(items) do
		tab:AddUrlButton(item[1], item[2], item[3] == true)
	end
end

-- ==================== TAB 1: VOORPR0DISCORD SERVERSCRIPT ====================
local DoorsModeTab = Window:AddTab({ Title = "tab_doors", Options = { Searchable = true } })
populateUrls(DoorsModeTab, {
	{ "Hardcore Reignited", "https://raw.githubusercontent.com/Outernal/Doors/refs/heads/main/Hardcore-Reignited-Recreated", false },
	{ "Doors Mode Script Hub", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/GUESTLY-DOORS-MODE-HUB", false },
	{ "Voidness Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Voidness-Mode-Made-By-Guestly-Vuivuiviu2-And-Voorpr0", true },
	{ "Fragmented Mode", "https://raw.githubusercontent.com/kethuacuoc190/fragemented/refs/heads/main/fullscript", false },
	{ "Mayhem mode", "https://raw.githubusercontent.com/localplayerr/Doors-stuff/refs/heads/main/Mayhem%20mode%20recreate/Code", false },
	{ "Cataclysmic mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Cataclysmic-Mode-Made-by-Guestly-and-Vuivuiviu4", true },
	{ "Dreamcore mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Dreamcore-Mode-Made-by-Guestly-and-Voorpr0", true },
	{ "Impossible mode Re-Degenerate", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Dreamcore-Mode-Made-by-Guestly-and-Voorpr0", true },
	{ "Ambush Mode", "https://pastefy.app/kuLssvSU/raw", false },
	{ "Fog mode", "https://raw.githubusercontent.com/Ganyu06112/Fog-Mode/refs/heads/main/Fog-Mode.lua", false },
	{ "Arctic mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Arctic-Mode-(Beta)-By-Guestly-And-Vuivuiviu2", false },
	{ "Bissastant mode", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Bissastant-Mode", false }
})

DoorsModeTab:AddButton({
	Title = "Degenerate mode",
	Callback = function()
		Window:RunOnceBusy("Degenerate mode", function()
			Window:SafeLoadUrl(
				"https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Degenerate-Mode-Made-By-Guestly",
				"Degenerate mode",
				true,
				"err_normal_mode"
			)
			task.wait(0.2)
			Window:SafeLoadUrl(
				"https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Degenerate-Mode-Reposted",
				"Degenerate mode",
				false,
				"err_reposted_mode"
			)
		end)
	end
})

-- ==================== TAB 2: SCRIPT I FOUND IN DISCORD ====================
local DiscordTab = Window:AddTab({ Title = "tab_discord", Options = { Searchable = true } })
populateUrls(DiscordTab, {
	{ "God is here", "https://pastefy.app/lAn7TCVE/raw", false },
	{ "Meme Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/meme-mode-m-p/refs/heads/main/Meme-mode-ma-hoa", true },
	{ "Hardcore Mode Legacy", "https://raw.githubusercontent.com/NTTTTTTTT/upload/refs/heads/main/content/4937605c2f674748b008d2fced112c3b_obf.lua", true },
	{ "Confusion mode", "https://raw.githubusercontent.com/UnknownRetrunz23/Question-mode-new/refs/heads/main/Yes%20this%20is%20my%20mode", false },
	{ "Rocket Launcher", "https://raw.githubusercontent.com/persopoiu/scripts/refs/heads/main/RocketLauncher/script.lua", false },
	{ "Trail Maniac Mode", "https://raw.githubusercontent.com/gonzalezmarrufoalexandersasuke-commits/Trail-Maniac-Mode/refs/heads/main/Maniac%20Mode", false },
	{ "Moon Jug", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/MoonJug", false },
	{ "Spiral Jug", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Spiral-Jug", false },
	{ "Viridis Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Viridis-Rift", false },
	{ "Mischievous Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Mischievous-Rift", false },
	{ "Glitch Rift", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Glitch-Rift", false },
	{ "Viridislight Jug", "https://raw.githubusercontent.com/Not-Guestly/Scripts/refs/heads/main/Viridislight-Jug", false },
	{ "Viridislight Bottle", "https://raw.githubusercontent.com/Not-Guestly/Scripts/refs/heads/main/Viridislight-Bottle", false },
	{ "ChuBeTeLiet Mode", "https://raw.githubusercontent.com/NTTTTTTTT/upload/refs/heads/main/content/23043260e1ef4fd9978fab5b422273c3_obf.lua", true },
	{ "Mega Hard Mode", "https://pastefy.app/jGU3jxSe/raw", false },
	{ "Madness Mode(Beta)", "https://pastefy.app/9jWIjfE6/raw", false },
	{ "Madness Mode v1.1", "https://pastefy.app/tD7aBKLf/raw", false },
	{ "Madness Mode v1.2", "https://pastefy.app/VOny4364/raw", false },
	{ "Threat Mode", "https://pastefy.app/HLvpvnAO/raw", false },
	{ "Schizophrenia Mode", "https://raw.githubusercontent.com/tranthienhao872-ship-it/Schizophrenia-mode/refs/heads/main/Schizophrenia%20mode", false },
	{ "Zombie Mode", "https://raw.githubusercontent.com/GrampyMods/ZombieMode/refs/heads/main/mode", false },
	{ "Hard Mode", "https://pastefy.app/kLRWKtZN/raw", false },
	{ "Maxwell Tool", "https://raw.githubusercontent.com/CastiSeek/Maxwell-the-cat-script/refs/heads/main/main.lua", false },
	{ "Glitched Scanner", "https://raw.githubusercontent.com/Agadigas/Doors/refs/heads/main/Glitched%20Scanner%20by%20Custom%20Doors", false },
	{ "Magic Runner", "https://raw.githubusercontent.com/skkenrgjt/HAHAHAH/refs/heads/main/MagicRunner", false },
	{ "Purple Shake Light", "https://raw.githubusercontent.com/thelostw3r/Scripts/refs/heads/main/PurpleFlashlight.lua", false },
	{ "Golden Shake Light", "https://raw.githubusercontent.com/aadyian9000/the-thing/main/GoldenGummyFlashlight.lua", true },
	{ "Coffee Script", "https://pastefy.app/d61ZlCc1/raw", false },
	{ "Guilding Light Candle", "https://raw.githubusercontent.com/Junbbinopro/Guiding-light-candle/refs/heads/main/Candle", false }
})

DiscordTab:AddButton({
	Title = "Egg",
	Callback = function()
		Window:RunOnceBusy("Egg", function()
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
	end
})

DiscordTab:AddButton({
	Title = "Radioactive Doors☢️",
	Callback = function()
		local myToken = Window:NextModeToken("radioactive_doors")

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
			while Window:IsModeTokenValid("radioactive_doors", myToken) do
				task.wait(3)
				if not Window:IsModeTokenValid("radioactive_doors", myToken) then
					break
				end
				scan()
			end
		end)
	end
})

DiscordTab:AddButton({
	Title = "Rainbow Hotel🌈",
	Callback = function()
		local myToken = Window:NextModeToken("rainbow_hotel")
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
			while Window:IsModeTokenValid("rainbow_hotel", myToken) do
				for _, room in ipairs(rooms:GetChildren()) do
					if not Window:IsModeTokenValid("rainbow_hotel", myToken) then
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
	end
})

DiscordTab:AddButton({
	Title = "Doors Cave Mode",
	Callback = function()
		local myToken = Window:NextModeToken("cave_mode")

		Lighting.FogColor = Color3.fromRGB(22, 28, 51)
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
			if canPlaySound and Window:IsModeTokenValid("cave_mode", myToken) then
				ambienceSound:Play()
			end

			while Window:IsModeTokenValid("cave_mode", myToken) do
				local waitTime = math.random(120, 250)
				task.wait(waitTime)
				if not Window:IsModeTokenValid("cave_mode", myToken) then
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
			while Window:IsModeTokenValid("cave_mode", myToken) do
				local root = workspace:FindFirstChild("CurrentRooms") or workspace
				for _, object in ipairs(root:GetDescendants()) do
					if not Window:IsModeTokenValid("cave_mode", myToken) then
						break
					end
					processObject(object)
				end
				task.wait(3)
			end
		end)
	end
})

populateUrls(DiscordTab, {
	{ "Forgotten Mode", "https://pastebin.com/raw/Wy7PSxjz", false },
	{ "Creepy Mode", "https://raw.githubusercontent.com/DripCapybara/Doors-Modes/refs/heads/main/CreepyMode/ObfuscatedMain.lua", false },
	{ "Combined Mode", "https://pastebin.com/raw/g4nvj2EP", false },
	{ "Hazy Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hazy-Mode-Recreated-made-by-Guestly-(Celestian)-on-Discord", false },
	{ "Void Mode", "https://raw.githubusercontent.com/minh-scripter/doors_void/refs/heads/main/Doors_Void_Mode.txt", false },
	{ "Null Mode", "https://raw.githubusercontent.com/rrealblueyt-oss/Null-mode/refs/heads/main/Null%20mode%20alpha%20by%20RealblueYT%20and%20LDLT_legacy", false },
	{ "Hallucination Mode(Easy)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hallucination-Mode-(Easy-Version)-Made-by-Celestian-on-Discord", false },
	{ "Water Rises Mode", "https://pastefy.app/mrM9vA2L/raw", false },
	{ "Insanitas Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Insanitas-Mode-Made-By-Guestly-And-Vuivuiviu2", false },
	{ "😜Crazy Mode😜", "https://raw.githubusercontent.com/FenzerPlayerPressure/Recreates/refs/heads/main/Crazy%20Mode.Lua", false },
	{ "Roomy Mode", "https://raw.githubusercontent.com/FenzerPlayerPressure/SubVersions/refs/heads/main/Roomy%20Mode.lua", false },
	{ "😨Scary Mode😨", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Scary%20Mode", false },
	{ "🐉Draco Mode🐉", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Draco%20Mode", true },
	{ "🏐Baller Mode⚽", "https://raw.githubusercontent.com/Junbbinopro/Baller-mode/refs/heads/main/Mode", false },
	{ "Critazy Mode", "https://raw.githubusercontent.com/rrealblueyt-oss/Critazy-mode-/refs/heads/main/Critazy%20mode.LocalPlayer", false },
	{ "😈Devil Mode😈", "https://raw.githubusercontent.com/datdoors/Devilmodefixed.main/refs/heads/main/Devilmodefixed", false },
	{ "Anarchy Mode", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Anarchy%20Release", false },
	{ "Chaos Recall Mode", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Chaos%20Recall%20V1.0", false },
	{ "Insane Mode", "https://raw.githubusercontent.com/TheDarkMan1334/Insane-mode/refs/heads/main/Insane%20Mode", false },
	{ "Voidness Mode ...", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Voidness-Mode-Made-By-Guestly-Vuivuiviu2-And-Voorpr0", false },
	{ "Forbidden Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Forbidden-Mode-recreated-by-Guestly", false },
	{ "Lunacy Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Lunacy-Mode-Made-By-Guestly-Vuivuiviu2-Nowhywhat-And-Voorpr0", false },
	{ "Fragmented Mode V5", "https://raw.githubusercontent.com/talales/Nhankg/refs/heads/main/fragmented%20v5", false },
	{ "Hardcore Mode (Fixed)", "https://raw.githubusercontent.com/thelostw3r/Mods/main/HardcoreMode.lua", false },
	{ "Hardcore Mode(Re-Remasted)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/main/Hardcore-Mode-Re-Remastered-Made-By-Guestly-Vuivuiviu2-Nowhywhat-Voorpr0", true },
	{ "Chaos Mode V1", "https://raw.githubusercontent.com/Tunder8401/Doors-Modes/refs/heads/main/Chaos%20Mode", false },
	{ "Plamen6789's Hardcore Mode (Remake)", "https://raw.githubusercontent.com/Junbbinopro/Hardcore-mode/refs/heads/main/hardcore.lua", false },
	{ "Insanity Mode (Reworked)", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Insanity%20Reworked%201.3", false },
	{ "Fear Mode (Remake)", "https://raw.githubusercontent.com/rrealblueyt-oss/Fearmode-/refs/heads/main/Fearmodereamake.txt", false },
	{ "Hardcore Mode V4 (Old Version)", "https://raw.githubusercontent.com/localplayerr/Doors-stuff/refs/heads/main/Hardcore%20v4%20recreate/main%20code", false },
	{ "Fragmented Mode V4 (Remake)", "https://raw.githubusercontent.com/rrealblueyt-oss/fragmented-v4-fixe/refs/heads/main/fragmentedv4fixed.lua", false },
	{ "Impossible Mode (Re-Degenerate)", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Impossible-Mode-Re-Degenerate-Made-By-Guestly", false },
	{ "Gab's Hardcore Mode", "https://raw.githubusercontent.com/idkman60093/Gabs-Hardcore-Mode/refs/heads/main/Gab's%20Hardcore%20Mode", false },
	{ "Silence Mode V3", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Silence%20Mode", false },
	{ "Degenerate Mode (Darkness Version)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Darkness-Degenerate-Mode-Made-By-Guestly", false },
	{ "Suggestion Mode", "https://raw.githubusercontent.com/Not-Guestly/Modes/refs/heads/main/Suggestions-Mode", false },
	{ "Cataclysm Mode", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Cataclysm-Mode-made-by-Guestly-and-Vuivuiviu3", false },
	{ "Sadness Mode", "https://raw.githubusercontent.com/LLGCAllIWantIsYou/urban-broccoli/refs/heads/main/SadnessMode.lua", false },
	{ "Hazy Mode + Extreme Mode (Combined)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hazy%2BExtreme-Mode-made-by-Guestly-on-Discord", false },
	{ "Terror Mode", "https://raw.githubusercontent.com/Teilsthebfdifan/Modhub-assets/refs/heads/main/TerrorModeOBF.lua", false },
	{ "Endless Mode (Remake)", "https://raw.githubusercontent.com/binhlforsaken156-sys/Enless-mode-remake/refs/heads/main/Endless-remake-by-chubeteliet.txt", true },
	{ "Fear Mode (Re-Remastered)", "https://raw.githubusercontent.com/rrealblueyt-oss/Fear-mode-re_remastere/refs/heads/main/obfuscated_script-1769600892332.lua.txt", false },
	{ "Hallucination Mode (Hard Version)", "https://raw.githubusercontent.com/GuestlyTheGreatestGuest/Modes/refs/heads/main/Hallucination-Mode-(Hard-Version)-Made-by-Celestian-On-Discord", false },
	{ "White Haze Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/White%20Haze%20Mode", false },
	{ "Chaos Mode V1 (Hardcore Version)", "https://raw.githubusercontent.com/idkman60093/Chaos-Mode-Hardcore-Version/refs/heads/main/Chaos%20Mode%20V1%20(Hardcore%20Version)", false },
	{ "Psychotic Mode", "https://raw.githubusercontent.com/Drop56796/Psychotic-mode/main/monste%20and%20Door%20Sounds.lua", false },
	{ "Darkness Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/Darkness-mode/refs/heads/main/Darkness%20mode%20rework", true },
	{ "Stryker Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Stryker-Mode-(Fully-Completed)", false },
	{ "Fragmented Mode (Recreation??)", "https://raw.githubusercontent.com/thelostw3r/Mods/refs/heads/main/FragmentedModeRemake.lua", false },
	{ "Broken Mode(Made by TheDarkMan)", "https://raw.githubusercontent.com/TheDarkMan1334/Broken-mode/refs/heads/main/BrokenMode%20Version%201.8%20Fix", false },
	{ "Super Crazy Mode", "https://raw.githubusercontent.com/eoyoustme2/dm123/refs/heads/main/super%20crazy%20mode", false },
	{ "Mental Mode", "https://raw.githubusercontent.com/TheLastOne5778/Read/refs/heads/main/Mental%20Mode", false },
	{ "Super Packed Mode", "https://raw.githubusercontent.com/Junbbinopro/Doors-sieu-don-mode/refs/heads/main/Modeee", false },
	{ "Hallucination Mode (IMPOSSIBLE VERSION⚠️⚠️⚠️)", "https://raw.githubusercontent.com/idkman60093/Hallucination-Mode-SUPER-IMPOSSIBLE-/refs/heads/main/Hallucination%20Mode%20(IMPOSSIBLE)", false },
	{ "Improbable Mode Final Version (IMPOSSIBLE⚠️⚠️⚠️)", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Improbable-Mode-Final-Version", false }
})

-- ==================== TAB 3: UNKNOWN DOORS SCRIPT ====================
local UnknownDoorsTab = Window:AddTab({ Title = "tab_unknown", Options = { Searchable = true } })
populateUrls(UnknownDoorsTab, {
	{ "Grace Entities Script", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/GraceEntitiesScript", false },
	{ "Retro+ mode", "https://rscripts.net/raw/brohax-for-door-retro_1756101656871_ygTRZ0NhO6.txt", true },
	{ "Creepy Mode", "https://raw.githubusercontent.com/DripCapybara/Doors-Modes/refs/heads/main/CreepyMode/ObfuscatedMain.lua", false },
	{ "Fragment Mode Remake", "https://raw.githubusercontent.com/thelostw3r/Mods/main/FragmentedModeRemake.lua", false },
	{ "Overdoors", "https://raw.githubusercontent.com/chubeteliet-cpu/OVERDOORS-rework-ver/refs/heads/main/OVERDOORS%20entity%20finale%20upd", true },
	{ "Ringer Mode", "https://raw.githubusercontent.com/chubeteliet-cpu/Ringer-doors/refs/heads/main/RINGER-DOORS-NEW!", true },
	{ "Generator Hard Mode", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/HardGenIThinkReupload", false },
	{ "Psychotic Mode", "https://raw.githubusercontent.com/realbluedeptrai/Psychoti/refs/heads/main/Psychotic-remake.lua", true },
	{ "Hollow Mode", "https://raw.githubusercontent.com/CastiSeek/Doors-Hollow-Mode/refs/heads/main/main.lua", false },
	{ "Horror Mode", "https://raw.githubusercontent.com/thelostw3r/Mods/main/HorrorMode.lua", false },
	{ "Room Low Detailed Mode", "https://raw.githubusercontent.com/eliazbp92-collab/Rooms-low-detailed-mode-doors/refs/heads/main/Script", false },
	{ "Hardcore Reiginited Recreate Mode (by @OG HUNGER(Femboy) ", "https://raw.githubusercontent.com/eoyoustme/Hardcore/refs/heads/main/Hardcore%20Reiginited%20Recreate", false },
	{ "Christmas Hardcore Mode", "https://pastefy.app/SJVcyyrV/raw", false },
	{ "Broken Mode", "https://raw.githubusercontent.com/idkman60093/Doors-Modes/refs/heads/main/Broken-Mode-V1.8-Fixed-Version", false },
	{ "Snuffer Mode", "https://raw.githubusercontent.com/Anctarus7105/My-Modes/refs/heads/main/SnufferV1.lua", false },
	{ "Hardcore Mode Remastered", "https://raw.githubusercontent.com/Anctarus7105/Recreated-modes/refs/heads/main/Hardmode.lua", false },
	{ "Inferno Mode", "https://raw.githubusercontent.com/Anctarus7105/My-Modes/refs/heads/main/Inferno.lua", false },
	{ "Mayhem Mode Remake", "https://raw.githubusercontent.com/eoyoustme/Mayhem-Remake/refs/heads/main/Mayhem%20Remake", false },
	{ "Ultra Hard Mode", "https://raw.githubusercontent.com/Junxd-03/UltraHardModeUpdate/refs/heads/main/UltraHardMode.lua", false },
	{ "Older Hardcore Mode", "https://raw.githubusercontent.com/eliazbp92-collab/Oldest-hardcore-mode/refs/heads/main/Script", false },
	{ "Hardcore Reiginited Recreate Mode (by @outernal)", "https://raw.githubusercontent.com/Guestly-Alt/Scripts/refs/heads/main/Hardcore-Reignited-(Recreated)", false },
	{ "Particulate Mode", "https://rawscripts.net/raw/DOORS-Particulate-Mode-241450", false },
	{ "Terminated Mode", "https://pastefy.app/hT2Q5AKa/raw", false }
})

-- ==================== TAB 4: REBOUND DOORS MODE SCRIPT ====================
local ReboundDoorsTab = Window:AddTab({ Title = "tab_rebound", Options = { Searchable = true } })
populateUrls(ReboundDoorsTab, {
	{ "Fear Mode", "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/Doors%20Fear%20Mode", false },
	{ "Nightmare Mode", "https://pastebin.com/raw/YbkbZ3fp", false },
	{ "Script Mode", "https://raw.githubusercontent.com/reboundplayz/Doors-Fixed-Modes/refs/heads/main/Script%20Mode", false },
	{ "Impossible OG Mode", "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/Impossible%20OG", false },
	{ "Abyss Mode", "https://raw.githubusercontent.com/GrampyMods/AbyssMode/refs/heads/main/mainfile", false },
	{ "Zombie Mode", "https://raw.githubusercontent.com/GrampyMods/ZombieMode/refs/heads/main/mode", false }
})

-- ==================== TAB 5: EXTRA ====================
local ExtraTab = Window:AddTab({ Title = "tab_extra", Options = { Searchable = true } })
populateUrls(ExtraTab, {
	{ "Floor 2 Theme Map", "https://raw.githubusercontent.com/Junxd-03/Floor-2/refs/heads/main/New", false },
	{ "Fog Map", "https://raw.githubusercontent.com/Junbbinopro/Fog-doors/refs/heads/main/Fogg", false },
	{ "Demon Map (Red Map)", "https://raw.githubusercontent.com/eoyoustme/Monoxide/refs/heads/main/DEMON", false },
	{ "Rust Map", "https://raw.githubusercontent.com/rrealblueyt-oss/Rust-maps/refs/heads/main/Rustmapuptdate.txt", false },
	{ "Chill Light", "https://pastebin.com/raw/nCYbqkAb", false },
	{ "Shaders", "https://raw.githubusercontent.com/randomstring0/pshade-ultimate/refs/heads/main/src/cd.lua", false },
	{ "Speedrun Timer", "https://raw.githubusercontent.com/Iliankytb/Iliankytb/main/SpeedrunTimer", false },
	{ "c00lkidd Seek Chase", "https://raw.githubusercontent.com/IdkMyNameLoll/PublicScripts/refs/heads/main/c00lkiddSeek", false },
	{ "The Lost Mines", "https://raw.githubusercontent.com/viet09544/RepliesGotIt/refs/heads/main/!the%3Flost%3Fmine!.lua", true },
	{ "OVERDOORS Rework", "https://raw.githubusercontent.com/chubeteliet-cpu/OVERDOORS-rework-ver/refs/heads/main/OVERDOORS-rework-chubeteliet", false },
	{ "Genade", "https://pastebin.com/raw/zeFBYYy9", true }
})

-- ==================== TAB 6 & 7: MISC, SETTINGS & INTRO ====================
Window:BuildMiscTab("tab_misc")
Window:BuildSettingsTab("tab_settings")

print("Load succeed")
warn("Perfect Loaded")

task.spawn(function()
	for _, entry in ipairs({
		{ "Doors Mode Hub V1 is Loaded", false },
		{ "Have fun using it!", false },
		{ "If you find any bugs in this hub", true },
		{ "Or need add anything in this msg me", true },
		{ "discord :viet09544", true }
	}) do
		task.wait(2)
		Window:Caption(entry[1], entry[2])
	end

	task.wait(2)
	Window:StartRoomWatchdog({
		"Loading Perfectly!",
		"Good luck for you play mode in this hub, and items"
	})
end)