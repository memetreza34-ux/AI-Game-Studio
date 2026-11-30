local playerCount = 1
local checkBonus = false
local signal = Instance.new("RemoteEvent")
signal.Name = "TemporaryReleaseCheck"
signal.Parent = game:GetService("ReplicatedStorage")

local server = Instance.new("Script")
server.Name = "TemporaryReleaseServer"
server.Source = [=[
local Players = game:GetService("Players")
local Test = game:GetService("StudioTestService")
local args = Test:GetTestArgs()
if type(args) ~= "table" or args.name ~= "LavaRelease" then return end

local reported, progressing, skills, retired, countdowns = {}, {}, {}, {}, {}
local bonusResults = {}
game.ReplicatedStorage.TemporaryReleaseCheck.OnServerEvent:Connect(function(player, message, ok)
    if message == "progress" then progressing[player] = true end
    if message == "result" then reported[player] = ok == true end
    if message == "skills" then skills[player] = ok == true end
    if message == "retired" then retired[player] = ok end
    if message == "countdown" then countdowns[player] = true end
    if message == "bonus" then bonusResults[player] = ok end
end)

local function layout()
    local names = {}
    for _, obstacle in ipairs(workspace.Obstacles:GetChildren()) do table.insert(names, obstacle.Name) end
    table.sort(names)
    return table.concat(names, ",")
end

local function waitFor(condition, timeout, message)
    local deadline = os.clock() + timeout
    repeat
        if condition() then return end
        task.wait(0.05)
    until os.clock() > deadline
    error(message)
end

local function runTwoPlayerChecks()
    waitFor(function()
        local active = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player:GetAttribute("LavaRunnerActive") then active += 1 end
        end
        return active == 2
    end, 22, "Both players did not start")

    local first, second = table.unpack(Players:GetPlayers())
    local function dropAt(player, part)
        local root = player.Character.HumanoidRootPart
        root:SetNetworkOwner(nil)
        root.CFrame = CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 4, 0))
        root.AssemblyLinearVelocity = Vector3.zero
    end

    local coin = workspace.Coins.CourseCoin_1
    dropAt(first, coin)
    dropAt(second, coin)
    waitFor(function() return first.leaderstats.Coins.Value > 0 and second.leaderstats.Coins.Value > 0 end,
        2, "The same coin was not awarded to both players")

    for _, player in ipairs({first, second}) do
        local root = player.Character.HumanoidRootPart
        root.CFrame = CFrame.new(0, 11, 30)
        root.AssemblyLinearVelocity = Vector3.zero
    end
    waitFor(function() return progressing[first] and progressing[second] end, 5, "A client did not render progress")

    local goal = workspace.TrophyWinGoal
    dropAt(first, goal)
    waitFor(function() return first.leaderstats.Wins.Value == 1 end, 2, "The first finish was not recorded")
    assert(second:GetAttribute("LavaRunnerActive") and second.leaderstats.Wins.Value == 0, "The first winner stopped the second player")
    dropAt(second, goal)
end

local firstCoin = workspace.Coins:WaitForChild("CourseCoin_1", 12)
if not firstCoin then
    Test:EndTest({passed = false, error = "Missing first course"})
    return
end
local firstLayout = layout()

if args.players == 2 then
    local ok, failure = pcall(runTwoPlayerChecks)
    if not ok then
        Test:EndTest({passed = false, error = tostring(failure)})
        return
    end
end

