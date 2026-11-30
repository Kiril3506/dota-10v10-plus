--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 狙击手 - 暗杀：UNIT_TARGET / ENEMY。
-- 
-- 冷却短，当远程消耗与收割；施法前摇长，敌人在普攻距离内时普攻更划算，只打够不着的。
____exports.SPECS = {{abilityName = "sniper_assassinate", targetSide = TargetSide.EnemyHero, condition = {target = {outOfAttackRange = true}}}}
return ____exports
