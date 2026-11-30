--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 大核荣耀冷酷 / 暴虐 / 黄金大核荣耀（升级链）：NO_TARGET buff，范围内有敌人即用。
____exports.SPECS = {{itemName = "item_wasp_callous", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}}}, {itemName = "item_wasp_despotic", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}}}, {itemName = "item_wasp_golden", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}}}}
return ____exports
