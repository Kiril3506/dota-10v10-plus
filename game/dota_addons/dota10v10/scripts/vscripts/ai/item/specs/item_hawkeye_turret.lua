--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 鹰眼炮台：NO_TARGET buff 范围内有敌人即用。
____exports.SPECS = {{itemName = "item_hawkeye_turret", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}}}}
return ____exports
