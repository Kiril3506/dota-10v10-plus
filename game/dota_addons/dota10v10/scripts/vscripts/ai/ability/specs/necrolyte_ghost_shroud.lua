--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死灵法师 - 幽魂护罩：NO_TARGET。
-- 
-- 敌人进入减速范围就开。
____exports.SPECS = {{abilityName = "necrolyte_ghost_shroud", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "slow_aoe"}}}}
return ____exports
