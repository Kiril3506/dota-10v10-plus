local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____property_declare = require("modifiers.property.property_declare")
local property_aoe_bonus_constant_stacking = ____property_declare.property_aoe_bonus_constant_stacking
local property_attack_range_bonus = ____property_declare.property_attack_range_bonus
local property_attackspeed_bonus_constant = ____property_declare.property_attackspeed_bonus_constant
local property_bonus_vision = ____property_declare.property_bonus_vision
local property_cannot_miss = ____property_declare.property_cannot_miss
local property_cast_range_bonus_stacking = ____property_declare.property_cast_range_bonus_stacking
local property_cooldown_percentage = ____property_declare.property_cooldown_percentage
local property_evasion_constant = ____property_declare.property_evasion_constant
local property_flying = ____property_declare.property_flying
local property_health_regen_percentage = ____property_declare.property_health_regen_percentage
local property_ignore_movespeed_limit = ____property_declare.property_ignore_movespeed_limit
local property_incoming_damage_percentage = ____property_declare.property_incoming_damage_percentage
local property_lifesteal = ____property_declare.property_lifesteal
local property_magical_resistance_bonus = ____property_declare.property_magical_resistance_bonus
local property_mana_regen_total_percentage = ____property_declare.property_mana_regen_total_percentage
local property_movespeed_bonus_constant = ____property_declare.property_movespeed_bonus_constant
local property_physical_armor_bonus = ____property_declare.property_physical_armor_bonus
local property_preattack_bonus_damage = ____property_declare.property_preattack_bonus_damage
local property_slow_immune = ____property_declare.property_slow_immune
local property_spell_amplify_percentage = ____property_declare.property_spell_amplify_percentage
local property_spell_lifesteal = ____property_declare.property_spell_lifesteal
local property_stats_agility_bonus = ____property_declare.property_stats_agility_bonus
local property_stats_intellect_bonus = ____property_declare.property_stats_intellect_bonus
local property_stats_strength_bonus = ____property_declare.property_stats_strength_bonus
local property_status_resistance_stacking = ____property_declare.property_status_resistance_stacking
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.PropertyController = __TS__Class()
local PropertyController = ____exports.PropertyController
PropertyController.name = "PropertyController"
function PropertyController.prototype.____constructor(self)
    print("PropertyController init")
    ____exports.PropertyController.propertyLuaModiferMap:set(property_cast_range_bonus_stacking.name, 25)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_status_resistance_stacking.name, 4)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_attack_range_bonus.name, 25)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_lifesteal.name, 10)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_spell_lifesteal.name, 8)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_ignore_movespeed_limit.name, 0.125)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_slow_immune.name, 0.125)
    ____exports.PropertyController.propertyLuaModiferMap:set(property_aoe_bonus_constant_stacking.name, 15)
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_cooldown_percentage.name, "modifier_player_property_cooldown_percentage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_movespeed_bonus_constant.name, "modifier_player_property_movespeed_bonus_constant_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_bonus_vision.name, "modifier_player_property_bonus_vision_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_evasion_constant.name, "modifier_player_property_evasion_constant_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_magical_resistance_bonus.name, "modifier_player_property_magical_resistance_bonus_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_physical_armor_bonus.name, "modifier_player_property_physical_armor_bonus_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_preattack_bonus_damage.name, "modifier_player_property_preattack_bonus_damage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_attackspeed_bonus_constant.name, "modifier_player_property_attackspeed_bonus_constant_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_stats_strength_bonus.name, "modifier_player_property_stats_strength_bonus_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_stats_agility_bonus.name, "modifier_player_property_stats_agility_bonus_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_stats_intellect_bonus.name, "modifier_player_property_stats_intellect_bonus_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_spell_amplify_percentage.name, "modifier_player_property_spell_amplify_percentage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_incoming_damage_percentage.name, "modifier_player_property_incoming_damage_percentage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_health_regen_percentage.name, "modifier_player_property_health_regen_percentage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_mana_regen_total_percentage.name, "modifier_player_property_mana_regen_total_percentage_level_")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_cannot_miss.name, "modifier_player_property_cannot_miss")
    ____exports.PropertyController.propertyDataDrivenModifierMap:set(property_flying.name, "modifier_player_property_flying")
end
function PropertyController.RemoveAllPlayerProperty(self, steamAccountId)
    local hero = PlayerHelper:FindHeroBySteeamAccountId(steamAccountId)
    if not hero then
        return
    end
    for ____, key in __TS__Iterator(____exports.PropertyController.propertyLuaModiferMap:keys()) do
        hero:RemoveModifierByName(key)
    end
    for ____, key in __TS__Iterator(____exports.PropertyController.propertyDataDrivenModifierMap:keys()) do
        local value = ____exports.PropertyController.propertyDataDrivenModifierMap:get(key)
        if value then
            ____exports.PropertyController:RemoveDataDrivenPlayerPropertyModifiers(hero, value)
        end
    end
