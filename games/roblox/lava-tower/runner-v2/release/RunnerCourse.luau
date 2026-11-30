--!strict
local PatternDirector = require(script.Parent.RunnerV2.PatternDirector)

type CourseConfig = {
    LANES: {number},
    TRACK_START_Z: number,
    TRACK_END_Z: number,
    BASE_RUN_SPEED: number,
}

export type BonusRoute = {obstacle: BasePart, checkpoint: BasePart, coins: {BasePart}, action: string}

local PRACTICE = {
    {kind = "block", action = "lanes", distance = 60, lane = 0, coinLane = -1},
    {kind = "jump", action = "jump", distance = 110, lane = 0, coinLane = 0},
    {kind = "slide", action = "slide", distance = 163, lane = 0, coinLane = 0},
}
local WAVE_DISTANCES = {215, 262, 308, 348, 390, 430, 470, 510}
local BONUS_ACTIONS: {[number]: string} = {[2] = "jump", [5] = "slide"}
local COURSE_TIERS = {
    {afterSeconds = 0, speed = 34, gapSeconds = 1.2, patterns = {"single", "jump", "coins"}},
    {afterSeconds = 7, speed = 34, gapSeconds = 1.2, patterns = {"single", "double", "jump", "slide"}},
    {afterSeconds = 11, speed = 34, gapSeconds = 1.2, patterns = {"double", "jump", "slide", "mixed"}},
}

local function getTemplate(parent: Instance, folderName: string, partName: string): BasePart
    local folder = parent:FindFirstChild(folderName)
    local part = folder and folder:FindFirstChild(partName)
    assert(part and part:IsA("BasePart"), "Missing runner obstacle template: " .. partName)
    return part:Clone()
end

local function makeTrigger(parent: BasePart, name: string, size: Vector3, position: Vector3): BasePart
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.Transparency = 1
    part.Parent = parent
    return part
end

