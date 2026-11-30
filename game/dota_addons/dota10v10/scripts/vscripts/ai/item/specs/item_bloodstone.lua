--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 血精石：交战中残血时开启回复。
____exports.SPECS = {{itemName = "item_bloodstone", priority = ItemPriority.Survival, targetSide = TargetSide.Self, condition = {self = {unitCondition = {healthPercent = {lte = 40}}, enemyHeroInRange = 1200}}}}
return ____exports
