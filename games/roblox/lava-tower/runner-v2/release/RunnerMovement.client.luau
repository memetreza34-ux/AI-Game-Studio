--!strict
-- RunnerMovement.luau
-- True Subway-Surfers 3-Lane Movement Controller & Chase Camera for AI Game Studio.
-- Features: Automatic Forward Running, Lateral Lane Snapping (-10, 0, +10), Jump,
-- Slide/Crouch under gates, Air-Dive Slam combo, Mobile Swipes, and Pentatonic Coin Audio.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera or Workspace:WaitForChild("Camera") :: Camera

local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local roundStateEvent = remotes and remotes:WaitForChild("RoundStateEvent", 5) :: RemoteEvent?
local playerActionEvent = remotes and remotes:WaitForChild("PlayerActionEvent", 5) :: RemoteEvent?
local powerUpEvent = remotes and remotes:WaitForChild("PowerUpEvent", 5) :: RemoteEvent?

-- 3-Lane Setup
local LANES = {-10, 0, 10}
local currentLane = 2 -- 1 = Left (-10), 2 = Center (0), 3 = Right (+10)

-- Runner State
local isRunning = false
local baseSpeed = 34.0
local currentSpeed = 34.0
local slidingHumanoid: Humanoid? = nil
local standingHipHeight = 0.0
local slideEndsAt = 0.0
local slideDuration = 0.75

-- Dynamic Camera & Speed Lines Polish
local targetRoll = 0.0
local currentRoll = 0.0
local cameraShake = 0.0
local targetFOV = 70.0

-- Dynamic Speed Lines Overlay (Edge Motion Effect)
local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
local speedGui = Instance.new("ScreenGui")
speedGui.Name = "SpeedLinesOverlay"
speedGui.ResetOnSpawn = false
speedGui.IgnoreGuiInset = true
speedGui.Parent = playerGui

type SpeedLine = {
	Frame: Frame,
	Side: number,
	BaseY: number,
	Length: number,
}
local speedLines: {SpeedLine} = {}

for i = 1, 12 do
	local f = Instance.new("Frame")
	f.Name = "SpeedLine_" .. i
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BackgroundTransparency = 0.4
	f.Visible = false

	local grad = Instance.new("UIGradient")
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.7, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = f

	local side = if i % 2 == 1 then -1 else 1
	if side == 1 then
		grad.Rotation = 180
	end
	f.Parent = speedGui

	table.insert(speedLines, {
		Frame = f,
		Side = side,
		BaseY = 0.08 + (i / 13) * 0.84,
		Length = 110 + (i % 4) * 35,
	})
end

-- Procedural Sound Effects
local soundFolder = Workspace:FindFirstChild("RunnerSounds")
if not soundFolder then
	soundFolder = Instance.new("Folder")
	soundFolder.Name = "RunnerSounds"
	soundFolder.Parent = Workspace
end

local function createSound(name: string, soundId: string, volume: number, pitch: number): Sound
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = soundId
	s.Volume = volume
	s.PlaybackSpeed = pitch
	s.Parent = soundFolder
	return s
end

local jumpSound = createSound("JumpSound", "rbxasset://sounds/action_jump.mp3", 0.6, 1.1)
local landSound = createSound("LandSound", "rbxasset://sounds/action_footsteps_plastic.mp3", 0.8, 0.9)
local coinSound = createSound("CoinSound", "rbxasset://sounds/electronicpingshort.wav", 0.7, 1.0)
local swooshSound = createSound("SwooshSound", "rbxasset://sounds/action_swim.mp3", 0.7, 1.6)
local slamSound = createSound("SlamSound", "rbxasset://sounds/impact_explosion_01.mp3", 0.5, 1.5)

-- Pentatonic Scale (C, D, E, G, A)
local PENTATONIC_PITCHES = {1.0, 1.122, 1.259, 1.498, 1.681}

-- Helper to Get Character Components
local function getCharacterParts(): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChild("Humanoid") :: Humanoid?
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return char, hum, hrp
end

-- Lane Switching
local function shiftLane(delta: number)
	if not isRunning then return end
	local newLane = math.clamp(currentLane + delta, 1, 3)
	if newLane ~= currentLane then
		currentLane = newLane
		targetRoll = -delta * 3.0 -- Slight arcade lean into the turn!
		swooshSound:Play()
	end
end

-- Slide
local function stopSlide()
	local humanoid = slidingHumanoid
	slidingHumanoid = nil
	if humanoid and humanoid.Parent then
		humanoid.HipHeight = standingHipHeight
	end
end

local function triggerSlide()
	if slidingHumanoid or not isRunning then return end
	local _char, hum, _hrp = getCharacterParts()
	if not hum or hum.Health <= 0 then return end

	slidingHumanoid = hum
	standingHipHeight = hum.HipHeight
	slideEndsAt = os.clock() + slideDuration
	hum.HipHeight = math.min(hum.HipHeight, 0.3)
	swooshSound:Play()
