local ____lualib = require("lualib_bundle")
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local ____exports = {}
local TraceCast, HasEnemyHeroInRange, CastOnNearestTree, IsUltimateReady, CountAbilitiesOnCooldown, HasAllyHeroInRange, CheckNoEnemyHeroInRangeFailure, CheckEnemyHeroInRangeFailure, CheckNoEnemyBuildingInRangeFailure, CheckFriendlyCreepNearbyFailure, CheckCooldownTotalFailure, resolveCastPosition, pickTarget, resolveTargetCondition, resolveRange, resolveCount, CanCastOnAncients, candidatesFor, TREE_SEARCH_EXTRA, ANCIENT_MIN_ABILITY_LEVEL
local ____ability_2Dcast = require("ai.ability.ability-cast")
local ApplyAbilityAction = ____ability_2Dcast.ApplyAbilityAction
local CastAbilityOnTargetByBehavior = ____ability_2Dcast.CastAbilityOnTargetByBehavior
local GetFullCastRange = ____ability_2Dcast.GetFullCastRange
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____engagement = require("ai.hero.engagement")
local matchesStance = ____engagement.matchesStance
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____action_2Dfind = require("ai.action.action-find")
local FRIENDLY_CREEP_SEARCH_RADIUS = ____action_2Dfind.FRIENDLY_CREEP_SEARCH_RADIUS
local ____cast_2Dcondition = require("ai.action.cast-condition")
local CheckAbilityConditionFailure = ____cast_2Dcondition.CheckAbilityConditionFailure
local CheckNumberRangeFailure = ____cast_2Dcondition.CheckNumberRangeFailure
local CheckUnitConditionFailure = ____cast_2Dcondition.CheckUnitConditionFailure
local FilterTargetWithCondition = ____cast_2Dcondition.FilterTargetWithCondition
local GetAbilityBehaviorBits = ____cast_2Dcondition.GetAbilityBehaviorBits
function TraceCast(self, ai, castable, side, target, kind)
    if not IS_DEBUG_RUN or not IsValidEntity(castable) then
        return
    end
    local hero = ai:GetHero()
    local time = GameRules:GetDOTATime(false, false)
    local clock = (tostring(math.floor(time / 60)) .. ":") .. string.format(
        "%02d",
        math.floor(time % 60)
    )
    local targetText = ""
    if target then
        local state = HeroUtil:NotActionable(target) and "hard" or (target:IsRooted() and "root" or "ms" .. tostring(math.floor(target:GetIdealSpeed())))
        targetText = ((" target=" .. __TS__StringReplace(
            target:GetUnitName(),
            "npc_dota_",
            ""
        )) .. " dist=" .. tostring(math.floor(hero:GetRangeToUnit(target)))) .. ((" hp=" .. tostring(math.floor(target:GetHealthPercent()))) .. "% state=") .. state
    end
    print((((("[bot-cast] t=" .. clock) .. " ") .. __TS__StringReplace(
        hero:GetUnitName(),
        "npc_dota_hero_",
        ""
    )) .. (((((((((" hp=" .. tostring(math.floor(hero:GetHealthPercent()))) .. "% stance=") .. ai:GetStance()) .. " ") .. castable:GetAbilityName()) .. " ") .. kind) .. " side=") .. side) .. targetText) .. ((" beh=" .. tostring(GetAbilityBehaviorBits(nil, castable))) .. " cd=") .. string.format(
        "%.1f",
        castable:GetCooldownTimeRemaining()
    ))
end
function HasEnemyHeroInRange(self, ai, range)
    local hero = ai:GetHero()
    for ____, enemy in ipairs(ai.aroundEnemyHeroes) do
        if enemy:IsAlive() and hero:GetRangeToUnit(enemy) <= range then
            return true
        end
    end
    return false
