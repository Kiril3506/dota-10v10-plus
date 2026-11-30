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
local ATROPHY_ABILITY = "abyssal_underlord_atrophy_aura"
local ATROPHY_DAMAGE_COUNTER = "modifier_abyssal_underlord_atrophy_aura_dmg_buff_counter"
local ATROPHY_ICON = "abyssal_underlord_atrophy_aura"
____exports.SpecialBonusUniqueUnderlordDemonsReachAwaken = __TS__Class()
local SpecialBonusUniqueUnderlordDemonsReachAwaken = ____exports.SpecialBonusUniqueUnderlordDemonsReachAwaken
SpecialBonusUniqueUnderlordDemonsReachAwaken.name = "SpecialBonusUniqueUnderlordDemonsReachAwaken"
__TS__ClassExtends(SpecialBonusUniqueUnderlordDemonsReachAwaken, BaseAbility)
function SpecialBonusUniqueUnderlordDemonsReachAwaken.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_underlord_demons_reach_awaken.name
end
SpecialBonusUniqueUnderlordDemonsReachAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_underlord_demons_reach_awaken")},
    SpecialBonusUniqueUnderlordDemonsReachAwaken
)
____exports.SpecialBonusUniqueUnderlordDemonsReachAwaken = SpecialBonusUniqueUnderlordDemonsReachAwaken
____exports.modifier_special_bonus_unique_underlord_demons_reach_awaken = __TS__Class()
local modifier_special_bonus_unique_underlord_demons_reach_awaken = ____exports.modifier_special_bonus_unique_underlord_demons_reach_awaken
modifier_special_bonus_unique_underlord_demons_reach_awaken.name = "modifier_special_bonus_unique_underlord_demons_reach_awaken"
__TS__ClassExtends(modifier_special_bonus_unique_underlord_demons_reach_awaken, BaseModifier)
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self:updateCleaveDistance()
    self:StartIntervalThink(0.5)
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.OnIntervalThink(self)
    self:updateCleaveDistance()
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.GetTexture(self)
    return ATROPHY_ICON
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.OnTooltip(self)
    return self:GetStackCount()
end
function modifier_special_bonus_unique_underlord_demons_reach_awaken.prototype.updateCleaveDistance(self)
    local parent = self:GetParent()
    local atrophyAura = parent:FindAbilityByName(ATROPHY_ABILITY)
    local damageCounter = parent:FindModifierByName(ATROPHY_DAMAGE_COUNTER)
    local bonusDamage = damageCounter and not damageCounter:IsNull() and damageCounter:GetStackCount() or 0
    local cleaveDistance = atrophyAura and not atrophyAura:IsNull() and bonusDamage > 0 and atrophyAura:GetSpecialValueFor("cleave_distance_base") + atrophyAura:GetSpecialValueFor("cleave_distance_per_stack") * bonusDamage or 0
    if cleaveDistance ~= self:GetStackCount() then
        self:SetStackCount(cleaveDistance)
    end
end
modifier_special_bonus_unique_underlord_demons_reach_awaken = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_underlord_demons_reach_awaken")},
    modifier_special_bonus_unique_underlord_demons_reach_awaken
)
____exports.modifier_special_bonus_unique_underlord_demons_reach_awaken = modifier_special_bonus_unique_underlord_demons_reach_awaken
return ____exports
