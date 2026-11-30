--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 初音飞踢：UNIT_TARGET + AOE / ENEMY / HERO+BASIC。
-- 
-- 施法距离定义在 AbilityValues 的 AbilityCastRange 子字段，engine 自动探测读不到，需显式指定。
____exports.SPECS = {{abilityName = "liu_kick", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "AbilityCastRange"}}}, {abilityName = "liu_kick", targetSide = TargetSide.EnemyCreep, condition = {target = {rangeFromAbilityValue = "AbilityCastRange"}}}}
return ____exports
