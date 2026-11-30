--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 希瓦的守护 / 雅典娜守护（升级链）：NO_TARGET buff，范围内有敌人即用。
____exports.SPECS = {{itemName = "item_shivas_guard_2", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}}}}, {itemName = "item_shivas_guard", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}}}}}
return ____exports
