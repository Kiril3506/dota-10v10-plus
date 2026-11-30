local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ILLUMINATE_ABILITY = "keeper_of_the_light_illuminate"
local ILLUMINATE_END_ABILITY = "keeper_of_the_light_illuminate_end"
local ILLUMINATE_TEXTURE = "keeper_of_the_light/kotl_ti7_immortal/keeper_of_the_light_illuminate_alt"
--- 光之守卫 冲击波觉醒：命中敌方英雄攒聚光，每层提升后续冲击波伤害
____exports.SpecialBonusUniqueKeeperOfTheLightUpgrade = __TS__Class()
local SpecialBonusUniqueKeeperOfTheLightUpgrade = ____exports.SpecialBonusUniqueKeeperOfTheLightUpgrade
SpecialBonusUniqueKeeperOfTheLightUpgrade.name = "SpecialBonusUniqueKeeperOfTheLightUpgrade"
__TS__ClassExtends(SpecialBonusUniqueKeeperOfTheLightUpgrade, BaseAbility)
function SpecialBonusUniqueKeeperOfTheLightUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade.name
end
SpecialBonusUniqueKeeperOfTheLightUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_keeper_of_the_light_upgrade")},
    SpecialBonusUniqueKeeperOfTheLightUpgrade
)
____exports.SpecialBonusUniqueKeeperOfTheLightUpgrade = SpecialBonusUniqueKeeperOfTheLightUpgrade
--- 技能本身是 HIDDEN behavior 不进技能栏，故常驻展示为 buff 图标承载觉醒说明
____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade = __TS__Class()
local modifier_special_bonus_unique_keeper_of_the_light_upgrade = ____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade
modifier_special_bonus_unique_keeper_of_the_light_upgrade.name = "modifier_special_bonus_unique_keeper_of_the_light_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_keeper_of_the_light_upgrade, BaseModifier)
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.hitHeroes = {}
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.IsBuff(self)
    return true
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.GetTexture(self)
    return ILLUMINATE_TEXTURE
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_START, MODIFIER_EVENT_ON_TAKEDAMAGE, MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL, MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE}
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.OnAbilityStart(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    local ability = event.ability
    if event.unit ~= parent or ability:GetAbilityName() ~= ILLUMINATE_ABILITY then
        return
    end
    self.hitHeroes = {}
    Timers:CreateTimer(
        ability:GetSpecialValueFor("max_channel_time"),
        function()
            if self:IsNull() or ability:IsNull() or not ability:IsChanneling() then
                return
            end
            local caster = self:GetParent()
            if caster:IsNull() or not caster:IsAlive() then
                return
            end
            local illuminateEnd = caster:FindAbilityByName(ILLUMINATE_END_ABILITY)
            if illuminateEnd and illuminateEnd:IsActivated() then
                caster:CastAbilityImmediately(
                    illuminateEnd,
                    caster:GetPlayerOwnerID()
                )
            else
                ability:EndChannel(false)
            end
        end
    )
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.OnTakeDamage(self, event)
    if not IsServer() then
        return
    end
    local inflictor = event.inflictor
    local parent = self:GetParent()
    if not inflictor or inflictor:GetAbilityName() ~= ILLUMINATE_ABILITY then
        return
    end
    if inflictor:GetCaster() ~= parent then
        return
    end
    local target = event.unit
    if target:GetTeamNumber() == parent:GetTeamNumber() then
        return
    end
    if not target:IsRealHero() or target:IsIllusion() then
        return
    end
    local targetIndex = target:GetEntityIndex()
    if __TS__ArrayIndexOf(self.hitHeroes, targetIndex) ~= -1 then
        return
    end
    local ____self_hitHeroes_0 = self.hitHeroes
    ____self_hitHeroes_0[#____self_hitHeroes_0 + 1] = targetIndex
    Timers:CreateTimer(
        0,
        function()
            if self:IsNull() then
                return
            end
            self:addFocusStack()
        end
    )
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.GetModifierOverrideAbilitySpecial(self, event)
    if not IsServer() then
        return 0
    end
    return event.ability:GetAbilityName() == ILLUMINATE_ABILITY and event.ability_special_value == "total_damage" and 1 or 0
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.GetModifierOverrideAbilitySpecialValue(self, event)
    local baseDamage = event.ability:GetLevelSpecialValueNoOverride(event.ability_special_value, event.ability_special_level)
    local ability = self:GetAbility()
    if not ability then
        return baseDamage
    end
    local bonusPct = self:getFocusStacks() * ability:GetSpecialValueFor("damage_pct_per_stack")
    return (baseDamage + ability:GetSpecialValueFor("base_damage_bonus")) * (1 + bonusPct / 100)
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.getFocusStacks(self)
    local focus = self:GetParent():FindModifierByName(____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.name)
    return focus and focus:GetStackCount() or 0
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade.prototype.addFocusStack(self)
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local duration = ability:GetSpecialValueFor("focus_duration")
    local focusName = ____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.name
    local focus = parent:FindModifierByName(focusName) or parent:AddNewModifier(parent, ability, focusName, {duration = duration})
    if not focus then
        return
    end
    focus:SetStackCount(math.min(
        ability:GetSpecialValueFor("max_focus_stacks"),
        focus:GetStackCount() + 1
    ))
    focus:SetDuration(duration, true)
end
modifier_special_bonus_unique_keeper_of_the_light_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_keeper_of_the_light_upgrade")},
    modifier_special_bonus_unique_keeper_of_the_light_upgrade
)
____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade = modifier_special_bonus_unique_keeper_of_the_light_upgrade
--- 聚光：带层数与剩余时间的独立图标，命中刷新，到期整体消失
____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus = __TS__Class()
local modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus = ____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus
modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.name = "modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus"
__TS__ClassExtends(modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus, BaseModifier)
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.IsBuff(self)
    return true
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.GetTexture(self)
    return ILLUMINATE_TEXTURE
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus.prototype.OnTooltip(self)
    local ability = self:GetAbility()
    if not ability then
        return 0
    end
    return self:GetStackCount() * ability:GetSpecialValueFor("damage_pct_per_stack")
end
modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_keeper_of_the_light_upgrade")},
    modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus
)
____exports.modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus = modifier_special_bonus_unique_keeper_of_the_light_upgrade_focus
return ____exports
