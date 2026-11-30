--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 缚灵索 / 风暴之锤（升级链）：POINT 施法，无条件释放——bot 视野内可能只有 1 个敌人，不设数量下限。
____exports.SPECS = {{itemName = "item_gungir_2", priority = ItemPriority.Control, targetSide = TargetSide.EnemyHero}, {itemName = "item_gungir", priority = ItemPriority.Control, targetSide = TargetSide.EnemyHero}}
return ____exports
