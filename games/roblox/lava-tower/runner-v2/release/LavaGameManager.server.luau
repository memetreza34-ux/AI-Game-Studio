--!strict
-- LavaGameManager.luau
-- Server-Authoritative Runner Champions: Lava Rush Game Manager.
-- Features: 3-Lane Highway Loop, Chasing Lava, Leaderstats (Wins, Coins, HighDist, Rebirths, Gems),
-- DataStore v2 Persistence, Rebirth & Prestige Upgrades, Egg Hatching Gacha (18 Pets),
-- Follower Pet Multipliers, Playtime Retention Crates, Winner Podium, and Global Leaderboards.

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local DataStoreService = game:GetService("DataStoreService")

Players.RespawnTime = 2.5

local RACER_COLLISION_GROUP = "LavaRunnerRacers"
if not PhysicsService:IsCollisionGroupRegistered(RACER_COLLISION_GROUP) then
	PhysicsService:RegisterCollisionGroup(RACER_COLLISION_GROUP)
end
PhysicsService:CollisionGroupSetCollidable(RACER_COLLISION_GROUP, RACER_COLLISION_GROUP, false)

local function configureCharacter(character: Model)
	local function assignGroup(part: Instance)
		if part:IsA("BasePart") then part.CollisionGroup = RACER_COLLISION_GROUP end
	end
	for _, part in ipairs(character:GetDescendants()) do assignGroup(part) end
	character.DescendantAdded:Connect(assignGroup)
end

-- Shared Config & Data Modules
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig", 10) :: ModuleScript)
local PetData = require(ReplicatedStorage:WaitForChild("PetData", 10) :: ModuleScript)
local RewardData = require(ReplicatedStorage:WaitForChild("RewardData", 10) :: ModuleScript)
local RunnerCourse = require(script.Parent.RunnerCourse)

-- Remote Events & Functions
local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local roundStateEvent = remotes and remotes:WaitForChild("RoundStateEvent", 5) :: RemoteEvent?
local shopBuyEvent = remotes and remotes:WaitForChild("ShopBuyEvent", 5) :: RemoteEvent?
local powerUpEvent = remotes and remotes:WaitForChild("PowerUpEvent", 5) :: RemoteEvent?
local playerActionEvent = remotes and remotes:WaitForChild("PlayerActionEvent", 5) :: RemoteEvent?
local petActionEvent = remotes and remotes:WaitForChild("PetActionEvent", 5) :: RemoteEvent?
local rewardClaimEvent = remotes and remotes:WaitForChild("RewardClaimEvent", 5) :: RemoteEvent?
local equipAuraEvent = remotes and remotes:WaitForChild("EquipAuraEvent", 5) :: RemoteEvent?

local rebirthRequestEvent = remotes and remotes:WaitForChild("RebirthRequestEvent", 5) :: RemoteFunction?
local upgradeStatEvent = remotes and remotes:WaitForChild("UpgradeStatEvent", 5) :: RemoteFunction?
local hatchEggEvent = remotes and remotes:WaitForChild("HatchEggEvent", 5) :: RemoteFunction?

-- World References
local chasingLava = Workspace:WaitForChild("ChasingLava", 10) :: BasePart?
local trophyGoal = Workspace:WaitForChild("TrophyWinGoal", 10) :: BasePart?
local lobbyPodium = Workspace:FindFirstChild("LobbyPodium") :: Model? or Workspace:FindFirstChild("LobbyPodium") :: Folder?

-- DataStore Setup
local okStore, statStore = pcall(function()
	return DataStoreService:GetDataStore("RunnerChampions_v3")
end)

-- Player State Types
export type PetRecord = {
	Id: string,
	Name: string,
	Rarity: string,
	CoinMultiplier: number,
	LuckMultiplier: number,
}

export type PlayerState = {
	activeShield: boolean,
	magnetExpiry: number,
	boostExpiry: number,
	doubleExpiry: number,
	distance: number,
	comboStreak: number,
	petCoinMultiplier: number,
	petLuckMultiplier: number,
	upgrades: {[string]: number},
	inventory: {PetRecord},
	equippedPets: {string},
	equippedAura: string?,
	playtimeClaims: {[number]: boolean},
	joinTime: number,
}

