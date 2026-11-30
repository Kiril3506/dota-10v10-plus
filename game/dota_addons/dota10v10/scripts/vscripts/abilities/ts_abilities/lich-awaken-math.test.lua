--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____lich_2Dawaken_2Dmath = require("abilities.ts_abilities.lich-awaken-math")
local calculateLichAwakenDamage = ____lich_2Dawaken_2Dmath.calculateLichAwakenDamage
local calculateLichAwakenDetonationDamage = ____lich_2Dawaken_2Dmath.calculateLichAwakenDetonationDamage
local isLichAwakenMarkTarget = ____lich_2Dawaken_2Dmath.isLichAwakenMarkTarget
local isRoshanUnitName = ____lich_2Dawaken_2Dmath.isRoshanUnitName
describe(
    nil,
    "lich awaken math",
    function()
        it(
            nil,
            "scales each Chain Frost hit from current intelligence",
            function()
                expect(
                    nil,
                    calculateLichAwakenDamage(nil, 400, 0.75)
                ):toBe(300)
            end
        )
        it(
            nil,
            "scales the natural three-stack detonation from current intelligence",
            function()
                expect(
                    nil,
                    calculateLichAwakenDetonationDamage(nil, 400, 2.25, 1)
                ):toBe(900)
            end
        )
        it(
            nil,
            "scales Frost Nova early detonation by consumed stacks",
            function()
                expect(
                    nil,
                    calculateLichAwakenDetonationDamage(nil, 400, 0.75, 2)
                ):toBe(600)
            end
        )
        it(
            nil,
            "recognizes only npc_dota_roshan as Roshan",
            function()
                expect(
                    nil,
                    isRoshanUnitName(nil, "npc_dota_roshan")
                ):toBe(true)
                expect(
                    nil,
                    isRoshanUnitName(nil, "npc_dota_roshan_custom")
                ):toBe(false)
                expect(
                    nil,
                    isRoshanUnitName(nil, "npc_dota_roshan_2")
                ):toBe(false)
            end
        )
        it(
            nil,
            "allows real heroes and Roshan to receive marks but rejects illusions and creeps",
            function()
                expect(
                    nil,
                    isLichAwakenMarkTarget(nil, false, true, false)
                ):toBe(true)
                expect(
                    nil,
                    isLichAwakenMarkTarget(nil, false, true, true)
                ):toBe(false)
                expect(
                    nil,
                    isLichAwakenMarkTarget(nil, true, false, false)
                ):toBe(true)
                expect(
                    nil,
                    isLichAwakenMarkTarget(nil, false, false, false)
                ):toBe(false)
            end
        )
    end
)
return ____exports
