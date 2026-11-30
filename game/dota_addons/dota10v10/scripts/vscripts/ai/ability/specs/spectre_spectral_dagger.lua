--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 幽鬼之刃：POINT + UNIT_TARGET / ENEMY / HERO。
____exports.SPECS = {{abilityName = "spectre_spectral_dagger", targetSide = TargetSide.EnemyHero, condition = {ability = {level = {gte = 3}}}}, {abilityName = "spectre_spectral_dagger", targetSide = TargetSide.EnemyCreep, condition = {target = {castMode = "targetPosition"}}}}
return ____exports
