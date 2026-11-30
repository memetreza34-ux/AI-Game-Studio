local shared = game:GetService("ReplicatedStorage")
local course = require(game.ServerScriptService.RunnerCourse).new(workspace.Obstacles, workspace.Coins, require(shared.GameConfig))
local waveZs = {-65, -112, -158, -198, -240, -280, -320, -360}

for seed = 1, 50 do
    local obstacles, coins, bonus = course.renderRound(seed)
    assert(#bonus == 2 and bonus[1].action == "jump" and bonus[2].action == "slide")
    local goldByZ = {}
    local previousX = 0
    for _, z in ipairs(waveZs) do
        for _, coin in ipairs(coins) do
            if coin.Position.Z == z + 5 then
                goldByZ[z] = coin.Position.X
                break
            end
        end
        local x = goldByZ[z]
        assert(x and math.abs(x - previousX) <= 10, "Unreachable safe route at seed " .. seed)
        previousX = x
        for obstacle in pairs(obstacles) do
            assert(obstacle.Position.Z ~= z or obstacle.Position.X ~= x, "Blocked safe lane at seed " .. seed)
        end
    end

    for _, route in ipairs(bonus) do
        local obstacle = route.obstacle
        local index = table.find(waveZs, obstacle.Position.Z)
        assert(index and obstacle.Position.X ~= goldByZ[waveZs[index]])
        assert(math.abs(obstacle.Position.X - goldByZ[waveZs[index + 1]]) <= 10)
        assert(#route.coins == 3 and not route.checkpoint.CanCollide)
        assert(obstacle:FindFirstChild("BonusSign"))
        for _, coin in ipairs(route.coins) do
            assert(coin.Position.X == obstacle.Position.X and coin.Position.Z < obstacle.Position.Z)
        end
    end
end
print("V5_LAYOUTS_PASS 50 routes, 400 safe waves, 100 optional challenges")
