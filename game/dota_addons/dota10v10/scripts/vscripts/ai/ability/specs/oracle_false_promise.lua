--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 神谕者 - 虚妄之诺：UNIT_TARGET / FRIENDLY。
-- 
-- 保命大招，交战中给快死的队友（包括自己）。
____exports.SPECS = {{abilityName = "oracle_false_promise", targetSide = TargetSide.FriendlyHero, condition = {self = {enemyHeroInRange = 1200}, target = {unitCondition = {healthPercent = {lte = 35}}}}}}
return ____exports