local playerStates: {[Player]: PlayerState} = {}
type Run = {
	character: Model, root: BasePart, humanoid: Humanoid, distance: number, coins: number,
	bonusCoins: number, failure: string?,
}
local runs: {[Player]: Run} = {}

local function getOrCreateState(player: Player): PlayerState
	if not playerStates[player] then
		playerStates[player] = {
			activeShield = false,
			magnetExpiry = 0,
			boostExpiry = 0,
			doubleExpiry = 0,
			distance = 0,
			comboStreak = 0,
			petCoinMultiplier = 1.0,
			petLuckMultiplier = 1.0,
			upgrades = {
				BaseSpeed = 0,
				JumpPower = 0,
				MagnetRange = 0,
				Luck = 0,
			},
			inventory = {},
			equippedPets = {},
			equippedAura = nil,
			playtimeClaims = {},
			joinTime = os.clock(),
		}
	end
	return playerStates[player]
end

-- Recalculate Active Pet Multipliers
local function recalculatePetMultipliers(state: PlayerState)
	local coinMult = 1.0
	local luckMult = 1.0

	for _, equippedId in state.equippedPets do
		for _, pet in state.inventory do
			if pet.Id == equippedId then
				coinMult += (pet.CoinMultiplier - 1.0)
				luckMult += (pet.LuckMultiplier - 1.0)
				break
			end
		end
	end

	state.petCoinMultiplier = math.max(1.0, coinMult)
	state.petLuckMultiplier = math.max(1.0, luckMult)
end

-- Update SurfaceGui on Podium Parts
local function updatePodiumWinners(winner1: string?, winner2: string?, winner3: string?)
	if not lobbyPodium then return end
	local p1 = lobbyPodium:FindFirstChild("Podium_1st") :: BasePart?
	local p2 = lobbyPodium:FindFirstChild("Podium_2nd") :: BasePart?
	local p3 = lobbyPodium:FindFirstChild("Podium_3rd") :: BasePart?

	local function setPartText(part: BasePart?, text: string)
		if not part then return end
		local sg = part:FindFirstChildOfClass("SurfaceGui")
		if sg then
			local label = sg:FindFirstChildOfClass("TextLabel")
			if label then
				label.Text = text
			end
		end
	end

	setPartText(p1, string.format("★ 1ST PLACE ★\n🏆 %s 🏆", winner1 or "Awaiting Champ..."))
	setPartText(p2, string.format("★ 2ND PLACE ★\n🥈 %s 🥈", winner2 or "Awaiting Runner..."))
	setPartText(p3, string.format("★ 3RD PLACE ★\n🥉 %s 🥉", winner3 or "Awaiting Runner..."))
end

-- Initialize Player Leaderstats & DataStore
Players.PlayerAdded:Connect(function(player: Player)
	player.CharacterAdded:Connect(configureCharacter)
	if player.Character then configureCharacter(player.Character) end
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = 0
	wins.Parent = leaderstats

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats

	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = 0
	rebirths.Parent = leaderstats

	local gems = Instance.new("IntValue")
	gems.Name = "Gems"
	gems.Value = 0
	gems.Parent = leaderstats

	local distanceVal = Instance.new("IntValue")
	distanceVal.Name = "HighDistance"
	distanceVal.Value = 0
	distanceVal.Parent = leaderstats

	local state = getOrCreateState(player)

	-- Safe DataStore Load
	if okStore and statStore then
		local ok, saved = pcall(function()
			return statStore:GetAsync("p_" .. tostring(player.UserId))
		end)
		if ok and type(saved) == "table" then
			wins.Value = saved.Wins or 0
			coins.Value = saved.Coins or 0
			rebirths.Value = saved.Rebirths or 0
			gems.Value = saved.Gems or 0
			distanceVal.Value = saved.HighDistance or 0

			if type(saved.Upgrades) == "table" then
				for k, v in saved.Upgrades do
					if type(v) == "number" then
						state.upgrades[k] = v
					end
				end
			end
			if type(saved.Inventory) == "table" then
				state.inventory = saved.Inventory
			end
			if type(saved.EquippedPets) == "table" then
				state.equippedPets = saved.EquippedPets
			end
			state.equippedAura = saved.EquippedAura
			recalculatePetMultipliers(state)
		end
	end
end)

