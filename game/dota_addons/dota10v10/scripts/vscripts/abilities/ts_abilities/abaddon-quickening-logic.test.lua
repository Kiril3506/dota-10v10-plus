--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____abaddon_2Dquickening_2Dlogic = require("abilities.ts_abilities.abaddon-quickening-logic")
local calculateQuickeningCooldownPlans = ____abaddon_2Dquickening_2Dlogic.calculateQuickeningCooldownPlans
local getQuickeningCooldownReduction = ____abaddon_2Dquickening_2Dlogic.getQuickeningCooldownReduction
local isQuickeningDeathInRange = ____abaddon_2Dquickening_2Dlogic.isQuickeningDeathInRange
describe(
    nil,
    "Abaddon Quickening death reduction",
    function()
        it(
            nil,
            "uses six seconds for a hero death",
            function()
                expect(
                    nil,
                    getQuickeningCooldownReduction(nil, true, 6, 0.5)
                ):toBe(6)
            end
        )
        it(
            nil,
            "uses half a second for every non-hero death",
            function()
                expect(
                    nil,
                    getQuickeningCooldownReduction(nil, false, 6, 0.5)
                ):toBe(0.5)
            end
        )
        it(
            nil,
            "triggers only inside the configured radius",
            function()
                expect(
                    nil,
                    isQuickeningDeathInRange(nil, 900, 900)
                ):toBe(true)
                expect(
                    nil,
                    isQuickeningDeathInRange(nil, 900.01, 900)
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "Abaddon Quickening cooldown plans",
    function()
        it(
            nil,
            "reduces active ability and item cooldowns",
            function()
                expect(
                    nil,
                    calculateQuickeningCooldownPlans(nil, {{entityIndex = 11, remainingCooldown = 10}, {entityIndex = 22, remainingCooldown = 8}}, 6)
                ):toEqual({{entityIndex = 11, nextCooldown = 4}, {entityIndex = 22, nextCooldown = 2}})
            end
        )
        it(
            nil,
            "never restarts a cooldown below zero",
            function()
                expect(
                    nil,
                    calculateQuickeningCooldownPlans(nil, {{entityIndex = 11, remainingCooldown = 3}}, 6)
                ):toEqual({{entityIndex = 11, nextCooldown = 0}})
            end
        )
        it(
            nil,
            "ignores ready abilities and deduplicates the same item entity",
            function()
                expect(
                    nil,
                    calculateQuickeningCooldownPlans(nil, {{entityIndex = 11, remainingCooldown = 0}, {entityIndex = 22, remainingCooldown = 9}, {entityIndex = 22, remainingCooldown = 9}}, 0.5)
                ):toEqual({{entityIndex = 22, nextCooldown = 8.5}})
            end
        )
    end
)
return ____exports
