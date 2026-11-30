local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____lifesteal = require("modules.lifesteal.lifesteal")
local Lifesteal = ____lifesteal.Lifesteal
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____property_base = require("modifiers.property.property_base")
local PropertyBaseModifier = ____property_base.PropertyBaseModifier
____exports.property_cooldown_percentage = __TS__Class()
local property_cooldown_percentage = ____exports.property_cooldown_percentage
property_cooldown_percentage.name = "property_cooldown_percentage"
__TS__ClassExtends(property_cooldown_percentage, PropertyBaseModifier)
function property_cooldown_percentage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE}
end
function property_cooldown_percentage.prototype.GetModifierPercentageCooldown(self)
    return self.value
end
property_cooldown_percentage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_cooldown_percentage
)
____exports.property_cooldown_percentage = property_cooldown_percentage
____exports.property_cast_range_bonus_stacking = __TS__Class()
local property_cast_range_bonus_stacking = ____exports.property_cast_range_bonus_stacking
property_cast_range_bonus_stacking.name = "property_cast_range_bonus_stacking"
__TS__ClassExtends(property_cast_range_bonus_stacking, PropertyBaseModifier)
function property_cast_range_bonus_stacking.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING}
end
function property_cast_range_bonus_stacking.prototype.GetModifierCastRangeBonusStacking(self)
    return self.value
end
property_cast_range_bonus_stacking = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_cast_range_bonus_stacking
)
____exports.property_cast_range_bonus_stacking = property_cast_range_bonus_stacking
____exports.property_aoe_bonus_constant_stacking = __TS__Class()
local property_aoe_bonus_constant_stacking = ____exports.property_aoe_bonus_constant_stacking
property_aoe_bonus_constant_stacking.name = "property_aoe_bonus_constant_stacking"
__TS__ClassExtends(property_aoe_bonus_constant_stacking, PropertyBaseModifier)
function property_aoe_bonus_constant_stacking.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_AOE_BONUS_CONSTANT_STACKING}
end
function property_aoe_bonus_constant_stacking.prototype.GetModifierAoEBonusConstantStacking(self)
    return self.value
end
property_aoe_bonus_constant_stacking = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_aoe_bonus_constant_stacking
)
____exports.property_aoe_bonus_constant_stacking = property_aoe_bonus_constant_stacking
____exports.property_spell_amplify_percentage = __TS__Class()
local property_spell_amplify_percentage = ____exports.property_spell_amplify_percentage
property_spell_amplify_percentage.name = "property_spell_amplify_percentage"
__TS__ClassExtends(property_spell_amplify_percentage, PropertyBaseModifier)
function property_spell_amplify_percentage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end
function property_spell_amplify_percentage.prototype.GetModifierSpellAmplify_Percentage(self)
    return self.value
end
property_spell_amplify_percentage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_spell_amplify_percentage
)
____exports.property_spell_amplify_percentage = property_spell_amplify_percentage
____exports.property_status_resistance_stacking = __TS__Class()
local property_status_resistance_stacking = ____exports.property_status_resistance_stacking
property_status_resistance_stacking.name = "property_status_resistance_stacking"
__TS__ClassExtends(property_status_resistance_stacking, PropertyBaseModifier)
function property_status_resistance_stacking.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING}
end
function property_status_resistance_stacking.prototype.GetModifierStatusResistanceStacking(self)
    return self.value
end
property_status_resistance_stacking = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_status_resistance_stacking
)
____exports.property_status_resistance_stacking = property_status_resistance_stacking
____exports.property_evasion_constant = __TS__Class()
local property_evasion_constant = ____exports.property_evasion_constant
property_evasion_constant.name = "property_evasion_constant"
__TS__ClassExtends(property_evasion_constant, PropertyBaseModifier)
function property_evasion_constant.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_EVASION_CONSTANT}
end
function property_evasion_constant.prototype.GetModifierEvasion_Constant(self)
    return self.value
