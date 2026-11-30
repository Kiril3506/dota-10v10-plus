--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 天堂之戟 / 无锋战戟（升级链）：缴械。无锋战戟是群体缴械，身边敌人多时才值得交。
____exports.SPECS = {{itemName = "item_heavens_halberd_v2", priority = ItemPriority.Control, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, count = {gte = 2}, ignoresMagicImmune = true}}}, {itemName = "item_heavens_halberd", priority = ItemPriority.Control, targetSide = TargetSide.EnemyHero}}
return ____exports
