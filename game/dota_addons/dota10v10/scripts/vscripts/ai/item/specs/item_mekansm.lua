--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 梅肯斯姆 / 卫士胫甲（升级链）：交战中身边有队友掉血时群体回复。
____exports.SPECS = {{itemName = "item_mekansm", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {range = {lte = 1200}, unitCondition = {healthPercent = {lte = 60}}}, self = {enemyHeroInRange = 1200}}}, {itemName = "item_guardian_greaves", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {range = {lte = 1200}, unitCondition = {healthPercent = {lte = 60}}}, self = {enemyHeroInRange = 1200}}}, {itemName = "item_guardian_greaves_artifact", priority = ItemPriority.Survival, targetSide = TargetSide.FriendlyHero, condition = {target = {range = {lte = 1200}, unitCondition = {healthPercent = {lte = 60}}}, self = {enemyHeroInRange = 1200}}}}
return ____exports
