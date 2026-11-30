--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 魔云法杖 / 仙云法杖 / 魔龙狂舞（升级链）：NO_TARGET buff，范围内有敌人即用。
____exports.SPECS = {{itemName = "item_magic_scepter", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}, {itemName = "item_hallowed_scepter", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}, {itemName = "item_magic_crit_blade", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}}
return ____exports
