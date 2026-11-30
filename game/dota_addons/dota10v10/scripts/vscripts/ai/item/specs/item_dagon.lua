--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 达贡（1~5 级共用同一条无条件伤害逻辑，合并一个文件维护）。
____exports.SPECS = {
    {itemName = "item_dagon", targetSide = TargetSide.EnemyHero, priority = ItemPriority.Damage},
    {itemName = "item_dagon_2", targetSide = TargetSide.EnemyHero, priority = ItemPriority.Damage},
    {itemName = "item_dagon_3", targetSide = TargetSide.EnemyHero, priority = ItemPriority.Damage},
    {itemName = "item_dagon_4", targetSide = TargetSide.EnemyHero, priority = ItemPriority.Damage},
    {itemName = "item_dagon_5", targetSide = TargetSide.EnemyHero, priority = ItemPriority.Damage}
}
return ____exports