end
property_evasion_constant = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_evasion_constant
)
____exports.property_evasion_constant = property_evasion_constant
____exports.property_magical_resistance_bonus = __TS__Class()
local property_magical_resistance_bonus = ____exports.property_magical_resistance_bonus
property_magical_resistance_bonus.name = "property_magical_resistance_bonus"
__TS__ClassExtends(property_magical_resistance_bonus, PropertyBaseModifier)
function property_magical_resistance_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS}
end
function property_magical_resistance_bonus.prototype.GetModifierMagicalResistanceBonus(self)
    return self.value
end
property_magical_resistance_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_magical_resistance_bonus
)
____exports.property_magical_resistance_bonus = property_magical_resistance_bonus
____exports.property_incoming_damage_percentage = __TS__Class()
local property_incoming_damage_percentage = ____exports.property_incoming_damage_percentage
property_incoming_damage_percentage.name = "property_incoming_damage_percentage"
__TS__ClassExtends(property_incoming_damage_percentage, PropertyBaseModifier)
function property_incoming_damage_percentage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE}
end
function property_incoming_damage_percentage.prototype.GetModifierIncomingDamage_Percentage(self)
    return self.value
end
property_incoming_damage_percentage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_incoming_damage_percentage
)
____exports.property_incoming_damage_percentage = property_incoming_damage_percentage
____exports.property_attack_range_bonus = __TS__Class()
local property_attack_range_bonus = ____exports.property_attack_range_bonus
property_attack_range_bonus.name = "property_attack_range_bonus"
__TS__ClassExtends(property_attack_range_bonus, PropertyBaseModifier)
function property_attack_range_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ATTACK_RANGE_BONUS}
end
function property_attack_range_bonus.prototype.GetModifierAttackRangeBonus(self)
    local parent = self:GetParent()
    if parent and parent:IsRangedAttacker() then
        return self.value
    end
    return 0
end
property_attack_range_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_attack_range_bonus
)
____exports.property_attack_range_bonus = property_attack_range_bonus
____exports.property_physical_armor_bonus = __TS__Class()
local property_physical_armor_bonus = ____exports.property_physical_armor_bonus
property_physical_armor_bonus.name = "property_physical_armor_bonus"
__TS__ClassExtends(property_physical_armor_bonus, PropertyBaseModifier)
function property_physical_armor_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end
function property_physical_armor_bonus.prototype.GetModifierPhysicalArmorBonus(self)
    return self.value
end
property_physical_armor_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_physical_armor_bonus
)
____exports.property_physical_armor_bonus = property_physical_armor_bonus
____exports.property_preattack_bonus_damage = __TS__Class()
local property_preattack_bonus_damage = ____exports.property_preattack_bonus_damage
property_preattack_bonus_damage.name = "property_preattack_bonus_damage"
__TS__ClassExtends(property_preattack_bonus_damage, PropertyBaseModifier)
function property_preattack_bonus_damage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE}
end
function property_preattack_bonus_damage.prototype.GetModifierPreAttack_BonusDamage(self)
    return self.value
end
property_preattack_bonus_damage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_preattack_bonus_damage
)
____exports.property_preattack_bonus_damage = property_preattack_bonus_damage
____exports.property_attackspeed_bonus_constant = __TS__Class()
local property_attackspeed_bonus_constant = ____exports.property_attackspeed_bonus_constant
property_attackspeed_bonus_constant.name = "property_attackspeed_bonus_constant"
__TS__ClassExtends(property_attackspeed_bonus_constant, PropertyBaseModifier)
function property_attackspeed_bonus_constant.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}
end
function property_attackspeed_bonus_constant.prototype.GetModifierAttackSpeedBonus_Constant(self)
    return self.value
end
property_attackspeed_bonus_constant = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_attackspeed_bonus_constant
)
____exports.property_attackspeed_bonus_constant = property_attackspeed_bonus_constant
____exports.property_stats_strength_bonus = __TS__Class()
local property_stats_strength_bonus = ____exports.property_stats_strength_bonus
property_stats_strength_bonus.name = "property_stats_strength_bonus"
__TS__ClassExtends(property_stats_strength_bonus, PropertyBaseModifier)
function property_stats_strength_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_STATS_STRENGTH_BONUS}
end
function property_stats_strength_bonus.prototype.GetModifierBonusStats_Strength(self)
    return self.value
