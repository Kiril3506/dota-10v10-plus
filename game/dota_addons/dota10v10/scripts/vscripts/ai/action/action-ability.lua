local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____ability_2Dcast = require("ai.ability.ability-cast")
local ApplyAbilityAction = ____ability_2Dcast.ApplyAbilityAction
local CastAbilityOnTargetByBehavior = ____ability_2Dcast.CastAbilityOnTargetByBehavior
local GetFullCastRange = ____ability_2Dcast.GetFullCastRange
local ____action_2Dfind = require("ai.action.action-find")
local ActionFind = ____action_2Dfind.ActionFind
local ____cast_2Dcondition = require("ai.action.cast-condition")
local CheckAbilityConditionFailure = ____cast_2Dcondition.CheckAbilityConditionFailure
local CheckUnitConditionFailure = ____cast_2Dcondition.CheckUnitConditionFailure
local DeepMerge = ____cast_2Dcondition.DeepMerge
local FilterTargetWithCondition = ____cast_2Dcondition.FilterTargetWithCondition
____exports.ActionAbility = __TS__Class()
local ActionAbility = ____exports.ActionAbility
ActionAbility.name = "ActionAbility"
function ActionAbility.prototype.____constructor(self)
end
function ActionAbility.CastAbilityOnFindEnemyHero(self, ai, abilityName, condition)
    return self:CastAbilityOnFindEnemy(ai, abilityName, condition, DOTA_UNIT_TARGET_HERO)
end
function ActionAbility.CastAbilityOnFindEnemyCreep(self, ai, abilityName, condition)
    local defaultCondition = {self = {unitCondition = {manaPercent = {gte = 50}, healthPercent = {gte = 50}}}, ability = {level = {gte = 3}}}
    local mergedCondition = DeepMerge(nil, defaultCondition, condition)
    return self:CastAbilityOnFindEnemy(
        ai,
        abilityName,
        mergedCondition,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS
    )
end
function ActionAbility.CastAbilityOnFindEnemy(self, ai, abilityName, condition, typeFilter, flagFilterExtra)
    local hero = ai:GetHero()
    local ability = hero:FindAbilityByName(abilityName)
    if not ability then
        return false
    end
    if not ability:IsFullyCastable() then
        return false
    end
    local ____CheckUnitConditionFailure_4 = CheckUnitConditionFailure
    local ____opt_0 = condition and condition.self
    if ____CheckUnitConditionFailure_4(nil, hero, ____opt_0 and ____opt_0.unitCondition) then
        return false
    end
    if CheckAbilityConditionFailure(nil, ability, condition and condition.ability) then
        return false
    end
    if typeFilter == DOTA_UNIT_TARGET_HERO then
        if ai:FindNearestEnemyHero() == nil then
            return false
        end
    elseif typeFilter == DOTA_UNIT_TARGET_CREEP then
        if ai:FindNearestEnemyCreep() == nil then
            return false
        end
    end
    local flagFilter = DOTA_UNIT_TARGET_FLAG_NONE
    if flagFilterExtra then
        flagFilter = flagFilter + flagFilterExtra
    end
    local ____opt_9 = condition and condition.target
    local ____opt_7 = ____opt_9 and ____opt_9.range
    local findRange = ____opt_7 and ____opt_7.lte or GetFullCastRange(nil, hero, ability)
    if condition and condition.debug then
        print((("[AI] CastAbilityOnEnemy " .. abilityName) .. " findRange ") .. tostring(findRange))
    end
    local enemies = ActionFind:FindEnemies(
        hero,
        findRange,
        typeFilter,
        flagFilter,
        FIND_ANY_ORDER
    )
    local target = FilterTargetWithCondition(nil, condition, enemies, hero)
    if not target then
        if condition and condition.debug then
            print(("[AI] CastAbilityOnEnemy " .. abilityName) .. " target not found")
        end
        return false
    end
    if condition and condition.action then
        return self:doAction(condition, ability)
    end
    return CastAbilityOnTargetByBehavior(nil, hero, ability, target)
end
function ActionAbility.findOneVisibleUnits(self, units, ____self)
    for ____, unit in ipairs(units) do
        if unit:IsAlive() and unit:CanEntityBeSeenByMyTeam(____self) then
            return unit
        end
    end
    return nil
end
function ActionAbility.doAction(self, condition, ability)
    if not condition.action then
        return false
    end
    return ApplyAbilityAction(nil, ability, condition.action)
end
return ____exports
