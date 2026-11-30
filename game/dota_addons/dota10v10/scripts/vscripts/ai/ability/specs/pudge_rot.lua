--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 帕吉 - 腐烂：NO_TARGET | TOGGLE，开着会持续掉自己的血。
-- 
-- 范围内有敌方英雄时开，没有就关。
____exports.SPECS = {{abilityName = "pudge_rot", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "rot_radius"}, action = {toggleByTarget = true}}}}
return ____exports
