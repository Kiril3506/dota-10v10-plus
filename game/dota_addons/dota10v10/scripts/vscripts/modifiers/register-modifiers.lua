--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
local ____hero_2Dtinker = require("ai.hero.hero-tinker")
local tinker_ai_modifier = ____hero_2Dtinker.tinker_ai_modifier
local ____modifier_2Devent_2Dlistener = require("modules.modifier-event.modifier-event-listener")
local modifier_attack_landed_event_listener = ____modifier_2Devent_2Dlistener.modifier_attack_landed_event_listener
local modifier_damage_event_listener = ____modifier_2Devent_2Dlistener.modifier_damage_event_listener
local modifier_modifier_added_event_listener = ____modifier_2Devent_2Dlistener.modifier_modifier_added_event_listener
local ____modifier_debug_manual_control = require("modifiers.debug.modifier_debug_manual_control")
local modifier_debug_manual_control = ____modifier_debug_manual_control.modifier_debug_manual_control
local ____modifier_treasure_chest = require("modifiers.global.modifier_treasure_chest")
local modifier_treasure_chest = ____modifier_treasure_chest.modifier_treasure_chest
local ____property_declare = require("modifiers.property.property_declare")
local property_aoe_bonus_constant_stacking = ____property_declare.property_aoe_bonus_constant_stacking
local property_attack_range_bonus = ____property_declare.property_attack_range_bonus
local property_cast_range_bonus_stacking = ____property_declare.property_cast_range_bonus_stacking
local property_ignore_movespeed_limit = ____property_declare.property_ignore_movespeed_limit
local property_lifesteal = ____property_declare.property_lifesteal
local property_slow_immune = ____property_declare.property_slow_immune
local property_spell_lifesteal = ____property_declare.property_spell_lifesteal
local property_status_resistance_stacking = ____property_declare.property_status_resistance_stacking
local PROPERTY_SCRIPT_PATH = "modifiers/property/property_declare"
function ____exports.RegisterModifiers(self)
    LinkLuaModifier(BotBaseAIModifier.name, "ai/hero/bot-base", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(modifier_treasure_chest.name, "modifiers/global/modifier_treasure_chest", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(tinker_ai_modifier.name, "ai/hero/hero-tinker", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(modifier_debug_manual_control.name, "modifiers/debug/modifier_debug_manual_control", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(modifier_damage_event_listener.name, "modules/modifier-event/modifier-event-listener", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(modifier_modifier_added_event_listener.name, "modules/modifier-event/modifier-event-listener", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(modifier_attack_landed_event_listener.name, "modules/modifier-event/modifier-event-listener", LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_cast_range_bonus_stacking.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_status_resistance_stacking.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_attack_range_bonus.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_lifesteal.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_spell_lifesteal.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_ignore_movespeed_limit.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_slow_immune.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
    LinkLuaModifier(property_aoe_bonus_constant_stacking.name, PROPERTY_SCRIPT_PATH, LUA_MODIFIER_MOTION_NONE)
end
return ____exports
