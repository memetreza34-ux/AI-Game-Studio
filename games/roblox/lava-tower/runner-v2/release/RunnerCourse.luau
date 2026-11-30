--!strict
local PatternDirector = require(script.Parent.RunnerV2.PatternDirector)

type CourseConfig = {
    LANES: {number},
    TRACK_START_Z: number,
    TRACK_END_Z: number,
    BASE_RUN_SPEED: number,
}

local WAVE_DISTANCES = {50, 95, 135, 175, 215, 262, 308, 348, 390, 430, 470, 510}
local COURSE_TIERS = {
    {afterSeconds = 0, speed = 34, gapSeconds = 1.2, patterns = {"single", "jump", "coins"}},
    {afterSeconds = 5, speed = 34, gapSeconds = 1.2, patterns = {"single", "double", "jump", "slide"}},
    {afterSeconds = 10, speed = 34, gapSeconds = 1.2, patterns = {"double", "jump", "slide", "mixed"}},
}

local function getTemplate(parent: Instance, folderName: string, partName: string): BasePart
    local folder = parent:FindFirstChild(folderName)
    local part = folder and folder:FindFirstChild(partName)
    assert(part and part:IsA("BasePart"), "Missing runner obstacle template: " .. partName)
    return part:Clone()
end

local RunnerCourse = {}

function RunnerCourse.new(obstacles: Instance, coins: Instance, config: CourseConfig)
    local templates: {[string]: BasePart} = {
        block = getTemplate(obstacles, "Monoliths", "Monolith_1"),
        jump = getTemplate(obstacles, "Hurdles", "Hurdle_1"),
        slide = getTemplate(obstacles, "HighGates", "Gate_1"),
    }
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
