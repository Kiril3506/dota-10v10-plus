--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 清莲宝珠 / 圣女白莲（升级链）：对友方残血英雄使用。
____exports.SPECS = {{itemName = "item_saint_orb", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 80}}}}}, {itemName = "item_lotus_orb", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 80}}}}}}
return ____exports
