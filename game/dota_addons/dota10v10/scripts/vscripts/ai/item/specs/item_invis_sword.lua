--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 影刃 / 白银之锋 / 无敌之刃（升级链）：决定上去打时隐身接近，决定撤退时隐身脱身。
____exports.SPECS = {
    {itemName = "item_invis_sword", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1500}, ignoresMagicImmune = true}, self = {stance = "fight"}}},
    {itemName = "item_invis_sword", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {stance = "retreat"}}},
    {itemName = "item_silver_edge", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1500}, ignoresMagicImmune = true}, self = {stance = "fight"}}},
    {itemName = "item_silver_edge", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {stance = "retreat"}}},
    {itemName = "item_silver_edge_2", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1500}, ignoresMagicImmune = true}, self = {stance = "fight"}}},
    {itemName = "item_silver_edge_2", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {stance = "retreat"}}}
}
return ____exports
