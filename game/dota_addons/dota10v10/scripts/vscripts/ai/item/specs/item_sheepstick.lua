--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 邪恶镰刀 / 死灵法杖（升级链）。
-- 邪恶镰刀跳过已被控目标，避免浪费；死灵法杖带伤害，目标已被控制也照放，让控制重叠。
____exports.SPECS = {{
    itemName = "item_sheepstick",
    priority = ItemPriority.Control,
    targetSide = TargetSide.EnemyHero,
    control = true,
    condition = {target = {unitCondition = {notActionable = true}}}
}, {itemName = "item_necronomicon_staff", priority = ItemPriority.Control, targetSide = TargetSide.EnemyHero, control = true}}
return ____exports
