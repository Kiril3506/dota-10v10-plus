--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 暗影法杖：纯伤害，简单粗暴直接放。
____exports.SPECS = {{itemName = "item_shadow_impact", priority = ItemPriority.Damage, targetSide = TargetSide.EnemyHero}}
return ____exports