end

-- Air-Dive Slam
local function triggerAirDive()
	if not isRunning then return end
	local _char, hum, hrp = getCharacterParts()
	if not hum or not hrp or hum.Health <= 0 then return end

	if hum.FloorMaterial == Enum.Material.Air then
		-- In the air: Air-Dive Slam!
		slamSound:Play()
		hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -85, -currentSpeed)

		local landedConn: RBXScriptConnection? = nil
		landedConn = hum.StateChanged:Connect(function(_oldState, newState)
			if newState == Enum.HumanoidStateType.Landed or hum.FloorMaterial ~= Enum.Material.Air then
				if landedConn then
					landedConn:Disconnect()
					landedConn = nil
				end
				landSound:Play()
				cameraShake = 0.8 -- Punchy ground impact shake!
				triggerSlide() -- Seamlessly chains into a slide!
				if playerActionEvent then
					playerActionEvent:FireServer("DiveSlam")
				end
			end
		end)

		task.delay(1.2, function()
			if landedConn then
				landedConn:Disconnect()
				landedConn = nil
			end
		end)
	else
		-- On ground: Normal Slide
		triggerSlide()
	end
end

-- Jump
local function triggerJump()
	if not isRunning then return end
	local _char, hum, _hrp = getCharacterParts()
	if hum and hum.FloorMaterial ~= Enum.Material.Air then
		hum.Jump = true
		jumpSound:Play()
	end
end

-- Keyboard Input
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
		shiftLane(-1)
	elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
		shiftLane(1)
	elseif input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
		triggerJump()
	elseif input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.Down then
		triggerAirDive()
	end
end)

-- Mobile Swipe Gestures
local activeTouch: InputObject? = nil
local touchStart = Vector2.zero
local touchTime = 0.0

UserInputService.TouchStarted:Connect(function(touch: InputObject, gameProcessed: boolean)
	if gameProcessed or not isRunning or activeTouch then return end
	activeTouch = touch
	touchStart = Vector2.new(touch.Position.X, touch.Position.Y)
	touchTime = os.clock()
end)

UserInputService.TouchEnded:Connect(function(touch: InputObject, gameProcessed: boolean)
	if activeTouch ~= touch then return end
	activeTouch = nil
	if gameProcessed or not isRunning then return end
	local delta = Vector2.new(touch.Position.X, touch.Position.Y) - touchStart
	local elapsed = os.clock() - touchTime

	if delta.Magnitude > 30 and elapsed < 0.6 then
		if math.abs(delta.X) > math.abs(delta.Y) then
			shiftLane(delta.X > 0 and 1 or -1)
		else
			if delta.Y > 0 then
				triggerAirDive()
			else
				triggerJump()
			end
		end
	end
end)

-- Power-Up Listeners (Speed Boost)
if powerUpEvent then
	powerUpEvent.OnClientEvent:Connect(function(puType: unknown, duration: unknown)
		if puType == "Boost" then
			currentSpeed = baseSpeed * 1.4
			targetFOV = 82.0 -- High-speed tunnel vision effect!
			local dur = typeof(duration) == "number" and duration or 8
			task.delay(dur, function()
				currentSpeed = baseSpeed
				targetFOV = 70.0
			end)
		end
	end)
end

