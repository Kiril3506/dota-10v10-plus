--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 黑皇杖 / 天神杖（升级链）：激进（贴身有敌直接开）+ 保守（远处有敌且残血）两条 spec 实现 OR。
____exports.SPECS = {{itemName = "item_black_king_bar_2", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}}}, {itemName = "item_black_king_bar_2", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1800}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 90}}}}}, {itemName = "item_black_king_bar", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}}}, {itemName = "item_black_king_bar", priority = ItemPriority.Survival, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1800}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 90}}}}}}
return ____exports
