--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 纷争面纱 / 赫拉的神秘面纱（升级链）：以自身为中心生效，范围内有敌方英雄就放。
____exports.SPECS = {{itemName = "item_veil_of_discord", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "debuff_radius", ignoresMagicImmune = true}}}, {itemName = "item_veil_of_discord_2", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "debuff_radius", ignoresMagicImmune = true}}}}
return ____exports
