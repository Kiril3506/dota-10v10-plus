--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 禁忌法锤：POINT 施法，选第一个敌人位置，无额外条件。
____exports.SPECS = {{itemName = "item_forbidden_staff", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero}}
return ____exports
