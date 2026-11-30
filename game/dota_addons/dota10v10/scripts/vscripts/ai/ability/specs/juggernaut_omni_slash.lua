--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 主宰 - 无敌斩：UNIT_TARGET / ENEMY。
-- 
-- 期间无敌，见到就放，兼作开团与躲技能。剑刃风暴期间放不出来，等它结束再放，免得每 tick 空下令。
____exports.SPECS = {{abilityName = "juggernaut_omni_slash", targetSide = TargetSide.EnemyHero, condition = {self = {unitCondition = {noModifier = {"modifier_juggernaut_blade_fury"}}}}}}
return ____exports
