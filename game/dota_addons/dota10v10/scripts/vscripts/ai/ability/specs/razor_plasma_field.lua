--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local target = {rangeFromAbilityValue = "radius"}
____exports.SPECS = {{abilityName = "razor_plasma_field", targetSide = TargetSide.EnemyHero, condition = {target = target}}, {abilityName = "razor_plasma_field", targetSide = TargetSide.EnemyCreep, condition = {target = target}}}
return ____exports
