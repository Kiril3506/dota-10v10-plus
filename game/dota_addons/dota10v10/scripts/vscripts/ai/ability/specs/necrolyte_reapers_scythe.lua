--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死神镰刀：目标生命较低时施放。
____exports.SPECS = {{abilityName = "necrolyte_reapers_scythe", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {healthPercent = {lte = 50}}}}}}
return ____exports