local deadline = os.clock() + 55
repeat
    local summary = {}
    local passed = 0
    for _, player in ipairs(Players:GetPlayers()) do
        local stats = player:FindFirstChild("leaderstats")
        if stats then
            local row = {
                wins = stats.Wins.Value, trackCoins = stats.Coins.Value - 250 * stats.Wins.Value,
                best = stats.HighDistance.Value, hud = reported[player] == true, skills = skills[player] == true,
            }
            if row.wins == 1 and row.trackCoins > 0 and row.best == 560 and row.hud
                and (args.players == 2 or row.skills) then passed += 1 end
            table.insert(summary, row)
        end
    end
    if passed == args.players then
        local resetDeadline = os.clock() + 8
        repeat task.wait(0.1) until not firstCoin.Parent or os.clock() >= resetDeadline
        local replacement = workspace.Coins:FindFirstChild("CourseCoin_1")
        local reset = replacement ~= nil and replacement ~= firstCoin and replacement.CanTouch
        local changed = layout() ~= firstLayout
        local recovery = nil
        if args.players == 1 and reset then
            local ok, failure = pcall(function()
                local player = Players:GetPlayers()[1]
                waitFor(function() return countdowns[player] end, 3, "Missing countdown on the winning result")
                waitFor(function() return player:GetAttribute("LavaRunnerActive") end, 8, "Missing second start")
                local firstCharacter = player.Character
                waitFor(function()
                    return retired[player] == "practice"
                end, 6, "Missing feedback after an unavoided practice obstacle")
                assert(firstCharacter.Humanoid.Health == firstCharacter.Humanoid.MaxHealth, "Practice obstacle did damage")
                local root = firstCharacter.HumanoidRootPart
                root:SetNetworkOwner(nil)
                if args.bonus then
                    local function expectNoBonus(coin, failure)
                        local total = player.leaderstats.Coins.Value
                        local touched = false
                        local volume = coin.PickupVolume
                        local connection = volume.Touched:Connect(function(hit)
                            if hit.Parent == firstCharacter then touched = true end
                        end)
                        root.CFrame = CFrame.new(volume.Position + Vector3.new(0, volume.Size.Y / 2 + 4, 0))
                        root.AssemblyLinearVelocity = Vector3.zero
                        waitFor(function() return touched end, 2, "Unqualified player did not touch bonus coin")
                        connection:Disconnect()
                        task.wait(0.25)
                        assert(player.leaderstats.Coins.Value == total, failure)
                    end

                    expectNoBonus(workspace.Coins.BonusCoin_jump_1, "Bonus was paid without crossing the hurdle")
                    local humanoid = firstCharacter.Humanoid
                    local health = humanoid.Health
                    local gate = workspace.Obstacles.BonusObstacle_slide
                    local standingY = 7 + humanoid.HipHeight + root.Size.Y / 2
                    root.CFrame = CFrame.new(gate.Position.X, standingY, gate.Position.Z + 3)
                    waitFor(function()
                        root.AssemblyLinearVelocity = Vector3.new(0, 0, -34)
                        return humanoid.Health < health
                    end, 2, "Standing player did not hit the gate")
                    expectNoBonus(workspace.Coins.BonusCoin_slide_1, "Bonus was paid after hitting the gate")
                end
                root.CFrame = CFrame.new(0, -6, 40)
                root.AssemblyLinearVelocity = Vector3.zero
                waitFor(function() return retired[player] == "fall" end, 4, "Missing personal fall result")
                waitFor(function()
                    return player.Character ~= firstCharacter and player:GetAttribute("LavaRunnerActive")
                end, 8, "No new start after falling")
            end)
            recovery = if ok then true else tostring(failure)
        end
        local bonus = bonusResults[Players:GetPlayers()[1]]
        local bonusOK = not args.bonus or (bonus and bonus.jump == 3 and bonus.slide == 3
            and bonus.total == 12 and bonus.hud)
        Test:EndTest({passed = reset and changed and (args.players == 2 or recovery == true) and bonusOK == true,
            players = summary, newRound = reset, recovery = recovery, bonus = bonus})
        return
    end
    if os.clock() >= deadline then
        Test:EndTest({passed = false, players = summary})
        return
    end
    task.wait(0.15)
until false
]=]
server.Parent = game.ServerScriptService