end
property_stats_strength_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_stats_strength_bonus
)
____exports.property_stats_strength_bonus = property_stats_strength_bonus
____exports.property_stats_agility_bonus = __TS__Class()
local property_stats_agility_bonus = ____exports.property_stats_agility_bonus
property_stats_agility_bonus.name = "property_stats_agility_bonus"
__TS__ClassExtends(property_stats_agility_bonus, PropertyBaseModifier)
function property_stats_agility_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS}
end
function property_stats_agility_bonus.prototype.GetModifierBonusStats_Agility(self)
    return self.value
end
property_stats_agility_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_stats_agility_bonus
)
____exports.property_stats_agility_bonus = property_stats_agility_bonus
____exports.property_stats_intellect_bonus = __TS__Class()
local property_stats_intellect_bonus = ____exports.property_stats_intellect_bonus
property_stats_intellect_bonus.name = "property_stats_intellect_bonus"
__TS__ClassExtends(property_stats_intellect_bonus, PropertyBaseModifier)
function property_stats_intellect_bonus.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS}
end
function property_stats_intellect_bonus.prototype.GetModifierBonusStats_Intellect(self)
    return self.value
end
property_stats_intellect_bonus = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_stats_intellect_bonus
)
____exports.property_stats_intellect_bonus = property_stats_intellect_bonus
____exports.property_health_regen_percentage = __TS__Class()
local property_health_regen_percentage = ____exports.property_health_regen_percentage
property_health_regen_percentage.name = "property_health_regen_percentage"
__TS__ClassExtends(property_health_regen_percentage, PropertyBaseModifier)
function property_health_regen_percentage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE}
end
function property_health_regen_percentage.prototype.GetModifierHealthRegenPercentage(self)
    return self.value
end
property_health_regen_percentage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_health_regen_percentage
)
____exports.property_health_regen_percentage = property_health_regen_percentage
____exports.property_mana_regen_total_percentage = __TS__Class()
local property_mana_regen_total_percentage = ____exports.property_mana_regen_total_percentage
property_mana_regen_total_percentage.name = "property_mana_regen_total_percentage"
__TS__ClassExtends(property_mana_regen_total_percentage, PropertyBaseModifier)
function property_mana_regen_total_percentage.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_MANA_REGEN_TOTAL_PERCENTAGE}
end
function property_mana_regen_total_percentage.prototype.GetModifierTotalPercentageManaRegen(self)
    return self.value
end
property_mana_regen_total_percentage = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_mana_regen_total_percentage
)
____exports.property_mana_regen_total_percentage = property_mana_regen_total_percentage
--- 把属性值登记为单位的吸血来源
local LifestealPropertyModifier = __TS__Class()
LifestealPropertyModifier.name = "LifestealPropertyModifier"
__TS__ClassExtends(LifestealPropertyModifier, PropertyBaseModifier)
function LifestealPropertyModifier.prototype.OnCreated(self, kv)
    PropertyBaseModifier.prototype.OnCreated(self, kv)
    if IsClient() then
        return
    end
    local attack, spell = unpack(self:Rates())
    Lifesteal:Set(
        self:GetParent(),
        self,
        attack,
        spell
    )
end
function LifestealPropertyModifier.prototype.OnDestroy(self)
    if IsClient() then
        return
    end
    Lifesteal:Remove(
        self:GetParent(),
        self
    )
end
____exports.property_lifesteal = __TS__Class()
local property_lifesteal = ____exports.property_lifesteal
property_lifesteal.name = "property_lifesteal"
__TS__ClassExtends(property_lifesteal, LifestealPropertyModifier)
function property_lifesteal.prototype.Rates(self)
    return {self.value, 0}
