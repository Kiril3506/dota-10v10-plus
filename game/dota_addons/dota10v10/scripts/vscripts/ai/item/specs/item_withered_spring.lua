--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 生命之心：治疗类，1200 内有敌人且残血才用。
____exports.SPECS = {{itemName = "item_withered_spring", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, count = {gte = 1}, ignoresMagicImmune = true}, self = {unitCondition = {healthPercent = {lte = 50}}}}}}
return ____exports
