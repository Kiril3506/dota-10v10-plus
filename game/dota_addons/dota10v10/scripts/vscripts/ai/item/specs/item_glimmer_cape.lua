--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 微光披风：交战中救残血的队友或自己。
____exports.SPECS = {{itemName = "item_glimmer_cape", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 35}, noModifier = {"modifier_item_glimmer_cape_fade"}}}, self = {enemyHeroInRange = 1200}}}}
return ____exports
