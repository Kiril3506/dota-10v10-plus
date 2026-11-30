local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArraySome = ____lualib.__TS__ArraySome
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
--- autocast 自动施放类技能的共享骨架：autocast 开关读取 + 低频 think。
-- 子类只实现 OnAutoCastThink（找目标 + 施放），骨架/施法距离/瞬发施放全复用。
____exports.AutoCastAbility = __TS__Class()
local AutoCastAbility = ____exports.AutoCastAbility
AutoCastAbility.name = "AutoCastAbility"
__TS__ClassExtends(AutoCastAbility, BaseAbility)
function AutoCastAbility.prototype.GetIntrinsicModifierName(self)
    return "modifier_autocast_think"
end
function AutoCastAbility.prototype.getThinkInterval(self)
    return 0.5
end
____exports.modifier_autocast_think = __TS__Class()
local modifier_autocast_think = ____exports.modifier_autocast_think
modifier_autocast_think.name = "modifier_autocast_think"
__TS__ClassExtends(modifier_autocast_think, BaseModifier)
function modifier_autocast_think.prototype.IsHidden(self)
    return true
end
function modifier_autocast_think.prototype.IsPurgable(self)
    return false
end
function modifier_autocast_think.prototype.RemoveOnDeath(self)
    return false
end
function modifier_autocast_think.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local ability = self:GetAbility()
    self:StartIntervalThink(ability:getThinkInterval())
end
function modifier_autocast_think.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    local caster = self:GetParent()
    if HeroUtil:NotActionable(caster) or caster:IsSilenced() then
        return
    end
    if caster:IsChanneling() then
        return
    end
    local ability = self:GetAbility()
    if not ability:GetAutoCastState() then
        return
    end
    ability:OnAutoCastThink(caster)
end
modifier_autocast_think = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/shared/auto-cast-ability")},
    modifier_autocast_think
)
____exports.modifier_autocast_think = modifier_autocast_think
--- 技能的有效施法距离 = KV cast range + 施法者施法距离增强。
function ____exports.getFullCastRange(self, caster, ability)
    return ability:GetCastRange(
        caster:GetAbsOrigin(),
        nil
    ) + caster:GetCastRangeBonus()
end
--- 在 range 内找敌方单位（最近优先）。始终排除迷雾外/隐身单位；extraFlags 可叠加额外过滤（如魔免单位可命中、排除幻象）。
function ____exports.findEnemiesInRange(self, caster, range, targetType, extraFlags)
    if extraFlags == nil then
        extraFlags = DOTA_UNIT_TARGET_FLAG_NONE
    end
    local flags = DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + extraFlags
    return FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        range,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        targetType,
        flags,
        FIND_CLOSEST,
        false
    )
end
--- 英雄优先、无英雄时退而取最近的小兵。
function ____exports.findHeroOrCreepInRange(self, caster, range, extraFlags, isExcluded)
    if extraFlags == nil then
        extraFlags = DOTA_UNIT_TARGET_FLAG_NONE
    end
    if isExcluded == nil then
        isExcluded = function() return false end
    end
    local enemies = __TS__ArrayFilter(
        ____exports.findEnemiesInRange(
            nil,
            caster,
            range,
            1 + 18,
            extraFlags
        ),
        function(____, enemy) return not isExcluded(nil, enemy) end
    )
    return __TS__ArrayFind(
        enemies,
        function(____, enemy) return enemy:IsHero() end
    ) or enemies[1]
end
--- 英雄优先；allowCreep 为 false 时只考虑英雄，不退而取小兵。
function ____exports.findAutoCastTarget(self, caster, range, allowCreep, extraFlags, isExcluded)
    if extraFlags == nil then
        extraFlags = DOTA_UNIT_TARGET_FLAG_NONE
    end
    if isExcluded == nil then
        isExcluded = function() return false end
    end
    if allowCreep then
        return ____exports.findHeroOrCreepInRange(
            nil,
            caster,
            range,
            extraFlags,
            isExcluded
        )
    end
    return __TS__ArrayFind(
        ____exports.findEnemiesInRange(
            nil,
            caster,
            range,
            1,
            extraFlags
        ),
        function(____, enemy) return not isExcluded(nil, enemy) end
    )
end
--- 瞬发施放（不抢玩家操作）；ability / target 须有效。
function ____exports.castImmediatelyOnTarget(self, caster, ability, target)
    caster:SetCursorCastTarget(target)
    caster:CastAbilityImmediately(
        ability,
        caster:GetPlayerOwnerID()
    )
    caster:SetCursorCastTarget(nil)
end
local LOTUS_MODIFIER = "modifier_item_lotus_orb_active"
local MIRROR_SHIELD = "item_mirror_shield"
--- 目标是否会反弹指向性技能（莲花球生效中，或中立栏里的镜盾已就绪）。只有指向性、被反弹有副作用的自动施放才调用。
function ____exports.willReflect(self, target)
    if target:HasModifier(LOTUS_MODIFIER) then
        return true
    end
    return __TS__ArraySome(
        {16, 17},
        function(____, slot)
            local item = target:GetItemInSlot(slot)
            return item ~= nil and item:GetAbilityName() == MIRROR_SHIELD and item:IsCooldownReady()
        end
    )
end
--- 先消耗目标的法术吸收（林肯），避免后续自动施放被格挡。
function ____exports.breakSpellAbsorb(self, target, ability)
    target:TriggerSpellAbsorb(ability)
end
return ____exports
