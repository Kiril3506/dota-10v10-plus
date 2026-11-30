local ____lualib = require("lualib_bundle")
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local ____exports = {}
local ____awaken_2Dconfig = require("modules.awaken.awaken-config")
local ABILITY_REPLACEMENTS = ____awaken_2Dconfig.ABILITY_REPLACEMENTS
--- 加新技能并设等级（不超过其 MaxLevel）
local function addAbilityAtLevel(self, hero, abilityName, level)
    local added = hero:AddAbility(abilityName)
    if added ~= nil then
        added:SetLevel(math.min(
            level,
            added:GetMaxLevel()
        ))
    end
    return added
end
--- 解析替换目标技能名：优先 targetAbility，其次 targetSlot 当前占用的技能
local function resolveTargetAbility(self, hero, replacement)
    if replacement.targetAbility ~= nil then
        return replacement.targetAbility
    end
    if replacement.targetSlot ~= nil then
        local ____opt_0 = hero:GetAbilityByIndex(replacement.targetSlot)
        return ____opt_0 and ____opt_0:GetAbilityName()
    end
    return nil
end
--- 新技能初始等级：配了 inheritLevelFrom 则继承该关联技能当前等级，否则用 fallback
local function resolveNewLevel(self, hero, replacement, fallbackLevel)
    if replacement.inheritLevelFrom ~= nil then
        local linked = hero:FindAbilityByName(replacement.inheritLevelFrom)
        if linked ~= nil then
            return linked:GetLevel()
        end
    end
    return fallbackLevel
end
--- 插入：保存原技能等级 → 移除 → 退点数 → 加新技能 → 加回原技能并恢复等级
local function insertAbility(self, hero, replacement, targetAbilityName)
    local oldAbility = hero:FindAbilityByName(targetAbilityName)
    if oldAbility == nil then
        return false
    end
    local savedLevel = oldAbility:GetLevel()
    local newAbilityLevel = resolveNewLevel(nil, hero, replacement, replacement.newLevel)
    hero:RemoveAbility(targetAbilityName)
    hero:SetAbilityPoints(hero:GetAbilityPoints() + savedLevel)
    addAbilityAtLevel(nil, hero, replacement.newAbility, newAbilityLevel)
    addAbilityAtLevel(nil, hero, targetAbilityName, savedLevel)
    return true
end
--- 标记技能可见（自身状态机中途）时，新技能应保持隐藏、旧技能不删
local function shouldKeepNewAbilityHidden(self, hero, replacement, targetAbilityName)
    if targetAbilityName == nil or replacement.keepHiddenWhile == nil then
        return false
    end
    local targetAbility = hero:FindAbilityByName(targetAbilityName)
    local markerAbility = hero:FindAbilityByName(replacement.keepHiddenWhile)
    return targetAbility ~= nil and markerAbility ~= nil and not markerAbility:IsHidden()
end
--- 替换：移除旧技能 → 加新技能，inheritLevelFrom > newLevel(>0) > 原已学等级（不退点数）
local function replaceAbility(self, hero, replacement, targetAbilityName)
    local savedLevel = 0
    if targetAbilityName ~= nil then
        local oldAbility = hero:FindAbilityByName(targetAbilityName)
        if oldAbility ~= nil then
            savedLevel = oldAbility:GetLevel()
        end
    end
    local fallbackLevel = replacement.newLevel > 0 and replacement.newLevel or savedLevel
    local newAbilityLevel = resolveNewLevel(nil, hero, replacement, fallbackLevel)
    local keepHidden = shouldKeepNewAbilityHidden(nil, hero, replacement, targetAbilityName)
    if targetAbilityName ~= nil and not keepHidden and hero:FindAbilityByName(targetAbilityName) ~= nil then
        hero:RemoveAbility(targetAbilityName)
    end
    local added = addAbilityAtLevel(nil, hero, replacement.newAbility, newAbilityLevel)
    if keepHidden and added ~= nil then
        added:SetHidden(true)
    end
    return true
end
--- 返回是否实际执行了觉醒；英雄已拥有 newAbility 时跳过并返回 false（幂等，供重复使用判定）
function ____exports.executeReplacement(self, hero, replacement)
    if hero:FindAbilityByName(replacement.newAbility) ~= nil then
        return false
    end
    if replacement.targetAbility == nil and replacement.targetSlot == nil then
        addAbilityAtLevel(
            nil,
            hero,
            replacement.newAbility,
            resolveNewLevel(nil, hero, replacement, replacement.newLevel)
        )
        return true
    end
    local targetAbilityName = resolveTargetAbility(nil, hero, replacement)
    if replacement.targetSlot ~= nil and targetAbilityName ~= nil and targetAbilityName ~= "generic_hidden" then
        return insertAbility(nil, hero, replacement, targetAbilityName)
    end
    return replaceAbility(nil, hero, replacement, targetAbilityName)
end
--- 英雄是否在觉醒支持列表内（用于施法前校验，不支持则拒绝施法并提示）
function ____exports.canAwaken(self, hero)
    local heroName = hero:GetUnitName()
    return __TS__ArraySome(
        ABILITY_REPLACEMENTS,
        function(____, r) return r.heroName == heroName end
    )
end
--- 支持觉醒的英雄是否已觉醒完毕（所有匹配条目的 newAbility 均已存在，无可执行的觉醒）
function ____exports.isAwakened(self, hero)
    local heroName = hero:GetUnitName()
    local matched = __TS__ArrayFilter(
        ABILITY_REPLACEMENTS,
        function(____, r) return r.heroName == heroName end
    )
    if #matched == 0 then
        return false
    end
    return __TS__ArrayEvery(
        matched,
        function(____, r) return hero:FindAbilityByName(r.newAbility) ~= nil end
    )
end
--- 对英雄应用所有匹配的觉醒替换，返回是否实际执行了觉醒（已觉醒/未命中均返回 false，供调用方决定是否消耗道具）
function ____exports.applyAwakenByHero(self, hero)
    local heroName = hero:GetUnitName()
    local applied = false
    for ____, replacement in ipairs(ABILITY_REPLACEMENTS) do
        do
            if heroName ~= replacement.heroName then
                goto __continue30
            end
            if ____exports.executeReplacement(nil, hero, replacement) then
                applied = true
            end
        end
        ::__continue30::
    end
    return applied
end
return ____exports
