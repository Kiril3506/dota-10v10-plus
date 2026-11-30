--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死亡脉冲：有效范围内有英雄时施放，只有兵群时也可清线。
____exports.SPECS = {{abilityName = "necrolyte_death_pulse", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "area_of_effect"}}}, {abilityName = "necrolyte_death_pulse", targetSide = TargetSide.EnemyCreep, condition = {target = {rangeFromAbilityValue = "area_of_effect"}}}}
return ____exports
