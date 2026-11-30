--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 魔龙狂舞：NO_TARGET buff，1200 范围内有敌人即用。
____exports.SPECS = {{itemName = "item_magic_crit_blade", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, count = {gte = 1}, ignoresMagicImmune = true}}}}
return ____exports
