local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local DeepMerge = ____cast_2Dcondition.DeepMerge
local ____target_2Ddispatch = require("ai.action.target-dispatch")
local TryCastBySpec = ____target_2Ddispatch.TryCastBySpec
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____generic_2Dability_2Dfallback = require("ai.ability.generic-ability-fallback")
local GenericAbilityFallback = ____generic_2Dability_2Dfallback.GenericAbilityFallback
--- 对小兵施法时自动套用的默认条件；spec 中的同路径值会通过 DeepMerge 覆盖。
local CREEP_DEFAULT_CONDITION = {self = {unitCondition = {manaPercent = {gte = 40}, healthPercent = {gte = 40}}, noEnemyHeroInRange = 900}, ability = {level = {gte = 2}}, target = {count = {gte = 2}}}
--- 合并结果只由两个模块级常量决定，跨 tick 恒定，重算只会白白制造垃圾对象。
local creepConditionCache = __TS__New(Map)
function ____exports.GetCreepCondition(self, spec)
    local cached = creepConditionCache:get(spec)
    if cached then
        return cached
    end
    local merged = DeepMerge(nil, CREEP_DEFAULT_CONDITION, spec.condition)
    creepConditionCache:set(spec, merged)
    return merged
end
function ____exports.ShouldTryCreepSpec(self, mode)
    return mode == "laning" or mode == "push" or mode == "farm" or mode == "defend" or mode == "roshan"
end
____exports.AbilityDispatcher = __TS__Class()
local AbilityDispatcher = ____exports.AbilityDispatcher
AbilityDispatcher.name = "AbilityDispatcher"
function AbilityDispatcher.prototype.____constructor(self)
end
function AbilityDispatcher.Run(self, ai)
    local hero = ai:GetHero()
    if hero:IsSilenced() then
        return false
    end
    local abilityCount = hero:GetAbilityCount()
    do
        local i = 0
        while i < abilityCount do
            do
                local ability = hero:GetAbilityByIndex(i)
                if not ability then
                    goto __continue8
                end
                if not ability:IsFullyCastable() then
                    goto __continue8
                end
                local specs = AbilityRegistry:get(ability:GetName())
                if specs then
                    for ____, spec in ipairs(specs) do
                        do
                            if spec.targetSide == TargetSide.EnemyCreep and not ____exports.ShouldTryCreepSpec(nil, ai.mode) then
                                goto __continue12
                            end
                            local condition = spec.targetSide == TargetSide.EnemyCreep and ____exports.GetCreepCondition(nil, spec) or spec.condition
                            if TryCastBySpec(
                                nil,
                                ai,
                                ability,
                                spec.targetSide,
                                condition
                            ) then
                                return true
                            end
                        end
                        ::__continue12::
                    end
                    goto __continue8
                end
                if GenericAbilityFallback:TryCast(ai, ability) then
                    return true
                end
            end
            ::__continue8::
            i = i + 1
        end
    end
    return false
end
return ____exports
