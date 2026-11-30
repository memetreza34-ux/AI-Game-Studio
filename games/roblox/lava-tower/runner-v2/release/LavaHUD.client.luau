--!strict
-- LavaHUD.luau
-- Client HUD Controller for Runner Champions: Lava Rush.
-- Features: Wave Progress Banner, Lava Distance Alert, Quick Shop [1-4],
-- Timed Playtime Reward Crates (1m-30m), Rebirth & Stat Upgrade Modal,
-- Egg Hatching Gacha (18 Pets, 3 Eggs), Follower Pet Inventory, and Fever Mode.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

-- Shared Modules
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig", 10) :: ModuleScript)
local PetData = require(ReplicatedStorage:WaitForChild("PetData", 10) :: ModuleScript)
local RewardData = require(ReplicatedStorage:WaitForChild("RewardData", 10) :: ModuleScript)

-- Remotes
local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local roundStateEvent = remotes and remotes:WaitForChild("RoundStateEvent", 5) :: RemoteEvent?
local shopBuyEvent = remotes and remotes:WaitForChild("ShopBuyEvent", 5) :: RemoteEvent?
local powerUpEvent = remotes and remotes:WaitForChild("PowerUpEvent", 5) :: RemoteEvent?
local playerActionEvent = remotes and remotes:WaitForChild("PlayerActionEvent", 5) :: RemoteEvent?
local rewardClaimEvent = remotes and remotes:WaitForChild("RewardClaimEvent", 5) :: RemoteEvent?
local petActionEvent = remotes and remotes:WaitForChild("PetActionEvent", 5) :: RemoteEvent?

local rebirthRequestEvent = remotes and remotes:WaitForChild("RebirthRequestEvent", 5) :: RemoteFunction?
local upgradeStatEvent = remotes and remotes:WaitForChild("UpgradeStatEvent", 5) :: RemoteFunction?
local hatchEggEvent = remotes and remotes:WaitForChild("HatchEggEvent", 5) :: RemoteFunction?

-- Root ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RunnerChampions_HUD"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Helper: Create Stylized Button
local function createStyledButton(name: string, text: string, bgColor: Color3, size: UDim2, pos: UDim2): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = bgColor
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Text = text
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = true

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.8
	stroke.Thickness = 1.5
	stroke.Parent = btn

	return btn
end

-- 1. TOP ROUND STATUS BANNER (Positioned below Roblox default Leaderboard)
local topFrame = Instance.new("Frame")
topFrame.Name = "StatusBanner"
topFrame.AnchorPoint = Vector2.new(0.5, 0)
topFrame.Size = UDim2.new(0.92, 0, 0, 67)
topFrame.Position = UDim2.new(0.5, 0, 0, 68)
topFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
topFrame.BackgroundTransparency = 0.15
topFrame.BorderSizePixel = 0

local bannerSize = Instance.new("UISizeConstraint")
bannerSize.MaxSize = Vector2.new(440, 67)
bannerSize.Parent = topFrame

local bannerCorner = Instance.new("UICorner")
bannerCorner.CornerRadius = UDim.new(0, 12)
bannerCorner.Parent = topFrame

local bannerStroke = Instance.new("UIStroke")
bannerStroke.Name = "BannerStroke"
bannerStroke.Color = Color3.fromRGB(0, 200, 255)
bannerStroke.Thickness = 2
bannerStroke.Parent = topFrame

local waveLabel = Instance.new("TextLabel")
waveLabel.Name = "WaveLabel"
waveLabel.Size = UDim2.new(1, -20, 0, 22)
waveLabel.Position = UDim2.new(0, 10, 0, 4)
waveLabel.BackgroundTransparency = 1
waveLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
waveLabel.Font = Enum.Font.GothamBold
waveLabel.TextSize = 13
waveLabel.Text = "Der nächste Lauf startet gleich"
waveLabel.Parent = topFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(1, -20, 0, 20)
statusLabel.Position = UDim2.new(0, 10, 0, 26)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.TextSize = 11
statusLabel.Text = "Erreiche das Ziel vor der Lava."
statusLabel.Parent = topFrame