end
function CastOnNearestTree(self, hero, castable)
    local origin = hero:GetAbsOrigin()
    local trees = GridNav:GetAllTreesAroundPoint(
        origin,
        GetFullCastRange(nil, hero, castable) + TREE_SEARCH_EXTRA,
        false
    )
    local nearest
    local nearestDistance = math.huge
    for ____, tree in ipairs(trees) do
        local distance = tree:GetAbsOrigin():__sub(origin):Length2D()
        if distance < nearestDistance then
            nearest = tree
            nearestDistance = distance
        end
    end
    if not nearest then
        return false
    end
    ExecuteOrderFromTable({
        UnitIndex = hero:entindex(),
        OrderType = DOTA_UNIT_ORDER_CAST_TARGET_TREE,
        TargetIndex = GetTreeIdForEntityIndex(nearest:entindex()),
        AbilityIndex = castable:entindex()
    })
    return true
end
function IsUltimateReady(self, hero)
    local abilityCount = hero:GetAbilityCount()
    do
        local i = 0
        while i < abilityCount do
            local ability = hero:GetAbilityByIndex(i)
            if ability and ability:GetAbilityType() == ABILITY_TYPE_ULTIMATE and ability:GetLevel() > 0 then
                return ability:IsFullyCastable()
            end
            i = i + 1
        end
    end
    return false
end
function CountAbilitiesOnCooldown(self, hero, seconds)
    local count = 0
    local abilityCount = hero:GetAbilityCount()
    do
        local i = 0
        while i < abilityCount do
            local ability = hero:GetAbilityByIndex(i)
            if ability and ability:GetLevel() > 0 and not ability:IsPassive() and ability:GetCooldownTimeRemaining() >= seconds then
                count = count + 1
            end
            i = i + 1
        end
    end
    return count
end
function HasAllyHeroInRange(self, ai, range)
    local hero = ai:GetHero()
    for ____, ally in ipairs(ai.aroundFriendlyHeroes) do
        if ally ~= hero and ally:IsAlive() and ally:IsRealHero() and hero:GetRangeToUnit(ally) <= range then
            return true
        end
    end
    return false
end
function CheckNoEnemyHeroInRangeFailure(self, ai, noHeroRange)
    if noHeroRange == nil then
        return false
    end
    return HasEnemyHeroInRange(nil, ai, noHeroRange)
end
function CheckEnemyHeroInRangeFailure(self, ai, heroRange)
    if heroRange == nil then
        return false
    end
    return not HasEnemyHeroInRange(nil, ai, heroRange)
end
function CheckNoEnemyBuildingInRangeFailure(self, ai, noBuildingRange)
    if noBuildingRange == nil then
        return false
    end
    local hero = ai:GetHero()
    for ____, building in ipairs(ai.aroundEnemyBuildings) do
        if building:IsAlive() and hero:GetRangeToUnit(building) <= noBuildingRange then
            return true
        end
    end
    return false