end
property_lifesteal = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_lifesteal
)
____exports.property_lifesteal = property_lifesteal
____exports.property_spell_lifesteal = __TS__Class()
local property_spell_lifesteal = ____exports.property_spell_lifesteal
property_spell_lifesteal.name = "property_spell_lifesteal"
__TS__ClassExtends(property_spell_lifesteal, LifestealPropertyModifier)
function property_spell_lifesteal.prototype.Rates(self)
    return {0, self.value}
end
property_spell_lifesteal = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_spell_lifesteal
)
____exports.property_spell_lifesteal = property_spell_lifesteal
____exports.property_movespeed_bonus_constant = __TS__Class()
local property_movespeed_bonus_constant = ____exports.property_movespeed_bonus_constant
property_movespeed_bonus_constant.name = "property_movespeed_bonus_constant"
__TS__ClassExtends(property_movespeed_bonus_constant, PropertyBaseModifier)
function property_movespeed_bonus_constant.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end
function property_movespeed_bonus_constant.prototype.GetModifierMoveSpeedBonus_Constant(self)
    return self.value
end
property_movespeed_bonus_constant = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_movespeed_bonus_constant
)
____exports.property_movespeed_bonus_constant = property_movespeed_bonus_constant
____exports.property_ignore_movespeed_limit = __TS__Class()
local property_ignore_movespeed_limit = ____exports.property_ignore_movespeed_limit
property_ignore_movespeed_limit.name = "property_ignore_movespeed_limit"
__TS__ClassExtends(property_ignore_movespeed_limit, PropertyBaseModifier)
function property_ignore_movespeed_limit.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT}
end
function property_ignore_movespeed_limit.prototype.GetModifierIgnoreMovespeedLimit(self)
    return 1
end
property_ignore_movespeed_limit = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_ignore_movespeed_limit
)
____exports.property_ignore_movespeed_limit = property_ignore_movespeed_limit
____exports.property_cannot_miss = __TS__Class()
local property_cannot_miss = ____exports.property_cannot_miss
property_cannot_miss.name = "property_cannot_miss"
__TS__ClassExtends(property_cannot_miss, PropertyBaseModifier)
function property_cannot_miss.prototype.CheckState(self)
    return {[MODIFIER_STATE_CANNOT_MISS] = true}
end
property_cannot_miss = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_cannot_miss
)
____exports.property_cannot_miss = property_cannot_miss
____exports.property_slow_immune = __TS__Class()
local property_slow_immune = ____exports.property_slow_immune
property_slow_immune.name = "property_slow_immune"
__TS__ClassExtends(property_slow_immune, PropertyBaseModifier)
function property_slow_immune.prototype.CheckState(self)
    return {[MODIFIER_STATE_UNSLOWABLE] = true}
end
property_slow_immune = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_slow_immune
)
____exports.property_slow_immune = property_slow_immune
____exports.property_flying = __TS__Class()
local property_flying = ____exports.property_flying
property_flying.name = "property_flying"
__TS__ClassExtends(property_flying, PropertyBaseModifier)
function property_flying.prototype.CheckState(self)
    return {[MODIFIER_STATE_FLYING] = true, [MODIFIER_STATE_FORCED_FLYING_VISION] = true}
end
property_flying = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_flying
)
____exports.property_flying = property_flying
____exports.property_bonus_vision = __TS__Class()
local property_bonus_vision = ____exports.property_bonus_vision
property_bonus_vision.name = "property_bonus_vision"
__TS__ClassExtends(property_bonus_vision, PropertyBaseModifier)
function property_bonus_vision.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_BONUS_DAY_VISION, MODIFIER_PROPERTY_BONUS_NIGHT_VISION}
end
function property_bonus_vision.prototype.GetModifierBonusDayVision(self)
    return self.value
end
function property_bonus_vision.prototype.GetModifierBonusNightVision(self)
    return self.value
end
property_bonus_vision = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/property/property_declare")},
    property_bonus_vision
)
____exports.property_bonus_vision = property_bonus_vision
return ____exports
