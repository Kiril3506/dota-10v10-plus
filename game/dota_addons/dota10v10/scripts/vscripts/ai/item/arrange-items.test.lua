--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____arrange_2Ditems = require("ai.item.arrange-items")
local EMPTY_SLOT = ____arrange_2Ditems.EMPTY_SLOT
local planSlotSwaps = ____arrange_2Ditems.planSlotSwaps
local function apply(self, items, tiers)
    local result = {unpack(items)}
    for ____, ____value in ipairs(planSlotSwaps(nil, tiers)) do
        local from = ____value[1]
        local to = ____value[2]
        local ____temp_0 = {result[to + 1], result[from + 1]}
        result[from + 1] = ____temp_0[1]
        result[to + 1] = ____temp_0[2]
    end
    return result
end
describe(
    nil,
    "planSlotSwaps",
    function()
        it(
            nil,
            "does nothing when already in order",
            function()
                expect(
                    nil,
                    planSlotSwaps(nil, {
                        1,
                        2,
                        5,
                        5,
                        6,
                        EMPTY_SLOT
                    })
                ):toEqual({})
            end
        )
        it(
            nil,
            "moves higher tiers forward and empty slots last",
            function()
                local tiers = {
                    6,
                    EMPTY_SLOT,
                    5,
                    2,
                    1,
                    5
                }
                expect(
                    nil,
                    apply(nil, tiers, tiers)
                ):toEqual({
                    1,
                    2,
                    5,
                    5,
                    6,
                    EMPTY_SLOT
                })
            end
        )
        it(
            nil,
            "keeps the original order within a tier",
            function()
                expect(
                    nil,
                    apply(nil, {53, 51, 20, 52}, {5, 5, 2, 5})
                ):toEqual({20, 53, 51, 52})
            end
        )
    end
)
return ____exports
