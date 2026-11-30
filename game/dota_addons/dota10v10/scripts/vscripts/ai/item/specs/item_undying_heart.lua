--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 不朽之心 / 生命之心（升级链）：治疗类，附近有敌人且残血才用。
____exports.SPECS = {{itemName = "item_undying_heart", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 50}}}}}, {itemName = "item_withered_spring", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 50}}}}}}
return ____exports
