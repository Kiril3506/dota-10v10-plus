--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 部署炮塔：炮塔导弹作用半径远大于 cast range，放宽搜索到 1800 并投影到 cast range 边缘。
____exports.SPECS = {{abilityName = "tinker_deploy_turrets", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1800}, castMode = "projectedOnCastRange"}}}, {abilityName = "tinker_deploy_turrets", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 2}}, ability = {level = {gte = 2}}}}}
return ____exports
