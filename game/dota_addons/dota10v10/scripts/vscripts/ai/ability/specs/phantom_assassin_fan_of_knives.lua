--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 刀阵旋风：NO_TARGET，穿魔法免疫。
-- 
-- KV 无施法距离字段，以 AbilityValues 的 radius 作为搜索上限。
____exports.SPECS = {{abilityName = "phantom_assassin_fan_of_knives", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "radius", ignoresMagicImmune = true}}}, {abilityName = "phantom_assassin_fan_of_knives", targetSide = TargetSide.EnemyCreep, condition = {target = {rangeFromAbilityValue = "radius", ignoresMagicImmune = true}}}}
return ____exports
