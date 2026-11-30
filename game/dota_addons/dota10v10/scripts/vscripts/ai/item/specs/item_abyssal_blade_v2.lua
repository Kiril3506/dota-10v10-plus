--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 深渊之刃 / 一闪（升级链）：目标已被控制也照放，让控制重叠，避免对单人玩家无缝连控。
____exports.SPECS = {{
    itemName = "item_abyssal_blade_v2",
    priority = ItemPriority.Control,
    targetSide = TargetSide.EnemyHero,
    control = true,
    condition = {self = {unitCondition = {healthPercent = {gte = 20}}}}
}, {
    itemName = "item_abyssal_blade",
    priority = ItemPriority.Control,
    targetSide = TargetSide.EnemyHero,
    control = true,
    condition = {self = {unitCondition = {healthPercent = {gte = 20}}}}
}}
return ____exports
