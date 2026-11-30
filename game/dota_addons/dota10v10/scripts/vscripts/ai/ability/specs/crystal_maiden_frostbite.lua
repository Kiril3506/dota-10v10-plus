--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 冰封禁制：打野时控制较耐打的目标。
____exports.SPECS = {{abilityName = "crystal_maiden_frostbite", targetSide = TargetSide.EnemyHero}, {abilityName = "crystal_maiden_frostbite", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {health = {gte = 1001}, neutralOnly = true}, count = {gte = 1}}, ability = {level = {gte = 1}}}}}
return ____exports
