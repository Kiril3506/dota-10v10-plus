--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____centaur_2Dawaken_2Dmath = require("abilities.ts_abilities.centaur-awaken-math")
local calculateNormalDoubleEdgeDamage = ____centaur_2Dawaken_2Dmath.calculateNormalDoubleEdgeDamage
local calculateShieldAmount = ____centaur_2Dawaken_2Dmath.calculateShieldAmount
local calculateStoredDamage = ____centaur_2Dawaken_2Dmath.calculateStoredDamage
local mergeShieldAmount = ____centaur_2Dawaken_2Dmath.mergeShieldAmount
local sumRecentDamage = ____centaur_2Dawaken_2Dmath.sumRecentDamage
describe(
    nil,
    "calculateStoredDamage",
    function()
        it(
            nil,
            "keeps the converted damage below the cap",
            function()
                expect(
                    nil,
                    calculateStoredDamage(
                        nil,
                        1000,
                        100,
                        800,
                        300
                    )
                ):toBe(1000)
            end
        )
        it(
            nil,
            "clamps to the cap",
            function()
                expect(
                    nil,
                    calculateStoredDamage(
                        nil,
                        5000,
                        100,
                        800,
                        300
                    )
                ):toBe(2400)
            end
        )
    end
)
describe(
    nil,
    "sumRecentDamage",
    function()
        it(
            nil,
            "drops samples that slid out of the window",
            function()
                local samples = {{time = 0, damage = 500}, {time = 5, damage = 300}}
                expect(
                    nil,
                    sumRecentDamage(nil, samples, 7, 6)
                ):toBe(300)
            end
        )
        it(
            nil,
            "keeps a sample exactly on the window edge",
            function()
                expect(
                    nil,
                    sumRecentDamage(nil, {{time = 1, damage = 200}}, 7, 6)
                ):toBe(200)
            end
        )
    end
)
describe(
    nil,
    "calculateNormalDoubleEdgeDamage",
    function()
        it(
            nil,
            "adds the strength part to the base damage",
            function()
                expect(
                    nil,
                    calculateNormalDoubleEdgeDamage(nil, 540, 100, 180)
                ):toBe(720)
            end
        )
    end
)
describe(
    nil,
    "shield",
    function()
        it(
            nil,
            "converts the consumed damage by the shield percent",
            function()
                expect(
                    nil,
                    calculateShieldAmount(nil, 2400, 100)
                ):toBe(2400)
            end
        )
        it(
            nil,
            "keeps the larger remaining shield when merging",
            function()
                expect(
                    nil,
                    mergeShieldAmount(nil, 1000, 600)
                ):toBe(1000)
            end
        )
        it(
            nil,
            "takes the new shield when it is larger",
            function()
                expect(
                    nil,
                    mergeShieldAmount(nil, 300, 600)
                ):toBe(600)
            end
        )
    end
)
return ____exports
