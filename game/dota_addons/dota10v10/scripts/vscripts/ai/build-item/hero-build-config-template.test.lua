--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____hero_2Dbuild_2Dconfig_2Dtemplate = require("ai.build-item.hero-build-config-template")
local GetTomePurchaseCap = ____hero_2Dbuild_2Dconfig_2Dtemplate.GetTomePurchaseCap
local PrimaryAttributeTomeWeights = ____hero_2Dbuild_2Dconfig_2Dtemplate.PrimaryAttributeTomeWeights
describe(
    nil,
    "PrimaryAttributeTomeWeights",
    function()
        it(
            nil,
            "weights strength primary attribute towards strength tomes",
            function()
                local weights = PrimaryAttributeTomeWeights[DOTA_ATTRIBUTE_STRENGTH]
                expect(nil, weights.strength):toBe(0.5)
                expect(nil, weights.agility):toBe(0.25)
                expect(nil, weights.intelligence):toBe(0.25)
            end
        )
        it(
            nil,
            "weights agility primary attribute towards agility tomes",
            function()
                local weights = PrimaryAttributeTomeWeights[DOTA_ATTRIBUTE_AGILITY]
                expect(nil, weights.agility):toBe(0.5)
                expect(nil, weights.strength):toBe(0.25)
                expect(nil, weights.intelligence):toBe(0.25)
            end
        )
        it(
            nil,
            "weights intellect primary attribute towards intelligence tomes",
            function()
                local weights = PrimaryAttributeTomeWeights[DOTA_ATTRIBUTE_INTELLECT]
                expect(nil, weights.intelligence):toBe(0.5)
                expect(nil, weights.strength):toBe(0.25)
                expect(nil, weights.agility):toBe(0.25)
            end
        )
        it(
            nil,
            "spreads weights evenly for all-around primary attribute",
            function()
                local weights = PrimaryAttributeTomeWeights[DOTA_ATTRIBUTE_ALL]
                expect(nil, weights.strength):toBeCloseTo(1 / 3)
                expect(nil, weights.agility):toBeCloseTo(1 / 3)
                expect(nil, weights.intelligence):toBeCloseTo(1 / 3)
            end
        )
    end
)
describe(
    nil,
    "GetTomePurchaseCap",
    function()
        it:each({
            {2.9, 6},
            {3, 12},
            {5.9, 12},
            {6, 20},
            {9.9, 20},
            {10, 30},
            {15, 60},
            {20, 60},
            {40, 60},
            {100, 60}
        })(
            nil,
            "returns %d cap for multiplier %d",
            function(____, multiplier, expectedCap)
                expect(
                    nil,
                    GetTomePurchaseCap(nil, multiplier)
                ):toBe(expectedCap)
            end
        )
    end
)
return ____exports
