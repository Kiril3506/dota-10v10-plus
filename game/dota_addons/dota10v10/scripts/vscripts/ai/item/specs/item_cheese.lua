--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 奶酪（肉山掉落）：快被打死时吃；放在备用栏也能用。
____exports.SPECS = {{
    itemName = "item_cheese",
    priority = ItemPriority.Survival,
    targetSide = TargetSide.Self,
    condition = {self = {unitCondition = {healthPercent = {lte = 25}}}},
    usableFromBackpack = true
}}
return ____exports
