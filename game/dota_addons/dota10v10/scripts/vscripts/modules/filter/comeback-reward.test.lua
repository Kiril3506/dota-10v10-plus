--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____comeback_2Dreward = require("modules.filter.comeback-reward")
local farmRewardBonus = ____comeback_2Dreward.farmRewardBonus
describe(
    nil,
    "farmRewardBonus",
    function()
        it:each({
            {0, 1},
            {1, 1.03},
            {6, 1.18},
            {10, 1.3},
            {11, 1.3}
        })(
            nil,
            "should scale the reward with %i towers lost",
            function(____, towersLost, expected)
                expect(
                    nil,
                    farmRewardBonus(nil, towersLost)
                ):toBeCloseTo(expected, 5)
            end
        )
    end
)
return ____exports