local progressTrack = Instance.new("Frame")
progressTrack.Name = "TrackProgress"
progressTrack.Size = UDim2.new(1, -22, 0, 5)
progressTrack.Position = UDim2.fromOffset(11, 52)
progressTrack.BorderSizePixel = 0
progressTrack.BackgroundColor3 = Color3.fromRGB(63, 52, 57)
progressTrack.ClipsDescendants = true
progressTrack.Parent = topFrame

local progressFill = Instance.new("Frame")
progressFill.Name = "Fill"
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BorderSizePixel = 0
progressFill.BackgroundColor3 = Color3.fromRGB(255, 174, 88)
progressFill.Parent = progressTrack
topFrame.Parent = screenGui

-- 2. POWER-UP STATUS CHIP
local powerUpFrame = Instance.new("Frame")
powerUpFrame.Name = "PowerUpFrame"
powerUpFrame.AnchorPoint = Vector2.new(0.5, 0)
powerUpFrame.Size = UDim2.new(0.92, 0, 0, 30)
powerUpFrame.Position = UDim2.new(0.5, 0, 0, 141)
powerUpFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
powerUpFrame.BackgroundTransparency = 0.3
powerUpFrame.BorderSizePixel = 0
powerUpFrame.Visible = false
local powerUpSize = Instance.new("UISizeConstraint")
powerUpSize.MaxSize = Vector2.new(360, 30)
powerUpSize.Parent = powerUpFrame

local puCorner = Instance.new("UICorner")
puCorner.CornerRadius = UDim.new(0, 8)
puCorner.Parent = powerUpFrame

local puLabel = Instance.new("TextLabel")
puLabel.Name = "PowerUpLabel"
puLabel.Size = UDim2.new(1, -20, 1, 0)
puLabel.Position = UDim2.new(0, 10, 0, 0)
puLabel.BackgroundTransparency = 1
puLabel.TextColor3 = Color3.fromRGB(255, 220, 50)
puLabel.Font = Enum.Font.GothamBold
puLabel.TextSize = 13
puLabel.Text = "⚡ POWER-UP AKTIV"
puLabel.Parent = powerUpFrame
powerUpFrame.Parent = screenGui

-- 3. COMBO & REWARD POPUP NOTIFICATION
local comboLabel = Instance.new("TextLabel")
comboLabel.Name = "ComboLabel"
comboLabel.AnchorPoint = Vector2.new(0.5, 0)
comboLabel.Size = UDim2.new(0.92, 0, 0, 44)
comboLabel.Position = UDim2.fromScale(0.5, 0.32)
comboLabel.BackgroundTransparency = 1
comboLabel.TextColor3 = Color3.fromRGB(255, 230, 0)
comboLabel.Font = Enum.Font.GothamBlack
comboLabel.TextSize = 20
comboLabel.Text = ""
comboLabel.Visible = false
comboLabel.TextWrapped = true
local comboSize = Instance.new("UISizeConstraint")
comboSize.MaxSize = Vector2.new(420, 44)
comboSize.Parent = comboLabel
comboLabel.Parent = screenGui

local function showPopup(text: string, color: Color3)
	comboLabel.Text = text
	comboLabel.TextColor3 = color
	comboLabel.TextTransparency = 0
	comboLabel.Visible = true

	local tween = TweenService:Create(comboLabel, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 1,
	})
	tween:Play()
	task.delay(0.95, function()
		if comboLabel.TextTransparency >= 0.95 then
			comboLabel.Visible = false
		end
	end)
end

-- 4. QUICK POWER-UP SHOP BAR (Bottom Left, Hotkeys [1-4])
local shopBar = Instance.new("Frame")
shopBar.Name = "ShopBar"
shopBar.Size = UDim2.new(0, 480, 0, 52)
shopBar.Position = UDim2.new(0, 20, 1, -72)
shopBar.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
shopBar.BackgroundTransparency = 0.2
shopBar.BorderSizePixel = 0

local shopCorner = Instance.new("UICorner")
shopCorner.CornerRadius = UDim.new(0, 10)
shopCorner.Parent = shopBar

