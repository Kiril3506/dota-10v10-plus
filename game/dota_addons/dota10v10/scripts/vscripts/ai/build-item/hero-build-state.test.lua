--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____hero_2Dbuild_2Dstate = require("ai.build-item.hero-build-state")
local GetT5ItemCount = ____hero_2Dbuild_2Dstate.GetT5ItemCount
describe(
    nil,
    "GetT5ItemCount",
    function()
        it:each({
            {1, 0},
            {2.9, 0},
            {3, 1},
            {4.9, 1},
            {5, 2},
            {6.9, 2},
            {7, 3},
            {9.9, 3},
            {10, 4},
            {14.9, 4},
            {15, 5},
            {19.9, 5},
            {20, 6},
            {40, 6}
        })(
            nil,
            "returns %d slots for multiplier %d",
            function(____, multiplier, expectedCount)
                expect(
                    nil,
                    GetT5ItemCount(nil, multiplier)
                ):toBe(expectedCount)
            end
        )
    end
)
return ____exports
