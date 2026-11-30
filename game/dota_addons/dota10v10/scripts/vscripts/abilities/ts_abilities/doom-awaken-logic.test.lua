--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____doom_2Dawaken_2Dlogic = require("abilities.ts_abilities.doom-awaken-logic")
local getDoomAwakenedNativeScepterRadius = ____doom_2Dawaken_2Dlogic.getDoomAwakenedNativeScepterRadius
describe(
    nil,
    "getDoomAwakenedNativeScepterRadius",
    function()
        it(
            nil,
            "reads the current native Scepter aura radius instead of using cast range",
            function()
                expect(
                    nil,
                    getDoomAwakenedNativeScepterRadius(nil, {AbilityValues = {scepter_aura_radius = {value = "0", special_bonus_scepter = "+350"}}}, 4)
                ):toBe(350)
            end
        )
        it(
            nil,
            "selects the current ability level and clamps invalid values to zero",
            function()
                expect(
                    nil,
                    getDoomAwakenedNativeScepterRadius(nil, {AbilityValues = {scepter_aura_radius = {value = "100 200 300 400", special_bonus_scepter = "10 20 30 40"}}}, 3)
                ):toBe(330)
                expect(
                    nil,
                    getDoomAwakenedNativeScepterRadius(nil, {}, 1)
                ):toBe(0)
            end
        )
    end
)
return ____exports