-- Safe DataStore Save on Exit
Players.PlayerRemoving:Connect(function(player: Player)
	runs[player] = nil
	local state = playerStates[player]
	if okStore and statStore and state then
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local wins = leaderstats:FindFirstChild("Wins") :: IntValue?
			local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
			local rebirths = leaderstats:FindFirstChild("Rebirths") :: IntValue?
			local gems = leaderstats:FindFirstChild("Gems") :: IntValue?
			local dist = leaderstats:FindFirstChild("HighDistance") :: IntValue?

			pcall(function()
				statStore:SetAsync("p_" .. tostring(player.UserId), {
					Wins = wins and wins.Value or 0,
					Coins = coins and coins.Value or 0,
					Rebirths = rebirths and rebirths.Value or 0,
					Gems = gems and gems.Value or 0,
					HighDistance = dist and dist.Value or 0,
					Upgrades = state.upgrades,
					Inventory = state.inventory,
					EquippedPets = state.equippedPets,
					EquippedAura = state.equippedAura,
				})
			end)
		end
	end
	playerStates[player] = nil
end)

-- Power-Up Award Helper
local function awardPowerUp(player: Player, powerType: string, duration: number)
	local state = getOrCreateState(player)
	local now = os.clock()

	if powerType == "Shield" then
		state.activeShield = true
		if powerUpEvent then
			powerUpEvent:FireClient(player, "Shield", 999)
		end
	elseif powerType == "Magnet" then
		state.magnetExpiry = now + duration
		if powerUpEvent then
			powerUpEvent:FireClient(player, "Magnet", duration)
		end
	elseif powerType == "Boost" then
		state.boostExpiry = now + duration
		if powerUpEvent then
			powerUpEvent:FireClient(player, "Boost", duration)
		end
	elseif powerType == "Double" then
		state.doubleExpiry = now + duration
		if powerUpEvent then
			powerUpEvent:FireClient(player, "Double", duration)
		end
	end
end

-- 1. Coin Collection Handler with Rebirth & Pet Multipliers
local function collectCoin(player: Player, coinPart: BasePart, baseValue: number)
	local run = runs[player]
	if not run then return end

	local state = getOrCreateState(player)
	local isDouble = os.clock() < state.doubleExpiry

	local leaderstats = player:FindFirstChild("leaderstats")
	local currentRebirths = 0
	if leaderstats then
		local rVal = leaderstats:FindFirstChild("Rebirths") :: IntValue?
		if rVal then currentRebirths = rVal.Value end
	end

	local rebirthMult = GameConfig.getRebirthMultiplier(currentRebirths)
	local petMult = state.petCoinMultiplier or 1.0
	local baseVal = if isDouble then baseValue * 2 else baseValue
	local finalValue = math.max(1, math.floor(baseVal * rebirthMult * petMult))
	run.coins += finalValue
	if baseValue > 1 then run.bonusCoins += finalValue end

	if leaderstats then
		local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
		if coins then
			coins.Value += finalValue
		end
	end

	state.comboStreak += 1
	if playerActionEvent then
		playerActionEvent:FireClient(player, "CoinChime", state.comboStreak, finalValue, coinPart, baseValue > 1)
	end
end

-- Obstacle Hit Handler
local function handleObstacleHit(player: Player, _obstacle: BasePart, damageAmount: number)
	local state = getOrCreateState(player)
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChild("Humanoid") :: Humanoid?
	if not hum or hum.Health <= 0 then return end

	if state.activeShield then
		state.activeShield = false
		if playerActionEvent then
			playerActionEvent:FireClient(player, "ShieldAbsorb")
		end
		return
	end

	hum:TakeDamage(damageAmount)
	local run = runs[player]
	if run and hum.Health <= 0 then run.failure = "obstacle" end
	state.comboStreak = 0

	if playerActionEvent then
		playerActionEvent:FireClient(player, "ObstacleStun", damageAmount)
	end
