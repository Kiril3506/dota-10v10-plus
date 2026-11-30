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
--- 风行者 风行-觉醒：施放风行时借用隐刺的隐身效果，限时生效。
____exports.SpecialBonusUniqueWindrunnerUpgrade = __TS__Class()
local SpecialBonusUniqueWindrunnerUpgrade = ____exports.SpecialBonusUniqueWindrunnerUpgrade
SpecialBonusUniqueWindrunnerUpgrade.name = "SpecialBonusUniqueWindrunnerUpgrade"
__TS__ClassExtends(SpecialBonusUniqueWindrunnerUpgrade, BaseAbility)
function SpecialBonusUniqueWindrunnerUpgrade.prototype.GetIntrinsicModifierName(self)
    return "modifier_special_bonus_unique_windrunner_upgrade"
end
SpecialBonusUniqueWindrunnerUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_windrunner_upgrade")},
    SpecialBonusUniqueWindrunnerUpgrade
)
____exports.SpecialBonusUniqueWindrunnerUpgrade = SpecialBonusUniqueWindrunnerUpgrade
____exports.modifier_special_bonus_unique_windrunner_upgrade = __TS__Class()
local modifier_special_bonus_unique_windrunner_upgrade = ____exports.modifier_special_bonus_unique_windrunner_upgrade
modifier_special_bonus_unique_windrunner_upgrade.name = "modifier_special_bonus_unique_windrunner_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_windrunner_upgrade, BaseModifier)
function modifier_special_bonus_unique_windrunner_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_windrunner_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_windrunner_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_windrunner_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_special_bonus_unique_windrunner_upgrade.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local ability = event.ability
    if ability:GetAbilityName() ~= "windrunner_windrun" then
        return
    end
    local duration = ability:GetSpecialValueFor("AbilityDuration")
    if duration <= 0 then
        return
    end
    local selfAbility = self:GetAbility()
    local fadeDelay = selfAbility and selfAbility:GetSpecialValueFor("fade_delay") or 0
    local invis = parent:AddNewModifier(parent, selfAbility, "modifier_riki_backstab", {duration = duration, fade_delay = fadeDelay})
    if not invis then
        return
    end
    Timers:CreateTimer(
        duration,
        function()
            if invis:IsNull() then
                return
            end
            invis:Destroy()
        end
    )
end
modifier_special_bonus_unique_windrunner_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_windrunner_upgrade")},
    modifier_special_bonus_unique_windrunner_upgrade
)
____exports.modifier_special_bonus_unique_windrunner_upgrade = modifier_special_bonus_unique_windrunner_upgrade
return ____exports
