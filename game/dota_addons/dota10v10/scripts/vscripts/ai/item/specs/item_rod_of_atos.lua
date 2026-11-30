--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 阿托斯之棍：缠住敌方英雄，跳过已被控制或已被缠住的目标。
____exports.SPECS = {{
    itemName = "item_rod_of_atos",
    priority = ItemPriority.Control,
    targetSide = TargetSide.EnemyHero,
    control = true,
    condition = {target = {unitCondition = {notActionable = true, noModifier = {"modifier_rod_of_atos_debuff"}}}}
}}
return ____exports
