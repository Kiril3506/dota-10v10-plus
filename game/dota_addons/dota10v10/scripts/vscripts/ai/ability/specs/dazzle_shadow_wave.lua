--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 戴泽 - 暗影波：UNIT_TARGET / FRIENDLY，治疗弹跳并伤害被治疗单位身边的敌人。
-- 
-- 队友掉血就奶；另外对身边挤着一堆敌人的队友或己方小兵放，当伤害技能用。
____exports.SPECS = {{abilityName = "dazzle_shadow_wave", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 80}}}}}, {abilityName = "dazzle_shadow_wave", targetSide = TargetSide.FriendlyHero, condition = {target = {enemiesNearby = {range = 200, count = 3}}}}, {abilityName = "dazzle_shadow_wave", targetSide = TargetSide.FriendlyCreep, condition = {target = {enemiesNearby = {range = 200, count = 3}}}}}
return ____exports