end
function CheckFriendlyCreepNearbyFailure(self, ai, friendlyCreepNearby)
    if friendlyCreepNearby == nil then
        return false
    end
    local hero = ai:GetHero()
    local range = friendlyCreepNearby.range or FRIENDLY_CREEP_SEARCH_RADIUS
    if range > FRIENDLY_CREEP_SEARCH_RADIUS then
        local creeps = FindUnitsInRadius(
            hero:GetTeamNumber(),
            hero:GetAbsOrigin(),
            nil,
            range,
            DOTA_UNIT_TARGET_TEAM_FRIENDLY,
            DOTA_UNIT_TARGET_CREEP,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        return CheckNumberRangeFailure(nil, #creeps, friendlyCreepNearby.count)
    end
    local count = 0
    for ____, creep in ipairs(ai.aroundFriendlyCreeps) do
        if creep:IsAlive() and hero:GetRangeToUnit(creep) <= range then
            count = count + 1
        end
    end
    return CheckNumberRangeFailure(nil, count, friendlyCreepNearby.count)
end
function CheckCooldownTotalFailure(self, hero, castable, cooldownTotal)
    if not cooldownTotal then
        return false
    end
    local exceptions = castable
    local totalCooldown = 0
    local abilityCount = hero:GetAbilityCount()
    do
        local i = 0
        while i < abilityCount do
            do
                local abil = hero:GetAbilityByIndex(i)
                if not abil then
                    goto __continue64
                end
                if exceptions.IsAbitilyException and exceptions:IsAbitilyException(abil) then
                    goto __continue64
                end
                totalCooldown = totalCooldown + abil:GetCooldownTimeRemaining()
            end
            ::__continue64::
            i = i + 1
        end
    end
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            do
                local item = hero:GetItemInSlot(slot)
                if not item then
                    goto __continue67
                end
                if exceptions.IsItemException and exceptions:IsItemException(item) then
                    goto __continue67
                end
                totalCooldown = totalCooldown + item:GetCooldownTimeRemaining()
            end
            ::__continue67::
            slot = slot + 1
        end
    end
    return CheckNumberRangeFailure(nil, totalCooldown, cooldownTotal)
end
function resolveCastPosition(self, hero, castable, target, condition)
    local ____opt_65 = condition and condition.target
    if (____opt_65 and ____opt_65.castMode) == "targetPosition" then
        return target:GetAbsOrigin()
    end
    local ____opt_69 = condition and condition.target
    if (____opt_69 and ____opt_69.castMode) ~= "projectedOnCastRange" then
        return nil
    end
    local heroPos = hero:GetAbsOrigin()
    local targetPos = target:GetAbsOrigin()
    local delta = targetPos:__sub(heroPos)
    local len = delta:Length2D()
    if len < 1 then
        return targetPos
    end
    local castRange = GetFullCastRange(nil, hero, castable)
    if len <= castRange then
        return targetPos
    end
    local direction = delta:__mul(1 / len)
    return heroPos:__add(direction:__mul(castRange))
end
function pickTarget(self, ai, castable, targetSide, condition)
    local hero = ai:GetHero()
    if targetSide == TargetSide.Self then
        return hero
    end
    local candidates = candidatesFor(nil, ai, targetSide)
    if targetSide == TargetSide.EnemyCreep and CanCastOnAncients(nil, ai, castable) then
        local ____array_73 = __TS__SparseArrayNew(unpack(candidates))
        __TS__SparseArrayPush(
            ____array_73,
            unpack(ai:GetAroundEnemyAncients())
        )
        candidates = {__TS__SparseArraySpread(____array_73)}
    end
    local resolved = resolveTargetCondition(
        nil,
        condition,
        hero,
        castable,
        targetSide
    )
    return FilterTargetWithCondition(
        nil,
        resolved,
        candidates,
        hero,
        castable
    )
end
function resolveTargetCondition(self, condition, hero, castable, targetSide)
    local existingTarget = condition and condition.target
    local range = resolveRange(nil, existingTarget, hero, castable)
    local count = resolveCount(
        nil,
        existingTarget,
        hero,
        targetSide,
        (condition and condition.action) ~= nil
    )
    if range == nil and count == nil then
        return condition
    end
    local target = {
        unitCondition = existingTarget and existingTarget.unitCondition,
        ignoresMagicImmune = existingTarget and existingTarget.ignoresMagicImmune,
        rangeFromAbilityValue = existingTarget and existingTarget.rangeFromAbilityValue,
        rangeFromAttackRange = existingTarget and existingTarget.rangeFromAttackRange,
        attackRangeOffset = existingTarget and existingTarget.attackRangeOffset,
        outOfAttackRange = existingTarget and existingTarget.outOfAttackRange,
        castMode = existingTarget and existingTarget.castMode,
        excludeSelf = existingTarget and existingTarget.excludeSelf,
        facing = existingTarget and existingTarget.facing,
        aheadCircle = existingTarget and existingTarget.aheadCircle,
        enemiesNearby = existingTarget and existingTarget.enemiesNearby,
        fleeing = existingTarget and existingTarget.fleeing,
        attackedByTower = existingTarget and existingTarget.attackedByTower,
        range = range or existingTarget and existingTarget.range,
        count = count or existingTarget and existingTarget.count
    }
    return {
        target = target,
        self = condition and condition.self,
        ability = condition and condition.ability,
        action = condition and condition.action,
        debug = condition and condition.debug
    }
end
function resolveRange(self, existingTarget, hero, castable)
    local existing = existingTarget and existingTarget.range
    if (existing and existing.lte) ~= nil and not (existingTarget and existingTarget.outOfAttackRange) then
        return nil
    end
    local abilityValueKey = existingTarget and existingTarget.rangeFromAbilityValue
    local castRange = abilityValueKey and castable:GetSpecialValueFor(abilityValueKey) or GetFullCastRange(nil, hero, castable)
    if existingTarget and existingTarget.rangeFromAttackRange then
        castRange = castRange + hero:Script_GetAttackRange()
    end
    if (existingTarget and existingTarget.attackRangeOffset) ~= nil then
        castRange = castRange + existingTarget.attackRangeOffset
    end
    local range = {lte = existing and existing.lte or castRange}
    if existingTarget and existingTarget.outOfAttackRange then
        range.gte = hero:Script_GetAttackRange()
    elseif (existing and existing.gte) ~= nil then
        range.gte = existing.gte
    end
    return range
end
function resolveCount(self, existingTarget, hero, targetSide, isToggleAction)
    local existing = existingTarget and existingTarget.count
    if (existing and existing.gte) == nil or existing.gte <= 1 or isToggleAction then
        return nil
    end
    local heroTotal
    if targetSide == TargetSide.EnemyHero then
        heroTotal = PlayerResource:GetPlayerCountForTeam(hero:GetOpposingTeamNumber())
    elseif targetSide == TargetSide.FriendlyHero then
        heroTotal = PlayerResource:GetPlayerCountForTeam(hero:GetTeamNumber())
    else
        return nil
    end
    if existing.gte <= heroTotal then
        return nil
    end
    local count = {gte = heroTotal}
    if existing.lte ~= nil then
        count.lte = existing.lte
    end
    return count
end
function CanCastOnAncients(self, ai, castable)
    return (ai.mode == "farm" or ai.mode == "roshan") and castable:GetLevel() >= ANCIENT_MIN_ABILITY_LEVEL and bit.band(
        castable:GetAbilityTargetFlags(),
        DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS
    ) == 0
end
function candidatesFor(self, ai, side)
    if side == TargetSide.EnemyHero then
        return ai.aroundEnemyHeroes
    end
    if side == TargetSide.EnemyCreep then
        return ai.aroundEnemyCreeps
    end
    if side == TargetSide.EnemyBuilding then
        return ai.aroundEnemyBuildings
    end
    if side == TargetSide.FriendlyHero then
        return ai.aroundFriendlyHeroes
    end
    if side == TargetSide.FriendlyCreep then
        return ai.aroundFriendlyCreeps
    end
    if side == TargetSide.FriendlyBuilding then
        return ai.aroundFriendlyBuildings
    end
    return {}
end
--- 技能与物品共用的目标筛选 + 施法派发核心。
-- 
-- 从 ability-dispatcher.ts 抽出，供 AbilityDispatcher 与 ItemDispatcher 共用：
-- 施法者/技能条件 → 候选目标（读 bot-base 预搜缓存）→ 目标筛选 → 施法位置计算 → 按 behavior 派发。
-- 
-- EnemyCreep 的 CREEP_DEFAULT_CONDITION 叠加逻辑由调用方（AbilityDispatcher）在调用前完成，
-- 这里只处理已经合并好的最终 condition。
function ____exports.TryCastBySpec(self, ai, castable, targetSide, condition)
    local hero = ai:GetHero()
    local ____CheckUnitConditionFailure_4 = CheckUnitConditionFailure
    local ____opt_0 = condition and condition.self
    if ____CheckUnitConditionFailure_4(nil, hero, ____opt_0 and ____opt_0.unitCondition) then
        return false
    end
    if CheckAbilityConditionFailure(nil, castable, condition and condition.ability) then
        return false
    end
    local ____CheckNoEnemyHeroInRangeFailure_12 = CheckNoEnemyHeroInRangeFailure
    local ____ai_11 = ai
    local ____opt_7 = condition and condition.self
    if ____CheckNoEnemyHeroInRangeFailure_12(nil, ____ai_11, ____opt_7 and ____opt_7.noEnemyHeroInRange) then
        return false
    end
    local ____CheckEnemyHeroInRangeFailure_18 = CheckEnemyHeroInRangeFailure
    local ____ai_17 = ai
    local ____opt_13 = condition and condition.self
    if ____CheckEnemyHeroInRangeFailure_18(nil, ____ai_17, ____opt_13 and ____opt_13.enemyHeroInRange) then
        return false
    end
    local ____opt_19 = condition and condition.self
    if (____opt_19 and ____opt_19.allyHeroInRange) ~= nil and not HasAllyHeroInRange(nil, ai, condition.self.allyHeroInRange) then
        return false
    end
    local ____opt_23 = condition and condition.self
    if (____opt_23 and ____opt_23.noAllyHeroInRange) ~= nil and HasAllyHeroInRange(nil, ai, condition.self.noAllyHeroInRange) then
        return false
    end
    local ____CheckNoEnemyBuildingInRangeFailure_32 = CheckNoEnemyBuildingInRangeFailure
    local ____ai_31 = ai
    local ____opt_27 = condition and condition.self
    if ____CheckNoEnemyBuildingInRangeFailure_32(nil, ____ai_31, ____opt_27 and ____opt_27.noEnemyBuildingInRange) then
        return false
    end
    local ____CheckFriendlyCreepNearbyFailure_38 = CheckFriendlyCreepNearbyFailure
    local ____ai_37 = ai
    local ____opt_33 = condition and condition.self
    if ____CheckFriendlyCreepNearbyFailure_38(nil, ____ai_37, ____opt_33 and ____opt_33.friendlyCreepNearby) then
        return false
    end
    local ____CheckCooldownTotalFailure_44 = CheckCooldownTotalFailure
    local ____castable_43 = castable
    local ____opt_39 = condition and condition.self
    if ____CheckCooldownTotalFailure_44(nil, hero, ____castable_43, ____opt_39 and ____opt_39.cooldownTotal) then
        return false
    end
    local ____opt_45 = condition and condition.self
    if ____opt_45 and ____opt_45.abilitiesOnCooldown and CountAbilitiesOnCooldown(nil, hero, condition.self.abilitiesOnCooldown.seconds) < condition.self.abilitiesOnCooldown.count then
        return false
    end
    local ____opt_49 = condition and condition.self
    if ____opt_49 and ____opt_49.ultimateNotReady and IsUltimateReady(nil, hero) then
        return false
    end
    local ____opt_53 = condition and condition.self
    local stance = ____opt_53 and ____opt_53.stance
    if stance and not matchesStance(
        nil,
        stance,
        ai:GetStance()
    ) then
        return false
    end
    if targetSide == TargetSide.Tree then
        local cast = CastOnNearestTree(nil, hero, castable)
        if cast then
            TraceCast(
                nil,
                ai,
                castable,
                targetSide,
                nil,
                "tree"
            )
        end
        return cast
    end
    local target = pickTarget(
        nil,
        ai,
        castable,
        targetSide,
        condition
    )
    local ____opt_57 = condition and condition.action
    if ____opt_57 and ____opt_57.toggleByTarget then
        local toggled = ApplyAbilityAction(nil, castable, {toggleOn = not not target, toggleOff = not target})
        if toggled then
            TraceCast(
                nil,
                ai,
                castable,
                targetSide,
                target,
                target and "toggle_on" or "toggle_off"
            )
        end
        return toggled
    end
    if not target then
        return false
    end
    if stance == "fight" and ai:IsProtectedByTower(target) then
        return false
    end
    if condition and condition.debug then
        print((("[AI] Dispatcher hit " .. castable:GetName()) .. " side=") .. targetSide)
    end
    if condition and condition.action then
        local autoCastBefore = castable:GetAutoCastState()
        local applied = ApplyAbilityAction(nil, castable, condition.action)
        if applied or castable:GetAutoCastState() ~= autoCastBefore then
            TraceCast(
                nil,
                ai,
                castable,
                targetSide,
                target,
                "action"
            )
        end
        return applied
    end
    local castPosition = resolveCastPosition(
        nil,
        hero,
        castable,
        target,
        condition
    )
    local cast = CastAbilityOnTargetByBehavior(
        nil,
        hero,
        castable,
        target,
        castPosition
    )
    if cast then
        TraceCast(
            nil,
            ai,
            castable,
            targetSide,
            target,
            "cast"
        )
    end
    return cast
end
TREE_SEARCH_EXTRA = 300
ANCIENT_MIN_ABILITY_LEVEL = 4
return ____exports
