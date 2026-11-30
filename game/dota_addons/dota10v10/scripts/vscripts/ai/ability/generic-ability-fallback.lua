local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local GetAbilityBehaviorBits = ____cast_2Dcondition.GetAbilityBehaviorBits
local HasAbilityBehavior = ____cast_2Dcondition.HasAbilityBehavior
local ____target_2Ddispatch = require("ai.action.target-dispatch")
local TryCastBySpec = ____target_2Ddispatch.TryCastBySpec
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 为未登记技能提供只面向敌方英雄的最低施法能力。
____exports.GenericAbilityFallback = __TS__Class()
local GenericAbilityFallback = ____exports.GenericAbilityFallback
GenericAbilityFallback.name = "GenericAbilityFallback"
function GenericAbilityFallback.prototype.____constructor(self)
end
function GenericAbilityFallback.TryCast(self, ai, ability)
    if not self:CanCast(ability) then
        return false
    end
    if not TryCastBySpec(
        nil,
        ai,
        ability,
        TargetSide.EnemyHero,
        nil
    ) then
        return false
    end
    return true
end
function GenericAbilityFallback.CanCast(self, ability)
    if ability:GetLevel() < 1 or not ability:IsFullyCastable() or ability:IsHidden() then
        return false
    end
    if ability:GetAbilityType() == ABILITY_TYPE_ULTIMATE then
        return false
    end
    local behavior = GetAbilityBehaviorBits(nil, ability)
    if self:HasUnsupportedBehavior(behavior) then
        return false
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then
        return self:CanTargetEnemyHero(ability)
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_POINT) then
        return self:CanUseEnemyHeroPosition(ability)
    end
    return false
end
function GenericAbilityFallback.HasUnsupportedBehavior(self, behavior)
    return HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_NO_TARGET) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_CHANNELLED) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_TOGGLE) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_AUTOCAST) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_ATTACK) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_VECTOR_TARGETING) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_OPTIONAL_UNIT_TARGET) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_OPTIONAL_POINT) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_OPTIONAL_NO_TARGET) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_ITEM) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_PASSIVE) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_HIDDEN) or HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE)
end
function GenericAbilityFallback.CanTargetEnemyHero(self, ability)
    local targetTeam = ability:GetAbilityTargetTeam()
    if targetTeam ~= DOTA_UNIT_TARGET_TEAM_ENEMY and targetTeam ~= DOTA_UNIT_TARGET_TEAM_BOTH then
        return false
    end
    return self:HasHeroTargetType(ability:GetAbilityTargetType())
end
function GenericAbilityFallback.CanUseEnemyHeroPosition(self, ability)
    local targetTeam = ability:GetAbilityTargetTeam()
    if targetTeam ~= DOTA_UNIT_TARGET_TEAM_ENEMY and targetTeam ~= DOTA_UNIT_TARGET_TEAM_BOTH and targetTeam ~= DOTA_UNIT_TARGET_TEAM_NONE then
        return false
    end
    local targetType = ability:GetAbilityTargetType()
    return targetType == DOTA_UNIT_TARGET_NONE or self:HasHeroTargetType(targetType)
end
function GenericAbilityFallback.HasHeroTargetType(self, targetType)
    return bit.band(targetType, DOTA_UNIT_TARGET_HERO) ~= 0 and bit.band(targetType, DOTA_UNIT_TARGET_CUSTOM) == 0
end
return ____exports
