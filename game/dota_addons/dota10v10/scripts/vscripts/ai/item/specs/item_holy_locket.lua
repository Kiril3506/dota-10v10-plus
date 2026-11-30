--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 圣洁吊坠 / 苍洋魔珠（升级链）：对友方残血英雄治疗。
____exports.SPECS = {{itemName = "item_holy_locket", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 40}}}}}, {itemName = "item_orb_of_the_brine", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 40}}}}}}
return ____exports
