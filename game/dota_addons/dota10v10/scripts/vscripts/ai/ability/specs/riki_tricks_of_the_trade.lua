--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 绝杀秘技：POINT + AOE + CHANNELLED，召唤分身群殴目标。
-- 
-- 运行时同时带指向单位的位，指向敌人会被拒绝，强制点地。
-- 施法距离定义在 AbilityValues 的 AbilityCastRange 子字段，engine 自动探测读不到，需显式指定。
____exports.SPECS = {{abilityName = "riki_tricks_of_the_trade", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "AbilityCastRange", castMode = "targetPosition"}}}, {abilityName = "riki_tricks_of_the_trade", targetSide = TargetSide.EnemyCreep, condition = {target = {rangeFromAbilityValue = "AbilityCastRange", castMode = "targetPosition"}}}}
return ____exports
