--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 禁忌战刃：T5 纯伤害，不检控制。
____exports.SPECS = {{itemName = "item_forbidden_blade", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero}}
return ____exports
