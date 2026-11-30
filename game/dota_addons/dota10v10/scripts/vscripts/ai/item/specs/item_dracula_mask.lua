--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 生命之盔：吸血类，附近有敌人且残血才用。
____exports.SPECS = {{itemName = "item_dracula_mask", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 60}}}}}}
return ____exports
