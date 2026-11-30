--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 帕吉 - 肉盾：NO_TARGET。
-- 
-- 交战中掉了血就开。
____exports.SPECS = {{abilityName = "pudge_flesh_heap", targetSide = TargetSide.Self, condition = {self = {unitCondition = {healthPercent = {lte = 90}}, enemyHeroInRange = 900}}}}
return ____exports
