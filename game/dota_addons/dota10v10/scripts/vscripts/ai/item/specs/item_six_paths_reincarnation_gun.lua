--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- Six Paths Reincarnation Gun: use the no-target combat buff near enemy heroes.
____exports.SPECS = {{itemName = "item_six_paths_reincarnation_gun", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, ignoresMagicImmune = true}}}}
return ____exports
