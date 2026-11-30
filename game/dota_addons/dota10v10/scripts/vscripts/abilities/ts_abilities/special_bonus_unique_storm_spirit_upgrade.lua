local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____storm_spirit_vortex_trigger_cooldown = require("abilities.ts_abilities.storm_spirit_vortex_trigger_cooldown")
local StormSpiritVortexTriggerCooldowns = ____storm_spirit_vortex_trigger_cooldown.StormSpiritVortexTriggerCooldowns
local BALL_LIGHTNING_ABILITY = "storm_spirit_ball_lightning"
local ELECTRIC_VORTEX_ABILITY = "storm_spirit_electric_vortex"
local VORTEX_PULL_MODIFIER = "modifier_storm_spirit_electric_vortex_pull"
--- 蓝猫 觉醒
____exports.SpecialBonusUniqueStormSpiritUpgrade = __TS__Class()
local SpecialBonusUniqueStormSpiritUpgrade = ____exports.SpecialBonusUniqueStormSpiritUpgrade
SpecialBonusUniqueStormSpiritUpgrade.name = "SpecialBonusUniqueStormSpiritUpgrade"
__TS__ClassExtends(SpecialBonusUniqueStormSpiritUpgrade, BaseAbility)
function SpecialBonusUniqueStormSpiritUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_storm_spirit_upgrade.name
end
SpecialBonusUniqueStormSpiritUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_storm_spirit_upgrade")},
    SpecialBonusUniqueStormSpiritUpgrade
)
____exports.SpecialBonusUniqueStormSpiritUpgrade = SpecialBonusUniqueStormSpiritUpgrade
____exports.modifier_special_bonus_unique_storm_spirit_upgrade = __TS__Class()
local modifier_special_bonus_unique_storm_spirit_upgrade = ____exports.modifier_special_bonus_unique_storm_spirit_upgrade
modifier_special_bonus_unique_storm_spirit_upgrade.name = "modifier_special_bonus_unique_storm_spirit_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_storm_spirit_upgrade, BaseModifier)
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.vortexTriggerCooldowns = __TS__New(StormSpiritVortexTriggerCooldowns)
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.GetTexture(self)
    return BALL_LIGHTNING_ABILITY
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    ModifierEventHub:RegisterDamageByAttacker(
        self:GetParent(),
        self,
        function(event) return self:OnParentDealDamage(event) end
    )
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.OnDestroy(self)
    if not IsServer() then
        return
    end
    ModifierEventHub:UnregisterDamageByAttacker(
        self:GetParent(),
        self
    )
    self.vortexTriggerCooldowns:clear()
end
function modifier_special_bonus_unique_storm_spirit_upgrade.prototype.OnParentDealDamage(self, event)
    local stormSpirit = self:GetParent()
    local awaken = self:GetAbility()
    local target = event.unit
    local inflictor = event.inflictor
    if not awaken or awaken:IsNull() or stormSpirit:PassivesDisabled() or not stormSpirit:IsRealHero() or not inflictor or inflictor:IsNull() or inflictor:GetAbilityName() ~= BALL_LIGHTNING_ABILITY or not target or target:IsNull() or not target:IsAlive() or not target:IsRealHero() or target:GetTeamNumber() == stormSpirit:GetTeamNumber() or target:IsDebuffImmune() then
        return
    end
    local vortex = stormSpirit:FindAbilityByName(ELECTRIC_VORTEX_ABILITY)
    if not vortex or vortex:IsNull() or vortex:GetLevel() <= 0 then
        return
    end
    local triggerCooldown = awaken:GetSpecialValueFor("vortex_trigger_cooldown")
    if not self.vortexTriggerCooldowns:tryAcquire(
        target:GetEntityIndex(),
        GameRules:GetGameTime(),
        triggerCooldown
    ) then
        return
    end
    local duration = calculateStatusResistedDuration(
        nil,
        vortex:GetSpecialValueFor("AbilityDuration") * awaken:GetSpecialValueFor("vortex_duration_multiplier"),
        target
    )
    target:AddNewModifier(stormSpirit, vortex, VORTEX_PULL_MODIFIER, {duration = duration})
end
modifier_special_bonus_unique_storm_spirit_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_storm_spirit_upgrade")},
    modifier_special_bonus_unique_storm_spirit_upgrade
)
____exports.modifier_special_bonus_unique_storm_spirit_upgrade = modifier_special_bonus_unique_storm_spirit_upgrade
return ____exports
