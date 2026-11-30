--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 风行者 - 集中火力：UNIT_TARGET / ENEMY。
-- 
-- 冷却短，打架与推塔都放。
____exports.SPECS = {{abilityName = "windrunner_focusfire", targetSide = TargetSide.EnemyHero}, {abilityName = "windrunner_focusfire", targetSide = TargetSide.EnemyBuilding, condition = {self = {friendlyCreepNearby = {count = {gte = 1}}}}}}
return ____exports
