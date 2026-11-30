--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 风行者 - 风行：NO_TARGET，闪避普攻。
-- 
-- 附近有敌方英雄，或靠近敌方建筑会挨塔打时开。
____exports.SPECS = {{abilityName = "windrunner_windrun", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}, {abilityName = "windrunner_windrun", targetSide = TargetSide.EnemyBuilding, condition = {target = {range = {lte = 800}}}}}
return ____exports
