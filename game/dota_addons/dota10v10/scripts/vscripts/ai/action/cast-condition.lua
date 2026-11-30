local ____lualib = require("lualib_bundle")
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local ____exports = {}
local CountUnitsInRange, CountEnemiesAround, IsFleeing, IsAttackedByTower, IsMovementImpaired, isObject, isNumberRange, TOWER_ATTACK_SEARCH_RADIUS, IMPAIRED_MOVE_SPEED
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
function CountUnitsInRange(self, condition, units, ____self)
    local total = 0
    for ____, unit in ipairs(units) do
        do
            if not unit:IsAlive() then
                goto __continue22
            end
            local ____opt_28 = condition and condition.target
            if ____opt_28 and ____opt_28.excludeSelf and unit:GetEntityIndex() == ____self:GetEntityIndex() then
                goto __continue22
            end
            local ____exports_CheckNumberRangeFailure_37 = ____exports.CheckNumberRangeFailure
            local ____temp_36 = ____self:GetRangeToUnit(unit)
            local ____opt_32 = condition and condition.target
            if ____exports_CheckNumberRangeFailure_37(nil, ____temp_36, ____opt_32 and ____opt_32.range) then
                goto __continue22
            end
            total = total + 1
        end
        ::__continue22::
    end
    return total
end
function CountEnemiesAround(self, ____self, unit, range)
    return #FindUnitsInRadius(
        ____self:GetTeamNumber(),
        unit:GetAbsOrigin(),
        nil,
        range,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
end
function IsFleeing(self, unit, range)
    local enemy = FindUnitsInRadius(
        unit:GetTeamNumber(),
        unit:GetAbsOrigin(),
        nil,
        range,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NO_INVIS,
        FIND_CLOSEST,
        false
    )[1]
    return enemy ~= nil and not ____exports.CheckFacingFailure(
        nil,
        "back",
        unit:GetForwardVector(),
        enemy:GetAbsOrigin():__sub(unit:GetAbsOrigin())
    )
end
function IsAttackedByTower(self, unit)
    local towers = FindUnitsInRadius(
        unit:GetTeamNumber(),
        unit:GetAbsOrigin(),
        nil,
        TOWER_ATTACK_SEARCH_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_BUILDING,
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )
    return __TS__ArraySome(
        towers,
        function(____, tower) return tower:IsTower() and tower:GetAttackTarget() == unit end
    )
end
--- 目标是否落在施法者身前 distance 处、半径 radius 的圆外。forward 须为单位向量。
function ____exports.CheckAheadCircleFailure(self, forward, toTarget, distance, radius)
    local dx = toTarget.x - forward.x * distance
    local dy = toTarget.y - forward.y * distance
    return dx * dx + dy * dy > radius * radius
end
function ____exports.CheckFacingFailure(self, facing, forward, toTarget)
    if not facing then
        return false
    end
    local dot = forward.x * toTarget.x + forward.y * toTarget.y
    if facing == "front" then
        return dot <= 0
    end
    return dot >= 0
end
--- 检查单位是否满足指定条件
-- 
-- @param unit - 要检查的单位
-- @param unitCondition - 可选的条件，用于检查单位
-- @returns 如果单位检测失败，则返回 `true`，否则返回 `false`
function ____exports.CheckUnitConditionFailure(self, unit, unitCondition)
    if not unitCondition then
        return false
    end
    if ____exports.CheckNumberRangeFailure(
        nil,
        unit:GetHealth(),
        unitCondition.health
    ) then
        return true
    end
    if ____exports.CheckNumberRangeFailure(
        nil,
        unit:GetHealthPercent(),
        unitCondition.healthPercent
    ) then
        return true
    end
    if ____exports.CheckNumberRangeFailure(
        nil,
        unit:GetManaPercent(),
        unitCondition.manaPercent
    ) then
        return true
    end
    if unitCondition.hasScepter and not unit:HasScepter() then
        return true
    end
    if unitCondition.hasShard and not unit:HasModifier("modifier_item_aghanims_shard") then
        return true
    end
    local noModifiers = unitCondition.noModifier
    if noModifiers and __TS__ArraySome(
        noModifiers,
        function(____, modifier) return unit:HasModifier(modifier) end
    ) then
        return true
    end
    local hasModifiers = unitCondition.hasModifier
    if hasModifiers and not __TS__ArraySome(
        hasModifiers,
        function(____, modifier) return unit:HasModifier(modifier) end
    ) then
        return true
    end
    if unitCondition.notActionable and HeroUtil:NotActionable(unit) then
        return true
    end
    if unitCondition.disabled == "hard" and not HeroUtil:NotActionable(unit) then
        return true
    end
    if unitCondition.disabled == "movement" and not IsMovementImpaired(nil, unit) then
        return true
    end
    if unitCondition.excludeAncient and unit:IsAncient() then
        return true
    end
    if unitCondition.neutralOnly and not unit:IsNeutralUnitType() then
        return true
    end
    return false