local client = Instance.new("LocalScript")
client.Name = "TemporaryReleaseClient"
client:SetAttribute("UseKeyboard", playerCount == 1)
client:SetAttribute("CheckBonus", checkBonus)
client.Source = [=[
local inputs = nil
if script:GetAttribute("UseKeyboard") then
    inputs = assert(game:GetService("UserInputService"):CreateVirtualInput(), "Virtual input unavailable")
end
local player = game:GetService("Players").LocalPlayer
local remotes = game.ReplicatedStorage:WaitForChild("Remotes")
local check = game.ReplicatedStorage:WaitForChild("TemporaryReleaseCheck")
local status = player:WaitForChild("PlayerGui"):WaitForChild("RunnerChampions_HUD"):WaitForChild("StatusBanner")
local coins = workspace:WaitForChild("Coins")
local waveZs = {-65, -112, -158, -198, -240, -280, -320, -360}
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
local sawProgress = false
local stageHints, practiceHits = {}, {}
local roundsStarted = 0
local checkBonus = script:GetAttribute("CheckBonus")
local awarded = {jump = 0, slide = 0}

remotes.PlayerActionEvent.OnClientEvent:Connect(function(action, name, _value, coin, isBonus)
    if action == "PracticeHit" then
        if roundsStarted == 1 then practiceHits[name] = true end
        if roundsStarted == 2 and name == "lanes" then check:FireServer("retired", "practice") end
    elseif action == "CoinChime" and isBonus and typeof(coin) == "Instance" then
        local move = string.match(coin.Name, "^BonusCoin_(%a+)_")
        if move and awarded[move] then awarded[move] += 1 end
    end
end)

remotes.RoundStateEvent.OnClientEvent:Connect(function(state, result, _lava, stage)
    if state == "RoundStart" then roundsStarted += 1 end
    if state == "Intermission" and roundsStarted == 1 then
        task.defer(function()
            local label = status.WaveLabel.Text
            if string.find(label, "Ziel erreicht · Neu in", 1, true) then check:FireServer("countdown") end
        end)
    end
    if state == "Active" then
        task.defer(function()
            if not sawProgress and status.TrackProgress.Fill.Size.X.Scale > 0 then
                sawProgress = true
                check:FireServer("progress")
            end
            if stage == "lanes" or stage == "jump" or stage == "slide" then
                local number = if stage == "lanes" then 1 elseif stage == "jump" then 2 else 3
                if string.find(status.WaveLabel.Text, "Übung " .. number, 1, true) then stageHints[stage] = true end
            end
        end)
    elseif state == "RunResult" and result.won then
        task.defer(function()
            local ok = sawProgress and status.TrackProgress.Fill.Size.X.Scale == 1
                and string.find(status.WaveLabel.Text, "Ziel erreicht", 1, true) ~= nil
            if checkBonus then
                check:FireServer("bonus", {jump = awarded.jump, slide = awarded.slide, total = result.bonusCoins,
                    hud = string.find(status.StatusLabel.Text, "Bonus", 1, true) ~= nil})
            end
            check:FireServer("result", ok)
        end)
    elseif state == "RunResult" and result.failure == "fall" then
        task.defer(function()
            local title = status.WaveLabel.Text
            if string.find(title, "Von der Strecke gefallen", 1, true) then check:FireServer("retired", "fall") end
        end)
    end
end)

if not inputs then return end

local function waitForZ(z)
    local deadline = os.clock() + 14
    repeat
        if math.abs(root.Position.X) < 15 and root.Position.Z <= z then return end
        assert(humanoid.Health > 0, "Runner died before Z=" .. z)
        assert(os.clock() < deadline, "Runner did not reach Z=" .. z)
        task.wait(0.02)
    until false
end

local function tap(key)
    inputs:SendKey(true, key, false)
    task.delay(0.05, function() inputs:SendKey(false, key, false) end)
end

local function changeLane(targetX)
    for _ = 1, 2 do
        if math.abs(targetX - root.Position.X) < 2 then break end
        tap(if targetX < root.Position.X then Enum.KeyCode.A else Enum.KeyCode.D)
        task.wait(0.21)
    end
    assert(math.abs(root.Position.X - targetX) < 2, "Lane did not hold")
end

waitForZ(145)
waitForZ(115)
changeLane(-10)
waitForZ(79)
changeLane(0)
waitForZ(51)
local groundY = root.Position.Y
tap(Enum.KeyCode.Space)
waitForZ(41)
local jumped = root.Position.Y > groundY + 4
waitForZ(0)
tap(Enum.KeyCode.S)
task.wait(0.12)
local slid = humanoid.HipHeight < 0.5
waitForZ(-24)
check:FireServer("skills", jumped and slid and stageHints.lanes and stageHints.jump and stageHints.slide
    and not next(practiceHits))

for _, z in ipairs(waveZs) do
    local move = if z == -112 then "jump" elseif z == -240 then "slide" else nil
    if checkBonus and move then
        waitForZ(z + 34)
        local obstacle = workspace.Obstacles:WaitForChild("BonusObstacle_" .. move)
        changeLane(obstacle.Position.X)
        waitForZ(z + 13)
        tap(if move == "jump" then Enum.KeyCode.Space else Enum.KeyCode.S)
        waitForZ(z - 24)
        continue
    end
    waitForZ(z + 25)
    local guide = nil
    for _, part in ipairs(coins:GetChildren()) do
        if part.Position.Z == z + 5 then
            guide = part
            break
        end
    end
    assert(guide, "Missing guide coin for Z=" .. z)
    changeLane(guide.Position.X)
end
waitForZ(-370)
changeLane(0)
]=]
client.Parent = game.StarterPlayer.StarterPlayerScripts

if playerCount == 2 then
    game.StarterPlayer.StarterPlayerScripts.RunnerMovement.Disabled = true
end

local test = game:GetService("StudioTestService")
local arguments = {name = "LavaRelease", players = playerCount, bonus = checkBonus}
task.wait(2)
local result
if playerCount == 1 then
    result = test:ExecutePlayModeAsync(arguments)
else
    result = test:ExecuteMultiplayerTestAsync(playerCount, arguments)
end
print("RUNNER_RELEASE_RESULT " .. game:GetService("HttpService"):JSONEncode(result))