end

-- Chasing Lava Kill Touch
if chasingLava then
	chasingLava.Touched:Connect(function(hit: BasePart)
		local char = hit.Parent
		if not char or not char:IsA("Model") then return end
		local player = Players:GetPlayerFromCharacter(char)
		local run = player and runs[player]
		if run and run.character == char and run.humanoid.Health > 0 then
			run.failure = "lava"
			run.humanoid.Health = 0
		end
	end)
end

-- Win Touch Detection
local roundWinner: string? = nil
local roundActive = false

local function finishRun(player: Player, won: boolean)
	local run = runs[player]
	if not run then return end
	runs[player] = nil
	player:SetAttribute("LavaRunnerActive", false)
	local totalDistance = GameConfig.TRACK_LENGTH
	local distance = if won then totalDistance else run.distance
	local leaderstats = player:FindFirstChild("leaderstats")
	local best = leaderstats and leaderstats:FindFirstChild("HighDistance")
	local newBest = best and best:IsA("IntValue") and distance > best.Value or false
	if best and best:IsA("IntValue") and newBest then best.Value = distance end
	if won then
		if not roundWinner then
			roundWinner = player.Name
			updatePodiumWinners(player.Name, nil, nil)
		end
		if leaderstats then
			local wins = leaderstats:FindFirstChild("Wins")
			local coins = leaderstats:FindFirstChild("Coins")
			local gems = leaderstats:FindFirstChild("Gems")
			if wins and wins:IsA("IntValue") then wins.Value += 1 end
			if coins and coins:IsA("IntValue") then coins.Value += 250 end
			if gems and gems:IsA("IntValue") then gems.Value += 5 end
		end
		run.root.CFrame = CFrame.new(GameConfig.LOBBY_SPAWN)
		run.root.AssemblyLinearVelocity = Vector3.zero
		run.humanoid.WalkSpeed = 16
		run.humanoid.JumpPower = 50
	end
	if roundStateEvent then
		roundStateEvent:FireClient(player, "RunResult", {
			won = won, distance = distance, coins = run.coins, bonusCoins = run.bonusCoins,
			newBest = newBest, failure = run.failure,
		})
	end
end

if trophyGoal then
	trophyGoal.Touched:Connect(function(hit: BasePart)
		if not roundActive then return end
		local char = hit.Parent
		if not char or not char:IsA("Model") then return end
		local player = Players:GetPlayerFromCharacter(char)
		local run = player and runs[player]
		if player and run and run.character == char and run.humanoid.Health > 0 then
			finishRun(player, true)
		end
	end)
end

-- Quick Shop Power-Up Handler
if shopBuyEvent then
	shopBuyEvent.OnServerEvent:Connect(function(player: Player, itemType: unknown)
		if typeof(itemType) ~= "string" then return end
		local leaderstats = player:FindFirstChild("leaderstats")
		if not leaderstats then return end
		local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
		if not coins then return end

		if itemType == "SpeedBoost" and coins.Value >= 30 then
			coins.Value -= 30
			awardPowerUp(player, "Boost", 8)
		elseif itemType == "SuperJump" and coins.Value >= 40 then
			coins.Value -= 40
			awardPowerUp(player, "Boost", 12)
		elseif itemType == "Shield" and coins.Value >= 50 then
			coins.Value -= 50
			awardPowerUp(player, "Shield", 999)
		elseif itemType == "Magnet" and coins.Value >= 60 then
			coins.Value -= 60
			awardPowerUp(player, "Magnet", 15)
		end
	end)
end