end
function IsMovementImpaired(self, unit)
    return HeroUtil:NotActionable(unit) or unit:IsRooted() or unit:GetIdealSpeed() < IMPAIRED_MOVE_SPEED
end
function ____exports.CheckNumberRangeFailure(self, value, range)
    if (range and range.gte) ~= nil and value < range.gte then
        return true
    end
    if (range and range.lte) ~= nil and value > range.lte then
        return true
    end
    return false
end
function isObject(self, item)
    return item ~= nil and type(item) == "table"
end
function isNumberRange(self, item)
    local keys = __TS__ObjectKeys(item)
    return #keys > 0 and __TS__ArrayEvery(
        keys,
        function(____, k) return k == "gte" or k == "lte" end
    )
end
function ____exports.FilterTargetWithCondition(self, condition, units, ____self, ability)
    local ____opt_0 = condition and condition.target
    local count = ____opt_0 and ____opt_0.count
    if count and ____exports.CheckNumberRangeFailure(
        nil,
        CountUnitsInRange(nil, condition, units, ____self),
        count
    ) then
        return nil
    end
    local targetCondition = condition and condition.target
    local range = targetCondition and targetCondition.range
    local excludeSelf = targetCondition and targetCondition.excludeSelf
    local unitCondition = targetCondition and targetCondition.unitCondition
    local facing = targetCondition and targetCondition.facing
    local ____ability_16
    if ability then
        ____ability_16 = targetCondition and targetCondition.aheadCircle
    else
        ____ability_16 = nil
    end
    local aheadCircle = ____ability_16
    local enemiesNearby = targetCondition and targetCondition.enemiesNearby
    local fleeing = targetCondition and targetCondition.fleeing
    local attackedByTower = targetCondition and targetCondition.attackedByTower
    local aheadDistance = aheadCircle and ability:GetSpecialValueFor(aheadCircle.distanceValue) or 0
    local aheadRadius = aheadCircle and ability:GetSpecialValueFor(aheadCircle.radiusValue) or 0
    local selfEntityIndex = excludeSelf and ____self:GetEntityIndex() or -1
    local ____ability_25
    if ability then
        ____ability_25 = unitCondition and unitCondition.healthAbilityValue
    else
        ____ability_25 = nil
    end
    local healthCondition = ____ability_25
    local healthThreshold = 0
    if ability and healthCondition then
        local baseValue = ability:GetSpecialValueFor(healthCondition.key)
        healthThreshold = healthCondition.includeSpellAmp and baseValue * (1 + ____self:GetSpellAmplification(false)) or baseValue
        healthThreshold = healthThreshold * (healthCondition.multiplier or 1)
    end
    for ____, unit in ipairs(units) do
        do
            if ____exports.CheckNumberRangeFailure(
                nil,
                ____self:GetRangeToUnit(unit),
                range
            ) then
                goto __continue5
            end
            if not unit:IsAlive() then
                goto __continue5
            end
            if excludeSelf and unit:GetEntityIndex() == selfEntityIndex then
                goto __continue5
            end
            if ability and unit:IsMagicImmune() then
                local canPierce = targetCondition and targetCondition.ignoresMagicImmune or bit.band(
                    ability:GetAbilityTargetFlags(),
                    DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
                ) ~= 0
                if not canPierce then
                    goto __continue5
                end
            end
            if ____exports.CheckUnitConditionFailure(nil, unit, unitCondition) then
                goto __continue5
            end
            if healthCondition then
                if healthCondition.lte and unit:GetHealth() > healthThreshold then
                    goto __continue5
                end
                if healthCondition.gte and unit:GetHealth() < healthThreshold then
                    goto __continue5
                end
            end
            if enemiesNearby and CountEnemiesAround(nil, ____self, unit, enemiesNearby.range) < enemiesNearby.count then
                goto __continue5
            end
            if fleeing ~= nil and not IsFleeing(nil, unit, fleeing) then
                goto __continue5
            end
            if attackedByTower and not IsAttackedByTower(nil, unit) then
                goto __continue5
            end
            if aheadCircle and ____exports.CheckAheadCircleFailure(
                nil,
                ____self:GetForwardVector(),
                unit:GetAbsOrigin():__sub(____self:GetAbsOrigin()),
                aheadDistance,
                aheadRadius
            ) then
                goto __continue5
            end
            if facing and ____exports.CheckFacingFailure(
                nil,
                facing,
                ____self:GetForwardVector(),
                unit:GetAbsOrigin():__sub(____self:GetAbsOrigin())
            ) then
                goto __continue5
            end
            return unit
        end
        ::__continue5::
    end
    return nil
