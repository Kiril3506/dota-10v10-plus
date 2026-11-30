--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 雷神之锤 / 神器·神雷锤（升级链）：交战中给自己或队友套静电护盾。
____exports.SPECS = {{itemName = "item_mjollnir", priority = ItemPriority.Buff, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {noModifier = {"modifier_item_mjollnir_static"}}}, self = {enemyHeroInRange = 900}}}, {itemName = "item_mjollnir_2", priority = ItemPriority.Buff, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {noModifier = {"modifier_item_mjollnir_static"}}}, self = {enemyHeroInRange = 900}}}}
return ____exports