local function createShopButton(name: string, text: string, color: Color3, xOffset: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(0, 108, 0, 36)
	btn.Position = UDim2.new(0, xOffset, 0, 8)
	btn.BackgroundColor3 = color
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Text = text
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn
	btn.Parent = shopBar
	return btn
end

local btnSpeed = createShopButton("BtnSpeed", "[1] ⚡ Speed (30 C)", Color3.fromRGB(0, 150, 255), 10)
local btnJump = createShopButton("BtnJump", "[2] 🦘 Sprung (40 C)", Color3.fromRGB(255, 140, 0), 126)
local btnShield = createShopButton("BtnShield", "[3] 🛡️ Schild (50 C)", Color3.fromRGB(0, 200, 100), 242)
local btnMagnet = createShopButton("BtnMagnet", "[4] 🧲 Magnet (60 C)", Color3.fromRGB(180, 50, 255), 358)
shopBar.Parent = screenGui

if shopBuyEvent then
	btnSpeed.MouseButton1Click:Connect(function() shopBuyEvent:FireServer("SpeedBoost") end)
	btnJump.MouseButton1Click:Connect(function() shopBuyEvent:FireServer("SuperJump") end)
	btnShield.MouseButton1Click:Connect(function() shopBuyEvent:FireServer("Shield") end)
	btnMagnet.MouseButton1Click:Connect(function() shopBuyEvent:FireServer("Magnet") end)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.One then shopBuyEvent:FireServer("SpeedBoost")
		elseif input.KeyCode == Enum.KeyCode.Two then shopBuyEvent:FireServer("SuperJump")
		elseif input.KeyCode == Enum.KeyCode.Three then shopBuyEvent:FireServer("Shield")
		elseif input.KeyCode == Enum.KeyCode.Four then shopBuyEvent:FireServer("Magnet")
		end
	end)
end

-- 5. RETENTION: TIMED PLAYTIME GIFT CRATE WIDGET (Top Left)
local giftButton = createStyledButton("BtnGift", "🎁 0:60", Color3.fromRGB(255, 170, 0), UDim2.new(0, 130, 0, 42), UDim2.new(0, 20, 0, 68))
giftButton.Parent = screenGui

local currentPlaytimeTierIdx = 1
local sessionStartTime = os.clock()

task.spawn(function()
	while true do
		task.wait(1.0)
		local elapsed = os.clock() - sessionStartTime
		local tier = RewardData.PLAYTIME_TIERS[currentPlaytimeTierIdx]
		if tier then
			local remain = math.max(0, math.floor(tier.RequiredSeconds - elapsed))
			if remain == 0 then
				giftButton.Text = "🎁 ABHOLEN!"
				giftButton.BackgroundColor3 = Color3.fromRGB(0, 230, 100)
			else
				local mins = math.floor(remain / 60)
				local secs = remain % 60
				giftButton.Text = string.format("🎁 %d:%02d", mins, secs)
				giftButton.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
			end
		else
			giftButton.Text = "🎁 ALLE GEHOLT!"
			giftButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
			break
		end
	end
end)

