--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 赏金猎人 - 暗影步：NO_TARGET。
-- 
-- 附近出现敌方英雄就隐身，逃跑时躲开，开战时摸过去打出眩晕；已隐身不重复开。
____exports.SPECS = {{abilityName = "bounty_hunter_wind_walk", targetSide = TargetSide.EnemyHero, condition = {self = {unitCondition = {noModifier = {"modifier_bounty_hunter_wind_walk"}}}, target = {range = {lte = 1800}}}}}
return ____exports
