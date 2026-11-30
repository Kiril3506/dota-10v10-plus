--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local GetAbilityBehaviorBits = ____cast_2Dcondition.GetAbilityBehaviorBits
local HasAbilityBehavior = ____cast_2Dcondition.HasAbilityBehavior
--- 技能的有效施法距离 = KV 中 AbilityCastRange + 施法者的施法距离加成。
function ____exports.GetFullCastRange(self, ____self, ability)
    local range = ability:GetCastRange(
        ____self:GetAbsOrigin(),
        nil
    )
    local castRangeIncrease = ____self:GetCastRangeBonus()
    return range + castRangeIncrease
end
--- 给定一个已选定的 target，按 ability 的 behavior 位掩码自动派发到对应的 CastAbility 调用。
-- 
--  - UNIT_TARGET   → CastAbilityOnTarget(target)
--  - POINT / AOE   → CastAbilityOnPosition(castPosition ?? target.GetAbsOrigin())
--  - NO_TARGET     → CastAbilityNoTarget()
-- 
-- castPosition 可选：当 spec 配置了 castMode='projectedOnCastRange' 时，dispatcher 会
-- 算出投影点并传入，覆盖默认的"释放点 = 目标位置"。
-- 
-- 由 dispatcher 根据技能 behavior 统一调用。
function ____exports.CastAbilityOnTargetByBehavior(self, hero, ability, target, castPosition)
    local playerId = hero:GetPlayerOwnerID()
    local behavior = GetAbilityBehaviorBits(nil, ability)
    if castPosition and HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_POINT) then
        hero:CastAbilityOnPosition(castPosition, ability, playerId)
        return true
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then
        hero:CastAbilityOnTarget(target, ability, playerId)
        return true
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_POINT) then
        hero:CastAbilityOnPosition(
            castPosition or target:GetAbsOrigin(),
            ability,
            playerId
        )
        return true
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_AOE) then
        hero:CastAbilityOnPosition(
            castPosition or target:GetAbsOrigin(),
            ability,
            playerId
        )
        return true
    end
    if HasAbilityBehavior(nil, behavior, DOTA_ABILITY_BEHAVIOR_NO_TARGET) then
        hero:CastAbilityNoTarget(ability, playerId)
        return true
    end
    return false
end
--- 执行 spec 中声明的开关动作（toggle / autocast）。仅切换状态，不走正常施法派发。
-- 
-- 用于 bot 主动开启抽奖抽到的法球/开关类被动技能（默认关闭，不开启永不生效）：
--  - toggleOn / toggleOff：切换 TOGGLE 技能开关（如分裂箭、严寒烧灼有 A 杖时）
--  - autoCastOn：开启自动施法（毒性攻击、霜冻之箭等攻击型法球）
-- 
-- 仅当目标状态与当前状态不一致时才切换；toggle 切换返回 true（命中本 tick），自动施法切换不占用本 tick。
-- 由 dispatcher 在命中对应 action 条件时调用。
function ____exports.ApplyAbilityAction(self, ability, action)
    if action.toggleOn and not ability:GetToggleState() then
        ability:ToggleAbility()
        return true
    end
    if action.toggleOff and ability:GetToggleState() then
        ability:ToggleAbility()
        return true
    end
    if action.autoCastOn and not ability:GetAutoCastState() then
        ability:ToggleAutoCast()
        return false
    end
    return false
end
return ____exports