local function markBonus(obstacle: BasePart, action: string): BasePart
    local sign = Instance.new("BillboardGui")
    sign.Name = "BonusSign"
    sign.Size = UDim2.fromOffset(112, 42)
    sign.StudsOffsetWorldSpace = Vector3.new(0, obstacle.Size.Y / 2 + 2.8, 0)
    sign.AlwaysOnTop = true
    sign.MaxDistance = 79
    sign.Parent = obstacle

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(36, 20, 54)
    label.BackgroundTransparency = 0.1
    label.BorderSizePixel = 0
    label.TextColor3 = Color3.fromRGB(244, 224, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Text = if action == "jump" then "BONUS +6\nSPRINGEN" else "BONUS +6\nRUTSCHEN"
    label.Parent = sign
    Instance.new("UICorner", label).CornerRadius = UDim.new(0, 7)

    return makeTrigger(obstacle, "BonusCheckpoint", Vector3.new(5.5, 14, 2.5),
        Vector3.new(obstacle.Position.X, 14, obstacle.Position.Z - 1.8))
end

local RunnerCourse = {}

function RunnerCourse.getStage(distance: number): string
    for _, step in ipairs(PRACTICE) do
        if distance < step.distance + 9 then return step.action end
    end
    return if distance >= 475 then "sprint" else "race"
end

function RunnerCourse.new(obstacles: Instance, coins: Instance, config: CourseConfig)
    local templates: {[string]: BasePart} = {
        block = getTemplate(obstacles, "Monoliths", "Monolith_1"),
        jump = getTemplate(obstacles, "Hurdles", "Hurdle_1"),
        slide = getTemplate(obstacles, "HighGates", "Gate_1"),
    }
    templates.jump.Color = Color3.fromRGB(255, 180, 62)
    templates.slide.Color = Color3.fromRGB(74, 224, 255)
    templates.slide.Position += Vector3.new(0, 2.75, 0)
    local originalCoin = coins:FindFirstChild("Coin_1")
    assert(originalCoin and originalCoin:IsA("BasePart"), "Missing runner coin template")
    local coinTemplate = originalCoin:Clone()

    local function renderRound(seed: number): ({[BasePart]: number}, {BasePart}, {BonusRoute})
        local director = PatternDirector.new(seed, COURSE_TIERS)
        local hits: {[BasePart]: number} = {}
        local pickups: {BasePart} = {}
        local bonusRoutes: {BonusRoute} = {}
        local waves = {}
        for _, distance in ipairs(WAVE_DISTANCES) do
            table.insert(waves, director:nextWave(distance / config.BASE_RUN_SPEED))
        end

        local function addCoin(lane: number, z: number)
            local coin = coinTemplate:Clone()
            coin.Name = "CourseCoin_" .. (#pickups + 1)
            coin.Position = Vector3.new(config.LANES[lane + 2], coinTemplate.Position.Y, z)
            table.insert(pickups, coin)
        end

        for distance = 10, 30, 10 do
            addCoin(0, config.TRACK_START_Z - distance)
        end
        addCoin(-1, config.TRACK_START_Z - 42)
        addCoin(-1, config.TRACK_START_Z - 50)

        for _, step in ipairs(PRACTICE) do
            local template = templates[step.kind]
            local z = config.TRACK_START_Z - step.distance
            local part = template:Clone()
            part.Name = "Practice_" .. step.action
            part.Position = Vector3.new(config.LANES[step.lane + 2], template.Position.Y, z)
            part.CanCollide = false
            part.CanTouch = true
            part.Transparency = 0.18
            part:SetAttribute("PracticeAction", step.action)
            hits[part] = 0
            addCoin(step.coinLane, z + 6)
            addCoin(step.coinLane, z - 7)
        end

        for index, distance in ipairs(WAVE_DISTANCES) do
            local z = config.TRACK_START_Z - distance
            local wave = waves[index]
            local action = BONUS_ACTIONS[index]
            local bonusLane: number? = nil
            if action then
                local nextSafe = waves[index + 1].safeLane
                bonusLane = if wave.safeLane ~= 0 then 0 elseif nextSafe ~= 0 then nextSafe elseif action == "jump" then -1 else 1
            end
            for _, obstacle in ipairs(wave.obstacles) do
                if obstacle.lane ~= bonusLane then
                    local template = templates[obstacle.kind]
                    local part = template:Clone()
                    part.Name = template.Name .. "_Wave" .. index .. "_Lane" .. (obstacle.lane + 2)
                    part.Position = Vector3.new(config.LANES[obstacle.lane + 2], template.Position.Y, z)
                    part:SetAttribute("Wave", index)
                    hits[part] = if obstacle.kind == "block" then 40 else 25
                end
            end

            if action and bonusLane ~= nil then
                local template = templates[action]
                local obstacle = template:Clone()
                obstacle.Name = "BonusObstacle_" .. action
                obstacle.Position = Vector3.new(config.LANES[bonusLane + 2], template.Position.Y, z)
                obstacle:SetAttribute("Wave", index)
                hits[obstacle] = 25
                local route = {obstacle = obstacle, checkpoint = markBonus(obstacle, action), coins = {}, action = action}
                local afterJump = action == "jump"
                for number, offset in ipairs(if afterJump then {14, 18, 22} else {10, 15, 20}) do
                    local coin = coinTemplate:Clone()
                    coin.Name = "BonusCoin_" .. action .. "_" .. number
                    coin.Color = Color3.fromRGB(200, 125, 255)
                    coin.Position = Vector3.new(obstacle.Position.X, coinTemplate.Position.Y + (if afterJump then 1.3 else 0), z - offset)
                    local height = if afterJump then 18 else 7
                    makeTrigger(coin, "PickupVolume", Vector3.new(3, height, 2.8),
                        Vector3.new(coin.Position.X, coinTemplate.Position.Y - 1.5 + height / 2, coin.Position.Z))
                    table.insert(route.coins, coin)
                end
                table.insert(bonusRoutes, route)
            end

            addCoin(wave.safeLane, z + 5)
            addCoin(wave.safeLane, z - 5)
            if wave.pattern == "breather" then
                addCoin(wave.safeLane, z + 10)
                addCoin(wave.safeLane, z)
                addCoin(wave.safeLane, z - 10)
            end
            for _, lane in ipairs(wave.coinLanes) do
                if lane ~= wave.safeLane and lane ~= bonusLane then
                    addCoin(lane, z)
                end
            end
        end

        addCoin(0, config.TRACK_END_Z + 28)
        addCoin(0, config.TRACK_END_Z + 16)

        obstacles:ClearAllChildren()
        coins:ClearAllChildren()
        for part in pairs(hits) do
            part.Parent = obstacles
        end
        for _, coin in ipairs(pickups) do
            coin.Parent = coins
        end
        for _, route in ipairs(bonusRoutes) do
            for _, coin in ipairs(route.coins) do
                coin.Parent = coins
            end
        end
        return hits, pickups, bonusRoutes
    end

    return {renderRound = renderRound}
end

return RunnerCourse