giftButton.MouseButton1Click:Connect(function()
	local tier = RewardData.PLAYTIME_TIERS[currentPlaytimeTierIdx]
	if not tier then return end
	local elapsed = os.clock() - sessionStartTime
	if elapsed >= tier.RequiredSeconds and rewardClaimEvent then
		rewardClaimEvent:FireServer("Playtime", currentPlaytimeTierIdx)
		currentPlaytimeTierIdx = math.min(#RewardData.PLAYTIME_TIERS + 1, currentPlaytimeTierIdx + 1)
	else
		showPopup("⏳ Kiste noch nicht bereit! Weiterspielen!", Color3.fromRGB(255, 200, 50))
	end
end)

-- 6. REBIRTH & STAT UPGRADES MENU MODAL (Top Right)
local btnOpenRebirth = createStyledButton("BtnOpenRebirth", "👑 REBIRTH & STATS", Color3.fromRGB(180, 50, 255), UDim2.new(0, 160, 0, 42), UDim2.new(1, -180, 0, 68))
btnOpenRebirth.Parent = screenGui

local modalRebirth = Instance.new("Frame")
modalRebirth.Name = "ModalRebirth"
modalRebirth.AnchorPoint = Vector2.new(0.5, 0.5)
modalRebirth.Size = UDim2.new(0, 460, 0, 360)
modalRebirth.Position = UDim2.new(0.5, 0, 0.5, 0)
modalRebirth.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
modalRebirth.BorderSizePixel = 0
modalRebirth.Visible = false
Instance.new("UICorner", modalRebirth).CornerRadius = UDim.new(0, 16)
local modalStroke = Instance.new("UIStroke", modalRebirth)
modalStroke.Color = Color3.fromRGB(180, 50, 255)
modalStroke.Thickness = 2
modalRebirth.Parent = screenGui

local modalTitle = Instance.new("TextLabel")
modalTitle.Size = UDim2.new(1, 0, 0, 40)
modalTitle.BackgroundTransparency = 1
modalTitle.TextColor3 = Color3.fromRGB(255, 215, 0)
modalTitle.Font = Enum.Font.GothamBlack
modalTitle.TextSize = 18
modalTitle.Text = "👑 REBIRTH PRESTIGE & STAT UPGRADES 👑"
modalTitle.Parent = modalRebirth

local btnCloseRebirth = createStyledButton("BtnClose", "✕", Color3.fromRGB(200, 40, 40), UDim2.new(0, 32, 0, 32), UDim2.new(1, -40, 0, 8))
btnCloseRebirth.Parent = modalRebirth
btnCloseRebirth.MouseButton1Click:Connect(function() modalRebirth.Visible = false end)

local rebirthInfoLabel = Instance.new("TextLabel")
rebirthInfoLabel.Size = UDim2.new(1, -40, 0, 45)
rebirthInfoLabel.Position = UDim2.new(0, 20, 0, 45)
rebirthInfoLabel.BackgroundTransparency = 1
rebirthInfoLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
rebirthInfoLabel.Font = Enum.Font.GothamMedium
rebirthInfoLabel.TextSize = 12
rebirthInfoLabel.Text = "Rebirth setzt deine Münzen zurück, verleiht GEMS und gibt permanente +25% Münz-Multiplikatoren!"
rebirthInfoLabel.TextWrapped = true
rebirthInfoLabel.Parent = modalRebirth

local btnDoRebirth = createStyledButton("BtnDoRebirth", "👑 REBIRTH DURCHFÜHREN", Color3.fromRGB(255, 170, 0), UDim2.new(1, -40, 0, 44), UDim2.new(0, 20, 0, 95))
btnDoRebirth.Parent = modalRebirth

btnDoRebirth.MouseButton1Click:Connect(function()
	if rebirthRequestEvent then
		local result = rebirthRequestEvent:InvokeServer()
		if result and result.Success then
			showPopup(string.format("👑 REBIRTH #%d ERFOLGREICH! +%d GEMS!", result.NewRebirths, result.NewGems), Color3.fromRGB(255, 215, 0))
		else
			local err = result and result.Error or "Unknown"
			local req = result and result.Required or "?"
			showPopup("❌ Nicht genug Münzen für Rebirth! (Benötigt: " .. tostring(req) .. ")", Color3.fromRGB(255, 60, 60))
		end
	end
end)

-- Stat Upgrade Buttons (Gems)
local statHeader = Instance.new("TextLabel")
statHeader.Size = UDim2.new(1, 0, 0, 30)
statHeader.Position = UDim2.new(0, 20, 0, 150)
statHeader.BackgroundTransparency = 1
statHeader.TextColor3 = Color3.fromRGB(0, 230, 255)
statHeader.Font = Enum.Font.GothamBold
statHeader.TextSize = 14
statHeader.Text = "💎 PERMANENTE STAT-UPGRADES (MIT GEMS) 💎"
statHeader.Parent = modalRebirth

local function createStatUpgradeBtn(statName: string, labelText: string, yPos: number): TextButton
	local btn = createStyledButton("BtnStat_" .. statName, labelText, Color3.fromRGB(35, 40, 55), UDim2.new(1, -40, 0, 38), UDim2.new(0, 20, 0, yPos))
	btn.Parent = modalRebirth
	btn.MouseButton1Click:Connect(function()
		if upgradeStatEvent then
			local res = upgradeStatEvent:InvokeServer(statName)
			if res and res.Success then
				showPopup(string.format("⚡ %s AUF LEVEL %d VERBESSERT!", statName, res.NewLevel), Color3.fromRGB(0, 255, 180))
			else
				local req = res and res.Required or "?"
				showPopup("❌ Nicht genug Gems! (Kosten: " .. tostring(req) .. " Gems)", Color3.fromRGB(255, 60, 60))
			end
		end
	end)
	return btn
end

createStatUpgradeBtn("BaseSpeed", "⚡ Tempo Upgrade (+1.5 Studs/s)", 185)
createStatUpgradeBtn("JumpPower", "🦘 Sprungkraft Upgrade (+2.0 Jump)", 228)
createStatUpgradeBtn("MagnetRange", "🧲 Passiver Magnet-Radius (+2.5 Studs)", 271)
createStatUpgradeBtn("Luck", "🍀 Ei-Glücks-Multiplikator (+10% Luck)", 314)

btnOpenRebirth.MouseButton1Click:Connect(function()
	modalRebirth.Visible = not modalRebirth.Visible
end)

-- 7. EGG HATCHING & PET INVENTORY MODAL (Top Right below Rebirth)
local btnOpenPets = createStyledButton("BtnOpenPets", "🥚 EIER & PETS", Color3.fromRGB(0, 200, 255), UDim2.new(0, 160, 0, 42), UDim2.new(1, -180, 0, 116))
btnOpenPets.Parent = screenGui

local modalPets = Instance.new("Frame")
modalPets.Name = "ModalPets"
modalPets.AnchorPoint = Vector2.new(0.5, 0.5)
modalPets.Size = UDim2.new(0, 520, 0, 380)
modalPets.Position = UDim2.new(0.5, 0, 0.5, 0)
modalPets.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
modalPets.BorderSizePixel = 0
modalPets.Visible = false
Instance.new("UICorner", modalPets).CornerRadius = UDim.new(0, 16)
local petStroke = Instance.new("UIStroke", modalPets)
petStroke.Color = Color3.fromRGB(0, 200, 255)
petStroke.Thickness = 2
modalPets.Parent = screenGui

local petTitle = Instance.new("TextLabel")
petTitle.Size = UDim2.new(1, 0, 0, 40)
petTitle.BackgroundTransparency = 1
petTitle.TextColor3 = Color3.fromRGB(0, 230, 255)
petTitle.Font = Enum.Font.GothamBlack
petTitle.TextSize = 18
petTitle.Text = "🥚 EIER ÖFFNEN & BEGLEITER-PETS 🐾"
petTitle.Parent = modalPets

local btnClosePets = createStyledButton("BtnClosePets", "✕", Color3.fromRGB(200, 40, 40), UDim2.new(0, 32, 0, 32), UDim2.new(1, -40, 0, 8))
btnClosePets.Parent = modalPets
btnClosePets.MouseButton1Click:Connect(function() modalPets.Visible = false end)

local function createEggHatchBtn(eggId: string, name: string, costStr: string, color: Color3, xPos: number): TextButton
	local btn = createStyledButton("BtnEgg_" .. eggId, string.format("%s\n%s", name, costStr), color, UDim2.new(0, 150, 0, 70), UDim2.new(0, xPos, 0, 50))
	btn.Parent = modalPets
	btn.MouseButton1Click:Connect(function()
		if hatchEggEvent then
			showPopup("🥚 Ei wird ausgebrütet...", Color3.fromRGB(255, 255, 255))
			local res = hatchEggEvent:InvokeServer(eggId)
			if res and res.Success and res.Pet then
				local pet = res.Pet
				local rarityColor = PetData.RARITIES[pet.Rarity] and PetData.RARITIES[pet.Rarity].Color or Color3.fromRGB(255, 215, 0)
				showPopup(string.format("✨ NEUES PET GEZOGEN: [%s] %s! (+%.1fx Münzen) ✨", pet.Rarity, pet.Name, pet.CoinMultiplier), rarityColor)
			else
				local req = res and res.Required or "?"
				showPopup("❌ Ausbrüten fehlgeschlagen! (Bedarf: " .. tostring(req) .. ")", Color3.fromRGB(255, 60, 60))
			end
		end
	end)
	return btn
end

createEggHatchBtn("LavaEgg", "🔥 LAVA EGG", "250 Münzen", Color3.fromRGB(255, 100, 0), 20)
createEggHatchBtn("CyberEgg", "⚡ CYBER EGG", "1,500 C (Reb 1)", Color3.fromRGB(0, 170, 255), 185)
createEggHatchBtn("VoidEgg", "🌌 VOID EGG", "100 Gems (Reb 3)", Color3.fromRGB(170, 0, 255), 350)

local petInfo = Instance.new("TextLabel")
petInfo.Size = UDim2.new(1, -40, 0, 30)
petInfo.Position = UDim2.new(0, 20, 0, 135)
petInfo.BackgroundTransparency = 1
petInfo.TextColor3 = Color3.fromRGB(255, 215, 0)
petInfo.Font = Enum.Font.GothamBold
petInfo.TextSize = 13
petInfo.Text = "🐾 Ausgerüstete Pets folgen dir im Rennen & verdoppeln deine Münzen! (Max 3)"
petInfo.Parent = modalPets

btnOpenPets.MouseButton1Click:Connect(function()
	modalPets.Visible = not modalPets.Visible
end)

-- 8. FEVER MODE RAINBOW VIGNETTE (Screen Juiciness)
local feverFrame = Instance.new("Frame")
feverFrame.Name = "FeverVignette"
feverFrame.Size = UDim2.new(1, 0, 1, 0)
feverFrame.BackgroundTransparency = 1
feverFrame.BorderSizePixel = 0
feverFrame.Visible = false

local feverStroke = Instance.new("UIStroke")
feverStroke.Color = Color3.fromRGB(255, 215, 0)
feverStroke.Thickness = 6
feverStroke.Transparency = 0.3
feverStroke.Parent = feverFrame
feverFrame.Parent = screenGui

-- 9. NETWORK EVENT LISTENERS
local hasResult = false
local raceActive = false
local resultTitle = ""
local stageNames = {lanes = "Spur wechseln", jump = "Über die Hürde springen", slide = "Unter der Schranke rutschen"}
local keyboardHints = {lanes = "A/D · Folge der Münzspur", jump = "Leertaste · Spring kurz vor der Hürde", slide = "S · Rutsch kurz vor der Schranke"}
local touchHints = {lanes = "Wische zur Seite · Folge den Münzen", jump = "Wische kurz vor der Hürde nach oben", slide = "Wische kurz vor der Schranke nach unten"}
local lossTitles = {lava = "Die Lava hat dich eingeholt", obstacle = "Am Hindernis ausgeschieden", fall = "Von der Strecke gefallen", time = "Zeit abgelaufen"}

local function controlsHint(stage: string): string
	local hints = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then touchHints else keyboardHints
	return hints[stage] or ""
end

local shopScale = Instance.new("UIScale", shopBar)
local rebirthScale = Instance.new("UIScale", modalRebirth)
local petsScale = Instance.new("UIScale", modalPets)
local lobbyButtons = {giftButton, btnOpenRebirth, btnOpenPets}
local wideSizes = {130, 160, 160}
local widePositions = {
	UDim2.fromOffset(20, 68), UDim2.new(1, -180, 0, 68), UDim2.new(1, -180, 0, 116),
}

local function fitView()
	local size = screenGui.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then return end
	local narrow = size.X < 820 or UserInputService.PreferredInput == Enum.PreferredInput.Touch
	topFrame.Position = UDim2.new(0.5, 0, 0, if narrow then 12 else 68)
	powerUpFrame.Position = UDim2.new(0.5, 0, 0, if narrow then 84 else 141)
	shopBar.AnchorPoint = if narrow then Vector2.new(0.5, 1) else Vector2.zero
	shopBar.Position = if narrow then UDim2.new(0.5, 0, 1, -12) else UDim2.new(0, 20, 1, -72)
	shopScale.Scale = math.min(1, (size.X - 24) / 480)
	rebirthScale.Scale = math.min(1, (size.X - 24) / 460, (size.Y - 24) / 360)
	petsScale.Scale = math.min(1, (size.X - 24) / 520, (size.Y - 24) / 380)
	for index, button in ipairs(lobbyButtons) do
		button.Size = if narrow then UDim2.new(0.3, 0, 0, 38) else UDim2.fromOffset(wideSizes[index], 42)
		button.Position = if narrow then UDim2.new(0.034 + (index - 1) * 0.316, 0, 0, 87) else widePositions[index]
		button.TextSize = if narrow then 10 else 13
		button.Visible = not narrow or not raceActive
	end
end

local function showWaitingForNextRace()
	if not raceActive and not hasResult and workspace:GetAttribute("LavaRunnerRaceInProgress") == true then
		waveLabel.Text = "Auf der Strecke läuft gerade eine Runde"
		statusLabel.Text = "Du startest bei der nächsten Runde."
	end
end

if roundStateEvent then
	roundStateEvent.OnClientEvent:Connect(function(state: unknown, p1: unknown, p2: unknown, p3: unknown)
		if state == "Intermission" then
			raceActive = false
			if hasResult then
				waveLabel.Text = string.format("%s · Neu in %s s", resultTitle, tostring(p1))
			else
				progressFill.Size = UDim2.fromScale(0, 1)
				waveLabel.Text = string.format("Nächster Lauf in %s s", tostring(p1))
				waveLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
				statusLabel.Text = "Erreiche das Ziel vor der Lava."
				bannerStroke.Color = Color3.fromRGB(0, 170, 255)
			end
			powerUpFrame.Visible = false
			feverFrame.Visible = false
			fitView()
		elseif state == "RoundStart" then
			hasResult = false
			raceActive = true
			modalRebirth.Visible = false
			modalPets.Visible = false
			progressFill.Size = UDim2.fromScale(0, 1)
			waveLabel.Text = "Übung 1/3 · Spur wechseln"
			waveLabel.TextColor3 = Color3.fromRGB(255, 170, 0)
			statusLabel.Text = controlsHint("lanes")
			bannerStroke.Color = Color3.fromRGB(255, 100, 0)
			fitView()
		elseif state == "Active" then
			if not raceActive then
				raceActive = true
				hasResult = false
				fitView()
			end
			local character = localPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not root or not root:IsA("BasePart") then return end
			local distance = math.clamp(GameConfig.TRACK_START_Z - root.Position.Z, 0, GameConfig.TRACK_LENGTH)
			local lavaDistance = math.max(0, math.floor((tonumber(p2) or root.Position.Z) - root.Position.Z - 5))
			progressFill.Size = UDim2.fromScale(distance / GameConfig.TRACK_LENGTH, 1)
			progressFill.BackgroundColor3 = if lavaDistance < 18 then Color3.fromRGB(255, 86, 66) else Color3.fromRGB(255, 174, 88)
			local stage = if typeof(p3) == "string" then p3 else "race"
			local tutorialLabel = stageNames[stage]
			if tutorialLabel then
				local stageNumber = if stage == "lanes" then 1 elseif stage == "jump" then 2 else 3
				waveLabel.Text = string.format("Übung %d/3 · %s", stageNumber, tutorialLabel)
				statusLabel.Text = controlsHint(stage)
			else
				local label = if stage == "sprint" then "Zielsprint" else "Bis zum Ziel"
				waveLabel.Text = string.format("%s · %d%% · %s s", label, math.floor(100 * distance / GameConfig.TRACK_LENGTH), tostring(p1))
				statusLabel.Text = string.format("Lava %d Studs hinter dir", lavaDistance)
			end
			waveLabel.TextColor3 = Color3.fromRGB(255, 170, 0)
			bannerStroke.Color = Color3.fromRGB(255, 100, 0)
		elseif state == "RunResult" and typeof(p1) == "table" then
			hasResult = true
			raceActive = false
			local distance = tonumber(p1.distance) or 0
			progressFill.Size = UDim2.fromScale(math.clamp(distance / GameConfig.TRACK_LENGTH, 0, 1), 1)
			resultTitle = if p1.won then "Ziel erreicht" else lossTitles[tostring(p1.failure)] or "Lauf beendet"
			waveLabel.Text = if p1.won then resultTitle .. " · +250 Münzen und 5 Gems" else resultTitle
			local bonus = tonumber(p1.bonusCoins) or 0
			local bonusText = if bonus > 0 then string.format(" (%d Bonus)", bonus) else ""
			statusLabel.Text = string.format("%d Studs · %d Münzen%s%s", distance, tonumber(p1.coins) or 0,
				bonusText, if p1.newBest then " · REKORD" else "")
			waveLabel.TextColor3 = Color3.fromRGB(255, 215, 118)
			bannerStroke.Color = Color3.fromRGB(255, 180, 80)
			powerUpFrame.Visible = false
			feverFrame.Visible = false
			fitView()
		elseif state == "RoundEnd" and not hasResult then
			waveLabel.Text = tostring(p1)
			waveLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
			bannerStroke.Color = Color3.fromRGB(150, 150, 150)
			powerUpFrame.Visible = false
			feverFrame.Visible = false
		end
	end)
end

if powerUpEvent then
	powerUpEvent.OnClientEvent:Connect(function(puType: unknown, duration: unknown)
		local pStr = tostring(puType)
		powerUpFrame.Visible = true
		if pStr == "Shield" then
			puLabel.Text = "🛡️ SCHUTZSCHILD AKTIV: Hält 1 Treffer ab!"
			puLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
		elseif pStr == "Magnet" then
			puLabel.Text = string.format("🧲 MÜNZ-MAGNET AKTIV (%ss): Zieht alle Münzen an!", tostring(duration))
			puLabel.TextColor3 = Color3.fromRGB(180, 100, 255)
		elseif pStr == "Boost" then
			puLabel.Text = string.format("⚡ SPEED-BOOST AKTIV (%ss): +40%% Tempo!", tostring(duration))
			puLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
		elseif pStr == "Double" then
			puLabel.Text = string.format("⭐ 2X MULTIPLIKATOR (%ss): Doppelte Münzen!", tostring(duration))
			puLabel.TextColor3 = Color3.fromRGB(255, 100, 200)
		end
		showPopup("✨ " .. pStr:upper() .. " AKTIVIERT! ✨", Color3.fromRGB(0, 255, 220))
	end)
end

if playerActionEvent then
	playerActionEvent.OnClientEvent:Connect(function(action: unknown, p1: unknown, p2: unknown, p3: unknown, isBonus: unknown)
		if action == "CoinChime" then
			if typeof(p3) == "Instance" and p3:IsA("BasePart") then p3.LocalTransparencyModifier = 1 end
			local streak = typeof(p1) == "number" and p1 or 1
			local val = typeof(p2) == "number" and p2 or 1
			if isBonus == true then
				showPopup(string.format("+%d BONUSMÜNZEN", val), Color3.fromRGB(228, 163, 255))
			elseif streak >= GameConfig.FEVER_STREAK_THRESHOLD then
				feverFrame.Visible = true
				showPopup(string.format("🌈 FEVER MODE! %dER KOMBO! (+%d MÜNZEN)", streak, val), Color3.fromRGB(255, 100, 255))
			elseif streak % 5 == 0 then
				showPopup(string.format("🎵 %dER MÜNZ-KOMBO! (+%d)", streak, val), Color3.fromRGB(255, 215, 0))
			end
		elseif action == "ShieldAbsorb" then
			showPopup("🛡️ SCHILD HAT TREFFER ABGEWEHRT!", Color3.fromRGB(0, 255, 150))
		elseif action == "ObstacleStun" then
			feverFrame.Visible = false
			showPopup(string.format("Hindernis getroffen · -%d HP", tonumber(p1) or 0), Color3.fromRGB(255, 80, 65))
		elseif action == "PracticeHit" and typeof(p1) == "string" then
			showPopup(controlsHint(p1), Color3.fromRGB(160, 242, 255))
		elseif action == "RebirthCelebration" then
			showPopup(string.format("👑 REBIRTH #%s FREIGESCHALTET! +%s GEMS! 👑", tostring(p1), tostring(p2)), Color3.fromRGB(255, 215, 0))
		elseif action == "PlaytimeClaimSuccess" then
			showPopup(string.format("🎁 KISTE EINGELÖST: +%s Münzen, +%s Gems! 🎁", tostring(p2), tostring(p3)), Color3.fromRGB(0, 255, 150))
		end
	end)
end

screenGui.Parent = playerGui
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitView)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(fitView)
workspace:GetAttributeChangedSignal("LavaRunnerRaceInProgress"):Connect(showWaitingForNextRace)
fitView()
showWaitingForNextRace()
print("[LavaHUD] Runner Champions: Lava Rush HUD loaded successfully.")