-- 2. REBIRTH REMOTE HANDLER (Coins -> Gems & Permanent Multiplier)
if rebirthRequestEvent then
	rebirthRequestEvent.OnServerInvoke = function(player: Player)
		local leaderstats = player:FindFirstChild("leaderstats")
		if not leaderstats then return {Success = false, Error = "NoLeaderstats"} end

		local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
		local rebirths = leaderstats:FindFirstChild("Rebirths") :: IntValue?
		local gems = leaderstats:FindFirstChild("Gems") :: IntValue?
		if not coins or not rebirths or not gems then
			return {Success = false, Error = "MissingValues"}
		end

		local cost = GameConfig.getRebirthCost(rebirths.Value)
		if coins.Value < cost then
			return {Success = false, Error = "NotEnoughCoins", Required = cost}
		end

		coins.Value = 0 -- Reset coins upon Rebirth
		rebirths.Value += 1
		local gemsAwarded = GameConfig.getGemsAwarded(rebirths.Value)
		gems.Value += gemsAwarded

		local tier = GameConfig.getRebirthTier(rebirths.Value)
		if playerActionEvent then
			playerActionEvent:FireClient(player, "RebirthCelebration", rebirths.Value, gemsAwarded, tier.Name)
		end

		return {
			Success = true,
			NewRebirths = rebirths.Value,
			NewGems = gems.Value,
			TierName = tier.Name,
			Multiplier = GameConfig.getRebirthMultiplier(rebirths.Value),
		}
	end
end

-- 3. PERMANENT STAT UPGRADES (Gems -> Speed, Jump, Magnet, Luck)
if upgradeStatEvent then
	upgradeStatEvent.OnServerInvoke = function(player: Player, rawStatName: unknown)
		if typeof(rawStatName) ~= "string" then return {Success = false, Error = "InvalidStat"} end
		local statKey = GameConfig.normalizeStatName(rawStatName)
		local upgradeInfo = GameConfig.UPGRADES[statKey]
		if not upgradeInfo then return {Success = false, Error = "UnknownUpgrade"} end

		local state = getOrCreateState(player)
		local currentLevel = state.upgrades[statKey] or 0
		if currentLevel >= upgradeInfo.MaxLevel then
			return {Success = false, Error = "MaxLevelReached"}
		end

		local leaderstats = player:FindFirstChild("leaderstats")
		local gems = leaderstats and leaderstats:FindFirstChild("Gems") :: IntValue?
		if not gems then return {Success = false, Error = "NoGemsValue"} end

		local cost = GameConfig.getUpgradeCost(statKey, currentLevel)
		if gems.Value < cost then
			return {Success = false, Error = "NotEnoughGems", Required = cost}
		end

		gems.Value -= cost
		currentLevel += 1
		state.upgrades[statKey] = currentLevel

		-- Apply attribute to Character Humanoid if Speed or Jump
		local char = player.Character
		local hum = char and char:FindFirstChild("Humanoid") :: Humanoid?
		if hum then
			if statKey == "BaseSpeed" then
				hum.WalkSpeed = GameConfig.getUpgradeValue("BaseSpeed", currentLevel)
			elseif statKey == "JumpPower" then
				hum.UseJumpPower = true
				hum.JumpPower = GameConfig.getUpgradeValue("JumpPower", currentLevel)
			end
		end

		return {
			Success = true,
			Stat = statKey,
			NewLevel = currentLevel,
			NewValue = GameConfig.getUpgradeValue(statKey, currentLevel),
			GemsRemaining = gems.Value,
		}
	end
end

