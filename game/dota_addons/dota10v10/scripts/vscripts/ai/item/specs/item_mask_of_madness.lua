--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 疯狂面具：开启后无法施法，等技能交出去再开，转为普攻输出。
____exports.SPECS = {{itemName = "item_mask_of_madness", priority = ItemPriority.Buff, targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, ignoresMagicImmune = true}, self = {abilitiesOnCooldown = {seconds = 4, count = 1}}}}}
return ____exports
