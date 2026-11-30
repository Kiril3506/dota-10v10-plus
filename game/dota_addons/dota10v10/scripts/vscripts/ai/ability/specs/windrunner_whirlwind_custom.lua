--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 旋风：搜索范围内有敌方英雄时施放，仅有普通单位时留给怪群。
____exports.SPECS = {{abilityName = "windrunner_whirlwind_custom", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "search_radius_bonus", rangeFromAttackRange = true}}}, {abilityName = "windrunner_whirlwind_custom", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 3}, rangeFromAbilityValue = "search_radius_bonus", rangeFromAttackRange = true}}}}
return ____exports
