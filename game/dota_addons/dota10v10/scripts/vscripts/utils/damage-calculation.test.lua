local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateActualDamage = ____damage_2Dcalculation.calculateActualDamage
local calculateAttackDPS = ____damage_2Dcalculation.calculateAttackDPS
local calculateExpectedHitDamage = ____damage_2Dcalculation.calculateExpectedHitDamage
local function createTarget(self, overrides)
    if overrides == nil then
        overrides = {}
    end
    return __TS__ObjectAssign(
        {
            GetPhysicalArmorValue = jest:fn():mockReturnValue(0),
            GetEvasion = jest:fn():mockReturnValue(0)
        },
        overrides
    )
end
describe(
    nil,
    "calculateActualDamage",
    function()
        it(
            nil,
            "reduces damage against positive armor",
            function()
                local target = createTarget(
                    nil,
                    {GetPhysicalArmorValue = jest:fn():mockReturnValue(10)}
                )
                expect(
                    nil,
                    calculateActualDamage(nil, 100, target)
                ):toBeCloseTo(62.5)
            end
        )
        it(
            nil,
            "leaves damage unchanged against zero armor",
            function()
                local target = createTarget(nil)
                expect(
                    nil,
                    calculateActualDamage(nil, 100, target)
                ):toBeCloseTo(100)
            end
        )
        it(
            nil,
            "amplifies damage against negative armor",
            function()
                local target = createTarget(
                    nil,
                    {GetPhysicalArmorValue = jest:fn():mockReturnValue(-5)}
                )
                expect(
                    nil,
                    calculateActualDamage(nil, 100, target)
                ):toBeCloseTo(123.08, 1)
            end
        )
    end
)
describe(
    nil,
    "calculateExpectedHitDamage",
    function()
        it(
            nil,
            "discounts damage by evasion chance",
            function()
                local target = createTarget(
                    nil,
                    {
                        GetPhysicalArmorValue = jest:fn():mockReturnValue(10),
                        GetEvasion = jest:fn():mockReturnValue(0.25)
                    }
                )
                expect(
                    nil,
                    calculateExpectedHitDamage(nil, 100, target)
                ):toBeCloseTo(62.5 * 0.75)
            end
        )
    end
)
describe(
    nil,
    "calculateAttackDPS",
    function()
        it(
            nil,
            "combines raw damage, mitigation and attack speed",
            function()
                local target = createTarget(
                    nil,
                    {
                        GetPhysicalArmorValue = jest:fn():mockReturnValue(10),
                        GetEvasion = jest:fn():mockReturnValue(0.2)
                    }
                )
                local attacker = {
                    GetAverageTrueAttackDamage = jest:fn():mockReturnValue(100),
                    GetAttacksPerSecond = jest:fn():mockReturnValue(1.5)
                }
                expect(
                    nil,
                    calculateAttackDPS(nil, attacker, target)
                ):toBeCloseTo(62.5 * 0.8 * 1.5)
            end
        )
        it(
            nil,
            "returns zero DPS when the attacker cannot hit",
            function()
                local target = createTarget(nil)
                local attacker = {
                    GetAverageTrueAttackDamage = jest:fn():mockReturnValue(0),
                    GetAttacksPerSecond = jest:fn():mockReturnValue(1)
                }
                expect(
                    nil,
                    calculateAttackDPS(nil, attacker, target)
                ):toBe(0)
            end
        )
    end
)
return ____exports
