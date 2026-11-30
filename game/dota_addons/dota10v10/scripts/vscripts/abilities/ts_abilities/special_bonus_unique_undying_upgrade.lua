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
local DECAY_ABILITY = "undying_decay"
local FLESH_GOLEM_MODIFIER = "modifier_undying_flesh_golem"
--- 尸王觉醒
____exports.SpecialBonusUniqueUndyingUpgrade = __TS__Class()
local SpecialBonusUniqueUndyingUpgrade = ____exports.SpecialBonusUniqueUndyingUpgrade
SpecialBonusUniqueUndyingUpgrade.name = "SpecialBonusUniqueUndyingUpgrade"
__TS__ClassExtends(SpecialBonusUniqueUndyingUpgrade, BaseAbility)
function SpecialBonusUniqueUndyingUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_undying_upgrade.name
end
SpecialBonusUniqueUndyingUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_undying_upgrade")},
    SpecialBonusUniqueUndyingUpgrade
)
____exports.SpecialBonusUniqueUndyingUpgrade = SpecialBonusUniqueUndyingUpgrade
____exports.modifier_special_bonus_unique_undying_upgrade = __TS__Class()
local modifier_special_bonus_unique_undying_upgrade = ____exports.modifier_special_bonus_unique_undying_upgrade
modifier_special_bonus_unique_undying_upgrade.name = "modifier_special_bonus_unique_undying_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_undying_upgrade, BaseModifier)
function modifier_special_bonus_unique_undying_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.lastTriggerTime = 0
end
function modifier_special_bonus_unique_undying_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_undying_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_undying_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_undying_upgrade.prototype.GetTexture(self)
    return DECAY_ABILITY
end
function modifier_special_bonus_unique_undying_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end
function modifier_special_bonus_unique_undying_upgrade.prototype.OnAttackLanded(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    local target = event.target
    local awaken = self:GetAbility()
    if event.attacker ~= parent or event.no_attack_cooldown or not parent:IsRealHero() or parent:IsIllusion() or parent:PassivesDisabled() or not parent:HasModifier(FLESH_GOLEM_MODIFIER) or not awaken or awaken:IsNull() or awaken:GetLevel() <= 0 or not awaken:IsActivated() or not target or target:IsNull() or target:GetTeamNumber() == parent:GetTeamNumber() then
        return
    end
    local decay = parent:FindAbilityByName(DECAY_ABILITY)
    if not decay or decay:IsNull() or decay:GetLevel() <= 0 then
        return
    end
    local now = GameRules:GetGameTime()
    local cooldown = awaken:GetSpecialValueFor("trigger_cooldown")
    if now - self.lastTriggerTime < cooldown then
        return
    end
    self.lastTriggerTime = now
    local previousCursorPosition = parent:GetCursorPosition()
    parent:SetCursorPosition(target:GetAbsOrigin())
    decay:OnSpellStart()
    parent:SetCursorPosition(previousCursorPosition)
end
modifier_special_bonus_unique_undying_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_undying_upgrade")},
    modifier_special_bonus_unique_undying_upgrade
)
____exports.modifier_special_bonus_unique_undying_upgrade = modifier_special_bonus_unique_undying_upgrade
return ____exports