end
TOWER_ATTACK_SEARCH_RADIUS = 900
IMPAIRED_MOVE_SPEED = 300
--- 检查技能是否满足指定条件
-- 
-- @param ability - 要检查的技能
-- @param abilityCoindition - 可选的条件，用于检查技能
-- @returns 如果技能检测失败，则返回 `true`，否则返回 `false`
function ____exports.CheckAbilityConditionFailure(self, ability, abilityCoindition)
    if not abilityCoindition then
        return false
    end
    if ____exports.CheckNumberRangeFailure(
        nil,
        ability:GetLevel(),
        abilityCoindition.level
    ) then
        return true
    end
    if ____exports.CheckNumberRangeFailure(
        nil,
        ability:GetCurrentAbilityCharges(),
        abilityCoindition.charges
    ) then
        return true
    end
    return false
end
--- 深度合并两个类型为 `T` 的对象，其中 `T` 扩展自 `CastCondition`。
-- 
-- @param target - 要合并的目标对象，必须存在
-- @param source - 要合并的源对象，可选
function ____exports.DeepMerge(self, target, source)
    if not source then
        return target
    end
    local result = __TS__ObjectAssign({}, target)
    __TS__ArrayForEach(
        __TS__ObjectKeys(source),
        function(____, key)
            local targetValue = result[key]
            local sourceValue = source[key]
            if sourceValue == nil then
                return
            end
            if isObject(nil, targetValue) and isObject(nil, sourceValue) then
                if isNumberRange(nil, sourceValue) then
                    result[key] = sourceValue
                else
                    result[key] = ____exports.DeepMerge(nil, targetValue, sourceValue)
                end
            else
                result[key] = sourceValue
            end
        end
    )
    return result
end
--- 取技能 behavior 的低 32 位，与 util.lua 的 GetBehaviorBits 同口径。带高位标志时数值超出 bit 库的
-- 精度范围，直接按位与会算错；自定义 Lua 技能返回 64 位 userdata，要先转成 number。
function ____exports.GetAbilityBehaviorBits(self, ability)
    local raw = ability:GetBehavior()
    local behavior = type(raw) == "number" and raw or tonumber(tostring(raw))
    return (behavior or 0) % 4294967296
end
function ____exports.HasAbilityBehavior(self, behaviorBits, behavior)
    return bit.band(behaviorBits, behavior) == behavior
end
function ____exports.IsAbilityBehavior(self, ability, behavior)
    return ____exports.HasAbilityBehavior(
        nil,
        ____exports.GetAbilityBehaviorBits(nil, ability),
        behavior
    )
end
return ____exports
