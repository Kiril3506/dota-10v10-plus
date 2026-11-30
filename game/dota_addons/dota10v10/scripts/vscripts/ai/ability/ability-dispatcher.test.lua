--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____ability_2Ddispatcher = require("ai.ability.ability-dispatcher")
local GetCreepCondition = ____ability_2Ddispatcher.GetCreepCondition
local ShouldTryCreepSpec = ____ability_2Ddispatcher.ShouldTryCreepSpec
local function creepSpec(____, condition)
    return {abilityName = "test_ability", targetSide = TargetSide.EnemyCreep, condition = condition}
end
describe(
    nil,
    "creep ability policy",
    function()
        it(
            nil,
            "requires two targets by default",
            function()
                local ____opt_0 = GetCreepCondition(
                    nil,
                    creepSpec(nil)
                ).target
                expect(nil, ____opt_0 and ____opt_0.count):toEqual({gte = 2})
            end
        )
        it(
            nil,
            "allows creep spells from level two by default",
            function()
                local ____opt_2 = GetCreepCondition(
                    nil,
                    creepSpec(nil)
                ).ability
                expect(nil, ____opt_2 and ____opt_2.level):toEqual({gte = 2})
            end
        )
        it(
            nil,
            "allows an explicit single-target use",
            function()
                local condition = GetCreepCondition(
                    nil,
                    creepSpec(nil, {target = {count = {gte = 1}}})
                )
                local ____opt_4 = condition.target
                expect(nil, ____opt_4 and ____opt_4.count):toEqual({gte = 1})
            end
        )
        it:each({"laning", "push", "farm", "defend"})(
            nil,
            "allows creep spells in %s mode",
            function(____, mode)
                expect(
                    nil,
                    ShouldTryCreepSpec(nil, mode)
                ):toBe(true)
            end
        )
        it:each({"fight", "retreat", "recover", "hold"})(
            nil,
            "skips creep spells in %s mode",
            function(____, mode)
                expect(
                    nil,
                    ShouldTryCreepSpec(nil, mode)
                ):toBe(false)
            end
        )
    end
)
return ____exports
