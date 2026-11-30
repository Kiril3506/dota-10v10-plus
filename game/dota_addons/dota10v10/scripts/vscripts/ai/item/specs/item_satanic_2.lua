--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 撒旦之邪力 / 真红撒旦（升级链）：吸血类，附近有敌人且残血才用。
____exports.SPECS = {{itemName = "item_satanic_2", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 60}}}}}, {itemName = "item_satanic", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 60}}}}}}
return ____exports
