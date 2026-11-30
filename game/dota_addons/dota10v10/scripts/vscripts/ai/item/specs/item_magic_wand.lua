--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 魔杖：交战中残血时回复，没攒够充能不交。
____exports.SPECS = {{itemName = "item_magic_wand", priority = ItemPriority.Survival, targetSide = TargetSide.Self, condition = {self = {unitCondition = {healthPercent = {lte = 35}}, enemyHeroInRange = 1200}, ability = {charges = {gte = 3}}}}}
return ____exports