-- Obstacle Hit Slowdown & Fever Speed Boost
if playerActionEvent then
	playerActionEvent.OnClientEvent:Connect(function(action: unknown, p1: unknown, _p2: unknown)
		if action == "CoinChime" then
			local streak = typeof(p1) == "number" and p1 or 1
			local pitchIdx = ((streak - 1) % #PENTATONIC_PITCHES) + 1
			coinSound.PlaybackSpeed = PENTATONIC_PITCHES[pitchIdx]
			coinSound:Play()

			if streak >= 15 then
				targetFOV = 88.0
				currentSpeed = baseSpeed * 1.25
				cameraShake = 0.3
			end
		elseif action == "ObstacleStun" then
			landSound.PlaybackSpeed = 0.6
			landSound:Play()
			targetFOV = 70.0
			-- Stumble: Slow down temporarily so chasing lava gets closer!
			currentSpeed = baseSpeed * 0.45
			task.delay(1.2, function()
				currentSpeed = baseSpeed
			end)
		end
	end)
end

-- Network Round State Listener
if roundStateEvent then
	roundStateEvent.OnClientEvent:Connect(function(state: unknown, _p1: unknown, _p2: unknown, _p3: unknown)
		if state == "RoundStart" or (state == "Active" and not isRunning and player:GetAttribute("LavaRunnerActive") == true) then
			local _c, hum, hrp = getCharacterParts()
			if not hum or hum.Health <= 0 or not hrp then return end
			stopSlide()
			activeTouch = nil
			isRunning = true
			currentLane = 2
			if hum.WalkSpeed >= 30 then
				baseSpeed = hum.WalkSpeed
			else
				baseSpeed = 34.0
			end
			currentSpeed = baseSpeed
		elseif state == "Intermission" or state == "RoundEnd" or state == "RunResult" then
			isRunning = false
			stopSlide()
			activeTouch = nil
			targetFOV = 70.0
			-- Restore normal camera for Safe Lobby
			camera.CameraType = Enum.CameraType.Custom
		end
	end)
end

-- Subway-Surfers Auto-Run Loop, Speed Lines & Cyber-Ice Camera
RunService.RenderStepped:Connect(function(_dt: number)
	if not isRunning then
		for _, sl in speedLines do
			sl.Frame.Visible = false
		end
		return
	end

	local _char, hum, hrp = getCharacterParts()
	if not hrp or not hum or hum.Health <= 0 then
		isRunning = false
		stopSlide()
		activeTouch = nil
		camera.CameraType = Enum.CameraType.Custom
		for _, sl in speedLines do
			sl.Frame.Visible = false
		end
		return
	end
	if slidingHumanoid and (slidingHumanoid ~= hum or os.clock() >= slideEndsAt) then
		stopSlide()
	end

	local targetX = LANES[currentLane]
	local pos = hrp.Position

	-- 1. Automatic Forward Running & Biome-Aware Drift Physics
	local isCyberIce = pos.Z <= -200.0
	local lateralLerp = if isCyberIce then 18.0 else 14.0 -- Snappier cyber-ice drift!
	local lateralVelocity = (targetX - pos.X) * lateralLerp
	hrp.AssemblyLinearVelocity = Vector3.new(lateralVelocity, hrp.AssemblyLinearVelocity.Y, -currentSpeed)

	-- Keep character facing forward along -Z (down the track)
	hrp.CFrame = CFrame.new(pos.X, pos.Y, pos.Z)

	-- 2. Fixed Subway-Surfers Chase Camera with Lean & Impact Shake
	currentRoll = currentRoll + (targetRoll - currentRoll) * math.clamp(_dt * 12.0, 0, 1)
	targetRoll = targetRoll * 0.85
	cameraShake = cameraShake * 0.85

	local shakeOffset = if cameraShake > 0.02
		then Vector3.new(math.sin(os.clock() * 45) * cameraShake, math.cos(os.clock() * 40) * cameraShake, 0)
		else Vector3.zero

	local biomeFOVBoost = if isCyberIce then 4.0 else 0.0
	local activeTargetFOV = targetFOV + biomeFOVBoost
	camera.FieldOfView = camera.FieldOfView + (activeTargetFOV - camera.FieldOfView) * math.clamp(_dt * 8.0, 0, 1)

	camera.CameraType = Enum.CameraType.Scriptable
	local camPos = Vector3.new(targetX * 0.35, pos.Y + 7.5, pos.Z + 15.0) + shakeOffset
	local camLook = Vector3.new(targetX * 0.5, pos.Y + 3.0, pos.Z - 25.0)
	camera.CFrame = CFrame.lookAt(camPos, camLook) * CFrame.Angles(0, 0, math.rad(currentRoll))

	-- 3. Dynamic Edge Speed-Lines (Adrenaline Rush)
	local isHighSpeed = currentSpeed > 38 or math.abs(hrp.AssemblyLinearVelocity.Z) > 38
	if isHighSpeed then
		local t = os.clock()
		for idx, sl in speedLines do
			local flicker = math.sin(t * 28 + idx * 2.2)
			if flicker > -0.15 then
				sl.Frame.Visible = true
				local dynamicLen = sl.Length * (1.0 + math.sin(t * 18 + idx) * 0.25)
				local yOffset = sl.BaseY + math.sin(t * 7 + idx) * 0.025
				if sl.Side == -1 then
					sl.Frame.Position = UDim2.new(0, 0, yOffset, 0)
					sl.Frame.Size = UDim2.new(0, dynamicLen, 0, 3)
				else
					sl.Frame.Position = UDim2.new(1, -dynamicLen, yOffset, 0)
					sl.Frame.Size = UDim2.new(0, dynamicLen, 0, 3)
				end

				if isCyberIce or currentSpeed > 44 then
					sl.Frame.BackgroundColor3 = Color3.fromRGB(0, 240, 255) -- Electric cyan
				else
					sl.Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				end
			else
				sl.Frame.Visible = false
			end
		end
	else
		for _, sl in speedLines do
			sl.Frame.Visible = false
		end
	end
end)

print("[RunnerMovement] Subway-Surfers Auto-Run & Chase Camera initialized.")
