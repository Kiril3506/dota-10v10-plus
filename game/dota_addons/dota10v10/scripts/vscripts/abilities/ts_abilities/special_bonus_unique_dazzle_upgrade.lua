local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____awaken_2Dmagic_2Dimmunity = require("abilities.ts_abilities.shared.awaken-magic-immunity")
local applyAwakenMagicImmunity = ____awaken_2Dmagic_2Dimmunity.applyAwakenMagicImmunity
local SHALLOW_GRAVE_ABILITY = "dazzle_shallow_grave"
--- 戴泽 薄葬-觉醒：薄葬期间目标获得魔免。
____exports.SpecialBonusUniqueDazzleUpgrade = __TS__Class()
local SpecialBonusUniqueDazzleUpgrade = ____exports.SpecialBonusUniqueDazzleUpgrade
SpecialBonusUniqueDazzleUpgrade.name = "SpecialBonusUniqueDazzleUpgrade"
__TS__ClassExtends(SpecialBonusUniqueDazzleUpgrade, BaseAbility)
function SpecialBonusUniqueDazzleUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_dazzle_upgrade.name
end
SpecialBonusUniqueDazzleUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_dazzle_upgrade")},
    SpecialBonusUniqueDazzleUpgrade
)
____exports.SpecialBonusUniqueDazzleUpgrade = SpecialBonusUniqueDazzleUpgrade
____exports.modifier_special_bonus_unique_dazzle_upgrade = __TS__Class()
local modifier_special_bonus_unique_dazzle_upgrade = ____exports.modifier_special_bonus_unique_dazzle_upgrade
modifier_special_bonus_unique_dazzle_upgrade.name = "modifier_special_bonus_unique_dazzle_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_dazzle_upgrade, BaseModifier)
function modifier_special_bonus_unique_dazzle_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_dazzle_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_dazzle_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_dazzle_upgrade.prototype.GetTexture(self)
    return SHALLOW_GRAVE_ABILITY
end
function modifier_special_bonus_unique_dazzle_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_special_bonus_unique_dazzle_upgrade.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    local ability = event.ability
    if event.unit ~= parent or ability:GetAbilityName() ~= SHALLOW_GRAVE_ABILITY then
        return
    end
    local target = ability:GetCursorTarget()
    if not target or target:IsNull() or not target:IsAlive() then
        return
    end
    if target:GetTeamNumber() ~= parent:GetTeamNumber() then
        return
    end
    local awakenAbility = self:GetAbility()
    if not awakenAbility or awakenAbility:IsNull() or awakenAbility:GetLevel() <= 0 then
        return
    end
    local duration = ability:GetSpecialValueFor("duration")
    if duration <= 0 then
        return
    end
    applyAwakenMagicImmunity(nil, target, awakenAbility, duration)
end
modifier_special_bonus_unique_dazzle_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_dazzle_upgrade")},
    modifier_special_bonus_unique_dazzle_upgrade
)
____exports.modifier_special_bonus_unique_dazzle_upgrade = modifier_special_bonus_unique_dazzle_upgrade
return ____exports
