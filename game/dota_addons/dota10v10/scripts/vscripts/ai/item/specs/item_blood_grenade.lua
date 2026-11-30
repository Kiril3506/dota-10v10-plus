--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 血腥榴弹：扔向施法距离内的敌方英雄，扣血施放，血量低时不扔。
____exports.SPECS = {{itemName = "item_blood_grenade", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero, condition = {target = {ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {gte = 40}}}}}}
return ____exports
