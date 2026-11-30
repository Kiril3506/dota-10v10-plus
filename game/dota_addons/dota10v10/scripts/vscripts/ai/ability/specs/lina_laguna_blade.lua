--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 神灭斩：UNIT_TARGET / ENEMY / HERO+BASIC。
____exports.SPECS = {{abilityName = "lina_laguna_blade", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {healthPercent = {lte = 80}}}}}}
return ____exports