end
function PropertyController.RemoveDataDrivenPlayerPropertyModifiers(self, hero, registeredModifierName)
    if __TS__StringEndsWith(registeredModifierName, "_level_") then
        do
            local i = 1
            while i <= 8 do
                hero:RemoveModifierByName(registeredModifierName .. tostring(i))
                i = i + 1
            end
        end
    else
        hero:RemoveModifierByName(registeredModifierName)
    end
end
function PropertyController.LevelupPlayerProperty(self, steamId, property)
    local hero = PlayerHelper:FindHeroBySteeamAccountId(steamId)
    if not hero then
        return
    end
    ____exports.PropertyController:LevelupHeroProperty(hero, property)
end
function PropertyController.GetPropertyActiveLevel(self, hero, property)
    if __TS__ArrayIncludes(____exports.PropertyController.limitPropertyNames, property.name) then
        local activeLevelMax = math.floor(hero:GetLevel() / ____exports.PropertyController.HERO_LEVEL_PER_POINT)
        return math.min(property.level, activeLevelMax)
    end
    return property.level
end
function PropertyController.LevelupHeroProperty(self, hero, property)
    local isMoveSpeedProperty = property.name == "property_movespeed_bonus_constant"
    if not GameRules.Option.enablePlayerAttribute and not isMoveSpeedProperty then
        return
    end
    local name = property.name
    local activeLevel = ____exports.PropertyController:GetPropertyActiveLevel(hero, property)
    if name == "property_skill_points_bonus" then
        ____exports.PropertyController:SetBonusSkillPoints(hero, property, activeLevel)
        return
    end
    if not hero:IsAlive() then
        return
    end
    local propertyValuePerLevel = ____exports.PropertyController.propertyLuaModiferMap:get(property.name)
    if propertyValuePerLevel then
        local value = propertyValuePerLevel * activeLevel
        if value == 0 then
            return
        end
        hero:RemoveModifierByName(property.name)
        hero:AddNewModifier(hero, nil, property.name, {value = value})
    else
        local dataDrivenModifierName = ____exports.PropertyController.propertyDataDrivenModifierMap:get(property.name)
        if dataDrivenModifierName then
            ____exports.PropertyController:RefreshDataDrivenPlayerProperty(hero, dataDrivenModifierName, activeLevel)
        end
    end
end
function PropertyController.SetBonusSkillPoints(self, hero, property, activeLevel)
    local steamId = PlayerResource:GetSteamAccountID(hero:GetPlayerOwnerID())
    local shoudAddSP = math.floor(activeLevel / 2)
    local currentAddedSP = ____exports.PropertyController.bnusSkillPointsAdded:get(steamId) or 0
    local deltaSP = shoudAddSP - currentAddedSP
    if deltaSP <= 0 then
        return
    end
    hero:SetAbilityPoints(hero:GetAbilityPoints() + deltaSP)
    ____exports.PropertyController.bnusSkillPointsAdded:set(steamId, shoudAddSP)
end
function PropertyController.RefreshDataDrivenPlayerProperty(self, hero, modifierName, level)
    local registeredName = modifierName
    ____exports.PropertyController:RemoveDataDrivenPlayerPropertyModifiers(hero, registeredName)
    local applyName = modifierName
    if __TS__StringEndsWith(registeredName, "_level_") then
        if level == 0 then
            return
        end
        applyName = registeredName .. tostring(level)
    elseif level < ____exports.PropertyController.SINGLE_DATA_DRIVEN_PROPERTY_MIN_LEVEL then
        return
    end
    if not self.PLAYER_MODIFER_DATA_DRIVEN_ITEM then
        self.PLAYER_MODIFER_DATA_DRIVEN_ITEM = CreateItem("item_player_modifiers", nil, nil)
    end
    self.PLAYER_MODIFER_DATA_DRIVEN_ITEM:ApplyDataDrivenModifier(hero, hero, applyName, {duration = -1})
end
PropertyController.propertyLuaModiferMap = __TS__New(Map)
PropertyController.propertyDataDrivenModifierMap = __TS__New(Map)
PropertyController.bnusSkillPointsAdded = __TS__New(Map)
PropertyController.HERO_LEVEL_PER_POINT = 2
PropertyController.SINGLE_DATA_DRIVEN_PROPERTY_MIN_LEVEL = 8
PropertyController.limitPropertyNames = {
    "property_skill_points_bonus",
    "property_cast_range_bonus_stacking",
    "property_spell_amplify_percentage",
    "property_status_resistance_stacking",
    "property_evasion_constant",
    "property_magical_resistance_bonus",
    "property_incoming_damage_percentage",
    "property_attack_range_bonus",
    "property_physical_armor_bonus",
    "property_preattack_bonus_damage",
    "property_attackspeed_bonus_constant",
    "property_stats_strength_bonus",
    "property_stats_agility_bonus",
    "property_stats_intellect_bonus",
    "property_lifesteal",
    "property_spell_lifesteal"
}
PropertyController = __TS__DecorateLegacy({reloadable}, PropertyController)
____exports.PropertyController = PropertyController
return ____exports
