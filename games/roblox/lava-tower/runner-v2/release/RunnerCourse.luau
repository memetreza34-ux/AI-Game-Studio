--!strict
local PatternDirector = require(script.Parent.RunnerV2.PatternDirector)

type CourseConfig = {
    LANES: {number},
    TRACK_START_Z: number,
    TRACK_END_Z: number,
    BASE_RUN_SPEED: number,
}

local PRACTICE = {
    {kind = "block", action = "lanes", distance = 60, lane = 0, coinLane = -1},
    {kind = "jump", action = "jump", distance = 110, lane = 0, coinLane = 0},
    {kind = "slide", action = "slide", distance = 163, lane = 0, coinLane = 0},
}
local WAVE_DISTANCES = {215, 262, 308, 348, 390, 430, 470, 510}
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

    local function renderRound(seed: number): ({[BasePart]: number}, {BasePart})
        local director = PatternDirector.new(seed, COURSE_TIERS)
        local hits: {[BasePart]: number} = {}
        local pickups: {BasePart} = {}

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
            local wave = director:nextWave(distance / config.BASE_RUN_SPEED)
            for _, obstacle in ipairs(wave.obstacles) do
                local template = templates[obstacle.kind]
                local part = template:Clone()
                part.Name = template.Name .. "_Wave" .. index .. "_Lane" .. (obstacle.lane + 2)
                part.Position = Vector3.new(config.LANES[obstacle.lane + 2], template.Position.Y, z)
                part:SetAttribute("Wave", index)
                hits[part] = if obstacle.kind == "block" then 40 else 25
            end

            addCoin(wave.safeLane, z + 5)
            addCoin(wave.safeLane, z - 5)
            if wave.pattern == "breather" then
                addCoin(wave.safeLane, z + 10)
                addCoin(wave.safeLane, z)
                addCoin(wave.safeLane, z - 10)
            end
            for _, lane in ipairs(wave.coinLanes) do
                if lane ~= wave.safeLane then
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
        return hits, pickups
    end

    return {renderRound = renderRound}
end

return RunnerCourse
