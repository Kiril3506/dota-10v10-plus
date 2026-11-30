--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 血魔 - 割裂：UNIT_TARGET / ENEMY。
-- 
-- 见到就放，不重复割裂同一目标。
____exports.SPECS = {{abilityName = "bloodseeker_rupture", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {noModifier = {"modifier_bloodseeker_rupture"}}}}}}
return ____exports
