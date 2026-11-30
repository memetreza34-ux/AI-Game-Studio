local playerCount = 1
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

local reported, progressing = {}, {}
game.ReplicatedStorage.TemporaryReleaseCheck.OnServerEvent:Connect(function(player, message, ok)
    if message == "progress" then progressing[player] = true end
    if message == "result" then reported[player] = ok == true end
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
            local row = {wins = stats.Wins.Value, trackCoins = stats.Coins.Value - 250 * stats.Wins.Value, best = stats.HighDistance.Value, hud = reported[player] == true}
            if row.wins == 1 and row.trackCoins > 0 and row.best == 560 and row.hud then passed += 1 end
            table.insert(summary, row)
        end
    end
    if passed == args.players then
        local before = layout()
        local coin = workspace.Coins.CourseCoin_1
        local resetDeadline = os.clock() + 8
        repeat task.wait(0.1) until not coin.Parent or os.clock() >= resetDeadline
        local replacement = workspace.Coins:FindFirstChild("CourseCoin_1")
        local reset = replacement ~= nil and replacement ~= coin and replacement.CanTouch
        Test:EndTest({passed = reset and layout() ~= before, players = summary, newRound = reset})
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
local waveZs = {100, 55, 15, -25, -65, -112, -158, -198, -240, -280, -320, -360}
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
local sawProgress = false

remotes.RoundStateEvent.OnClientEvent:Connect(function(state, result)
    if state == "Active" and not sawProgress then
        task.defer(function()
            if not sawProgress and status.TrackProgress.Fill.Size.X.Scale > 0 then
                sawProgress = true
                check:FireServer("progress")
            end
        end)
    elseif state == "RunResult" and result.won then
        task.defer(function()
            local ok = sawProgress and status.TrackProgress.Fill.Size.X.Scale == 1
                and string.find(status.WaveLabel.Text, "Ziel erreicht", 1, true) ~= nil
            check:FireServer("result", ok)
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

local function changeLane(targetX)
    if math.abs(targetX - root.Position.X) < 2 then return end
    local key = if targetX < root.Position.X then Enum.KeyCode.A else Enum.KeyCode.D
    inputs:SendKey(true, key, false)
    task.wait(0.04)
    inputs:SendKey(false, key, false)
    task.wait(0.3)
    assert(math.abs(root.Position.X - targetX) < 2, "Lane did not hold")
end

waitForZ(145)
for _, z in ipairs(waveZs) do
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
local arguments = {name = "LavaRelease", players = playerCount}
task.wait(2)
local result
if playerCount == 1 then
    result = test:ExecutePlayModeAsync(arguments)
else
    result = test:ExecuteMultiplayerTestAsync(playerCount, arguments)
end
print("RUNNER_RELEASE_RESULT " .. game:GetService("HttpService"):JSONEncode(result))