-- 4. EGG HATCHING GACHA (Common -> Secret 0.1% with Luck Scaling)
if hatchEggEvent then
	hatchEggEvent.OnServerInvoke = function(player: Player, eggTypeId: unknown)
		if typeof(eggTypeId) ~= "string" then return {Success = false, Error = "InvalidEggType"} end
		local eggInfo = PetData.EGGS[eggTypeId]
		if not eggInfo then return {Success = false, Error = "EggNotFound"} end

		local leaderstats = player:FindFirstChild("leaderstats")
		if not leaderstats then return {Success = false, Error = "NoLeaderstats"} end

		local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
		local gems = leaderstats:FindFirstChild("Gems") :: IntValue?
		local rebirths = leaderstats:FindFirstChild("Rebirths") :: IntValue?

		local currentRebirths = rebirths and rebirths.Value or 0
		if currentRebirths < eggInfo.RebirthRequirement then
			return {Success = false, Error = "RebirthTooLow", Required = eggInfo.RebirthRequirement}
		end

		if eggInfo.Currency == "Coins" then
			if not coins or coins.Value < eggInfo.Cost then
				return {Success = false, Error = "NotEnoughCoins", Required = eggInfo.Cost}
			end
			coins.Value -= eggInfo.Cost
		else
			if not gems or gems.Value < eggInfo.Cost then
				return {Success = false, Error = "NotEnoughGems", Required = eggInfo.Cost}
			end
			gems.Value -= eggInfo.Cost
		end

		local state = getOrCreateState(player)
		local luckLevel = state.upgrades.Luck or 0
		local totalLuck = GameConfig.getUpgradeValue("Luck", luckLevel) * (state.petLuckMultiplier or 1.0)

		local _, rolledPet = PetData.rollEgg(eggTypeId, totalLuck)
		if not rolledPet then return {Success = false, Error = "RollFailed"} end

		local petRecord: PetRecord = {
			Id = string.format("%s_%d", rolledPet.Id, os.time() + #state.inventory),
			Name = rolledPet.Name,
			Rarity = rolledPet.Rarity,
			CoinMultiplier = rolledPet.CoinMultiplier,
			LuckMultiplier = rolledPet.LuckMultiplier,
		}

		table.insert(state.inventory, petRecord)

		return {
			Success = true,
			Pet = petRecord,
			TotalOwned = #state.inventory,
			CoinsLeft = coins and coins.Value or 0,
			GemsLeft = gems and gems.Value or 0,
		}
	end
end

-- 5. PET EQUIP & MANAGEMENT (Max 3 Equipped Pets)
if petActionEvent then
	petActionEvent.OnServerEvent:Connect(function(player: Player, action: unknown, petId: unknown)
		if typeof(action) ~= "string" or typeof(petId) ~= "string" then return end
		local state = getOrCreateState(player)

		if action == "Equip" then
			-- Verify ownership
			local owns = false
			for _, p in state.inventory do
				if p.Id == petId then owns = true; break end
			end
			if not owns then return end

			-- Check max equipped
			if #state.equippedPets >= 3 then
				table.remove(state.equippedPets, 1) -- Shift oldest out
			end
			table.insert(state.equippedPets, petId)
			recalculatePetMultipliers(state)

		elseif action == "Unequip" then
			for idx, id in state.equippedPets do
				if id == petId then
					table.remove(state.equippedPets, idx)
					break
				end
			end
			recalculatePetMultipliers(state)
		end
	end)
end

-- 6. RETENTION PLAYTIME REWARDS (1m, 3m, 5m, 10m, 15m, 30m Crates)
if rewardClaimEvent then
	rewardClaimEvent.OnServerEvent:Connect(function(player: Player, rewardType: unknown, tierIdx: unknown)
		if rewardType ~= "Playtime" or typeof(tierIdx) ~= "number" then return end
		local state = getOrCreateState(player)
		local tier = RewardData.PLAYTIME_TIERS[tierIdx]
		if not tier then return end

		if state.playtimeClaims[tierIdx] then
			return -- Already claimed this session
		end

		local sessionTime = os.clock() - state.joinTime
		if sessionTime < tier.RequiredSeconds then
			return -- Not ready yet
		end

		state.playtimeClaims[tierIdx] = true

		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local coins = leaderstats:FindFirstChild("Coins") :: IntValue?
			local gems = leaderstats:FindFirstChild("Gems") :: IntValue?
			if coins then coins.Value += tier.Coins end
			if gems then gems.Value += tier.Gems end
		end

		if tier.Booster == "Magnet10s" then
			awardPowerUp(player, "Magnet", 10)
		end

		if playerActionEvent then
			playerActionEvent:FireClient(player, "PlaytimeClaimSuccess", tier.Name, tier.Coins, tier.Gems)
		end
	end)
end

local function coursePlayer(hit: BasePart): Player?
	local character = hit.Parent
	if not roundActive or not character or not character:IsA("Model") then return nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return nil end
	local player = Players:GetPlayerFromCharacter(character)
	local run = player and runs[player]
	return if run and run.character == character then player else nil
end

local function connectCoin(coin: BasePart, value: number, eligible: ((Player) -> boolean)?)
	local collected: {[Player]: boolean} = {}
	local volume = coin:FindFirstChild("PickupVolume")
	local trigger = if volume and volume:IsA("BasePart") then volume else coin
	trigger.Touched:Connect(function(hit: BasePart)
		local player = coursePlayer(hit)
		if player and not collected[player] and (not eligible or eligible(player)) then
			collected[player] = true
			collectCoin(player, coin, value)
		end
	end)
end

local function setupRoundTriggers(obstacles: {[BasePart]: number}, coins: {BasePart}, bonusRoutes: {RunnerCourse.BonusRoute})
	for _, coin in ipairs(coins) do
		connectCoin(coin, 1)
	end
	local hitsByObstacle: {[BasePart]: {[Player]: boolean}} = {}
	for obstacle, damage in pairs(obstacles) do
		local hitPlayers: {[Player]: boolean} = {}
		hitsByObstacle[obstacle] = hitPlayers
		local practiceAction = obstacle:GetAttribute("PracticeAction")
		obstacle.Touched:Connect(function(hit: BasePart)
			local player = coursePlayer(hit)
			if not player or hitPlayers[player] then return end
			hitPlayers[player] = true
			if typeof(practiceAction) == "string" then
				if playerActionEvent then playerActionEvent:FireClient(player, "PracticeHit", practiceAction) end
			else
				handleObstacleHit(player, obstacle, damage)
			end
		end)
	end

	for _, route in ipairs(bonusRoutes) do
		local cleared: {[Player]: boolean} = {}
		local hitPlayers = hitsByObstacle[route.obstacle]
		route.checkpoint.Touched:Connect(function(hit: BasePart)
			local player = coursePlayer(hit)
			if not player or cleared[player] or hitPlayers[player] then return end
			local run = runs[player]
			local root = run.root
			local obstacle = route.obstacle
			local offset = root.Position - obstacle.Position
			if math.abs(offset.X) > 3 or math.abs(offset.Z) > 4 or root.AssemblyLinearVelocity.Z >= -8 then return end

			if route.action == "jump" then
				local hurdleTop = obstacle.Position.Y + obstacle.Size.Y / 2
				cleared[player] = root.Position.Y - root.Size.Y / 2 > hurdleTop + 0.4
			else
				local head = run.character:FindFirstChild("Head")
				local gateBottom = obstacle.Position.Y - obstacle.Size.Y / 2
				if head and head:IsA("BasePart") then
					cleared[player] = head.Position.Y + head.Size.Y / 2 <= gateBottom + 0.1
				end
			end
		end)
		for _, coin in ipairs(route.coins) do
			connectCoin(coin, 2, function(player)
				return cleared[player] == true and not hitPlayers[player]
			end)
		end
	end
end

local function setupPowerUpTriggers()
	local powerUpsFolder = Workspace:FindFirstChild("PowerUps")
	if powerUpsFolder then
		for _, pad in powerUpsFolder:GetChildren() do
			if pad:IsA("BasePart") then
				local pType = pad.Name:gsub("PowerUp_", "")
				pad.Touched:Connect(function(hit: BasePart)
					local char = hit.Parent
					if not char then return end
					local player = Players:GetPlayerFromCharacter(char)
					if player then
						if pType == "Magnet" then awardPowerUp(player, "Magnet", 12)
						elseif pType == "Shield" then awardPowerUp(player, "Shield", 999)
						elseif pType == "Boost" then awardPowerUp(player, "Boost", 8)
						elseif pType == "Double" then awardPowerUp(player, "Double", 15)
						end
					end
				end)
			end
		end
	end
end

-- Reset Pickups for New Round
local function resetPickups()
	for _, state in playerStates do
		state.activeShield = false
		state.magnetExpiry = 0
		state.boostExpiry = 0
		state.doubleExpiry = 0
		state.comboStreak = 0
	end
end

-- Main Round Loop
task.spawn(function()
	local LOBBY_SPAWN = GameConfig.LOBBY_SPAWN
	local TRACK_START = GameConfig.TRACK_SPAWN
	local LAVA_START_Z = 195.0
	local LAVA_END_Z = -430.0

	local course = RunnerCourse.new(Workspace:WaitForChild("Obstacles"), Workspace:WaitForChild("Coins"), GameConfig)
	local roundSeeds = Random.new()
	setupPowerUpTriggers()

	while true do
		-- 1. Intermission in Safe Lobby
		roundWinner = nil
		resetPickups()
		local obstacles, coins, bonusRoutes = course.renderRound(roundSeeds:NextInteger(1, 2147483646))
		setupRoundTriggers(obstacles, coins, bonusRoutes)

		if chasingLava then
			chasingLava.Position = Vector3.new(0, 14, LAVA_START_Z)
		end

		for t = 4, 1, -1 do
			if roundStateEvent then
				roundStateEvent:FireAllClients("Intermission", t)
			end
			task.wait(1.0)
		end

		-- 2. Teleport Players to Highway Start
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = char and char:FindFirstChild("Humanoid") :: Humanoid?
			local state = getOrCreateState(player)
			if char and hrp and hum and hum.Health > 0 then
				hrp.CFrame = CFrame.new(TRACK_START)
				hrp.AssemblyLinearVelocity = Vector3.zero
				hum.WalkSpeed = GameConfig.getUpgradeValue("BaseSpeed", state.upgrades.BaseSpeed or 0)
				hum.UseJumpPower = true
				hum.JumpPower = GameConfig.getUpgradeValue("JumpPower", state.upgrades.JumpPower or 0)
				runs[player] = {character = char, root = hrp, humanoid = hum, distance = 0, coins = 0, bonusCoins = 0}
				player:SetAttribute("LavaRunnerActive", true)
			end
		end

		-- 3. Active Round
		roundActive = next(runs) ~= nil
		Workspace:SetAttribute("LavaRunnerRaceInProgress", roundActive)
		if roundStateEvent then
			for player in pairs(runs) do roundStateEvent:FireClient(player, "RoundStart") end
		end

		local roundDuration = 32.0
		local elapsed = 0.0

		while elapsed < roundDuration and next(runs) do
			task.wait(0.2)
			elapsed += 0.2
			local currentLavaZ = LAVA_START_Z + (elapsed / roundDuration) * (LAVA_END_Z - LAVA_START_Z)

			if chasingLava then
				chasingLava.Position = Vector3.new(0, 14, currentLavaZ)
			end
			for player, run in pairs(runs) do
				if player.Character == run.character and run.root.Parent == run.character then
					local meters = math.clamp(math.floor(TRACK_START.Z - run.root.Position.Z), 0, GameConfig.TRACK_LENGTH)
					run.distance = math.max(run.distance, meters)
				end
				if player.Character ~= run.character or run.humanoid.Health <= 0 then
					finishRun(player, false)
				elseif run.root.Position.Y < 0 then
					run.failure = "fall"
					run.humanoid.Health = 0
					finishRun(player, false)
				end
			end

			if roundStateEvent then
				for player, run in pairs(runs) do
					roundStateEvent:FireClient(player, "Active", math.max(0, math.ceil(roundDuration - elapsed)),
						currentLavaZ, RunnerCourse.getStage(run.distance))
				end
			end
		end

		-- 4. Round End
		roundActive = false
		Workspace:SetAttribute("LavaRunnerRaceInProgress", false)
		for player, run in pairs(runs) do
			run.failure = "time"
			finishRun(player, false)
		end
		if roundStateEvent then
			if roundWinner then
				roundStateEvent:FireAllClients("RoundEnd", string.format("★ %s HAT DEN GIPFEL ERREICHT! (+250 Münzen, +5 Gems) ★", roundWinner))
			else
				roundStateEvent:FireAllClients("RoundEnd", "Die Runde ist vorbei")
			end
		end

		-- Return Survivors to Lobby
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = char and char:FindFirstChild("Humanoid") :: Humanoid?
			if hrp and hum and hum.Health > 0 then
				hrp.CFrame = CFrame.new(LOBBY_SPAWN + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4)))
				hum.WalkSpeed = 16
				hum.JumpPower = 50
			end
		end
	end
end)

print("[LavaGameManager] Server Runner Champions: Lava Rush Game Loop initialized successfully.")
