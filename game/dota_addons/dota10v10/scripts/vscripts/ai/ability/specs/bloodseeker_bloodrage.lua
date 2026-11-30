--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 血魔 - 血怒：NO_TARGET 自身增益。
-- 
-- 打架与推塔都开。
____exports.SPECS = {{abilityName = "bloodseeker_bloodrage", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}, {abilityName = "bloodseeker_bloodrage", targetSide = TargetSide.EnemyBuilding, condition = {self = {friendlyCreepNearby = {count = {gte = 1}}}, target = {range = {lte = 800}}}}}
return ____exports
