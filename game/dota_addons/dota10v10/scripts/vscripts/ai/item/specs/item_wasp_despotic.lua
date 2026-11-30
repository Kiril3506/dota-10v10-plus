--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 大核荣耀暴虐：NO_TARGET buff，900 范围内有敌人即用。
____exports.SPECS = {{itemName = "item_wasp_despotic", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}, count = {gte = 1}, ignoresMagicImmune = true}}}}
return ____exports
