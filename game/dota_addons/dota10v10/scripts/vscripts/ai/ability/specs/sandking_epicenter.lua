--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 沙王 - 地震：NO_TARGET，施法前需要引导。
-- 
-- 引导会被打断，只在身边敌人被硬控时放。
____exports.SPECS = {{abilityName = "sandking_epicenter", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "epicenter_radius_base", unitCondition = {disabled = "hard"}}}}}
return ____exports
